package com.anafitlab.backend.admin.dto;

import java.util.List;

public record AdminUserPage(List<AdminUser> items, int page, int size, long totalItems, int totalPages) {
}
