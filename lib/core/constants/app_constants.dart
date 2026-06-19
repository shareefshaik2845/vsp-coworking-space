class AppConstants {
  AppConstants._();

  static const String appName = 'VSP CoSpace';
  static const String appTagline = 'Find Your Perfect Workspace';

  static const Duration splashDuration = Duration(milliseconds: 2500);
  static const Duration otpResendDuration = Duration(seconds: 59);

  static const int maxComparisonItems = 3;
  static const double taxRate = 0.18;

  static const String defaultAvatar = 'https://api.dicebear.com/7.x/avataaars/svg';

  static const List<String> amenities = [
    'WiFi', 'Parking', 'Security', 'Power Backup',
    'Reception', 'Cafeteria', 'Pantry', 'Lift',
    'Air Conditioning', 'Conference Rooms', 'Visitor Management',
  ];

  static const Map<String, Map<String, List<String>>> locationStructure = {
    'USA': {
      'Texas': ['Houston', 'San Antonio', 'Dallas', 'Austin', 'Fort Worth',
                'El Paso', 'Arlington', 'Corpus Christi', 'Plano', 'Lubbock'],
      'Michigan': ['Detroit', 'Grand Rapids', 'Warren', 'Sterling Heights',
                   'Ann Arbor', 'Lansing', 'Flint', 'Dearborn', 'Livonia', 'Troy'],
    },
    'India': {
      'Hyderabad': ['HITEC City', 'Gachibowli', 'Madhapur', 'Kondapur', 'KPHB',
                    'Ameerpet', 'Secunderabad', 'Banjara Hills', 'Jubilee Hills', 'Begumpet'],
      'Bengaluru': ['Whitefield', 'MG Road', 'Indiranagar', 'Koramangala', 'JP Nagar',
                    'Electronic City', 'BTM Layout', 'Hebbal', 'Marathahalli', 'Yelahanka'],
      'Pune': ['Hinjewadi', 'Kharadi', 'Viman Nagar', 'Koregaon Park', 'Baner',
               'Shivajinagar', 'Aundh', 'Wakad', 'Magarpatta', 'Hadapsar'],
      'Delhi': ['Connaught Place', 'Nehru Place', 'Dwarka', 'Noida', 'Gurgaon',
                'Saket', 'Karol Bagh', 'Rohini', 'Laxmi Nagar', 'Pitampura'],
      'Mumbai': ['Bandra Kurla Complex', 'Andheri', 'Powai', 'Lower Parel', 'Worli',
                 'Navi Mumbai', 'Thane', 'Malad', 'Goregaon', 'Borivali'],
    },
  };
}
