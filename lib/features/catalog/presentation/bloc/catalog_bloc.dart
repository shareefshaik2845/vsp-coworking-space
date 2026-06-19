import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/property.dart';
import '../../domain/entities/inquiry.dart';
import '../../domain/repositories/catalog_repository.dart';

part 'catalog_event.dart';
part 'catalog_state.dart';

class CatalogBloc extends Bloc<CatalogEvent, CatalogState> {
  final CatalogRepository _repository;

  CatalogBloc({required CatalogRepository repository})
      : _repository = repository,
        super(const CatalogState()) {
    on<CatalogLoad>(_onLoad);
    on<CatalogSearch>(_onSearch);
    on<CatalogFilterChange>(_onFilterChange);
    on<CatalogToggleFavorite>(_onToggleFavorite);
    on<CatalogToggleComparison>(_onToggleComparison);
    on<CatalogClearComparison>(_onClearComparison);
    on<CatalogAddProperty>(_onAddProperty);
    on<CatalogUpdateProperty>(_onUpdateProperty);
    on<CatalogDeleteProperty>(_onDeleteProperty);
    on<CatalogAddInquiry>(_onAddInquiry);
    on<CatalogClearFilters>(_onClearFilters);
  }

  void _onLoad(CatalogLoad event, Emitter<CatalogState> emit) {
    final properties = _getFiltered();
    final favorites = _repository.getFavorites(event.userId);
    emit(state.copyWith(
      properties: properties,
      favorites: favorites,
      isLoading: false,
    ));
  }

  void _onSearch(CatalogSearch event, Emitter<CatalogState> emit) {
    emit(state.copyWith(searchQuery: event.query));
    final properties = _getFiltered(
      searchQuery: event.query,
    );
    emit(state.copyWith(properties: properties));
  }

  void _onFilterChange(CatalogFilterChange event, Emitter<CatalogState> emit) {
    emit(state.copyWith(
      country: event.country,
      state: event.state,
      city: event.city,
      area: event.area,
      category: event.category,
      subtype: event.subtype,
      capacityMin: event.capacityMin,
      capacityMax: event.capacityMax,
      budgetMax: event.budgetMax,
      selectedAmenities: event.amenities,
      verifiedOnly: event.verifiedOnly,
      featuredOnly: event.featuredOnly,
      premiumOnly: event.premiumOnly,
    ));
    final properties = _getFiltered(
      searchQuery: state.searchQuery,
      country: event.country,
      stateValue: event.state,
      city: event.city,
      area: event.area,
      category: event.category,
      subtype: event.subtype,
      capacityMin: event.capacityMin,
      capacityMax: event.capacityMax,
      budgetMax: event.budgetMax,
      amenities: event.amenities,
      verifiedOnly: event.verifiedOnly,
      featuredOnly: event.featuredOnly,
      premiumOnly: event.premiumOnly,
    );
    emit(state.copyWith(properties: properties));
  }

  void _onToggleFavorite(CatalogToggleFavorite event, Emitter<CatalogState> emit) {
    _repository.toggleFavorite(event.userId, event.propertyId);
    final favorites = _repository.getFavorites(event.userId);
    emit(state.copyWith(favorites: favorites));
  }

  void _onToggleComparison(CatalogToggleComparison event, Emitter<CatalogState> emit) {
    final added = _repository.toggleComparison(event.property);
    emit(state.copyWith(
      comparedProperties: _repository.getComparedProperties(),
      comparisonError: !added ? 'Maximum 3 properties can be compared' : null,
    ));
  }

  void _onClearComparison(CatalogClearComparison event, Emitter<CatalogState> emit) {
    _repository.clearComparison();
    emit(state.copyWith(comparedProperties: []));
  }

  void _onAddProperty(CatalogAddProperty event, Emitter<CatalogState> emit) {
    _repository.addProperty(event.property);
    final properties = _getFiltered();
    emit(state.copyWith(properties: properties));
  }

  void _onUpdateProperty(CatalogUpdateProperty event, Emitter<CatalogState> emit) {
    _repository.updateProperty(event.property);
    final properties = _getFiltered();
    emit(state.copyWith(properties: properties));
  }

  void _onDeleteProperty(CatalogDeleteProperty event, Emitter<CatalogState> emit) {
    _repository.deleteProperty(event.propertyId);
    final properties = _getFiltered();
    emit(state.copyWith(properties: properties));
  }

  void _onAddInquiry(CatalogAddInquiry event, Emitter<CatalogState> emit) {
    _repository.addInquiry(event.inquiry);
  }

  void _onClearFilters(CatalogClearFilters event, Emitter<CatalogState> emit) {
    emit(state.copyWith(
      searchQuery: '',
      country: null,
      state: null,
      city: null,
      area: null,
      category: null,
      subtype: null,
      capacityMin: null,
      capacityMax: null,
      budgetMax: null,
      selectedAmenities: [],
      verifiedOnly: false,
      featuredOnly: false,
      premiumOnly: false,
    ));
    final properties = _getFiltered();
    emit(state.copyWith(properties: properties));
  }

  List<Property> _getFiltered({
    String? searchQuery,
    String? country,
    String? stateValue,
    String? city,
    String? area,
    String? category,
    String? subtype,
    int? capacityMin,
    int? capacityMax,
    double? budgetMax,
    List<String>? amenities,
    bool? verifiedOnly,
    bool? featuredOnly,
    bool? premiumOnly,
  }) {
    final currentState = state;
    return _repository.getFilteredProperties(
      searchQuery: searchQuery ?? currentState.searchQuery,
      country: country ?? currentState.country,
      state: stateValue ?? currentState.state,
      city: city ?? currentState.city,
      area: area ?? currentState.area,
      category: category ?? currentState.category,
      subtype: subtype ?? currentState.subtype,
      capacityMin: capacityMin ?? currentState.capacityMin,
      capacityMax: capacityMax ?? currentState.capacityMax,
      budgetMax: budgetMax ?? currentState.budgetMax,
      amenities: amenities ?? currentState.selectedAmenities,
      verifiedOnly: verifiedOnly ?? currentState.verifiedOnly,
      featuredOnly: featuredOnly ?? currentState.featuredOnly,
      premiumOnly: premiumOnly ?? currentState.premiumOnly,
    );
  }
}
