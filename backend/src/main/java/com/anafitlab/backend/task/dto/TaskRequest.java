package com.anafitlab.backend.task.dto;

import java.time.LocalDate;

/** Title and description are trimmed and checked in the service; the whole task content is replaced on update. */
public record TaskRequest(String title, String description, LocalDate dueDate) {

}
