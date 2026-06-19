enum PropertyCategory {
  buyResidential('buy_residential', 'Buy Residential'),
  buyCommercial('buy_commercial', 'Buy Commercial'),
  rentCommercial('rent_commercial', 'Rent Commercial'),
  coworking('coworking', 'Coworking');

  final String value;
  final String label;
  const PropertyCategory(this.value, this.label);

  static PropertyCategory fromValue(String value) {
    return PropertyCategory.values.firstWhere(
      (c) => c.value == value,
      orElse: () => PropertyCategory.coworking,
    );
  }
}
