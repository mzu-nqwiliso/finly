import 'package:finly/app/router/route_names.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/services/notification_permission_service.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/profile/presentation/providers/profile_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controllers/notification_controller.dart';

class NotificationScreen extends ConsumerStatefulWidget {
  const NotificationScreen({super.key});

  @override
  ConsumerState<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends ConsumerState<NotificationScreen> {
  late final NotificationController _controller;

  bool _isRefreshingProfile = false;

  bool get _isBusy => _controller.isProcessing || _isRefreshingProfile;

  @override
  void initState() {
    super.initState();

    _controller = NotificationController(
      permissionService: NotificationPermissionService(),
      profileRepository: ref.read(profileRepositoryProvider),
    );
  }

  void _onBackPressed() {
    if (_isBusy) return;

    context.goNamed(
      RouteNames.currencyScreen,
      queryParameters: {'edit': 'true'},
    );
  }

  Future<void> _onLaterPressed() {
    return _handleCompletion(requestNotifications: false);
  }

  Future<void> _onGetNotifiedPressed() {
    return _handleCompletion(requestNotifications: true);
  }

  Future<void> _handleCompletion({required bool requestNotifications}) async {
    if (_isBusy) return;

    final completed = requestNotifications
        ? await _controller.enableNotifications()
        : await _controller.skipNotifications();

    if (!mounted) return;

    if (!completed) {
      final message = _controller.errorMessage;

      if (message != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
      }

      return;
    }

    setState(() {
      _isRefreshingProfile = true;
    });

    try {
      await ref.read(authSessionControllerProvider).refreshProfile();
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshingProfile = false;
        });
      }
    }
  }

  Widget _buildNotificationItem({required String icon, required String label}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SvgPicture.asset(
          icon,
          width: 24,
          height: 24,
          colorFilter: const ColorFilter.mode(
            AppColors.textPrimary,
            BlendMode.srcIn,
          ),
        ),
        const SizedBox(width: AppDimensions.spacing12),
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.textPrimary,
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radius8),
      ),
      child: Column(
        children: [
          _buildNotificationItem(
            icon: AppAssets.walletIcon,
            label: 'A new transaction is detected',
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.chartPieSliceIcon,
            label: "You're approaching your budget limit",
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.calendarIcon,
            label: 'An upcoming payment is due',
          ),

          const SizedBox(height: AppDimensions.spacing24),

          _buildNotificationItem(
            icon: AppAssets.receiptIcon,
            label: 'Your spending summary is ready',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You can change these settings later.',
          style: AppTextStyles.bodySmall.copyWith(
            color: AppColors.textSecondary,
          ),
        ),

        const SizedBox(height: AppDimensions.spacing12),

        Row(
          children: [
            Expanded(
              child: AppButton(
                label: 'Later',
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.textPrimary,
                borderRadius: AppDimensions.radius4,
                enabled: !_isBusy,
                onPressed: _onLaterPressed,
              ),
            ),

            const SizedBox(width: AppDimensions.spacing12),

            Expanded(
              child: AppButton(
                label: 'Get notified',
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.white,
                borderRadius: AppDimensions.radius4,
                enabled: !_isBusy,
                onPressed: _onGetNotifiedPressed,
              ),
            ),
          ],
        ),

        const SizedBox(height: AppDimensions.spacing16),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop && !_isBusy) {
              _onBackPressed();
            }
          },
          child: AnnotatedRegion<SystemUiOverlayStyle>(
            value: const SystemUiOverlayStyle(
              statusBarColor: Colors.transparent,
              statusBarIconBrightness: Brightness.light,
              statusBarBrightness: Brightness.dark,
              systemNavigationBarColor: AppColors.background,
              systemNavigationBarIconBrightness: Brightness.light,
            ),
            child: Scaffold(
              backgroundColor: AppColors.background,
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.screenPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconButton(
                        onPressed: _isBusy ? null : _onBackPressed,
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.white,
                        ),
                        padding: EdgeInsets.zero,
                        alignment: Alignment.centerLeft,
                      ),

                      Expanded(
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.only(
                              top: AppDimensions.spacing24,
                              bottom: AppDimensions.spacing24,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Get notified about what matters',
                                  style: AppTextStyles.headlineMedium,
                                ),

                                const SizedBox(height: AppDimensions.spacing24),

                                const Text(
                                  "We'll notify you when",
                                  style: AppTextStyles.titleLarge,
                                ),

                                const SizedBox(height: AppDimensions.spacing12),

                                _buildNotificationCard(),
                              ],
                            ),
                          ),
                        ),
                      ),

                      _buildFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
