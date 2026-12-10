import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/constants/app_currencies.dart';
import 'package:finly/core/widgets/inputs/app_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sealed_currencies/sealed_currencies.dart';

import '../controllers/currency_controller.dart';
import '../providers/profile_providers.dart';
import '../widgets/currency_list_tile.dart';

import 'package:finly/app/router/route_names.dart';
import 'package:finly/features/authentication/presentation/providers/auth_providers.dart';
import 'package:finly/features/authentication/presentation/states/auth_session_state.dart';
import 'package:go_router/go_router.dart';

class CurrencyScreen extends ConsumerStatefulWidget {
  const CurrencyScreen({super.key});

  @override
  ConsumerState<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends ConsumerState<CurrencyScreen> {
  final TextEditingController _searchController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  late final CurrencyController _controller;

  bool _isRefreshingProfile = false;

  bool get _isBusy => _controller.isSaving || _isRefreshingProfile;

  String _query = '';

  bool get _isSearching => _query.trim().isNotEmpty;

  List<FiatCurrency> get _currencies => AppCurrencies.search(_query);

  @override
  void initState() {
    super.initState();

    final profile = ref.read(authSessionControllerProvider).profile;

    _controller = CurrencyController(
      repository: ref.read(profileRepositoryProvider),
      initialCurrencyCode: profile?.preferredCurrency,
    );
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
    });

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  Future<void> _onCurrencySelected(FiatCurrency currency) async {
    if (_isBusy) return;

    FocusScope.of(context).unfocus();

    setState(() {
      _isRefreshingProfile = true;
    });

    try {
      final saved = await _controller.selectCurrency(currency.code);

      if (!mounted) return;

      if (!saved) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _controller.errorMessage ??
                  'Unable to save currency. Please try again.',
            ),
          ),
        );

        return;
      }

      final sessionController = ref.read(authSessionControllerProvider);
      await sessionController.refreshProfile();

      if (!mounted) return;

      if (sessionController.state == AuthSessionState.onboardingIncomplete) {
        context.goNamed(RouteNames.notificationScreen);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshingProfile = false;
        });
      }
    }
  }

  void _onBackPressed() {
    if (_isBusy) return;

    FocusScope.of(context).unfocus();

    context.goNamed(
      RouteNames.usernameScreen,
      queryParameters: {'edit': 'true'},
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppDimensions.spacing16,
        bottom: AppDimensions.spacing8,
        left: AppDimensions.spacing12,
        right: AppDimensions.spacing12,
      ),
      child: Text(title, style: AppTextStyles.bodySmall),
    );
  }

  Widget _buildCurrencyTile(FiatCurrency currency) {
    return CurrencyListTile(
      currency: currency,
      isSelected: _controller.selectedCurrencyCode == currency.code,
      enabled: !_isBusy,
      onTap: () => _onCurrencySelected(currency),
    );
  }

  Widget _buildHeader() {
    return SizedBox(
      height: AppDimensions.spacing48,
      child: Row(
        children: [
          IconButton(
            onPressed: _isBusy ? null : _onBackPressed,
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),
          const Expanded(
            child: Text(
              'Select Currency',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
          ),
          const SizedBox(width: AppDimensions.spacing48),
        ],
      ),
    );
  }

  Widget _buildCurrencyList() {
    final currencies = _currencies;

    if (currencies.isEmpty) {
      return const Center(
        child: Text('No currencies found', style: AppTextStyles.bodyMedium),
      );
    }

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: CustomScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (!_isSearching) ...[
            SliverToBoxAdapter(child: _buildSectionTitle('Popular Currencies')),
            SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                return _buildCurrencyTile(AppCurrencies.popular[index]);
              }, childCount: AppCurrencies.popular.length),
            ),
            SliverToBoxAdapter(child: _buildSectionTitle('All Currencies')),
          ],
          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return _buildCurrencyTile(currencies[index]);
            }, childCount: currencies.length),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: AppDimensions.spacing16),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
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
              resizeToAvoidBottomInset: true,
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.screenPadding,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),

                      const SizedBox(height: AppDimensions.spacing12),

                      AppSearchField(
                        controller: _searchController,
                        placeholder: 'Search by name or code',
                        backgroundColor: AppColors.surface,
                        borderRadius: AppDimensions.radius4,
                        height: AppDimensions.spacing48,
                        showSearchIcon: false,
                        enabled: !_isBusy,
                        onChanged: _onSearchChanged,
                      ),

                      const SizedBox(height: AppDimensions.spacing4),

                      Expanded(child: _buildCurrencyList()),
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
