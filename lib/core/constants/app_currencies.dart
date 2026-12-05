import 'package:sealed_currencies/sealed_currencies.dart';

class AppCurrencies {
  AppCurrencies._();

  static const List<String> popularCodes = [
    'ZAR',
    'USD',
    'EUR',
    'GBP',
    'CAD',
    'AUD',
  ];

  static final List<FiatCurrency> all = List.unmodifiable(
    [...FiatCurrency.list]..sort((a, b) => a.name.compareTo(b.name)),
  );

  static final List<FiatCurrency> popular = List.unmodifiable(
    popularCodes.map((code) => FiatCurrency.fromCode(code)),
  );

  static List<FiatCurrency> search(String query) {
    final value = query.trim().toLowerCase();

    if (value.isEmpty) {
      return all;
    }

    return all.where((currency) {
      return currency.name.toLowerCase().contains(value) ||
          currency.code.toLowerCase().contains(value);
    }).toList();
  }

  static FiatCurrency? findByCode(String code) {
    return FiatCurrency.maybeFromCode(code.trim().toUpperCase());
  }

  static bool isSupported(String code) {
    final value = code.trim().toUpperCase();

    return all.any((currency) => currency.code == value);
  }
}
