import 'dart:async';

/// Starts a Firestore write without waiting for the server.
///
/// Offline, a write's Future only completes once the device reconnects, so
/// awaiting it would hang the UI. Firestore applies the write to its local
/// cache at once and queues it (docs/specs/subjects-notes.md § 7: no error
/// for queued writes). A later server rejection cannot reach a screen that
/// has already moved on, so it is dropped here instead of crashing the app
/// as an unhandled async error.
void fireAndForget(Future<void> write) {
  unawaited(write.then<void>((_) {}, onError: (Object _) {}));
}
