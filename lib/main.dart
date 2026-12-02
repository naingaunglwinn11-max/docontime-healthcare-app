import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'pages/login_page.dart';
import 'pages/sign_up_page.dart';
import 'pages/dash_board_page.dart';
import 'pages/appointment_details_page.dart';
import 'pages/appointment_creation_page.dart';
import 'pages/notifications_page.dart';
import 'pages/profile_page.dart';
import 'pages/patient_info_page.dart' as patient_info; // Aliased import to resolve naming conflicts
import 'pages/billing_info_page.dart';
import 'pages/support_page.dart';
import 'pages/notification_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Entry point of the application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized(); // Ensure bindings are initialized before Firebase setup
  await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: const String.fromEnvironment('FIREBASE_API_KEY'),
      authDomain: const String.fromEnvironment('FIREBASE_AUTH_DOMAIN'),
      projectId: const String.fromEnvironment('FIREBASE_PROJECT_ID'),
      storageBucket: const String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
      messagingSenderId: const String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
      appId: const String.fromEnvironment('FIREBASE_APP_ID'),
      measurementId: const String.fromEnvironment('FIREBASE_MEASUREMENT_ID'),
    ),
  );
  runApp(const MyApp());
}

/// Root widget of the application.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => NotificationProvider(), // Providing the notification state management
      child: MaterialApp(
        debugShowCheckedModeBanner: false, // Remove the debug banner
        initialRoute: '/', // Default route
        routes: {
          '/': (context) => const LoginPage(),
          '/signin': (context) => const LoginPage(),
          '/signup': (context) => const SignUpPage(),
          '/appointment_creation': (context) => AppointmentCreationPage(),
          '/notifications': (context) => const NotificationsPage(),
          '/profile': (context) => const ProfilePage(),
          '/billing_info': (context) => const BillingInfoPage(),
          '/support': (context) => const SupportPage(),
        },
        onGenerateRoute: (settings) {
          // Dashboard Route
          if (settings.name == '/dashboard') {
            final uid = settings.arguments as String?;
            if (uid != null) {
              return MaterialPageRoute(
                builder: (context) => DashboardPage(uid: uid),
              );
            } else {
              return _errorRoute('Invalid user ID for Dashboard');
            }
          }

          // Appointment Details Route
          if (settings.name == '/appointment_details') {
            final args = settings.arguments as Map<String, dynamic>?;
            if (args != null) {
              return MaterialPageRoute(
                builder: (context) => AppointmentDetailsPage(
                  appointmentId: args['appointmentId'] ?? '',
                  patientName: args['patientName'] ?? '',
                  patientAge: args['patientAge'] ?? '',
                  patientEmail: args['email'] ?? '',
                  patientPhone: args['phoneNumber'] ?? '',
                  purpose: args['purpose'] ?? '',
                  appointmentDate: args['appointmentDate'] ?? '',
                  appointmentTime: args['appointmentTime'] ?? '',
                  serviceType: args['serviceType'] ?? '',
                  totalAmount: args['totalAmount'] ?? '',
                  discount: args['discount'] ?? '',
                ),
              );
            } else {
              return _errorRoute('Invalid arguments for Appointment Details');
            }
          }

          // Patient Info Route
          if (settings.name == '/patientinfo') {
            final user = FirebaseAuth.instance.currentUser;
            if (user != null) {
              final uid = user.uid;
              final patientId = settings.arguments as String? ?? '';
              return MaterialPageRoute(
                builder: (context) =>
                    patient_info.PatientInfoPage(patientId: patientId, uid: uid),
              );
            } else {
              return _errorRoute('User not logged in');
            }
          }

          // Default: Route Not Found
          return _errorRoute('Route not found: ${settings.name}');
        },
        theme: ThemeData(
          primarySwatch: Colors.blue, // Theme's primary color
          fontFamily: 'Roboto', // Default font family
        ),
      ),
    );
  }

  /// Returns a MaterialPageRoute for error messages.
  MaterialPageRoute _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(
          child: Text(
            message,
            style: const TextStyle(fontSize: 18, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
