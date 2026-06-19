import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/search_widget.dart';
import '../../../../core/widgets/chip_widget.dart';
import '../../../../core/widgets/custom_dropdown.dart';
import '../../../../core/widgets/property_card.dart';
import '../../../../core/widgets/shimmer_loader.dart';
import '../../../../core/utils/location_utils.dart';
import '../../domain/entities/property.dart';
import '../bloc/catalog_bloc.dart';
import '../widgets/comparison_bar.dart';
import '../../../property_details/presentation/pages/property_details_page.dart';

class CatalogPage extends StatefulWidget {
  const CatalogPage({super.key});

  @override
  State<CatalogPage> createState() => _CatalogPageState();
}

class _CatalogPageState extends State<CatalogPage> {
  final TextEditingController _searchController = TextEditingController();
  bool _showFilters = false;
  String? _localCategory;
  String? _localSubtype;
  String? _localCountry;
  String? _localState;
  String? _localCity;

  final List<String> _categories = [
    'All',
    'Coworking',
    'Buy Residential',
    'Buy Commercial',
    'Rent Commercial',
  ];

  final Map<String, List<String>> _subtypes = {
    'Coworking': ['Hot Desk', 'Dedicated Desk', 'Private Cabin', 'Meeting Room', 'Conference Room', 'Event Space'],
    'Buy Residential': ['Apartment', 'Villa', 'Independent House', 'Plot'],
    'Buy Commercial': ['Office Space', 'Commercial Building', 'Retail Shop', 'Warehouse', 'Business Center', 'Commercial Plot'],
    'Rent Commercial': ['Office Spaces', 'Coworking Spaces', 'Meeting Rooms', 'Conference Rooms', 'Commercial Buildings', 'Retail Spaces', 'Warehouses', 'Business Centers'],
  };

