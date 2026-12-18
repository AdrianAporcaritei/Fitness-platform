# Coach–client chat — design

Status: approved in conversation 2026-12-18 (scope chosen 2026-12-13). Branch `feature/chat`.

## Goal

A coach and each of their clients can message each other inside the app, with live delivery, history, unread counts and a "seen" mark. It replaces texting outside the platform for day-to-day coaching.

## Scope

In: text messages; live delivery over STOMP; history with "Load older"; unread counts per conversation and a menu badge; "Seen" under your own latest message; read-only history after a relationship ends.

Out: attachments and photos, typing indicator, online presence, editing or deleting messages, message search, notifications (slice 8), group chat, ADMIN access, audit log entries.

## Decisions (become domain model decision #56)

1. **A conversation is a `coach_client` row.** No conversation table. When a client changes coach, the new relationship starts a new conversation (already in the domain model).
2. **Who reads:** only the two people in the relationship, in every status: `ACTIVE`, `PAUSED` and `ENDED`. This is a deliberate exception to "`ENDED` gives no access": the coach keeps read access to that conversation only, not to any other client data. ADMIN never reads messages. Every access failure is 404 `CONVERSATION_NOT_FOUND`.
3. **Who sends:** either person while the relationship is `ACTIVE` or `PAUSED` (#31: the chat stays open while paused). In an `ENDED` conversation sending is 409 `CONVERSATION_ENDED` (not 404: the person can still see it).
4. **Message text:** trimmed; 1–2000 Unicode code points after trimming; blank → field error `body` `REQUIRED`, longer → `TOO_LONG`. DB CHECK `char_length(body) BETWEEN 1 AND 2000`.
5. **Messages are immutable:** no edit, no delete. They disappear only with the relationship (client account deletion, §8.2).
6. **Seen / unread:** `read_at` is set on every message from the other person when the reader opens the conversation (`POST …/read`). Unread = messages from the other person with `read_at IS NULL`. "Seen" shows under your latest message once its `read_at` is set.
7. **Rate limit:** sending is limited to 30 messages per minute per user (existing `RateLimiter`, bucket `chat-send`), 429 `RATE_LIMITED` as elsewhere.
8. **New app dependency:** `stomp_dart_client`. Flutter has no STOMP client; this is the standard, maintained package. Nothing else is added (the backend already has `spring-boot-starter-websocket` and its test starter).

## Data

Migration `V25__message.sql`, table `message` as in the domain model:

| Column | Type | Notes |
|---|---|---|
| id | uuid PK | `gen_random_uuid()` |
| coach_client_id | uuid NOT NULL | FK → `coach_client`, `ON DELETE CASCADE` |
| sender_id | uuid NOT NULL | FK → `app_user`, `ON DELETE CASCADE` |
| body | text NOT NULL | CHECK `ck_message_body`: `char_length(body) BETWEEN 1 AND 2000` |
| sent_at | timestamptz NOT NULL | default `now()` |
| read_at | timestamptz NULL | set when the other person reads it |

Indexes: `ix_message_conversation_sent (coach_client_id, sent_at DESC, id DESC)` for history and the latest message; partial `ix_message_unread (coach_client_id, sender_id) WHERE read_at IS NULL` for counts.

The sender must be one of the relationship's two users; the service guarantees it (no DB check).

## API (contract-first in `docs/api/openapi.yaml`, under `/api/v1`)

All endpoints: COACH and CLIENT. On the list endpoints ADMIN gets 403; on a single conversation, 404.

| Operation | Request | Response |
|---|---|---|
| `listConversations` `GET /conversations` | — | `Conversation[]` |
| `getUnreadMessageCount` `GET /conversations/unread-count` | — | `{count}` |
| `listMessages` `GET /conversations/{conversationId}/messages` | `before` (message id, optional), `size` (1–100, default 50) | `MessagePage {items, hasMore}` |
| `sendMessage` `POST /conversations/{conversationId}/messages` | `{body}` | 201 `Message` |
| `markConversationRead` `POST /conversations/{conversationId}/read` | — | 204 |

- `Conversation`: `id` (the `coach_client` id), `clientId`, `other` (the existing `Author` schema: `id`, `firstName`, `lastName`, `role`, like the review cards), `status` (`ACTIVE`/`PAUSED`/`ENDED`), `startedAt` and `endedAt` (nullable; the "Past conversations" list shows when each ended), `lastMessage` (`{body, sentAt, mine}` or null), `unreadCount`, `canSend`.
  - Which rows: the caller's relationships in `ACTIVE` or `PAUSED`, plus `ENDED` ones that have at least one message. `PENDING` invitations are not conversations.
  - Coach order: not ended before ended; within each, latest message first, then conversations without messages by the other person's name, then id.
  - Client order: the current relationship first, then past ones by latest message.
- `Message`: `id`, `senderId`, `mine`, `body`, `sentAt`, `readAt` (nullable).
- `MessagePage` is a cursor page `{items, hasMore}`, not the numbered page shape: "Load older" passes `before` = the oldest loaded message id.
- `listMessages`: newest first, ordered by `(sent_at, id)` descending. `before` returns messages strictly older than that message in the same order; a `before` id not in this conversation is 404 `MESSAGE_NOT_FOUND`.
- `markConversationRead`: sets `read_at = now()` on every unread message from the other person, also in `ENDED` conversations. Allowed for both people. Publishes a `READ` event to the other person when at least one row changed.

Error texts (en/ro, `messages*.properties` and app ARB): `CONVERSATION_NOT_FOUND` "Conversation not found." / "Conversația nu a fost găsită."; `CONVERSATION_ENDED` "This conversation has ended." / "Această conversație s-a încheiat."; `MESSAGE_NOT_FOUND` "Message not found." / "Mesajul nu a fost găsit."

## Live updates (STOMP)

- Endpoint `/ws`: plain WebSocket, no SockJS. Spring Security permits the HTTP upgrade; authentication happens in STOMP.
- **Authentication at the STOMP handshake:** the app sends `Authorization: Bearer <access token>` as a header of the `CONNECT` frame. A `ChannelInterceptor` verifies it with the existing JWT decoder and rejects a missing, invalid or expired token; ADMIN is rejected. The token is never put in the URL (URLs end up in logs).
- **Subscribing:** only `/user/queue/chat` is allowed; any other destination is refused with an ERROR frame. Clients never send messages over the socket (no `@MessageMapping`); a `SEND` frame is refused.
- **Events,** published only after the database transaction commits (`@TransactionalEventListener(AFTER_COMMIT)`) with `convertAndSendToUser`:
  - `{type: "MESSAGE", conversationId, message}` to both people (`mine` computed per recipient).
  - `{type: "READ", conversationId, readAt}` to the person whose messages were read.
- **Expiry:** the session remembers its token's expiry; a scheduled sweep closes sessions past it. The app reconnects with a refreshed token.
- **Broker:** Spring's in-memory simple broker (one server instance). Several instances would need an external broker later.
- Membership on every push is guaranteed by construction: the server sends only to the two users of the relationship, and each user can subscribe only to their own queue.

## Backend layout

Package `messaging`: `controller/ConversationController`, `service/ConversationService` (list, counts, access, read), `service/MessageService` (send with trim/length/rate limit, history), `service/ChatEvents` (after-commit publisher), `entity/Message`, `repository/MessageRepository` + a JDBC query for the conversation list (latest message and unread count per relationship in one query), `dto/*`, `config/WebSocketConfig`, `config/StompAuthInterceptor`, `config/StompSessionExpiry`. Access reuses `coach_client` lookups; it does not use `ClientAccessPolicy`, because chat access differs (ENDED readable, client and coach symmetric).

Domain model: v0.32, decision #56, `message` entity notes (CHECK, indexes, `read_at` semantics), §11 order item updated.

## App

Folder `lib/features/messages/`.

- **Routes:** client `/messages` (current conversation), `/messages/past` (past list), `/messages/:conversationId`; coach `/coach/messages` (list, and the two-pane view on wide screens; `?conversation=<id>` selects one) and `/coach/messages/:conversationId` (thread on narrow screens). Wide = the same breakpoint the coach shell uses for its sidebar.
- **Navigation:** the coach sidebar's existing disabled "Chat" item (`navChat`) becomes the live "Messages" item; the key `navChat` is replaced by `navMessages` ("Messages" / "Mesaje"). The client gets a sixth destination "Messages" (rail and bottom bar).
- **Tab visibility** uses Flutter's `AppLifecycleListener` (web maps `visibilitychange` to `hidden`/`resumed`); no web-specific code.
- **STOMP URL** is derived from `apiBaseUrl`: same host and port, scheme `ws`/`wss`, path `/ws` (default `ws://localhost:8080/ws`).

- **`ChatSocket`** (interface + `StompChatSocket`): connects after login with the current access token, reconnects with backoff (1, 2, 5, 10, 30 s) after refreshing the token, disconnects on logout, exposes `Stream<ChatEvent>` and a connection-state stream. Widget tests use a `FakeChatSocket`.
- **After every (re)connect** the app invalidates the conversation list, the unread count and the open thread, so messages missed while offline appear.
- **Without a socket** everything still works through REST; new messages show when a screen opens or reloads.
- **Providers:** `conversationsProvider`, `unreadCountProvider`, a per-conversation thread controller holding loaded pages and live additions, de-duplicated by message id (the sender receives its own message from REST and from the push).
- **On a `MESSAGE` event:** for the open thread → append, and call `markConversationRead` only while the browser tab is visible (otherwise when it becomes visible again); for any other conversation → invalidate the list and the count. **On `READ`:** update `readAt` in the open thread.

**Coach:** sidebar item "Messages" with an unread badge → `/coach/messages`. Wide layout: two panes (list left, thread right); ended conversations greyed at the bottom with an "Ended" label. Narrow layout: list, and the thread at `/coach/messages/:conversationId`. The client page gets a "Message" button that opens that client's conversation (found by `clientId`).

**Client:** menu item "Messages" with an unread badge → opens the current coach's conversation directly. If there are past conversations, a "Past conversations" link lists them, read-only. No coach and no history → an empty state.

**Thread:** own messages right in the primary colour, the other person's left; a date separator between days; the time under each message; "Seen" under your latest message once read; "Load older" at the top. Composer: Enter sends and Shift+Enter adds a line on the web; Send disabled while blank; a counter from 1800 characters (limit 2000); a failed send keeps the text and shows the error. Ended conversation: the composer is replaced by "This conversation has ended." While disconnected: a small "Reconnecting…" line.

All text goes through ARB (en, ro).

## Testing

Backend (Testcontainers): every access case (ACTIVE, PAUSED, ENDED; another coach, another client, ADMIN); the text rules (trim, blank, 2000/2001 code points); history paging with `before`; mark read and unread counts; the conversation list's rows and order for both roles; the rate limit; client account deletion removes the messages. One real STOMP test: CONNECT without or with a bad token is rejected; subscribing elsewhere is refused; a send pushes `MESSAGE` to both people; reading pushes `READ` to the sender.

App: list order and badges; send and de-duplication; a live message in the open thread versus another conversation; "Seen"; "Load older"; ended conversation and past conversations; reload after reconnect; two-pane and narrow layouts down to 390 px.

## Review focus

1. A message arriving for the open thread while the browser tab is hidden must stay unread (no "Seen" for the sender) until the tab is visible again.
2. Access token refresh while connected: the socket must not drop messages; the reload after reconnect covers the gap.
3. Two tabs of the same user both receive pushes (`/user/queue` delivers to every session of that user).
4. A relationship ended while the thread is open: the next send gets 409 and the composer switches to the ended notice.
5. Clock and ordering: messages sent in the same microsecond are ordered by id, the same in the list, the page and the `before` cursor.
