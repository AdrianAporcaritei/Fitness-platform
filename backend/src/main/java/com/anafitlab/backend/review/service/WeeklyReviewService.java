package com.anafitlab.backend.review.service;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.ConstraintViolations;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.validation.TrimmedText;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.service.AuthorLookup;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.review.dto.CreateWeeklyReviewRequest;
import com.anafitlab.backend.review.dto.UpdateWeeklyReviewRequest;
import com.anafitlab.backend.review.dto.WeeklyReviewPageResponse;
import com.anafitlab.backend.review.dto.WeeklyReviewResponse;
import com.anafitlab.backend.review.entity.WeeklyReview;
import com.anafitlab.backend.review.repository.WeeklyReviewRepository;

/**
 * A coach's review of a client's calendar week. Everyone with read access sees every review of the client; only the
 * author, as a coach with an ACTIVE relationship, writes. Not audited.
 */
@Service
public class WeeklyReviewService {

	private static final String UNIQUE_CONSTRAINT = "uq_weekly_review_client_coach_week";

	private final ClientAccessPolicy policy;
	private final WeeklyReviewRepository reviews;
	private final CoachClientRepository relationships;
	private final AuthorLookup authors;
	private final ClientToday clientToday;
	private final NotificationService notifications;
	private final TransactionTemplate separateRead;

	WeeklyReviewService(ClientAccessPolicy policy, WeeklyReviewRepository reviews,
			CoachClientRepository relationships, AuthorLookup authors, ClientToday clientToday,
			NotificationService notifications, PlatformTransactionManager transactionManager) {
		this.policy = policy;
		this.reviews = reviews;
		this.relationships = relationships;
		this.authors = authors;
		this.clientToday = clientToday;
		this.notifications = notifications;
		this.separateRead = new TransactionTemplate(transactionManager);
		this.separateRead.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
		this.separateRead.setReadOnly(true);
	}

	/** Newest week first, then newest review first. */
	@Transactional(readOnly = true)
	public WeeklyReviewPageResponse list(CurrentUser current, UUID clientId, int page, int size) {
		policy.requireReadAccess(current, clientId);
		boolean canWrite = canWrite(current, clientId);
		Page<WeeklyReview> found = reviews.findByClientIdOrderByWeekStartDescCreatedAtDesc(clientId,
				PageRequest.of(page, size));
		Map<UUID, AuthorResponse> coaches = authors.byIds(found.map(WeeklyReview::getCoachId).toList());
		List<WeeklyReviewResponse> items = found.stream()
			.map(r -> WeeklyReviewResponse.from(r, coaches.get(r.getCoachId()),
					canWrite && current.id().equals(r.getCoachId())))
			.toList();
		ZoneId zone = clientToday.zoneOf(clientId);
		return new WeeklyReviewPageResponse(items, page, size, found.getTotalElements(), found.getTotalPages(),
				currentWeekStart(zone), firstWeekStart(clientId, zone));
	}

	@Transactional
	public WeeklyReviewResponse create(CurrentUser current, UUID clientId, CreateWeeklyReviewRequest request) {
		requireCoachWriteAccess(current, clientId);
		String message = TrimmedText.required(request.message(), "message");
		ZoneId zone = clientToday.zoneOf(clientId);
		LocalDate first = firstWeekStart(clientId, zone);
		// Writes always have a current ACTIVE relationship; a missing start date leaves no lower bound.
		ReviewWeeks.check(request.weekStart(), currentWeekStart(zone), first == null ? LocalDate.MIN : first);
		reviews.findByClientIdAndCoachIdAndWeekStart(clientId, current.id(), request.weekStart())
			.ifPresent(existing -> {
				throw new WeeklyReviewExistsException(existing.getId());
			});
		WeeklyReview review = new WeeklyReview();
		review.setClientId(clientId);
		review.setCoachId(current.id());
		review.setWeekStart(request.weekStart());
		review.setRating(request.rating().shortValue());
		review.setMessage(message);
		WeeklyReview saved;
		try {
			saved = reviews.saveAndFlush(review);
		}
		catch (DataIntegrityViolationException e) {
			if (ConstraintViolations.violates(e, UNIQUE_CONSTRAINT)) {
				throw raceLost(clientId, current.id(), request.weekStart(), e);
			}
			throw e;
		}
		notifications.notify(current.id(), clientId, NotificationType.WEEKLY_REVIEW_POSTED,
				NotificationPayload.weeklyReviewPosted(saved.getId(), saved.getWeekStart()));
		return respond(saved);
	}

	/** Rating and message only; the week never changes. Author only. */
	@Transactional
	public WeeklyReviewResponse update(CurrentUser current, UUID clientId, UUID id,
			UpdateWeeklyReviewRequest request) {
		requireCoachWriteAccess(current, clientId);
		WeeklyReview review = findOwn(current, clientId, id);
		String message = TrimmedText.required(request.message(), "message");
		review.setRating(request.rating().shortValue());
		review.setMessage(message);
		return respond(reviews.saveAndFlush(review));
	}

	@Transactional
	public void delete(CurrentUser current, UUID clientId, UUID id) {
		requireCoachWriteAccess(current, clientId);
		reviews.delete(findOwn(current, clientId, id));
	}

	private boolean canWrite(CurrentUser current, UUID clientId) {
		return current.role() == Role.COACH && policy.canWrite(current, clientId);
	}

	private void requireCoachWriteAccess(CurrentUser current, UUID clientId) {
		policy.requireWriteAccess(current, clientId);
		if (current.role() != Role.COACH) {
			throw new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND");
		}
	}

	/** Missing, another client's or another coach's review: all 404. */
	private WeeklyReview findOwn(CurrentUser current, UUID clientId, UUID id) {
		return reviews.findByIdAndClientId(id, clientId)
			.filter(r -> current.id().equals(r.getCoachId()))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WEEKLY_REVIEW_NOT_FOUND"));
	}

	private LocalDate currentWeekStart(ZoneId zone) {
		return ReviewWeeks.monday(clientToday.ofZone(zone.getId()));
	}

	private LocalDate firstWeekStart(UUID clientId, ZoneId zone) {
		return relationships.findCurrentByClientId(clientId)
			.filter(link -> link.getStartedAt() != null)
			.map(link -> ReviewWeeks.firstWeekStart(link.getStartedAt(), zone))
			.orElse(null);
	}

	/**
	 * A concurrent request saved the same week first. This transaction is aborted, so the winner is read in a
	 * separate one.
	 */
	private RuntimeException raceLost(UUID clientId, UUID coachId, LocalDate weekStart,
			DataIntegrityViolationException cause) {
		UUID existingId = separateRead
			.execute(status -> reviews.findByClientIdAndCoachIdAndWeekStart(clientId, coachId, weekStart)
				.map(WeeklyReview::getId)
				.orElse(null));
		return existingId == null ? cause : new WeeklyReviewExistsException(existingId);
	}

	private WeeklyReviewResponse respond(WeeklyReview review) {
		AuthorResponse coach = authors.byIds(Set.of(review.getCoachId())).get(review.getCoachId());
		return WeeklyReviewResponse.from(review, coach, true);
	}

}
