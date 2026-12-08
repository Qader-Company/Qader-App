/// A hiring request waiting for the client's payment.
class PaymentReview {
  const PaymentReview({
    required this.requestCode,
    required this.requestName,
    required this.items,
    required this.currency,
    this.feesConfirmed = false,
    this.totalFees,
    this.amountToTransfer,
    this.bank,
  });
  final String requestCode;
  final String requestName;
  final List<PaymentItem> items;

  /// Symbol the amounts are shown with ($).
  final String currency;

  /// Until Qader sets the fees, only the salaries are known.
  final bool feesConfirmed;
  final num? totalFees;
  final num? amountToTransfer;
  final BankDetails? bank;

  num get salaries => items.fold<num>(0, (sum, item) => sum + item.salary);
}

class PaymentItem {
  const PaymentItem({
    required this.title,
    required this.talentCode,
    required this.contractType,
    required this.salary,
    this.fee,
  });
  final String title;
  final String talentCode;
  final String contractType;
  final num salary;
  final num? fee;
}

class BankDetails {
  const BankDetails({
    required this.method,
    required this.currencyCode,
    required this.iban,
    required this.accountName,
    required this.accountNumber,
  });
  final String method;
  final String currencyCode;
  final String iban;
  final String accountName;
  final String accountNumber;
}
