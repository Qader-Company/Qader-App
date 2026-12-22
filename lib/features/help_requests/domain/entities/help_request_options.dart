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
  const HelpRequestOptions({
    required this.types,
    this.contact = HelpContact.email,
    this.email = '',
  });
  final List<HelpType> types;

  /// What the backend fills in first: the account's own way and address.
  final HelpContact contact;
  final String email;
}

/// How Qader gets back to the client.
enum HelpContact { email, whatsapp }

/// What the assistance form sends. A WhatsApp number comes as its country
/// code (`+20`) and the rest of the number.
class HelpRequestDraft {
  const HelpRequestDraft({
    required this.type,
    required this.contact,
    this.details = '',
    this.email = '',
    this.phoneCode = '',
    this.phoneNumber = '',
  });
  final String type;
  final HelpContact contact;
  final String details;
  final String email;
  final String phoneCode;
  final String phoneNumber;
}
