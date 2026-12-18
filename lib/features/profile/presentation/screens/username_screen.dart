import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_assets.dart';
import 'package:finly/core/widgets/buttons/app_button.dart';
import 'package:finly/core/widgets/dialogs/app_confirmation_dialog.dart';
import 'package:finly/core/widgets/inputs/app_text_field.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../controllers/username_controller.dart';
import '../providers/profile_providers.dart';

import 'package:finly/app/router/route_names.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:go_router/go_router.dart';

class UsernameScreen extends ConsumerStatefulWidget {
  const UsernameScreen({super.key});

  @override
  ConsumerState<UsernameScreen> createState() => _UsernameScreenState();
}

class _UsernameScreenState extends ConsumerState<UsernameScreen> {
  final TextEditingController _usernameController = TextEditingController();
  final FocusNode _usernameFocusNode = FocusNode();

  late final UsernameController _controller;

  bool _isLeaving = false;

  bool get _isBusy => _controller.isSaving || _isLeaving;

  @override
  void initState() {
    super.initState();

    final profile = ref.read(authSessionControllerProvider).profile;

    final initialUsername = profile?.username;

    _usernameController.text = initialUsername ?? '';

    _controller = UsernameController(
      repository: ref.read(profileRepositoryProvider),
      initialUsername: initialUsername,
    );
  }

  Future<void> _onBackPressed() async {
    if (_isBusy) return;

    setState(() {
      _isLeaving = true;
    });

    FocusScope.of(context).unfocus();

    try {
      final confirmed = await AppConfirmationDialog.show(
        context: context,
        title: 'Are you sure?',
        message:
            "You haven't finished setting up your account. "
            'You can always come back and complete it later.',
        confirmLabel: 'Sign out',
      );

      if (!mounted || !confirmed) return;

      await ref.read(authRepositoryProvider).signOut();
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out. Please try again.')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLeaving = false;
        });
      }
    }
  }

  Future<void> _onContinue() async {
    if (_isBusy) return;

    if (_controller.canContinue) {
      FocusScope.of(context).unfocus();
    }

    final saved = await _controller.saveUsername();

    if (!mounted) return;

    if (!saved) {
      if (_controller.status == UsernameStatus.invalid) {
        _usernameFocusNode.requestFocus();
      }

      return;
    }

    setState(() {
      _isLeaving = true;
    });

    try {
      final sessionController = ref.read(authSessionControllerProvider);

      await sessionController.refreshProfile();

      if (!mounted) return;

      if (sessionController.state == AuthSessionState.currencyRequired) {
        context.goNamed(RouteNames.currencyScreen);
      } else if (sessionController.state ==
          AuthSessionState.onboardingIncomplete) {
        context.goNamed(
          RouteNames.currencyScreen,
          queryParameters: {'edit': 'true'},
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLeaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _usernameFocusNode.dispose();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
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
          resizeToAvoidBottomInset: true,
          body: DecoratedBox(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage(AppAssets.appBackground),
                fit: BoxFit.cover,
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.screenPadding,
                ),
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    return Column(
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
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.only(
                              top: AppDimensions.spacing32,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SvgPicture.asset(
                                  AppAssets.finlyyLogo,
                                  width: 100,
                                  fit: BoxFit.contain,
                                ),

                                const SizedBox(height: AppDimensions.spacing16),

                                const Text(
                                  'Choose a username',
                                  style: AppTextStyles.headlineMedium,
                                ),

                                const SizedBox(height: AppDimensions.spacing8),

                                Text(
                                  'Choose a unique username to '
                                  'personalise your FINLYY account '
                                  'and easily identify your profile.',
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    height: 1.5,
                                    color: AppColors.textSecondary,
                                  ),
                                ),

                                const SizedBox(height: AppDimensions.spacing24),

                                IgnorePointer(
                                  ignoring: _isBusy,
                                  child: AppTextField(
                                    controller: _usernameController,
                                    focusNode: _usernameFocusNode,
                                    label: 'Username',
                                    placeholder: 'username',
                                    prefixText: '@',
                                    errorText: _controller.hasError
                                        ? _controller.message
                                        : null,
                                    supportingText:
                                        !_controller.hasError &&
                                            _controller.status !=
                                                UsernameStatus.checking
                                        ? _controller.message
                                        : null,
                                    autocorrect: false,
                                    enableSuggestions: false,
                                    onChanged: _controller.onUsernameChanged,
                                  ),
                                ),

                                if (_controller.status == UsernameStatus.error)
                                  TextButton(
                                    onPressed: _isBusy
                                        ? null
                                        : _controller.retry,
                                    child: const Text('Try again'),
                                  ),
                              ],
                            ),
                          ),
                        ),

                        AppButton(
                          label: _controller.isSaving
                              ? 'Saving...'
                              : 'Continue',
                          enabled: _controller.hasInput && !_isBusy,
                          backgroundColor: _controller.hasInput
                              ? AppColors.primary
                              : AppColors.surface,
                          borderRadius: AppDimensions.radius4,
                          onPressed: _onContinue,
                        ),

                        const SizedBox(height: AppDimensions.spacing16),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
