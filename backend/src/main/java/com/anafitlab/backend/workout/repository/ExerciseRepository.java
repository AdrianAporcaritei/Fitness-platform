package com.anafitlab.backend.workout.repository;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.workout.entity.Exercise;

public interface ExerciseRepository extends JpaRepository<Exercise, UUID> {

	/** Global exercises and the coach's own among the given ids; deleted ones included. */
	@Query("select e from Exercise e where e.id in :ids and (e.ownerId is null or e.ownerId = :coachId)")
	List<Exercise> findVisible(@Param("ids") Collection<UUID> ids, @Param("coachId") UUID coachId);

}
