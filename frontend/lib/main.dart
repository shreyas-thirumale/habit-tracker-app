import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'screens/goal_screen.dart';
import 'package:frontend/features/agent/presentation/pages/agent_prompt_screen.dart';
import 'features/habits/habits.dart';
import 'package:frontend/features/agent/presentation/pages/coach_selection_screen.dart';
import 'package:frontend/features/agent/presentation/pages/agent_chat_screen.dart';
import 'screens/onboarding_screen.dart';
import 'package:frontend/features/auth/presentation/pages/login_screen.dart';
import 'package:frontend/features/auth/presentation/pages/signup_screen.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'package:flutter/widgets.dart';
import 'screens/personality_test_screen.dart';
import 'package:frontend/features/companion/presentation/pages/companion_screen.dart';
import 'features/settings/presentation/pages/settings_screen.dart';
import 'package:frontend/features/habits/presentation/pages/progress_screen.dart';
import 'package:frontend/features/friends/presentation/pages/friends_screen.dart';

// Apply a consistent global theme to the app using Bungee for headings and Inter for body text.
// Include color scheme based on mockups (main purple, accent orange, light background).
final ThemeData habitTheme = ThemeData(
  scaffoldBackgroundColor: const Color(0xFFF9F8F4),

  fontFamily: 'Inter',
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 28,
      color: Color(0xFF3C3C3C),
      fontWeight: FontWeight.bold,
    ),
    displayMedium: TextStyle(
      fontSize: 22,
      color: Color(0xFF3C3C3C),
      fontWeight: FontWeight.bold,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: Color(0xFF4F4F4F)),
    bodyMedium: TextStyle(fontSize: 14, color: Color(0xFF757575)),
    labelLarge: TextStyle(
      fontSize: 16,
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
  ),

  colorScheme: ColorScheme.fromSwatch().copyWith(
    primary: const Color(0xFF6D5DD3),
    secondary: const Color(0xFFFDAF5B),
    error: const Color(0xFFDA5552),
    background: const Color(0xFFF9F8F4),
  ),

  checkboxTheme: CheckboxThemeData(
    fillColor: MaterialStateProperty.resolveWith<Color>((states) {
      if (states.contains(MaterialState.selected))
        return const Color(0xFF6D5DD3);
      return const Color(0xFFDADADA);
    }),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
  ),

  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF6D5DD3),
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
    ),
  ),
);
final ThemeData habitDarkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF181820),
  fontFamily: 'Inter',
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontSize: 28,
      color: Color(0xFFF9F8F4),
      fontWeight: FontWeight.bold,
    ),
    displayMedium: TextStyle(
      fontSize: 22,
      color: Color(0xFFF9F8F4),
      fontWeight: FontWeight.bold,
    ),
    bodyLarge: TextStyle(fontSize: 16, color: Color(0xFFDADADA)),
    bodyMedium: TextStyle(fontSize: 14, color: Color(0xFFB0B0B0)),
    labelLarge: TextStyle(
      fontSize: 16,
      color: Colors.white,
      fontWeight: FontWeight.bold,
    ),
  ),
  colorScheme: ColorScheme.fromSwatch(brightness: Brightness.dark).copyWith(
    primary: const Color(0xFF6D5DD3),
    secondary: const Color(0xFFFDAF5B),
    error: const Color(0xFFDA5552),
    background: const Color(0xFF181820),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: const Color(0xFF6D5DD3),
      foregroundColor: Colors.white,
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
    ),
  ),
);

