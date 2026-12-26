import 'dart:async';

/// Waits for the server to confirm [write] and returns true, or returns false
/// if it hasn't after [timeout]. Offline, Firestore keeps the write on the
/// device and sends it later, but the future doesn't complete until then.
Future<bool> confirmWrite(Future<void> write,
    {Duration timeout = const Duration(seconds: 8)}) async {
  try {
    await write.timeout(timeout);
    return true;
  } on TimeoutException {
    return false;
  }
}
