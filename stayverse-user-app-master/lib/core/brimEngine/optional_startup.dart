/// Runs an optional native service without allowing it to block startup forever.
/// Failures are reported by category by the caller; raw errors may contain secrets.
Future<bool> runOptionalStartupTask(
  Future<void> Function() task, {
  Duration timeout = const Duration(seconds: 3),
}) async {
  try {
    await task().timeout(timeout);
    return true;
  } catch (_) {
    return false;
  }
}
