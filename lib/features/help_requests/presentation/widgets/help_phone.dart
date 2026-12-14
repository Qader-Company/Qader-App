import 'package:country_picker/country_picker.dart';

/// Every country calling code, longest first, so `+971` wins over `+97`.
final List<String> _codes = {
  for (final country in CountryService().getAll())
    if (country.phoneCode.isNotEmpty) country.phoneCode,
}.toList()..sort((a, b) => b.length.compareTo(a.length));

/// Splits an international number (`+20 100 000 0000`) into its calling
/// code (`+20`) and the rest (`1000000000`), as the API takes them. `null`
/// when it has no `+` or no known code.
(String code, String number)? splitPhone(String raw) {
  final text = raw.replaceAll(RegExp(r'[\s-]'), '');
  if (!text.startsWith('+')) return null;
  final digits = text.substring(1);
  for (final code in _codes) {
    if (digits.startsWith(code) && digits.length > code.length) {
      return ('+$code', digits.substring(code.length));
    }
  }
  return null;
}
