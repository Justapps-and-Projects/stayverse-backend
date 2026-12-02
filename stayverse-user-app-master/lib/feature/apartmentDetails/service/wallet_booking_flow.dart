class CheckoutSession {
  const CheckoutSession({required this.url, required this.reference});
  final String url;
  final String reference;
}

/// A callback is not payment proof. Booking only follows verified wallet funds.
class WalletBookingFlow {
  WalletBookingFlow(
      {required this.balance,
      required this.initialize,
      required this.checkout,
      required this.verify,
      required this.book});
  final Future<double?> Function() balance;
  final Future<CheckoutSession?> Function(double) initialize;
  final Future<bool> Function(CheckoutSession) checkout;
  final Future<bool> Function(String) verify;
  final Future<bool> Function() book;
  bool _running = false;

  Future<bool> run(double total) async {
    if (_running) return false;
    if (!total.isFinite || total <= 0) {
      throw StateError('The booking amount is invalid.');
    }
    _running = true;
    try {
      var available = await balance();
      if (available == null || !available.isFinite) {
        throw StateError('Unable to refresh your wallet. Please try again.');
      }
      if (available < total) {
        final session = await initialize(
            double.parse((total - available).toStringAsFixed(2)));
        if (session == null) return false;
        if (!await checkout(session)) return false;
        if (!await verify(session.reference)) return false;
        available = await balance();
        if (available == null || available + 0.001 < total) {
          throw StateError(
              'Your payment is being confirmed in your wallet. Check your balance before trying again; do not pay twice.');
        }
      }
      return await book();
    } finally {
      _running = false;
    }
  }
}