// Add a global RouteObserver
final RouteObserver<ModalRoute<void>> routeObserver =
    RouteObserver<ModalRoute<void>>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  print('AI features enabled with API key!');

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    String initialRoute = '/';
    if (auth.isAuthenticated) {
      initialRoute = auth.onboardingComplete ? '/home' : '/goal';
    }
    return MaterialApp(
      title: 'Habit Quest',
      theme: habitTheme,
      darkTheme: habitDarkTheme,
      themeMode: themeProvider.themeMode,
      debugShowCheckedModeBanner: false,
      navigatorObservers: [routeObserver],
      initialRoute: initialRoute,
      onGenerateRoute: (settings) {
        // Auth-based routing
        if (!auth.isAuthenticated) {
          switch (settings.name) {
            case '/signup':
              return MaterialPageRoute(
                builder: (context) => const SignUpScreen(),
                settings: settings,
              );
            case '/login':
              return MaterialPageRoute(
                builder: (context) => const LoginScreen(),
                settings: settings,
              );
            case '/onboarding':
              return MaterialPageRoute(
                builder: (context) => const OnboardingScreen(),
                settings: settings,
              );
            case '/':
            default:
              return MaterialPageRoute(
                builder: (context) => const OnboardingScreen(),
                settings: settings,
              );
          }
        }
        // Authenticated routes
        // Allow onboarding flow screens if onboarding is not complete
        final onboardingRoutes = [
          '/goal',
          '/agent_prompt',
          '/timeline',
          '/habit_plan_preview',
          '/personality_test',
          '/coach',
        ];
        if (!auth.onboardingComplete &&
            !onboardingRoutes.contains(settings.name)) {
          // Force onboarding flow for non-onboarding routes
          return MaterialPageRoute(builder: (context) => const GoalScreen());
        }
        // If onboarding is complete, always send '/' or unknown routes to /home
        if (auth.onboardingComplete &&
            (settings.name == '/' || settings.name == null)) {
          return MaterialPageRoute(
            builder: (context) => const DailyTrackerScreen(),
            settings: RouteSettings(name: '/home'),
          );
        }
        Map<String, dynamic> _mockArgs(String route) {
          switch (route) {
            case '/agent_prompt':
              return {'goal': 'Get in shape'};
            case '/timeline':
              return {
                'goal': 'Get in shape',
                'approaches': ['Gym'],
              };
            case '/habit_plan_preview':
              return {
                'goal': 'Get in shape',
                'approaches': ['Gym'],
                'timeline': '2 Weeks',
              };
            case '/coach':
              return {
                'goal': 'Get in shape',
                'approaches': ['Gym'],
                'timeline': '2 Weeks',
                'habits': [],
              };
            case '/tracker':
              return {'habits': []};
            case '/chat':
              return {
                'coach': {'name': 'Coach'},
              };
            default:
              return {};
          }
        }

        switch (settings.name) {
          case '/goal':
            return MaterialPageRoute(
              builder: (context) => const GoalScreen(),
              settings: settings,
            );
          case '/agent_prompt':
            final args = settings.arguments;
            final argVal = (args is String && args.isNotEmpty)
                ? args
                : _mockArgs('/agent_prompt')['goal'];
            return MaterialPageRoute(
              builder: (context) => AgentPromptScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/timeline':
            final args = settings.arguments;
            final argVal =
                (args is Map &&
                    args['goal'] != null &&
                    (args['approach'] != null || args['approaches'] != null))
                ? args
                : _mockArgs('/timeline');
            return MaterialPageRoute(
              builder: (context) => TimelineSelectionScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/timeline_habit_plan':
            return MaterialPageRoute(
              builder: (context) => const TimelineHabitPlanScreen(),
              settings: settings,
            );
          case '/habit_plan_preview':
            final args = settings.arguments;
            final argVal =
                (args is Map &&
                    args['goal'] != null &&
                    (args['approach'] != null || args['approaches'] != null) &&
                    args['timeline'] != null)
                ? args
                : _mockArgs('/habit_plan_preview');
            return MaterialPageRoute(
              builder: (context) => HabitPlanPreviewScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/personality_test':
            return MaterialPageRoute(
              builder: (context) => const PersonalityTestScreen(),
              settings: settings,
            );
          case '/coach':
            final args = settings.arguments;
            final argVal =
                (args is Map &&
                    args['goal'] != null &&
                    (args['approach'] != null || args['approaches'] != null) &&
                    args['timeline'] != null &&
                    args['habits'] != null &&
                    args['coachType'] != null)
                ? args
                : _mockArgs('/coach');
            return MaterialPageRoute(
              builder: (context) => CoachSelectionScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/home':
            return MaterialPageRoute(
              builder: (context) => const DailyTrackerScreen(),
              settings: settings,
            );
          case '/tracker':
            final args = settings.arguments;
            final argVal = (args is Map && args['habits'] != null)
                ? args
                : _mockArgs('/tracker');
            return MaterialPageRoute(
              builder: (context) => const ProgressScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/chat':
            final args = settings.arguments;
            final argVal = (args is Map && args['coach'] != null)
                ? args
                : _mockArgs('/chat');
            return MaterialPageRoute(
              builder: (context) => AgentChatScreen(),
              settings: RouteSettings(arguments: argVal),
            );
          case '/companion':
            return MaterialPageRoute(
              builder: (context) => const CompanionScreen(),
              settings: settings,
            );
          case '/settings':
            return MaterialPageRoute(
              builder: (context) => const SettingsScreen(),
              settings: settings,
            );
          case '/friends':
            return MaterialPageRoute(
              builder: (context) => const FriendsScreen(),
              settings: settings,
            );
          default:
            // At the end, if onboarding is complete and route is unknown, go to /home
            if (auth.onboardingComplete) {
              return MaterialPageRoute(
                builder: (context) => const DailyTrackerScreen(),
                settings: RouteSettings(name: '/home'),
              );
            }
            return MaterialPageRoute(
              builder: (context) => const GoalScreen(),
              settings: settings,
            );
        }
      },
    );
  }
}