  String? get _selectedCategoryValue {
    if (_localCategory == null || _localCategory == 'All') return null;
    switch (_localCategory) {
      case 'Coworking': return 'coworking';
      case 'Buy Residential': return 'buy_residential';
      case 'Buy Commercial': return 'buy_commercial';
      case 'Rent Commercial': return 'rent_commercial';
      default: return null;
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<CatalogBloc>().add(const CatalogLoad(userId: 'user1'));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    context.read<CatalogBloc>().add(CatalogFilterChange(
      country: _localCountry,
      state: _localState,
      city: _localCity,
      area: null,
      category: _selectedCategoryValue,
      subtype: _localSubtype,
      capacityMin: null,
      capacityMax: null,
      budgetMax: null,
      amenities: null,
      verifiedOnly: false,
      featuredOnly: false,
      premiumOnly: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocListener<CatalogBloc, CatalogState>(
          listenWhen: (prev, current) => prev.comparisonError != current.comparisonError,
          listener: (context, state) {
            if (state.comparisonError != null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.comparisonError!),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            }
          },
          child: Column(
            children: [
              _buildHeader(),
              SizedBox(height: AppSpacing.sm.h),
              _buildSearchSection(),
              SizedBox(height: AppSpacing.sm.h),
              _buildCategoryChips(),
              SizedBox(height: AppSpacing.md.h),
              _buildLocationRow(),
              SizedBox(height: AppSpacing.sm.h),
              if (_showFilters) _buildFiltersPanel(),
              Expanded(
                child: BlocBuilder<CatalogBloc, CatalogState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return Padding(
                        padding: AppSpacing.screenPaddingResponsive(context),
                        child: const ShimmerGridLoader(),
                      );
                    }
                    if (state.properties.isEmpty) {
                      return _buildEmptyState();
                    }
                    return Stack(
                      children: [
                        _buildPropertyGrid(state),
                        if (state.comparedProperties.isNotEmpty)
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: ComparisonBar(
                              properties: state.comparedProperties,
                              onCompareNow: () => _showComparison(context, state),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: AppSpacing.screenPaddingResponsive(context).copyWith(top: AppSpacing.sm.h),
      child: Row(
        children: [
          Text(
            'Explore Spaces',
            style: GoogleFonts.inter(
              fontSize: 22.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          BlocBuilder<CatalogBloc, CatalogState>(
            builder: (context, state) {
              return Badge(
                isLabelVisible: state.comparedProperties.isNotEmpty,
                label: Text(
                  '${state.comparedProperties.length}',
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),
                child: IconButton(
                  icon: Icon(
                    Icons.compare_arrows_rounded,
                    color: state.comparedProperties.isNotEmpty
                        ? AppColors.primary
                        : AppColors.textHint,
                  ),
                  onPressed: state.comparedProperties.isNotEmpty
                      ? () => _showComparison(context, state)
                      : null,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchSection() {
    return Padding(
      padding: AppSpacing.screenPaddingResponsive(context),
      child: Row(
        children: [
          Expanded(
            child: SearchWidget(
              controller: _searchController,
              hint: 'Search spaces...',
              onChanged: (query) {
                context.read<CatalogBloc>().add(CatalogSearch(query: query));
              },
            ),
          ),
          SizedBox(width: AppSpacing.sm.w),
          GestureDetector(
            onTap: () => setState(() => _showFilters = !_showFilters),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 52.w,
              height: 52.h,
              decoration: BoxDecoration(
                gradient: _showFilters
                    ? const LinearGradient(
                        colors: [AppColors.gradientStart, AppColors.gradientEnd],
                      )
                    : null,
                color: _showFilters ? null : AppColors.surface,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: _showFilters ? Colors.transparent : AppColors.border,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                Icons.tune_rounded,
                size: 22.w,
                color: _showFilters ? Colors.white : AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChips() {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        return SizedBox(
          height: 44.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: AppSpacing.screenPaddingResponsive(context),
            itemCount: _categories.length + ((_selectedCategoryValue != null && _subtypes[_localCategory] != null) ? _subtypes[_localCategory]!.length : 0),
            separatorBuilder: (_, __) => SizedBox(width: AppSpacing.sm.w),
            itemBuilder: (context, index) {
              if (index < _categories.length) {
                final cat = _categories[index];
                final isSelected = (_localCategory ?? 'All') == cat;
                return ChipWidget(
                  label: cat,
                  isSelected: isSelected,
                  onTap: () {
                    setState(() {
                      _localCategory = isSelected ? 'All' : cat;
                      _localSubtype = null;
                    });
                    _applyFilters();
                  },
                );
              }
              final subIndex = index - _categories.length;
              final subs = _subtypes[_localCategory] ?? [];
              if (subIndex >= subs.length) return const SizedBox.shrink();
              final sub = subs[subIndex];
              final isSelected = _localSubtype == sub;
              return ChipWidget(
                label: sub,
                isSelected: isSelected,
                onTap: () {
                  setState(() => _localSubtype = isSelected ? null : sub);
                  _applyFilters();
                },
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildLocationRow() {
    return BlocBuilder<CatalogBloc, CatalogState>(
      builder: (context, state) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 500;
            return Padding(
              padding: AppSpacing.screenPaddingResponsive(context),
              child: isWide
                  ? Row(
                      children: [
                        Expanded(
                          child: CustomDropdown(
                            value: _localCountry ?? state.country,
                            items: ['All', ...LocationUtils.getCountries()],
                            label: 'Country',
                            prefixIcon: Icons.public_rounded,
                            onChanged: (v) {
                              setState(() {
                                _localCountry = v == 'All' ? null : v;
                                _localState = null;
                                _localCity = null;
                              });
                              _applyFilters();
                            },
                          ),
                        ),
                        if ((_localCountry ?? state.country) != null) ...[
                          SizedBox(width: AppSpacing.sm.w),
                          Expanded(
                            child: CustomDropdown(
                              value: _localState ?? state.state,
                              items: LocationUtils.getStates(_localCountry ?? state.country!),
                              label: 'State',
                              prefixIcon: Icons.location_city_rounded,
                              onChanged: (v) {
                                setState(() {
                                  _localState = v;
                                  _localCity = null;
                                });
                                _applyFilters();
                              },
                            ),
                          ),
                        ],
                        if ((_localState ?? state.state) != null && (_localState ?? state.state)!.isNotEmpty) ...[
                          SizedBox(width: AppSpacing.sm.w),
                          Expanded(
                            child: CustomDropdown(
                              value: _localCity ?? state.city,
                              items: LocationUtils.getCities(
                                _localCountry ?? state.country!,
                                _localState ?? state.state!,
                              ),
                              label: LocationUtils.isIndia(_localCountry ?? state.country!) ? 'Area' : 'City',
                              prefixIcon: Icons.map_rounded,
                              onChanged: (v) {
                                setState(() => _localCity = v);
                                _applyFilters();
                              },
                            ),
                          ),
                        ],
                      ],
                    )
                  : Column(
                      children: [
                        CustomDropdown(
                          value: _localCountry ?? state.country,
                          items: ['All', ...LocationUtils.getCountries()],
                          label: 'Country',
                          prefixIcon: Icons.public_rounded,
                          onChanged: (v) {
                            setState(() {
                              _localCountry = v == 'All' ? null : v;
                              _localState = null;
                              _localCity = null;
                            });
                            _applyFilters();
                          },
                        ),
                        if ((_localCountry ?? state.country) != null) ...[
                          SizedBox(height: AppSpacing.sm.h),
                          CustomDropdown(
                            value: _localState ?? state.state,
                            items: LocationUtils.getStates(_localCountry ?? state.country!),
                            label: 'State',
                            prefixIcon: Icons.location_city_rounded,
                            onChanged: (v) {
                              setState(() {
                                _localState = v;
                                _localCity = null;
                              });
                              _applyFilters();
                            },
                          ),
                        ],
                        if ((_localState ?? state.state) != null && (_localState ?? state.state)!.isNotEmpty) ...[
                          SizedBox(height: AppSpacing.sm.h),
                          CustomDropdown(
                            value: _localCity ?? state.city,
                            items: LocationUtils.getCities(
                              _localCountry ?? state.country!,
                              _localState ?? state.state!,
                            ),
                            label: LocationUtils.isIndia(_localCountry ?? state.country!) ? 'Area' : 'City',
                            prefixIcon: Icons.map_rounded,
                            onChanged: (v) {
                              setState(() => _localCity = v);
                              _applyFilters();
                            },
                          ),
                        ],
                      ],
                    ),
            );
          },
        );
      },
    );
  }

  Widget _buildFiltersPanel() {
    return Padding(
      padding: AppSpacing.screenPaddingResponsive(context),
      child: Container(
        padding: EdgeInsets.all(AppSpacing.lg.w),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd.r),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.tune_rounded, size: 18.w, color: AppColors.primary),
                SizedBox(width: AppSpacing.sm.w),
                Text(
                  'Filters',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _localCategory = null;
                      _localSubtype = null;
                      _localCountry = null;
                      _localState = null;
                      _localCity = null;
                    });
                    context.read<CatalogBloc>().add(const CatalogClearFilters());
                  },
                  child: Text(
                    'Clear All',
                    style: GoogleFonts.inter(
                      fontSize: 13.sp,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppSpacing.md.h),
            Wrap(
              spacing: AppSpacing.sm.w,
              runSpacing: AppSpacing.sm.h,
              children: [
                _buildFilterChip('Verified Only', Icons.verified_rounded),
                _buildFilterChip('Featured', Icons.star_rounded),
                _buildFilterChip('Premium', Icons.workspace_premium_rounded),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.inter(fontSize: 12.sp),
      ),
      avatar: Icon(icon, size: 16.w),
      selected: false,
      onSelected: (_) {},
      selectedColor: AppColors.primary.withValues(alpha: 0.1),
      checkmarkColor: AppColors.primary,
    );
  }

  Widget _buildPropertyGrid(CatalogState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4
            : constraints.maxWidth > 600 ? 3
            : constraints.maxWidth > 400 ? 2
            : 1;
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.responsivePadding(context).w,
            AppSpacing.sm.h,
            AppSpacing.responsivePadding(context).w,
            state.comparedProperties.isNotEmpty ? 160.h : 80.h,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppSpacing.md.w,
            mainAxisSpacing: AppSpacing.md.h,
            childAspectRatio: 0.75,
          ),
          itemCount: state.properties.length,
          itemBuilder: (context, index) {
            final property = state.properties[index];
            final isFavorite = state.favorites.contains(property.id);
            final isCompared = state.comparedProperties.any((p) => p.id == property.id);
            return PropertyCard(
              property: property,
              isFavorite: isFavorite,
              isCompared: isCompared,
              onTap: () => _showPropertyDetails(context, property),
              onFavoriteToggle: () {
                context.read<CatalogBloc>().add(CatalogToggleFavorite(
                  userId: 'user1',
                  propertyId: property.id,
                ));
              },
              onCompareToggle: () {
                context.read<CatalogBloc>().add(CatalogToggleComparison(property: property));
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.xxxl.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.search_off_rounded,
                size: 36.w,
                color: AppColors.primary,
              ),
            ),
            SizedBox(height: AppSpacing.lg.h),
            Text(
              'No Spaces Found',
              style: GoogleFonts.inter(
                fontSize: 18.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(height: AppSpacing.sm.h),
            Text(
              'Try adjusting your search or filters',
              style: GoogleFonts.inter(
                fontSize: 14.sp,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showPropertyDetails(BuildContext context, Property property) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            PropertyDetailsPage(property: property),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
  }

  void _showComparison(BuildContext context, CatalogState state) {
    showComparisonModal(context, state.comparedProperties,
      onRemove: (propertyId) {
        final property = state.comparedProperties.firstWhere((p) => p.id == propertyId);
        context.read<CatalogBloc>().add(CatalogToggleComparison(property: property));
      },
    );
  }
}
