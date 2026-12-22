package com.anafitlab.backend.auth.repository;

import java.util.UUID;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

/**
 * Account deletion (domain model 8.2). The database cascade does the deleting; only what it does not cover is
 * explicit here. JDBC, so the persistence context holds nothing for the deleted rows.
 */
@Repository
public class AccountDeletionQueries {

	private final JdbcTemplate jdbc;

	AccountDeletionQueries(JdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * Locks the user row until the transaction ends; a missing row locks nothing. A second deletion waits here, and
	 * so does any insert that references the user, such as a login's audit row. Plain SQL because it has to be FOR
	 * UPDATE: the weaker FOR NO KEY UPDATE does not block foreign key checks.
	 */
	public void lockUser(UUID userId) {
		jdbc.queryForList("SELECT id FROM app_user WHERE id = ? FOR UPDATE", userId);
	}

	/** Used invites hold the client's name and email as the coach typed them. */
	public void deleteInvitesUsedBy(UUID clientId) {
		jdbc.update("DELETE FROM coach_invite WHERE used_by_client_id = ?", clientId);
	}

	/** Must run before the user is deleted: the cascade nulls the ids these rows are found by. */
	public void clearAuditIps(UUID userId) {
		jdbc.update("UPDATE audit_log SET ip_address = NULL WHERE actor_user_id = ? OR subject_user_id = ?", userId,
				userId);
	}

	/** entity_id has no foreign key, so no cascade removes the user's id from it. */
	public void clearAuditEntityIds(UUID userId) {
		jdbc.update("UPDATE audit_log SET entity_id = NULL WHERE entity_id = ?", userId);
	}

	public void deleteUser(UUID userId) {
		jdbc.update("DELETE FROM app_user WHERE id = ?", userId);
	}

}
