import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/search_widget.dart';
import '../../../../core/widgets/property_card.dart';
import '../../../../core/widgets/shimmer_loader.dart';
import '../../../../core/utils/location_utils.dart';
import '../../../../features/authentication/presentation/bloc/auth_bloc.dart';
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
  double _budgetMax = 100000;
  int _capacityFilter = 0;
  List<String> _selectedAmenities = [];
  bool _filterVerifiedOnly = false;
  bool _filterFeaturedOnly = false;
  bool _filterPremiumOnly = false;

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
      capacityMin: _capacityFilter > 0 ? _capacityFilter : null,
      capacityMax: _capacityFilter > 0 ? (_capacityFilter == 150 ? null : _capacityFilter + 50) : null,
      budgetMax: _budgetMax > 0 ? _budgetMax : null,
      amenities: _selectedAmenities.isNotEmpty ? _selectedAmenities : null,
      verifiedOnly: _filterVerifiedOnly,
      featuredOnly: _filterFeaturedOnly,
      premiumOnly: _filterPremiumOnly,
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
                ),
              );
            }
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              SizedBox(height: 16.h),
              _buildSearchSection(),
              SizedBox(height: 16.h),
              _buildCategoryChips(),
              SizedBox(height: 12.h),
              Expanded(
                child: BlocBuilder<CatalogBloc, CatalogState>(
                  builder: (context, state) {
                    if (state.isLoading) {
                      return Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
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
      padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Explore Spaces',
                style: AppTextStyles.h2,
              ),
              Text(
                'Find your perfect workspace',
                style: AppTextStyles.caption,
              ),
            ],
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
                        : AppColors.textTertiary,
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
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              // Search - takes remaining space
              SizedBox(
                width: 200.w,
                child: SearchWidget(
                  controller: _searchController,
                  hint: 'Search spaces...',
                  onChanged: (query) {
                    context.read<CatalogBloc>().add(CatalogSearch(query: query));
                  },
                ),
              ),
              // Location dropdowns
              SizedBox(
                width: 100.w,
                child: _buildLocationDropdown(
                  value: _localCountry,
                  items: ['All', 'USA', 'India'],
                  hint: 'Country',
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
              SizedBox(
                width: 110.w,
                child: _buildLocationDropdown(
                  value: _localState,
                  items: _getStatesForCountry(_localCountry),
                  hint: 'State/City',
                  onChanged: (v) {
                    setState(() {
                      _localState = v;
                      _localCity = null;
                    });
                    _applyFilters();
                  },
                ),
              ),
              SizedBox(
                width: 110.w,
                child: _buildLocationDropdown(
                  value: _localCity,
                  items: _getCitiesForState(_localCountry, _localState),
                  hint: _localCountry == 'USA' ? 'City' : 'Area',
                  onChanged: (v) {
                    setState(() => _localCity = v);
                    _applyFilters();
                  },
                ),
              ),
              // Filter toggle
              GestureDetector(
                onTap: () => setState(() => _showFilters = !_showFilters),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  width: 48.w,
                  height: 48.h,
                  decoration: BoxDecoration(
                    gradient: _showFilters
                        ? const LinearGradient(
                            colors: [AppColors.gradientStart, AppColors.gradientEnd],
                          )
                        : null,
                    color: _showFilters ? null : AppColors.surface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: _showFilters ? Colors.transparent : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    size: 20.w,
                    color: _showFilters ? Colors.white : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (_showFilters) ...[
            SizedBox(height: 12.h),
            _buildAdvancedFilters(),
          ],
        ],
      ),
    );
  }

  Widget _buildLocationDropdown({
    required String? value,
    required List<String> items,
    required String hint,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      height: 48.h,
      padding: EdgeInsets.symmetric(horizontal: 10.w),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String?>(
          value: value,
          isExpanded: true,
          hint: Text(hint, style: AppTextStyles.small.copyWith(color: AppColors.textHint)),
          dropdownColor: AppColors.card,
          icon: Icon(Icons.expand_more_rounded, size: 16.w, color: AppColors.textTertiary),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text('All $hint', style: AppTextStyles.small.copyWith(color: AppColors.textTertiary)),
            ),
            ...items.map((item) => DropdownMenuItem<String?>(
              value: item,
              child: Text(item, style: AppTextStyles.small),
            )),
          ],
          onChanged: onChanged,
        ),
      ),
    );
  }

  List<String> _getStatesForCountry(String? country) {
    if (country == null) return [];
    return LocationUtils.getStates(country);
  }

  List<String> _getCitiesForState(String? country, String? state) {
    if (country == null || state == null) return [];
    return LocationUtils.getCities(country, state);
  }

  Widget _buildCategoryChips() {
    return Column(
      children: [
        // Category buttons
        SizedBox(
          height: 42.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            itemCount: _categories.length,
            separatorBuilder: (_, __) => SizedBox(width: 8.w),
            itemBuilder: (context, index) {
              final cat = _categories[index];
              final isSelected = (_localCategory ?? 'All') == cat;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _localCategory = isSelected ? 'All' : cat;
                    _localSubtype = null;
                  });
                  _applyFilters();
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : AppColors.surface,
                    borderRadius: BorderRadius.circular(14.r),
                    border: Border.all(
                      color: isSelected ? Colors.transparent : AppColors.border,
                    ),
                    boxShadow: isSelected ? [
                      BoxShadow(color: AppColors.primary.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 2)),
                    ] : null,
                  ),
                  child: Center(
                    child: Text(
                      ['All Listings', 'Coworking', 'Buy Residential', 'Buy Commercial', 'Rent Commercial'][index],
                      style: AppTextStyles.small.copyWith(
                        color: isSelected ? Colors.white : AppColors.textSecondary,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Subtype chips when a specific category is selected
        if (_localCategory != null && _localCategory != 'All') ...[
          SizedBox(height: 8.h),
          SizedBox(
            height: 34.h,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              itemCount: (_subtypes[_localCategory]?.length ?? 0) + 1,
              separatorBuilder: (_, __) => SizedBox(width: 6.w),
              itemBuilder: (context, index) {
                final subtypes = _subtypes[_localCategory] ?? [];
                final isAll = index == 0;
                final sub = isAll ? null : subtypes[index - 1];
                final isSelected = isAll ? _localSubtype == null : _localSubtype == sub;
                final label = isAll ? 'All ${_localCategory!}' : sub!;
                return GestureDetector(
                  onTap: () {
                    setState(() => _localSubtype = isAll ? null : sub);
                    _applyFilters();
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
                      borderRadius: BorderRadius.circular(18.r),
                      border: Border.all(
                        color: isSelected ? AppColors.primary : AppColors.border,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        label,
                        style: AppTextStyles.small.copyWith(
                          color: isSelected ? AppColors.primary : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildAdvancedFilters() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Budget row
          Row(
            children: [
              Icon(Icons.currency_rupee_rounded, size: 16.w, color: AppColors.success),
              SizedBox(width: 6.w),
              Text('Max Budget', style: AppTextStyles.bodyMedium),
              const Spacer(),
              Text(
                _budgetMax >= 100000 ? 'No Limit' : '₹${_budgetMax.toInt()}',
                style: AppTextStyles.small.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.divider,
              thumbColor: AppColors.primary,
              overlayColor: AppColors.primary.withValues(alpha: 0.1),
            ),
            child: Slider(
              value: _budgetMax,
              min: 0,
              max: 500000,
              divisions: 100,
              onChanged: (v) => setState(() => _budgetMax = v),
              onChangeEnd: (_) => _applyFilters(),
            ),
          ),
          SizedBox(height: 12.h),

          // Capacity badges
          Row(
            children: [
              Icon(Icons.people_outline_rounded, size: 16.w, color: AppColors.textSecondary),
              SizedBox(width: 6.w),
              Text('Capacity', style: AppTextStyles.bodyMedium),
            ],
          ),
          SizedBox(height: 6.h),
          Row(
            children: [
              _buildCapacityChip('Any', 0),
              SizedBox(width: 6.w),
              _buildCapacityChip('1-10', 1),
              SizedBox(width: 6.w),
              _buildCapacityChip('10-50', 10),
              SizedBox(width: 6.w),
              _buildCapacityChip('50-150', 50),
              SizedBox(width: 6.w),
              _buildCapacityChip('150+', 150),
            ],
          ),
          SizedBox(height: 12.h),

          // Badge toggles
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: [
              _buildBadgeToggle(
                label: 'Verified Only',
                icon: Icons.verified_rounded,
                selected: _filterVerifiedOnly,
                onToggle: () {
                  setState(() => _filterVerifiedOnly = !_filterVerifiedOnly);
                  _applyFilters();
                },
              ),
              _buildBadgeToggle(
                label: 'Featured',
                icon: Icons.star_rounded,
                selected: _filterFeaturedOnly,
                onToggle: () {
                  setState(() => _filterFeaturedOnly = !_filterFeaturedOnly);
                  _applyFilters();
                },
              ),
              _buildBadgeToggle(
                label: 'Premium',
                icon: Icons.workspace_premium_rounded,
                selected: _filterPremiumOnly,
                onToggle: () {
                  setState(() => _filterPremiumOnly = !_filterPremiumOnly);
                  _applyFilters();
                },
              ),
            ],
          ),
          SizedBox(height: 12.h),

          // Amenities grid
          Text('Amenities', style: AppTextStyles.bodyMedium),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: AppConstants.amenities.map((am) {
              final selected = _selectedAmenities.contains(am);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedAmenities.remove(am);
                    } else {
                      _selectedAmenities.add(am);
                    }
                  });
                  _applyFilters();
                },
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '$am ${selected ? "✓" : ""}',
                    style: AppTextStyles.small.copyWith(
                      color: selected ? AppColors.primary : AppColors.textSecondary,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildCapacityChip(String label, int value) {
    final isSelected = _capacityFilter == value;
    return GestureDetector(
      onTap: () {
        setState(() => _capacityFilter = value);
        _applyFilters();
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Text(
          label,
          style: AppTextStyles.small.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeToggle({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onToggle,
  }) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withValues(alpha: 0.1) : AppColors.background,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.border,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14.w, color: selected ? AppColors.primary : AppColors.textHint),
            SizedBox(width: 4.w),
            Text(label, style: AppTextStyles.small.copyWith(
              color: selected ? AppColors.primary : AppColors.textSecondary,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyGrid(CatalogState state) {
    final userId = context.watch<AuthBloc>().state.user?.id;
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 900 ? 4
            : constraints.maxWidth > 600 ? 3
            : constraints.maxWidth > 400 ? 2
            : 1;
        return GridView.builder(
          padding: EdgeInsets.fromLTRB(
            16.w,
            0,
            16.w,
            state.comparedProperties.isNotEmpty ? 120.h : 24.h,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 12.w,
            mainAxisSpacing: 12.h,
            childAspectRatio: 0.72,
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
              isOwnListing: userId != null && property.ownerId == userId,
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
        padding: EdgeInsets.all(32.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.w,
              height: 72.w,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.search_off_rounded, size: 36.w, color: AppColors.primary),
            ),
            16.verticalSpace,
            Text(
              'No Spaces Found',
              style: AppTextStyles.h3,
            ),
            8.verticalSpace,
            Text(
              'Try adjusting your search or filters',
              style: AppTextStyles.body.copyWith(color: AppColors.textSecondary),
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
