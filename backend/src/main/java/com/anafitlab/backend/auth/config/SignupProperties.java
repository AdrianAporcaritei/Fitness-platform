package com.anafitlab.backend.auth.config;

import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.boot.context.properties.bind.DefaultValue;

/** {@code app.signup.*}: whether anyone may register as a coach. Client signup by invite is not affected. */
@ConfigurationProperties("app.signup")
public record SignupProperties(@DefaultValue("true") boolean coachEnabled) {
}
