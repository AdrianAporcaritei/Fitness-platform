package com.anafitlab.backend.profile.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.format.annotation.DateTimeFormat.ISO;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.MeasurementListResponse;
import com.anafitlab.backend.profile.dto.MeasurementResponse;
import com.anafitlab.backend.profile.dto.SaveMeasurementRequest;
import com.anafitlab.backend.profile.service.MeasurementService;

import jakarta.validation.Valid;

@RestController
class MeasurementController {

	private final MeasurementService measurements;

	MeasurementController(MeasurementService measurements) {
		this.measurements = measurements;
	}

	@GetMapping("/clients/{clientId}/measurements")
	MeasurementListResponse list(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(required = false) @DateTimeFormat(iso = ISO.DATE) LocalDate from) {
		return measurements.list(current, clientId, from);
	}

	@PostMapping("/clients/{clientId}/measurements")
	@ResponseStatus(HttpStatus.CREATED)
	MeasurementResponse create(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody SaveMeasurementRequest request) {
		return measurements.create(current, clientId, request);
	}

	@PutMapping("/clients/{clientId}/measurements/{id}")
	MeasurementResponse update(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody SaveMeasurementRequest request) {
		return measurements.update(current, clientId, id, request);
	}

	@DeleteMapping("/clients/{clientId}/measurements/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		measurements.delete(current, clientId, id);
	}

}
