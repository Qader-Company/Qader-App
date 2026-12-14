/// A started Expert Opinion purchase
/// (`POST …/expert-opinion/checkout`): the client pays on [url].
class ExpertCheckout {
  const ExpertCheckout({required this.reference, required this.url});

  /// Path parameter of the payment status.
  final String reference;
  final Uri url;

  /// `null` unless the backend asks for a redirect to a web URL.
  static ExpertCheckout? fromJson(Map<String, dynamic> data) {
    final payment = data['payment'];
    final checkout = data['checkout'];
    if (payment is! Map || checkout is! Map) return null;
    final reference = payment['reference'];
    final url = checkout['checkout_url'];
    if (checkout['mode'] != 'redirect' ||
        reference is! String ||
        reference.isEmpty ||
        url is! String) {
      return null;
    }
    final uri = Uri.tryParse(url);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return null;
    }
    return ExpertCheckout(reference: reference, url: uri);
  }
}

/// Where a payment stands (`GET …/payments/{reference}`). Apidog shows
/// `processing` and `paid`; any other status means it was not paid.
enum PaymentState { processing, paid, notPaid }

PaymentState paymentStateOf(Object? status) => switch (status) {
  'paid' => PaymentState.paid,
  'processing' => PaymentState.processing,
  _ => PaymentState.notPaid,
};
