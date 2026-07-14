# Firebase Setup

1. Install FlutterFire CLI:
   - `dart pub global activate flutterfire_cli`
2. Login:
   - `firebase login`
3. Configure project:
   - `flutterfire configure`
4. Enable these Firebase services in console:
   - Authentication (Email/Password)
   - Cloud Firestore
   - Cloud Messaging (optional for reminders)
5. Android setup:
   - Ensure `android/app/google-services.json` exists
   - Ensure Gradle plugins are configured by FlutterFire CLI
6. iOS setup:
   - Ensure `ios/Runner/GoogleService-Info.plist` exists
7. Run:
   - `flutter run`

Current app stores analysis history in Firestore collection `analysis_history`.
