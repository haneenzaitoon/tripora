import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';

import 'package:travel_app/services/auth_logic.dart';
import 'package:travel_app/providers/navigation_provider.dart';
import 'package:travel_app/screens/auth_screens.dart';
import 'package:travel_app/firebase_options.dart';
import 'package:travel_app/screens/profile_screens.dart';
import 'package:travel_app/theme.dart';

import 'package:travel_app/screens/main_screen.dart';
import 'package:travel_app/screens/explore_screen.dart';
import 'package:travel_app/screens/trip_planner_screen.dart';
import 'package:travel_app/screens/favorites_screen.dart';
import 'package:travel_app/screens/planned_trips_screen.dart';
import 'package:travel_app/screens/travel_chat_screen.dart';
import 'package:travel_app/screens/trip_media_screen.dart';
import 'package:travel_app/services/push_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      title: 'Tripora',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),

      initialRoute: '/',

      routes: {
        // Auth flow
        '/': (_) => const SplashScreen(),
        '/login': (_) => const LoginScreen(),
        '/signup': (_) => const SignUpScreen(),
        '/forgot-password': (_) => const ForgotPasswordScreen(),

        // Main app: bottom navigation (Home / Explore / Trips / Favorites / Profile)
        '/home': (_) => const MainScreen(),

        // Pushed screens (open on top of the main screen)
        '/edit-profile': (_) => const EditProfileScreen(),
        '/smart-trip-planner': (_) => const SmartTripPlannerScreen(),
        '/travel-chat': (_) => const TravelChatScreen(),
        '/trip-media': (_) => const TripMediaScreen(),

        // Standalone versions of the tab screens (kept for deep links / tests).
        '/profile': (_) => const ProfileScreen(),
        '/explore': (_) => const ExploreScreen(),
        '/favorites': (_) => const FavoritesScreen(),
        '/planned-trips': (_) => const PlannedTripsScreen(),
      },

      // Any unknown route goes back to the splash screen, which decides
      // between login and home.
      onUnknownRoute: (_) =>
          MaterialPageRoute(builder: (_) => const SplashScreen()),
    );
  }
}