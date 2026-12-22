package com.anafitlab.backend.support;

import static org.assertj.core.api.Assertions.assertThat;

import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;

import org.springframework.http.HttpHeaders;
import org.springframework.messaging.converter.CompositeMessageConverter;
import org.springframework.messaging.converter.JacksonJsonMessageConverter;
import org.springframework.messaging.converter.StringMessageConverter;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.messaging.simp.stomp.StompFrameHandler;
import org.springframework.messaging.simp.stomp.StompHeaders;
import org.springframework.messaging.simp.stomp.StompSession;
import org.springframework.messaging.simp.stomp.StompSessionHandlerAdapter;
import org.springframework.web.socket.WebSocketHttpHeaders;
import org.springframework.web.socket.client.standard.StandardWebSocketClient;
import org.springframework.web.socket.messaging.WebSocketStompClient;

/** STOMP client for socket tests against a running server; {@link #close()} disconnects every session it opened. */
public class StompTestClient implements AutoCloseable {

	public static final String ORIGIN = "http://app.test";

	public static final long WAIT_SECONDS = 5;

	public static final long QUIET_MILLIS = 1000;

	private final WebSocketStompClient stompClient = new WebSocketStompClient(new StandardWebSocketClient());

	private final List<Client> clients = new ArrayList<>();

	private final int port;

	private final SimpMessagingTemplate messaging;

	public StompTestClient(int port, SimpMessagingTemplate messaging) {
		this.port = port;
		this.messaging = messaging;
		stompClient.setMessageConverter(
				new CompositeMessageConverter(List.of(new StringMessageConverter(), new JacksonJsonMessageConverter())));
	}

	@Override
	public void close() {
		for (Client c : clients) {
			if (c.session != null && c.session.isConnected()) {
				c.session.disconnect();
			}
		}
		stompClient.stop();
	}

	public Client newClient() {
		Client c = new Client();
		clients.add(c);
		return c;
	}

	public CompletableFuture<StompSession> connectAsync(Client c, String authorization, String origin) {
		WebSocketHttpHeaders http = new WebSocketHttpHeaders();
		http.add(HttpHeaders.ORIGIN, origin);
		StompHeaders stomp = new StompHeaders();
		if (authorization != null) {
			stomp.add(HttpHeaders.AUTHORIZATION, authorization);
		}
		return stompClient.connectAsync("ws://localhost:" + port + "/ws", http, stomp, c);
	}

	public Client connect(String authorization) throws InterruptedException, ExecutionException, TimeoutException {
		Client c = newClient();
		c.session = connectAsync(c, authorization, ORIGIN).get(WAIT_SECONDS, TimeUnit.SECONDS);
		return c;
	}

	/** Subscribes to {@code /user} + {@code queue} and waits until a probe pushed to the user arrives on it. */
	public void subscribe(Client c, UUID userId, String queue) throws InterruptedException {
		c.session.subscribe("/user" + queue, c.frames());
		awaitLive(c, userId, queue);
	}

	/** Proves the broker delivers to the user's queue right now (a probe round trip). */
	public void awaitLive(Client c, UUID userId, String queue) throws InterruptedException {
		long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(WAIT_SECONDS);
		while (System.nanoTime() < deadline) {
			messaging.convertAndSendToUser(userId.toString(), queue, Map.of("type", "PROBE", "queue", queue));
			if (queue.equals(c.probes.poll(100, TimeUnit.MILLISECONDS))) {
				return;
			}
		}
		throw new AssertionError("subscription to " + queue + " for " + userId + " never became live");
	}

	public static StompHeaders expectErrorAndClosed(Client c) throws InterruptedException {
		StompHeaders error = c.errors.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		assertThat(error).as("ERROR frame").isNotNull();
		assertThat(c.closed.await(WAIT_SECONDS, TimeUnit.SECONDS)).as("session closed").isTrue();
		return error;
	}

	/** Records session-level ERROR frames, the transport closing, and events of every queue (probes kept apart). */
	public static final class Client extends StompSessionHandlerAdapter {

		public final BlockingQueue<Map<String, Object>> events = new LinkedBlockingQueue<>();
		public final BlockingQueue<StompHeaders> errors = new LinkedBlockingQueue<>();
		public volatile StompSession session;
		private final BlockingQueue<String> probes = new LinkedBlockingQueue<>();
		private final CountDownLatch closed = new CountDownLatch(1);

		@Override
		public Type getPayloadType(StompHeaders headers) {
			return String.class;
		}

		@Override
		public void handleFrame(StompHeaders headers, Object payload) {
			errors.add(headers);
		}

		@Override
		public void handleTransportError(StompSession session, Throwable exception) {
			closed.countDown();
		}

		public StompFrameHandler frames() {
			return new StompFrameHandler() {
				@Override
				public Type getPayloadType(StompHeaders headers) {
					return Map.class;
				}

				@Override
				@SuppressWarnings("unchecked")
				public void handleFrame(StompHeaders headers, Object payload) {
					Map<String, Object> event = (Map<String, Object>) payload;
					if ("PROBE".equals(event.get("type"))) {
						probes.add((String) event.get("queue"));
					}
					else {
						events.add(event);
					}
				}
			};
		}

	}

}
