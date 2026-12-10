import 'package:finly/core/services/notification_permission_service.dart';
import 'package:finly/features/profile/domain/repositories/profile_repository.dart';
import 'package:flutter/foundation.dart';

class NotificationController extends ChangeNotifier {
  NotificationController({
    required this.permissionService,
    required this.profileRepository,
  });

  final NotificationPermissionService permissionService;
  final ProfileRepository profileRepository;

  bool _isProcessing = false;
  bool _disposed = false;
  bool _permissionRequestHandled = false;

  String? _errorMessage;

  bool get isProcessing => _isProcessing;

  String? get errorMessage => _errorMessage;

  Future<bool> enableNotifications() {
    return _completeOnboarding(requestNotifications: true);
  }

  Future<bool> skipNotifications() {
    return _completeOnboarding(requestNotifications: false);
  }

  Future<bool> _completeOnboarding({required bool requestNotifications}) async {
    if (_disposed || _isProcessing) return false;

    _isProcessing = true;
    _errorMessage = null;

    _notify();

    try {
      if (requestNotifications && !_permissionRequestHandled) {
        try {
          await permissionService.requestPermission();

          _permissionRequestHandled = true;
        } catch (_) {
          _errorMessage =
              'Unable to request notification permission. Please try again.';

          return false;
        }
      }

      if (_disposed) return false;

      await profileRepository.completeOnboarding();

      return !_disposed;
    } catch (_) {
      _errorMessage =
          'Unable to complete your account setup. Please try again.';

      return false;
    } finally {
      _isProcessing = false;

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
