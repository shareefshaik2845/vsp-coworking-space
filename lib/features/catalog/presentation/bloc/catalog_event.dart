part of 'catalog_bloc.dart';

abstract class CatalogEvent extends Equatable {
  const CatalogEvent();

  @override
  List<Object?> get props => [];
}

class CatalogLoad extends CatalogEvent {
  final String userId;
  const CatalogLoad({this.userId = 'user1'});

  @override
  List<Object?> get props => [userId];
}

class CatalogSearch extends CatalogEvent {
  final String query;
  const CatalogSearch({required this.query});

  @override
  List<Object?> get props => [query];
}

class CatalogFilterChange extends CatalogEvent {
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

  const CatalogFilterChange({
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

  @override
  List<Object?> get props => [
    country, state, city, area, category, subtype,
    capacityMin, capacityMax, budgetMax, amenities,
    verifiedOnly, featuredOnly, premiumOnly,
  ];
}

class CatalogToggleFavorite extends CatalogEvent {
  final String userId;
  final String propertyId;

  const CatalogToggleFavorite({
    required this.userId,
    required this.propertyId,
  });

  @override
  List<Object?> get props => [userId, propertyId];
}

class CatalogToggleComparison extends CatalogEvent {
  final Property property;

  const CatalogToggleComparison({required this.property});

  @override
  List<Object?> get props => [property];
}

class CatalogClearComparison extends CatalogEvent {
  const CatalogClearComparison();
}

class CatalogAddProperty extends CatalogEvent {
  final Property property;
  const CatalogAddProperty({required this.property});

  @override
  List<Object?> get props => [property];
}

class CatalogUpdateProperty extends CatalogEvent {
  final Property property;
  const CatalogUpdateProperty({required this.property});

  @override
  List<Object?> get props => [property];
}

class CatalogDeleteProperty extends CatalogEvent {
  final String propertyId;
  const CatalogDeleteProperty({required this.propertyId});

  @override
  List<Object?> get props => [propertyId];
}

class CatalogAddInquiry extends CatalogEvent {
  final Inquiry inquiry;
  const CatalogAddInquiry({required this.inquiry});

  @override
  List<Object?> get props => [inquiry];
}

class CatalogClearFilters extends CatalogEvent {
  const CatalogClearFilters();
}
