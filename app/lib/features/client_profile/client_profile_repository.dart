import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/generated/export.dart';
import '../../core/errors/api_error.dart';

/// A client's profile, health notes, goals and account deletion. Failures are thrown as
/// [ApiError].
class ClientProfileRepository {
  ClientProfileRepository(this._api);

  final ApiClient _api;

  Future<ClientSummary> summary(String clientId) =>
      apiCall(() => _api.openapi.getClientSummary(clientId: clientId));

  /// The profile, or null when the client has not completed it yet.
  Future<ClientProfile?> profile(String clientId) async {
    try {
      return await apiCall(
        () => _api.openapi.getClientProfile(clientId: clientId),
      );
    } on ApiError catch (e) {
      if (e.code == 'CLIENT_PROFILE_NOT_FOUND') return null;
      rethrow;
    }
  }

  Future<ClientProfile> saveProfile(
    String clientId,
    SaveClientProfileRequest body,
  ) => apiCall(
    () => _api.openapi.saveClientProfile(clientId: clientId, body: body),
  );

  Future<List<HealthNote>> healthNotes(String clientId) =>
      apiCall(() => _api.openapi.listHealthNotes(clientId: clientId));

  Future<HealthNote> createHealthNote(
    String clientId,
    SaveHealthNoteRequest body,
  ) => apiCall(
    () => _api.openapi.createHealthNote(clientId: clientId, body: body),
  );

  Future<HealthNote> updateHealthNote(
    String clientId,
    String id,
    SaveHealthNoteRequest body,
  ) => apiCall(
    () => _api.openapi.updateHealthNote(clientId: clientId, id: id, body: body),
  );

  Future<HealthNote> setHealthNoteActive(
    String clientId,
    String id,
    bool active,
  ) => apiCall(
    () => _api.openapi.changeHealthNoteActive(
      clientId: clientId,
      id: id,
      body: ChangeHealthNoteActiveRequest(active: active),
    ),
  );

  Future<List<Goal>> goals(String clientId) =>
      apiCall(() => _api.openapi.listGoals(clientId: clientId));

  Future<Goal> createGoal(String clientId, SaveGoalRequest body) =>
      apiCall(() => _api.openapi.createGoal(clientId: clientId, body: body));

  Future<Goal> updateGoal(String clientId, String id, SaveGoalRequest body) =>
      apiCall(
        () => _api.openapi.updateGoal(clientId: clientId, id: id, body: body),
      );

  /// Marks a goal ACHIEVED or ABANDONED.
  Future<Goal> closeGoal(String clientId, String id, GoalStatus status) =>
      apiCall(
        () => _api.openapi.closeGoal(
          clientId: clientId,
          id: id,
          body: CloseGoalRequest(status: status),
        ),
      );

  /// Permanently deletes the signed-in client's account and all their data.
  Future<void> deleteAccount(String password) => apiCall(
    () => _api.openapi.deleteMe(body: DeleteAccountRequest(password: password)),
  );
}

final clientProfileRepositoryProvider = Provider<ClientProfileRepository>(
  (ref) => ClientProfileRepository(ref.watch(apiProvider)),
);

// No automatic retry: pages show the error and a Retry button. Refresh after
// a change with `ref.invalidate`.
final clientSummaryProvider = FutureProvider.autoDispose
    .family<ClientSummary, String>(
      (ref, clientId) =>
          ref.watch(clientProfileRepositoryProvider).summary(clientId),
      retry: (_, _) => null,
    );

/// Null when the client has not completed their profile.
final clientProfileProvider = FutureProvider.autoDispose
    .family<ClientProfile?, String>(
      (ref, clientId) =>
          ref.watch(clientProfileRepositoryProvider).profile(clientId),
      retry: (_, _) => null,
    );

final healthNotesProvider = FutureProvider.autoDispose
    .family<List<HealthNote>, String>(
      (ref, clientId) =>
          ref.watch(clientProfileRepositoryProvider).healthNotes(clientId),
      retry: (_, _) => null,
    );

final goalsProvider = FutureProvider.autoDispose.family<List<Goal>, String>(
  (ref, clientId) => ref.watch(clientProfileRepositoryProvider).goals(clientId),
  retry: (_, _) => null,
);
