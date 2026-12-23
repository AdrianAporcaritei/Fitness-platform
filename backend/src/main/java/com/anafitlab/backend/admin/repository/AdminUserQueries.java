package com.anafitlab.backend.admin.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.admin.dto.AdminCurrentCoach;
import com.anafitlab.backend.admin.dto.AdminOverview;
import com.anafitlab.backend.admin.dto.AdminUser;
import com.anafitlab.backend.admin.dto.AdminUserRole;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.common.util.LikePatterns;

/** Account data of coaches and clients for the admin area. ADMIN accounts are never read. */
@Repository
public class AdminUserQueries {

	private static final String SELECT = """
			SELECT u.id, u.email, u.first_name, u.last_name, u.role, u.status, u.locale, u.created_at, u.email_verified_at,
			       GREATEST(u.last_login_at, (SELECT max(t.created_at) FROM refresh_token t WHERE t.user_id = u.id)) AS last_active_at,
			       CASE WHEN u.role = 'COACH' THEN (SELECT count(*) FROM coach_client c
			            WHERE c.coach_id = u.id AND c.status IN ('ACTIVE', 'PAUSED')) END AS client_count,
			       cur.status AS relationship_status, co.id AS coach_id, co.first_name AS coach_first_name, co.last_name AS coach_last_name
			FROM app_user u
			LEFT JOIN coach_client cur ON cur.client_id = u.id AND cur.status IN ('ACTIVE', 'PAUSED')
			LEFT JOIN app_user co ON co.id = cur.coach_id
			WHERE u.role IN ('COACH', 'CLIENT')
			""";

	private static final String OVERVIEW = """
			SELECT count(*) FILTER (WHERE role = 'COACH') AS coaches,
			       count(*) FILTER (WHERE role = 'CLIENT') AS clients,
			       count(*) FILTER (WHERE created_at >= :since7) AS signups_7,
			       count(*) FILTER (WHERE created_at >= :since30) AS signups_30,
			       count(*) FILTER (WHERE status = 'PENDING') AS pending,
			       count(*) FILTER (WHERE status = 'SUSPENDED') AS suspended
			FROM app_user
			WHERE role IN ('COACH', 'CLIENT')
			""";

	private final NamedParameterJdbcTemplate jdbc;

	AdminUserQueries(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Result(List<AdminUser> rows, long total) {
	}

	/** @param since7 signups from this moment on count as the last 7 days; {@code since30} likewise */
	public AdminOverview overview(Instant since7, Instant since30, boolean coachSignupEnabled) {
		MapSqlParameterSource params = new MapSqlParameterSource("since7", Timestamp.from(since7))
			.addValue("since30", Timestamp.from(since30));
		return jdbc.queryForObject(OVERVIEW, params,
				(rs, n) -> new AdminOverview(rs.getLong("coaches"), rs.getLong("clients"), rs.getLong("signups_7"),
						rs.getLong("signups_30"), rs.getLong("pending"), rs.getLong("suspended"), coachSignupEnabled));
	}

	public Optional<AdminUser> find(UUID id) {
		return jdbc.query(SELECT + " AND u.id = :id", new MapSqlParameterSource("id", id), (rs, n) -> row(rs))
			.stream()
			.findFirst();
	}

	/**
	 * One page, newest signup first.
	 *
	 * @param search null or blank for no search; otherwise a case-insensitive substring of name or email
	 * @param status null for every status
	 */
	public Result find(AdminUserRole role, String search, UserStatus status, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("role", role.name());
		String where = " AND u.role = :role";
		if (status != null) {
			where += " AND u.status = :status";
			params.addValue("status", status.name());
		}
		if (search != null && !search.isBlank()) {
			where += " AND (lower(u.first_name || ' ' || u.last_name) LIKE :pattern ESCAPE '\\'"
					+ " OR lower(u.email) LIKE :pattern ESCAPE '\\')";
			params.addValue("pattern", LikePatterns.contains(search));
		}

		Long total = jdbc.queryForObject("SELECT count(*) FROM app_user u WHERE u.role IN ('COACH', 'CLIENT')" + where,
				params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		List<AdminUser> rows = jdbc.query(
				SELECT + where + " ORDER BY u.created_at DESC, u.id LIMIT :limit OFFSET :offset", params,
				(rs, n) -> row(rs));
		return new Result(rows, total == null ? 0 : total);
	}

	private static AdminUser row(ResultSet rs) throws SQLException {
		Long clientCount = rs.getObject("client_count", Long.class);
		UUID coachId = rs.getObject("coach_id", UUID.class);
		AdminCurrentCoach coach = coachId == null ? null
				: new AdminCurrentCoach(coachId, rs.getString("coach_first_name"), rs.getString("coach_last_name"),
						RelationshipStatus.valueOf(rs.getString("relationship_status")));
		return new AdminUser(rs.getObject("id", UUID.class), rs.getString("email"), rs.getString("first_name"),
				rs.getString("last_name"), AdminUserRole.valueOf(rs.getString("role")),
				UserStatus.valueOf(rs.getString("status")), rs.getString("locale"),
				instant(rs.getTimestamp("created_at")), instant(rs.getTimestamp("email_verified_at")),
				instant(rs.getTimestamp("last_active_at")), clientCount == null ? null : Math.toIntExact(clientCount),
				coach);
	}

	private static Instant instant(Timestamp timestamp) {
		return timestamp == null ? null : timestamp.toInstant();
	}

}
