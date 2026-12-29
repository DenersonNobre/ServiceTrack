import 'package:flutter/services.dart';
import 'package:kortex/kortex.dart';

/// Formats CPF or CNPJ while the user types.
final class DocumentInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final raw = newValue.text.replaceAll(RegExp(r'[^0-9A-Za-z]'), '');
    final formatted = raw.length > 11 ? CnpjFormatter.format(raw) : CpfFormatter.format(raw);
    return TextEditingValue(text: formatted, selection: TextSelection.collapsed(offset: formatted.length));
  }
}
