import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/location_utils.dart';
import '../bloc/catalog_bloc.dart';

class FilterValues {
  final String? country;
  final String? state;
  final String? city;
  final String? area;
  final String? category;
  final String? subtype;
  final int? capacityMin;
  final int? capacityMax;
  final double? budgetMax;
  final List<String>? amenities;
  final bool? verifiedOnly;
  final bool? featuredOnly;
  final bool? premiumOnly;

  const FilterValues({
    this.country,
    this.state,
    this.city,
    this.area,
    this.category,
    this.subtype,
    this.capacityMin,
    this.capacityMax,
    this.budgetMax,
    this.amenities,
    this.verifiedOnly,
    this.featuredOnly,
    this.premiumOnly,
  });
}

class PropertyFiltersSheet extends StatefulWidget {
  final CatalogState state;
  final Function(FilterValues) onApply;
  final VoidCallback onClear;

  const PropertyFiltersSheet({
    super.key,
    required this.state,
    required this.onApply,
    required this.onClear,
  });

  @override
  State<PropertyFiltersSheet> createState() => _PropertyFiltersSheetState();
}

class _PropertyFiltersSheetState extends State<PropertyFiltersSheet> {
  late String? _country;
  late String? _state;
  late String? _city;
  late String? _area;
  late String? _category;
  late String? _subtype;
  late int? _capacityMin;
  late int? _capacityMax;
  late double _budgetMax;
  late List<String> _selectedAmenities;
  late bool _verifiedOnly;
  late bool _featuredOnly;
  late bool _premiumOnly;

  final List<String> _categories = ['all', 'coworking', 'buy_residential', 'buy_commercial', 'rent_commercial'];
  final Map<String, List<String>> _subtypes = {
    'coworking': ['Hot Desk', 'Dedicated Desk', 'Private Cabin', 'Meeting Room', 'Conference Room', 'Event Space'],
    'buy_residential': ['Apartment', 'Villa', 'Independent House', 'Plot'],
    'buy_commercial': ['Office Space', 'Commercial Building', 'Retail Shop', 'Warehouse', 'Business Center', 'Commercial Plot'],
    'rent_commercial': ['Office Spaces', 'Coworking Spaces', 'Meeting Rooms', 'Conference Rooms', 'Commercial Buildings', 'Retail Spaces', 'Warehouses', 'Business Centers'],
  };
  final List<String> _capacityOptions = ['Any', '1-10', '10-50', '50-150', '150+'];

