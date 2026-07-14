import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:skin_care/app.dart';
import 'package:skin_care/services/messaging_service.dart';
import 'package:skin_care/services/model_service.dart';
import 'package:skin_care/services/notification_service.dart';
import 'package:skin_care/state/app_state.dart';
import 'firebase_options.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  ).catchError((_) {});

  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const SkinCareApp(),
    ),
  );

  // Background init — no blocking
  NotificationService.instance.initialize().catchError((_) {});
  MessagingService.instance.initialize().catchError((_) {});
  ModelService.instance.initialize().catchError((_) {});
}