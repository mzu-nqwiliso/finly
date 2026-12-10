import 'package:flutter/foundation.dart';
import 'package:finly/core/constants/app_currencies.dart';

import '../../domain/repositories/profile_repository.dart';

class CurrencyController extends ChangeNotifier {
  CurrencyController({required this.repository, String? initialCurrencyCode}) {
    if (initialCurrencyCode != null &&
        AppCurrencies.isSupported(initialCurrencyCode)) {
      _selectedCurrencyCode = initialCurrencyCode.trim().toUpperCase();
    }
  }

  final ProfileRepository repository;

  String? _selectedCurrencyCode;
  String? _errorMessage;

  bool _isSaving = false;
  bool _disposed = false;

  String? get selectedCurrencyCode => _selectedCurrencyCode;

  String? get errorMessage => _errorMessage;

  bool get isSaving => _isSaving;

  Future<bool> selectCurrency(String currencyCode) async {
    if (_disposed || _isSaving) return false;

    if (!AppCurrencies.isSupported(currencyCode)) {
      _errorMessage = 'Invalid currency selected.';
      _notify();
      return false;
    }

    final previousCurrency = _selectedCurrencyCode;

    _selectedCurrencyCode = currencyCode;
    _errorMessage = null;
    _isSaving = true;

    _notify();

    try {
      await repository.saveCurrency(currencyCode);

      return !_disposed;
    } catch (_) {
      if (_disposed) return false;

      _selectedCurrencyCode = previousCurrency;
      _errorMessage = 'Unable to save currency. Please try again.';

      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
