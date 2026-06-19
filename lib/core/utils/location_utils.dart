import '../constants/app_constants.dart';

class LocationUtils {
  LocationUtils._();

  static List<String> getCountries() {
    return AppConstants.locationStructure.keys.toList();
  }

  static List<String> getStates(String country) {
    final states = AppConstants.locationStructure[country];
    if (states == null) return [];
    return states.keys.toList();
  }

  static List<String> getCities(String country, String state) {
    final states = AppConstants.locationStructure[country];
    if (states == null) return [];
    return states[state] ?? [];
  }

  static bool isIndia(String country) => country == 'India';
  static bool isUSA(String country) => country == 'USA';
}
