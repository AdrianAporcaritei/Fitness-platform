package com.anafitlab.backend.task.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.task.dto.TaskPageResponse;
import com.anafitlab.backend.task.dto.TaskRequest;
import com.anafitlab.backend.task.dto.TaskResponse;
import com.anafitlab.backend.task.service.TaskService;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/clients/{clientId}/tasks")
class TaskController {

	private final TaskService tasks;

	TaskController(TaskService tasks) {
		this.tasks = tasks;
	}

	@GetMapping
	List<TaskResponse> listOpen(CurrentUser current, @PathVariable UUID clientId) {
		return tasks.listOpen(current, clientId);
	}

	@GetMapping("/history")
	TaskPageResponse history(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 50, message = "MAX") int size) {
		return tasks.listClosed(current, clientId, page, size);
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	TaskResponse create(CurrentUser current, @PathVariable UUID clientId, @RequestBody TaskRequest request) {
		return tasks.create(current, clientId, request);
	}

	@PutMapping("/{id}")
	TaskResponse update(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@RequestBody TaskRequest request) {
		return tasks.update(current, clientId, id, request);
	}

	@PostMapping("/{id}/cancel")
	TaskResponse cancel(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		return tasks.cancel(current, clientId, id);
	}

	@PutMapping("/{id}/done")
	TaskResponse complete(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		return tasks.complete(current, clientId, id);
	}

	@DeleteMapping("/{id}/done")
	TaskResponse reopen(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		return tasks.reopen(current, clientId, id);
	}

}
