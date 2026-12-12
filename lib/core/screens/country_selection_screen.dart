import 'package:country_picker/country_picker.dart';
import 'package:finly/app/theme/app_colors.dart';
import 'package:finly/app/theme/app_dimensions.dart';
import 'package:finly/app/theme/app_text_styles.dart';
import 'package:finly/core/widgets/inputs/app_search_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CountrySelectionScreen extends StatefulWidget {
  const CountrySelectionScreen({super.key, required this.selectedCountry});

  final Country selectedCountry;

  @override
  State<CountrySelectionScreen> createState() => _CountrySelectionScreenState();
}

class _CountrySelectionScreenState extends State<CountrySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();

  final ScrollController _scrollController = ScrollController();

  late final List<Country> _countries;

  String _query = '';

  bool get _isSearching => _query.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();

    _countries =
        CountryService()
            .getAll()
            .where(
              (country) =>
                  country.countryCode != 'WW' && country.phoneCode.isNotEmpty,
            )
            .toList()
          ..sort((a, b) => a.name.compareTo(b.name));
  }

  List<Country> get _filteredCountries {
    final query = _query.trim().toLowerCase();

    if (query.isEmpty) {
      return _countries.where((country) {
        return country.countryCode != widget.selectedCountry.countryCode;
      }).toList();
    }

    return _countries.where((country) {
      return country.name.toLowerCase().contains(query) ||
          country.countryCode.toLowerCase().contains(query) ||
          '+${country.phoneCode}'.contains(query);
    }).toList();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _query = value;
    });

    if (_scrollController.hasClients) {
      _scrollController.jumpTo(0);
    }
  }

  void _onCountrySelected(Country country) {
    Navigator.of(context).pop(country);
  }

  void _onBackPressed() {
    Navigator.of(context).pop();
  }

  Widget _buildHeader() {
    return SizedBox(
      height: AppDimensions.spacing48,
      child: Row(
        children: [
          IconButton(
            onPressed: _onBackPressed,
            icon: const Icon(Icons.arrow_back, color: AppColors.white),
            padding: EdgeInsets.zero,
            alignment: Alignment.centerLeft,
          ),

          const Expanded(
            child: Text(
              'Select Country',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
          ),

          const SizedBox(width: AppDimensions.spacing48),
        ],
      ),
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

  Widget _buildCountryTile(Country country) {
    final isSelected =
        country.countryCode == widget.selectedCountry.countryCode;

    return Material(
      color: isSelected
          ? AppColors.primary.withValues(alpha: 0.15)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimensions.radius4),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimensions.radius4),
        onTap: () => _onCountrySelected(country),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacing12,
            vertical: AppDimensions.spacing12,
          ),
          child: Row(
            children: [
              Text(country.flagEmoji, style: const TextStyle(fontSize: 22)),

              const SizedBox(width: AppDimensions.spacing12),

              Expanded(
                child: Text(
                  country.name,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              const SizedBox(width: AppDimensions.spacing12),

              Text(
                '+${country.phoneCode}',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCountryList() {
    final countries = _filteredCountries;

    if (_isSearching && countries.isEmpty) {
      return const Center(
        child: Text('No countries found', style: AppTextStyles.bodyMedium),
      );
    }

    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: CustomScrollView(
        controller: _scrollController,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (!_isSearching) ...[
            SliverToBoxAdapter(child: _buildSectionTitle('Selected Country')),

            SliverToBoxAdapter(
              child: _buildCountryTile(widget.selectedCountry),
            ),

            SliverToBoxAdapter(child: _buildSectionTitle('Other Countries')),
          ],

          SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              return _buildCountryTile(countries[index]);
            }, childCount: countries.length),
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

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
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
                  onChanged: _onSearchChanged,
                ),

                const SizedBox(height: AppDimensions.spacing4),

                Expanded(child: _buildCountryList()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
