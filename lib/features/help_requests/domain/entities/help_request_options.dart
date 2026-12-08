/// A kind of help the client can ask Qader for.
class HelpType {
  const HelpType({
    required this.value,
    required this.label,
    this.needsDetails = false,
  });
  final String value;
  final String label;

  /// "Other": the client tells what they need in their own words.
  final bool needsDetails;
}

/// The choices of the "Request Qader Assistance" form.
class HelpRequestOptions {
  const HelpRequestOptions({required this.types});
  final List<HelpType> types;
}

/// How Qader gets back to the client.
enum HelpContact { email, whatsapp }
