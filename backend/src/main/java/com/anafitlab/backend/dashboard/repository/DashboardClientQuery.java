package com.anafitlab.backend.dashboard.repository;

import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.client.entity.RelationshipStatus;

/** The coach's current clients (ACTIVE and PAUSED) with the time zone each one's dates follow. */
@Repository
public class DashboardClientQuery {

	private final NamedParameterJdbcTemplate jdbc;

	DashboardClientQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record DashboardClient(UUID id, String name, RelationshipStatus status, String timezone,
			String avatar) {
	}

	public List<DashboardClient> clients(UUID coachId) {
		return jdbc.query("""
				SELECT u.id, u.first_name || ' ' || u.last_name AS name, c.status, u.timezone, u.avatar
				FROM coach_client c JOIN app_user u ON u.id = c.client_id
				WHERE c.coach_id = :coachId AND c.status IN ('ACTIVE', 'PAUSED')
				ORDER BY lower(u.first_name || ' ' || u.last_name), u.id
				""", new MapSqlParameterSource("coachId", coachId),
				(rs, n) -> new DashboardClient(rs.getObject("id", UUID.class), rs.getString("name"),
						RelationshipStatus.valueOf(rs.getString("status")), rs.getString("timezone"),
						rs.getString("avatar")));
	}

}
