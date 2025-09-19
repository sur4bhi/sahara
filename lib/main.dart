import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'models/senior.dart';
import 'models/event.dart';
import 'models/group.dart';
import 'models/volunteer.dart';
import 'providers/auth_provider.dart';
import 'screens/splash_screen.dart';
import 'screens/auth/phone_login_screen.dart';
import 'screens/auth/otp_verification_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/profile_setup_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/events/events_list_screen.dart';
import 'screens/events/event_detail_screen.dart';
import 'screens/groups/groups_list_screen.dart';
import 'screens/groups/group_detail_screen.dart';
import 'screens/profile/profile_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/volunteers/volunteers_list_screen.dart';
import 'utils/theme.dart';
import 'services/speech_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp();
  
  // Initialize Hive for local storage
  await Hive.initFlutter();
  Hive.registerAdapter(SeniorAdapter());
  Hive.registerAdapter(LocationAdapter());
  Hive.registerAdapter(EventAdapter());
  Hive.registerAdapter(EventLocationAdapter());
  Hive.registerAdapter(GroupAdapter());
  Hive.registerAdapter(VolunteerAdapter());
  Hive.registerAdapter(NGOAdapter());
  
  // Set preferred orientations to portrait
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize speech service
  final speechService = SpeechService();
  await speechService.initialize();
  
  runApp(
    ProviderScope(
      child: SeniorCitizenApp(),
    ),
  );
}

class SeniorCitizenApp extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = _createRouter(ref);
    
    return MaterialApp.router(
      title: 'Senior Citizen Community',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: [
        Locale('en', 'IN'), // English (India)
        Locale('hi', 'IN'), // Hindi (India)
        Locale('mr', 'IN'), // Marathi (India)
      ],
    );
  }
}

GoRouter _createRouter(WidgetRef ref) {
  return GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = ref.read(authStateProvider);
      final senior = ref.read(seniorProfileProvider);
      
      return authState.when(
        data: (user) {
          if (user == null) {
            // User not authenticated
            if (state.location.startsWith('/auth') || state.location == '/splash') {
              return null; // Allow access to auth screens and splash
            }
            return '/auth/phone'; // Redirect to login
          } else {
            // User authenticated, check if profile is complete
            return senior.when(
              data: (seniorData) {
                if (seniorData == null) {
                  // Profile not created yet
                  if (state.location.startsWith('/onboarding')) {
                    return null; // Allow access to onboarding
                  }
                  return '/onboarding'; // Redirect to onboarding
                } else {
                  // Profile exists, allow access to main app
                  if (state.location == '/splash' || 
                      state.location.startsWith('/auth') || 
                      state.location.startsWith('/onboarding')) {
                    return '/home'; // Redirect to home
                  }
                  return null; // Allow access to requested route
                }
              },
              loading: () => null, // Stay on current route while loading
              error: (_, __) => '/onboarding', // Redirect to onboarding on error
            );
          }
        },
        loading: () => null, // Stay on current route while loading
        error: (_, __) => '/auth/phone', // Redirect to login on error
      );
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => SplashScreen(),
      ),
      GoRoute(
        path: '/auth/phone',
        builder: (context, state) => PhoneLoginScreen(),
      ),
      GoRoute(
        path: '/auth/otp',
        builder: (context, state) {
          final phoneNumber = state.queryParams['phone'] ?? '';
          return OtpVerificationScreen(phoneNumber: phoneNumber);
        },
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => OnboardingScreen(),
      ),
      GoRoute(
        path: '/onboarding/profile-setup',
        builder: (context, state) => ProfileSetupScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => HomeScreen(),
      ),
      GoRoute(
        path: '/events',
        builder: (context, state) => EventsListScreen(),
      ),
      GoRoute(
        path: '/events/:eventId',
        builder: (context, state) {
          final eventId = state.params['eventId']!;
          return EventDetailScreen(eventId: eventId);
        },
      ),
      GoRoute(
        path: '/groups',
        builder: (context, state) => GroupsListScreen(),
      ),
      GoRoute(
        path: '/groups/:groupId',
        builder: (context, state) {
          final groupId = state.params['groupId']!;
          return GroupDetailScreen(groupId: groupId);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => ProfileScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => SettingsScreen(),
      ),
      GoRoute(
        path: '/volunteers',
        builder: (context, state) => VolunteersListScreen(),
      ),
    ],
  );
}