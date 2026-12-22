package com.anafitlab.backend.review.service;

import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.dao.DataIntegrityViolationException;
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
import com.anafitlab.backend.review.dto.NutritionDayReviewResponse;
import com.anafitlab.backend.review.dto.NutritionDayReviewsResponse;
import com.anafitlab.backend.review.dto.SetNutritionDayReviewRequest;
import com.anafitlab.backend.review.entity.NutritionDayReview;
import com.anafitlab.backend.review.repository.NutritionDayReviewRepository;

/**
 * A coach's feedback on what the client ate on one day (the client's calendar date). Everyone with read access sees
 * every coach's feedback; only the author, as a coach with an ACTIVE relationship, writes. PUT is an upsert of the
 * caller's own row. Not audited.
 */
@Service
public class NutritionDayReviewService {

	private static final String UNIQUE_CONSTRAINT = "uq_nutrition_day_review_client_coach_day";

	private final ClientAccessPolicy policy;
	private final NutritionDayReviewRepository reviews;
	private final CoachClientRepository relationships;
	private final AuthorLookup authors;
	private final ClientToday clientToday;
	private final NotificationService notifications;
	private final TransactionTemplate writes;

	NutritionDayReviewService(ClientAccessPolicy policy, NutritionDayReviewRepository reviews,
			CoachClientRepository relationships, AuthorLookup authors, ClientToday clientToday,
			NotificationService notifications, PlatformTransactionManager transactionManager) {
		this.policy = policy;
		this.reviews = reviews;
		this.relationships = relationships;
		this.authors = authors;
		this.clientToday = clientToday;
		this.notifications = notifications;
		this.writes = new TransactionTemplate(transactionManager);
		this.writes.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
	}

	/** Every coach's feedback for the day, oldest first. */
	@Transactional(readOnly = true)
	public NutritionDayReviewsResponse list(CurrentUser current, UUID clientId, LocalDate date) {
		policy.requireReadAccess(current, clientId);
		boolean canEdit = canWrite(current, clientId);
		boolean canWrite = canEdit && dayAllowed(clientId, date);
		List<NutritionDayReview> found = reviews.findByClientIdAndDayOrderByCreatedAtAsc(clientId, date);
		Map<UUID, AuthorResponse> coaches = authors.byIds(found.stream().map(NutritionDayReview::getCoachId).toList());
		List<NutritionDayReviewResponse> items = found.stream()
			.map(r -> NutritionDayReviewResponse.from(r, coaches.get(r.getCoachId()),
					canEdit && current.id().equals(r.getCoachId())))
			.toList();
		return new NutritionDayReviewsResponse(date, items, canWrite);
	}

	/**
	 * Creates or replaces the caller's own feedback for the day; always 200. Not one transaction: an insert that loses
	 * the race on the unique constraint aborts its transaction, so the winner is then updated in a new one.
	 */
	public NutritionDayReviewResponse set(CurrentUser current, UUID clientId, LocalDate day,
			SetNutritionDayReviewRequest request) {
		requireCoachWriteAccess(current, clientId);
		String message = TrimmedText.optional(request.message(), "message");
		checkDay(clientId, day);
		NutritionDayReview saved;
		try {
			saved = writes.execute(status -> upsert(clientId, current.id(), day, request, message));
		}
		catch (DataIntegrityViolationException e) {
			if (!ConstraintViolations.violates(e, UNIQUE_CONSTRAINT)) {
				throw e;
			}
			saved = writes.execute(status -> upsert(clientId, current.id(), day, request, message));
		}
		return respond(saved);
	}

	@Transactional
	public void delete(CurrentUser current, UUID clientId, LocalDate day) {
		requireCoachWriteAccess(current, clientId);
		NutritionDayReview review = reviews.findByClientIdAndCoachIdAndDay(clientId, current.id(), day)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "NUTRITION_DAY_REVIEW_NOT_FOUND"));
		reviews.delete(review);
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

	private boolean dayAllowed(UUID clientId, LocalDate day) {
		ZoneId zone = clientToday.zoneOf(clientId);
		return ReviewDays.allowed(day, clientToday.ofZone(zone.getId()), firstDay(clientId, zone));
	}

	private void checkDay(UUID clientId, LocalDate day) {
		ZoneId zone = clientToday.zoneOf(clientId);
		ReviewDays.check(day, clientToday.ofZone(zone.getId()), firstDay(clientId, zone));
	}

	/** The current relationship's start in the client's zone; a missing start date leaves no lower bound. */
	private LocalDate firstDay(UUID clientId, ZoneId zone) {
		return relationships.findCurrentByClientId(clientId)
			.filter(link -> link.getStartedAt() != null)
			.map(link -> ReviewDays.firstDay(link.getStartedAt(), zone))
			.orElse(LocalDate.MIN);
	}

	private static NutritionDayReview newReview(UUID clientId, UUID coachId, LocalDate day) {
		NutritionDayReview review = new NutritionDayReview();
		review.setClientId(clientId);
		review.setCoachId(coachId);
		review.setDay(day);
		return review;
	}

	private NutritionDayReview upsert(UUID clientId, UUID coachId, LocalDate day,
			SetNutritionDayReviewRequest request, String message) {
		NutritionDayReview review = reviews.findByClientIdAndCoachIdAndDay(clientId, coachId, day)
			.orElseGet(() -> newReview(clientId, coachId, day));
		review.setVerdict(request.verdict());
		review.setMessage(message);
		NutritionDayReview saved = reviews.saveAndFlush(review);
		notifications.notifyGrouped(coachId, clientId, NotificationType.NUTRITION_DAY_REVIEWED,
				NotificationPayload.nutritionDayReviewed(day),
				NotificationService.groupKey(NotificationType.NUTRITION_DAY_REVIEWED, clientId, day));
		return saved;
	}

	private NutritionDayReviewResponse respond(NutritionDayReview review) {
		AuthorResponse coach = authors.byIds(Set.of(review.getCoachId())).get(review.getCoachId());
		return NutritionDayReviewResponse.from(review, coach, true);
	}

}
