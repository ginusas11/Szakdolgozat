import 'package:app/services/notification_sync_service.dart';
import 'package:flutter/material.dart';
import 'models/app_flow_state.dart';
import 'routes/app_routes.dart';
import 'screens/auth/home_welcome_screen.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/register_screen.dart';
import 'screens/onboarding_and_parent/welcome_transition_screen.dart';
import 'screens/onboarding_and_parent/parent_screen.dart';
import 'screens/onboarding_and_parent/child_sequence_screen.dart';
import 'screens/onboarding_and_parent/settings_screen.dart';
import 'screens/onboarding_and_parent/parent_schedule_editor_screen.dart';
import 'screens/learning_app/app_main_screen.dart';
import 'screens/learning_app/season_select_screen.dart';
import 'screens/learning_app/indoor_home_screen.dart';
import 'screens/learning_app/games_screen.dart';
import 'screens/learning_app/routine_screen.dart';
import 'screens/learning_app/rooms_screen.dart';
import 'screens/learning_app/room_detail_screen.dart';
import 'screens/learning_app/outdoor_places_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationSyncService.instance.init();
  runApp(const AutiSkeletonApp());
}

class AutiSkeletonApp extends StatefulWidget {
  const AutiSkeletonApp({super.key});

  @override
  State<AutiSkeletonApp> createState() => _AutiSkeletonAppState();
}

class _AutiSkeletonAppState extends State<AutiSkeletonApp> {
  final AppFlowState _flowState = AppFlowState();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fejlesztő Alkalmazás Váz',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.teal,
      ),
      initialRoute: AppRoutes.start,
      routes: {
        AppRoutes.start: (context) => const HomeWelcomeScreen(),
        AppRoutes.login: (context) => const LoginScreen(),
        AppRoutes.register: (context) => const RegisterScreen(),
        AppRoutes.welcome: (context) => WelcomeTransitionScreen(flowState: _flowState),
        AppRoutes.parent: (context) => ParentScreen(flowState: _flowState),
        AppRoutes.childSequence: (context) => ChildSequenceScreen(flowState: _flowState),
        AppRoutes.settings: (context) => const SettingsScreen(),
        AppRoutes.learningApp: (context) => AppMainScreen(flowState: _flowState),
        AppRoutes.seasonSelect: (context) => SeasonSelectScreen(flowState: _flowState),
        AppRoutes.indoorHome: (context) => IndoorHomeScreen(flowState: _flowState),
        AppRoutes.games: (context) => const GamesScreen(),
        AppRoutes.rooms: (context) => const RoomsScreen(),
        AppRoutes.roomDetail: (context) => const RoomDetailScreen(),
        AppRoutes.outdoorPlaces: (context) => const OutdoorPlacesScreen(),
        AppRoutes.routine: (context) => const DailyScheduleScreen(),
        AppRoutes.scheduleEditor: (context) => const ParentScheduleEditorScreen(),
      },
    );
  }
}