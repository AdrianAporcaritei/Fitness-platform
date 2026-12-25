package com.anafitlab.backend.auth.service;

import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.TokenResponse;
import com.anafitlab.backend.auth.dto.UserResponse;
import com.anafitlab.backend.auth.entity.AppUser;

/** Opens a session: an access token plus the first refresh token of a new family. */
@Component
public class SessionFactory {

	private final AccessTokenIssuer accessTokens;
	private final RefreshTokenService refreshTokens;
	private final ConsentService consents;
	private final ActionTokenService actionTokens;

	SessionFactory(AccessTokenIssuer accessTokens, RefreshTokenService refreshTokens, ConsentService consents,
			ActionTokenService actionTokens) {
		this.accessTokens = accessTokens;
		this.refreshTokens = refreshTokens;
		this.consents = consents;
		this.actionTokens = actionTokens;
	}

	@Transactional
	public TokenResponse create(AppUser user) {
		IssuedAccessToken access = accessTokens.issue(user);
		IssuedRefreshToken refresh = refreshTokens.startFamily(user);
		return new TokenResponse(access.token(), access.expiresAt(), refresh.raw(), refresh.expiresAt(),
				response(user));
	}

	/** Continues an existing session after rotation: same family, new refresh token. */
	public TokenResponse continueSession(RotationResult rotation) {
		IssuedAccessToken access = accessTokens.issue(rotation.user());
		IssuedRefreshToken refresh = rotation.next();
		return new TokenResponse(access.token(), access.expiresAt(), refresh.raw(), refresh.expiresAt(),
				response(rotation.user()));
	}

	/** The user as the app sees it, in a session and on its own. */
	UserResponse response(AppUser user) {
		return UserResponse.from(user, actionTokens.pendingEmail(user.getId()).orElse(null),
				consents.isMissing(user.getId(), user.getRole()));
	}

}
