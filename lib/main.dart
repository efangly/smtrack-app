import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:temp_noti/firebase_options.dart';
import 'package:temp_noti/src/app.dart';
import 'package:temp_noti/src/bloc/device/devices_bloc.dart';
import 'package:temp_noti/src/bloc/notification/notifications_bloc.dart';
import 'package:temp_noti/src/bloc/user/users_bloc.dart';
import 'package:temp_noti/src/services/services.dart';
import 'package:temp_noti/src/widgets/utils/preference.dart';

/// Application entry point
void main() async {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  final initialRoute = await _initializeApp();

  FlutterNativeSplash.remove();

  runApp(
    MultiBlocProvider(
      providers: _createBlocProviders(),
      child: App(route: initialRoute),
    ),
  );
}

/// Initialize app and determine initial route
Future<String> _initializeApp() async {
  // Check network connectivity
  final hasConnection = await _checkConnectivity();
  if (!hasConnection) {
    return '/error';
  }

  // Initialize core services
  await _initializeServices();

  // Check authentication status
  return await _checkAuthStatus();
}

/// Check if device has network connectivity
Future<bool> _checkConnectivity() async {
  try {
    final connectivityResult = await Connectivity().checkConnectivity();
    return !connectivityResult.contains(ConnectivityResult.none);
  } catch (e) {
    if (kDebugMode) print('Connectivity check failed: $e');
    return false;
  }
}

/// Initialize Firebase and other core services
Future<void> _initializeServices() async {
  HttpOverrides.global = PostHttpOverrides();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final firebaseApi = FirebaseApi();
  await firebaseApi.initNotifications();
}

/// Check if user is authenticated and return appropriate route
Future<String> _checkAuthStatus() async {
  final configStorage = ConfigStorage();
  final token = await configStorage.getAccessToken();

  if (token == null) {
    await configStorage.clearTokens();
    return '/login';
  }

  return '/';
}

/// Create list of BLoC providers for the app
List<BlocProvider> _createBlocProviders() {
  return [
    BlocProvider<DevicesBloc>(create: (_) => DevicesBloc()),
    BlocProvider<NotificationsBloc>(create: (_) => NotificationsBloc()),
    BlocProvider<UsersBloc>(create: (_) => UsersBloc()),
  ];
}
