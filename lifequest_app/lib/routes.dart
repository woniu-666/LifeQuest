import 'package:flutter/material.dart' hide Text;

import 'l10n/ui_text.dart';

import 'data/models.dart';
import 'screens/closet_screen.dart';
import 'screens/dish_detail_screen.dart';
import 'screens/footprints_screen.dart';
import 'screens/idea_detail_screen.dart';
import 'screens/ideas_screen.dart';
import 'screens/ledger_screen.dart';
import 'screens/life_nodes_screen.dart';
import 'screens/login_screen.dart';
import 'screens/me_screen.dart';
import 'screens/menu_screen.dart';
import 'screens/movies_screen.dart';
import 'screens/packing_screen.dart';
import 'screens/pets_screens.dart';
import 'screens/quick_note_screen.dart';
import 'screens/workout_screen.dart';
import 'theme.dart';
import 'widgets/common.dart';

/// 全应用命名路由表：主入口、详情页统一走 pushNamed。
abstract final class AppRoutes {
  static const login = '/login';
  static const menu = '/menu';
  static const dish = '/dish';
  static const packing = '/packing';
  static const workout = '/workout';
  static const ledger = '/ledger';
  static const closet = '/closet';
  static const movies = '/movies';
  static const pets = '/pets';
  static const petForm = '/pet-form';
  static const petProfile = '/pet-profile';
  static const nodes = '/nodes';
  static const footprints = '/footprints';
  static const ideas = '/ideas';
  static const idea = '/idea';
  static const note = '/note';
  static const profile = '/profile';
  static const settings = '/settings';
  static const about = '/about';

  static final Map<String, Widget Function(RouteSettings)> _builders = {
    login: (_) => const LoginScreen(),
    menu: (_) => const MenuScreen(),
    packing: (_) => const PackingScreen(),
    workout: (_) => const WorkoutScreen(),
    ledger: (_) => const LedgerScreen(),
    closet: (_) => const ClosetScreen(),
    movies: (_) => const MoviesScreen(),
    pets: (_) => const PetsScreen(),
    nodes: (_) => const LifeNodesScreen(),
    footprints: (_) => const FootprintsScreen(),
    ideas: (_) => const IdeasScreen(),
    note: (_) => const QuickNoteScreen(),
    profile: (_) => const ProfileInfoPage(),
    settings: (_) => const SettingsPage(),
    about: (_) => const AboutPage(),
    dish: (settings) {
      final id = settings.arguments;
      return id is String ? DishDetailScreen(dishId: id) : const _MissingPage();
    },
    petForm: (settings) {
      final pet = settings.arguments;
      return PetFormScreen(pet: pet is Pet ? pet : null);
    },
    petProfile: (settings) {
      final id = settings.arguments;
      return id is String ? PetProfileScreen(petId: id) : const _MissingPage();
    },
    idea: (settings) {
      final idea = settings.arguments;
      return idea is Idea ? IdeaDetailScreen(idea: idea) : const _MissingPage();
    },
  };

  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final builder = _builders[settings.name];
    if (builder == null) {
      return softRoute(const _MissingPage(), settings: settings);
    }
    return softRoute(builder(settings), settings: settings);
  }
}

class _MissingPage extends StatelessWidget {
  const _MissingPage();

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '走丢了',
      child: Center(child: Text('这条小路还没有铺好。', style: AppText.small)),
    );
  }
}
