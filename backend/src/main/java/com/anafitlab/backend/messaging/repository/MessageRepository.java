package com.anafitlab.backend.messaging.repository;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.messaging.entity.Message;

public interface MessageRepository extends JpaRepository<Message, UUID> {

	Optional<Message> findByIdAndCoachClientId(UUID id, UUID coachClientId);

	/** Marks the other person's unread messages in the conversation as read; returns the rows changed. */
	@Transactional
	@Modifying(clearAutomatically = true, flushAutomatically = true)
	@Query("""
			UPDATE Message m SET m.readAt = :at
			WHERE m.coachClientId = :coachClientId AND m.senderId <> :readerId AND m.readAt IS NULL
			""")
	int markRead(@Param("coachClientId") UUID coachClientId, @Param("readerId") UUID readerId,
			@Param("at") Instant at);

	/** Unread messages sent by the other person, across all the user's relationships (any status). */
	@Query("""
			SELECT count(m) FROM Message m, CoachClient c
			WHERE m.coachClientId = c.id AND (c.coachId = :userId OR c.clientId = :userId)
			  AND m.senderId <> :userId AND m.readAt IS NULL
			""")
	long countUnreadFor(@Param("userId") UUID userId);

}
