import 'package:flutter/foundation.dart';

class MockDataService {
  static final MockDataService _instance = MockDataService._();
  factory MockDataService() => _instance;
  MockDataService._();

  final ValueNotifier<int> _dataVersion = ValueNotifier<int>(0);
  ValueNotifier<int> get dataVersion => _dataVersion;

  void notifyDataChange() {
    _dataVersion.value++;
  }
}
