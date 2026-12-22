/// Arguments passed between features through the router (`extra`).
/// Kept in core so features don't import each other for them.
library;

/// Name and email to prefill profile setup with after sign-in.
class ProfileSetupSeed {
  const ProfileSetupSeed({required this.name, required this.email});
  final String name;
  final String email;
}

/// The rejected hiring item a marketplace talent is offered instead of, with
/// the terms of its last offer ("Use Previous Offer").
class ReplacementTarget {
  const ReplacementTarget({
    required this.itemId,
    required this.salary,
    required this.currency,
    required this.contractType,
    required this.interviewRequired,
  });
  final String itemId;
  final num salary;

  /// Code such as `USD`.
  final String currency;

  /// `managed` or `one_time`.
  final String contractType;
  final bool interviewRequired;
}
