enum RentalDuration {
  hourly('hourly', 'Hourly'),
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  monthly('monthly', 'Monthly'),
  oneTimeBuy('one_time_buy', 'One Time');

  final String value;
  final String label;
  const RentalDuration(this.value, this.label);

  static RentalDuration fromValue(String value) {
    return RentalDuration.values.firstWhere(
      (d) => d.value == value,
      orElse: () => RentalDuration.monthly,
    );
  }
}
