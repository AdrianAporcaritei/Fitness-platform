package com.anafitlab.backend.auth.dto;

import com.anafitlab.backend.common.validation.ValidLocale;
import com.anafitlab.backend.common.validation.ValidTimezone;

import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** Every field is optional; null means unchanged. A present name must not be blank; an empty avatar removes it. */
public record UpdateMeRequest(
		@Pattern(regexp = ".*\\S.*", message = "REQUIRED") @Size(max = 100, message = "TOO_LONG") String firstName,
		@Pattern(regexp = ".*\\S.*", message = "REQUIRED") @Size(max = 100, message = "TOO_LONG") String lastName,
		@ValidLocale String locale, @ValidTimezone String timezone,
		@Pattern(regexp = "^$|^[a-z0-9_-]{1,40}$", message = "INVALID_AVATAR") String avatar) {
}