  @override
  void initState() {
    super.initState();
    _country = widget.state.country;
    _state = widget.state.state;
    _city = widget.state.city;
    _area = widget.state.area;
    _category = widget.state.category;
    _subtype = widget.state.subtype;
    _capacityMin = widget.state.capacityMin;
    _capacityMax = widget.state.capacityMax;
    _budgetMax = widget.state.budgetMax ?? 500000;
    _selectedAmenities = List.from(widget.state.selectedAmenities);
    _verifiedOnly = widget.state.verifiedOnly;
    _featuredOnly = widget.state.featuredOnly;
    _premiumOnly = widget.state.premiumOnly;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text('Filters', style: Theme.of(context).textTheme.titleLarge),
                const Spacer(),
                TextButton(onPressed: widget.onClear, child: const Text('Clear All')),
              ],
            ),
            8.verticalSpace,
            _buildCategoryRow(),
            12.verticalSpace,
            _buildLocationRow(),
            12.verticalSpace,
            if (_category != null && _category != 'all')
              _buildSubtypeRow(),
            12.verticalSpace,
            _buildCapacityRow(),
            12.verticalSpace,
            _buildBudgetSlider(),
            12.verticalSpace,
            _buildBadgeFilters(),
            12.verticalSpace,
            _buildAmenitiesGrid(),
            16.verticalSpace,
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => widget.onApply(FilterValues(
                  country: _country,
                  state: _state,
                  city: _city,
                  area: _area,
                  category: _category,
                  subtype: _subtype,
                  capacityMin: _capacityMin,
                  capacityMax: _capacityMax,
                  budgetMax: _budgetMax,
                  amenities: _selectedAmenities.isEmpty ? null : _selectedAmenities,
                  verifiedOnly: _verifiedOnly,
                  featuredOnly: _featuredOnly,
                  premiumOnly: _premiumOnly,
                )),
                child: const Text('Apply Filters'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Category', style: Theme.of(context).textTheme.titleSmall),
        8.verticalSpace,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories.map((cat) {
              final isSelected = _category == cat;
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: ChoiceChip(
                  label: Text(cat.replaceAll('_', ' ').replaceAll('buy', 'Buy ').replaceAll('rent', 'Rent ').replaceAll('coworking', 'Coworking').replaceAll('all', 'All')),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      _category = selected ? cat : null;
                      _subtype = null;
                    });
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                    fontSize: 12.sp,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Location', style: Theme.of(context).textTheme.titleSmall),
        8.verticalSpace,
        Row(
          children: [
            Expanded(
              child: _buildDropdown(
                value: _country,
                items: ['All', ...LocationUtils.getCountries()],
                label: 'Country',
                onChanged: (v) {
                  setState(() {
                    _country = v == 'All' ? null : v;
                    _state = null;
                    _city = null;
                    _area = null;
                  });
                },
              ),
            ),
            if (_country != null) ...[
              8.horizontalSpace,
              Expanded(
                child: _buildDropdown(
                  value: _state,
                  items: LocationUtils.getStates(_country!),
                  label: 'State',
                  onChanged: (v) {
                    setState(() {
                      _state = v;
                      _city = null;
                      _area = null;
                    });
                  },
                ),
              ),
            ],
          ],
        ),
        if (_state != null && _state!.isNotEmpty) ...[
          8.verticalSpace,
          Row(
            children: [
              Expanded(
                child: _buildDropdown(
                  value: _city,
                  items: LocationUtils.getCities(_country!, _state!),
                  label: LocationUtils.isIndia(_country!) ? 'City' : 'City',
                  onChanged: (v) {
                    setState(() {
                      _city = v;
                      _area = null;
                    });
                  },
                ),
              ),
              if (_city != null) ...[
                8.horizontalSpace,
                Expanded(
                  child: _buildDropdown(
                    value: _area,
                    items: LocationUtils.getCities(_country!, _state!),
                    label: 'Area',
                    onChanged: (v) => setState(() => _area = v),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildSubtypeRow() {
    final subtypes = _subtypes[_category] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Subtype', style: Theme.of(context).textTheme.titleSmall),
        8.verticalSpace,
        Wrap(
          spacing: 8.w,
          runSpacing: 8.h,
          children: subtypes.map((st) {
            final isSelected = _subtype == st;
            return ChoiceChip(
              label: Text(st, style: TextStyle(fontSize: 11.sp)),
              selected: isSelected,
              onSelected: (selected) => setState(() => _subtype = selected ? st : null),
              selectedColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : AppColors.textPrimary,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCapacityRow() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Seating Capacity', style: Theme.of(context).textTheme.titleSmall),
        8.verticalSpace,
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _capacityOptions.map((opt) {
              final isSelected = _getCapacityLabel() == opt;
              return Padding(
                padding: EdgeInsets.only(right: 8.w),
                child: ChoiceChip(
                  label: Text(opt, style: TextStyle(fontSize: 12.sp)),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      switch (opt) {
                        case '1-10': _capacityMin = 1; _capacityMax = 10;
                        case '10-50': _capacityMin = 10; _capacityMax = 50;
                        case '50-150': _capacityMin = 50; _capacityMax = 150;
                        case '150+': _capacityMin = 150; _capacityMax = null;
                        default: _capacityMin = null; _capacityMax = null;
                      }
                    });
                  },
                  selectedColor: AppColors.primary,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _getCapacityLabel() {
    if (_capacityMin == null) return 'Any';
    if (_capacityMin == 1 && _capacityMax == 10) return '1-10';
    if (_capacityMin == 10 && _capacityMax == 50) return '10-50';
    if (_capacityMin == 50 && _capacityMax == 150) return '50-150';
    if (_capacityMin == 150 && _capacityMax == null) return '150+';
    return 'Any';
  }

  Widget _buildBudgetSlider() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Max Budget: \$${_budgetMax.toStringAsFixed(0)}', style: Theme.of(context).textTheme.titleSmall),
        Slider(
          value: _budgetMax,
          min: 500,
          max: 500000,
          divisions: 100,
          activeColor: AppColors.primary,
          onChanged: (v) => setState(() => _budgetMax = v),
        ),
      ],
    );
  }

  Widget _buildBadgeFilters() {
    return Row(
      children: [
        _buildToggleChip('Verified', _verifiedOnly, (v) => setState(() => _verifiedOnly = v), AppColors.success),
        8.horizontalSpace,
        _buildToggleChip('Featured', _featuredOnly, (v) => setState(() => _featuredOnly = v), AppColors.primary),
        8.horizontalSpace,
        _buildToggleChip('Premium', _premiumOnly, (v) => setState(() => _premiumOnly = v), const Color(0xFFFFB800)),
      ],
    );
  }

  Widget _buildToggleChip(String label, bool value, ValueChanged<bool> onChanged, Color color) {
    return FilterChip(
      label: Text(label, style: TextStyle(fontSize: 12.sp)),
      selected: value,
      onSelected: onChanged,
      selectedColor: color.withValues(alpha: 0.2),
      checkmarkColor: color,
    );
  }

  Widget _buildAmenitiesGrid() {
    final amenities = AppConstants.amenities;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Amenities', style: Theme.of(context).textTheme.titleSmall),
        8.verticalSpace,
        Wrap(
          spacing: 6.w,
          runSpacing: 6.h,
          children: amenities.map((a) {
            final isSelected = _selectedAmenities.contains(a);
            return FilterChip(
              label: Text(a, style: TextStyle(fontSize: 11.sp)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _selectedAmenities.add(a);
                  } else {
                    _selectedAmenities.remove(a);
                  }
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required String label,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      ),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i, style: TextStyle(fontSize: 12.sp)))).toList(),
      onChanged: onChanged,
    );
  }
}
