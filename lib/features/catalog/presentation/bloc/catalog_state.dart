part of 'catalog_bloc.dart';

class CatalogState extends Equatable {
  final List<Property> properties;
  final bool isLoading;
  final String searchQuery;
  final String? country;
  final String? state;
  final String? city;
  final String? area;
  final String? category;
  final String? subtype;
  final int? capacityMin;
  final int? capacityMax;
  final double? budgetMax;
  final List<String> selectedAmenities;
  final bool verifiedOnly;
  final bool featuredOnly;
  final bool premiumOnly;
  final List<String> favorites;
  final List<Property> comparedProperties;
  final String? comparisonError;

  const CatalogState({
    this.properties = const [],
    this.isLoading = true,
    this.searchQuery = '',
    this.country,
    this.state,
    this.city,
    this.area,
    this.category,
    this.subtype,
    this.capacityMin,
    this.capacityMax,
    this.budgetMax,
    this.selectedAmenities = const [],
    this.verifiedOnly = false,
    this.featuredOnly = false,
    this.premiumOnly = false,
    this.favorites = const [],
    this.comparedProperties = const [],
    this.comparisonError,
  });

  CatalogState copyWith({
    List<Property>? properties,
    bool? isLoading,
    String? searchQuery,
    String? country,
    String? state,
    String? city,
    String? area,
    String? category,
    String? subtype,
    int? capacityMin,
    int? capacityMax,
    double? budgetMax,
    List<String>? selectedAmenities,
    bool? verifiedOnly,
    bool? featuredOnly,
    bool? premiumOnly,
    List<String>? favorites,
    List<Property>? comparedProperties,
    String? comparisonError,
  }) {
    return CatalogState(
      properties: properties ?? this.properties,
      isLoading: isLoading ?? this.isLoading,
      searchQuery: searchQuery ?? this.searchQuery,
      country: country ?? this.country,
      state: state ?? this.state,
      city: city ?? this.city,
      area: area ?? this.area,
      category: category ?? this.category,
      subtype: subtype ?? this.subtype,
      capacityMin: capacityMin ?? this.capacityMin,
      capacityMax: capacityMax ?? this.capacityMax,
      budgetMax: budgetMax ?? this.budgetMax,
      selectedAmenities: selectedAmenities ?? this.selectedAmenities,
      verifiedOnly: verifiedOnly ?? this.verifiedOnly,
      featuredOnly: featuredOnly ?? this.featuredOnly,
      premiumOnly: premiumOnly ?? this.premiumOnly,
      favorites: favorites ?? this.favorites,
      comparedProperties: comparedProperties ?? this.comparedProperties,
      comparisonError: comparisonError,
    );
  }

  @override
  List<Object?> get props => [
    properties, isLoading, searchQuery, country, state, city, area,
    category, subtype, capacityMin, capacityMax, budgetMax,
    selectedAmenities, verifiedOnly, featuredOnly, premiumOnly,
    favorites, comparedProperties, comparisonError,
  ];
}
