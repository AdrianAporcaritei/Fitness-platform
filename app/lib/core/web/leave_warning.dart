/// `setLeaveWarning(bool enabled)`: while enabled, closing or reloading the
/// browser tab shows the browser's "leave page?" warning. No-op off the web.
library;

export 'leave_warning_stub.dart'
    if (dart.library.js_interop) 'leave_warning_web.dart';
