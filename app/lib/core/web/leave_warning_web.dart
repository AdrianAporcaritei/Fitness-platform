import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// The registered `beforeunload` listener, or null when off.
JSFunction? _listener;

/// Registers (or removes) a `beforeunload` listener on `window`; while it is
/// registered the browser asks before the tab is closed or reloaded.
void setLeaveWarning(bool enabled) {
  final current = _listener;
  if (enabled == (current != null)) return;
  if (current != null) {
    globalContext.callMethod<JSAny?>(
      'removeEventListener'.toJS,
      'beforeunload'.toJS,
      current,
    );
    _listener = null;
    return;
  }
  final listener = ((JSObject event) {
    event.callMethod<JSAny?>('preventDefault'.toJS);
    // Older browsers show the warning only when returnValue is set.
    event['returnValue'] = ''.toJS;
  }).toJS;
  globalContext.callMethod<JSAny?>(
    'addEventListener'.toJS,
    'beforeunload'.toJS,
    listener,
  );
  _listener = listener;
}
