import 'package:get_it/get_it.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  await _initCore();
  await _initAuth();
  await _initCatalog();
  await _initBooking();
  await _initDashboard();
  await _initAdmin();
  await _initProfile();
  await _initSubscription();
}

Future<void> _initCore() async {
}

Future<void> _initAuth() async {
}

Future<void> _initCatalog() async {
}

Future<void> _initBooking() async {
}

Future<void> _initDashboard() async {
}

Future<void> _initAdmin() async {
}

Future<void> _initProfile() async {
}

Future<void> _initSubscription() async {
}
