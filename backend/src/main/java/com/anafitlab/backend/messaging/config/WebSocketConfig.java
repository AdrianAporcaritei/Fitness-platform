package com.anafitlab.backend.messaging.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.messaging.simp.config.ChannelRegistration;
import org.springframework.messaging.simp.config.MessageBrokerRegistry;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.web.socket.config.annotation.EnableWebSocketMessageBroker;
import org.springframework.web.socket.config.annotation.StompEndpointRegistry;
import org.springframework.web.socket.config.annotation.WebSocketMessageBrokerConfigurer;

import com.anafitlab.backend.common.AppProperties;

/**
 * STOMP over a plain WebSocket at {@code /ws} (no SockJS) with the in-memory simple broker on {@code /queue}.
 * Clients only receive: there are no application destinations, and {@link StompAuthInterceptor} refuses SEND.
 */
@Configuration(proxyBeanMethods = false)
@EnableWebSocketMessageBroker
@EnableScheduling
class WebSocketConfig implements WebSocketMessageBrokerConfigurer {

	private final AppProperties properties;
	private final StompAuthInterceptor authInterceptor;

	WebSocketConfig(AppProperties properties, StompAuthInterceptor authInterceptor) {
		this.properties = properties;
		this.authInterceptor = authInterceptor;
	}

	@Override
	public void registerStompEndpoints(StompEndpointRegistry registry) {
		registry.addEndpoint("/ws").setAllowedOrigins(properties.corsAllowedOrigins().toArray(String[]::new));
	}

	@Override
	public void configureMessageBroker(MessageBrokerRegistry registry) {
		registry.enableSimpleBroker("/queue");
		registry.setUserDestinationPrefix("/user");
	}

	@Override
	public void configureClientInboundChannel(ChannelRegistration registration) {
		registration.interceptors(authInterceptor);
	}

}
