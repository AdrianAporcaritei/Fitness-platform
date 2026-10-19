import '../../core/errors/api_error.dart';
import '../../core/errors/error_messages.dart';
import '../../core/l10n/app_localizations.dart';

/// The server's answer to a form submit: field errors shown under their
/// field (until the user edits it) and a banner for everything else,
/// including field errors that match no visible field.
class ServerErrors {
  final _fields = <String, String>{};
  String? _banner;

  /// Message for the form-level banner, or null.
  String? get banner => _banner;

  void clear() {
    _fields.clear();
    _banner = null;
  }

  /// Records [error]; [visibleFields] are the API field names the form shows.
  void set(AppLocalizations l, ApiError error, Set<String> visibleFields) {
    clear();
    if (error.fieldErrors.isEmpty) {
      _banner = errorMessage(l, error);
      return;
    }
    for (final f in error.fieldErrors) {
      if (visibleFields.contains(f.field)) {
        _fields[f.field] = f.code;
      } else {
        _banner ??= fieldErrorMessage(l, f.code);
      }
    }
  }

  String? field(AppLocalizations l, String name) {
    final code = _fields[name];
    return code == null ? null : fieldErrorMessage(l, code);
  }

  /// The user edited [name]: its server error no longer applies.
  void clearField(String name) => _fields.remove(name);
}
