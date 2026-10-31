import 'package:flutter/material.dart';

import '../../data/models/recipe.dart';
import '../../data/models/recipe_region.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/cooking/cooking_mode_screen.dart';
import '../../features/create_recipe/create_recipe_screen.dart';
import '../../features/explore_regions/region_recipes_screen.dart';
import '../../features/profile/edit_profile_screen.dart';
import '../../features/recipe_detail/recipe_detail_screen.dart';

/// Nama route + payload halaman di luar tab utama.
class AppRoutes {
  AppRoutes._();

  static const String login = '/login';
  static const String register = '/register';
  static const String recipe = '/recipe';
  static const String cooking = '/cooking';
  static const String create = '/create';
  static const String regionRecipes = '/region-recipes';
  static const String editProfile = '/edit-profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return _fade(const LoginScreen(), settings);
      case register:
        return _fade(const RegisterScreen(), settings);
      case recipe:
        final args = settings.arguments;
        if (args is Recipe) {
          return _slide(RecipeDetailScreen(recipe: args), settings);
        }
        return _errorRoute(settings);
      case cooking:
        final args = settings.arguments;
        if (args is CookingArgs) {
          return _slide(
            CookingModeScreen(recipe: args.recipe, servings: args.servings),
            settings,
          );
        }
        return _errorRoute(settings);
      case create:
        final args = settings.arguments;
        return _slide(
          CreateRecipeScreen(draft: args is Recipe ? args : null),
          settings,
        );
      case regionRecipes:
        final args = settings.arguments;
        if (args is RegionArgs) {
          return _slide(
            RegionRecipesScreen(region: args.region, origin: args.origin),
            settings,
          );
        }
        return _errorRoute(settings);
      case editProfile:
        return _slide(const EditProfileScreen(), settings);
      default:
        return _errorRoute(settings);
    }
  }

  static Route<dynamic> _errorRoute(RouteSettings settings) {
    return MaterialPageRoute(
      settings: settings,
      builder: (context) => const Scaffold(
        body: Center(child: Text('Halaman tidak ditemukan.')),
      ),
    );
  }

  /// Transisi geser-atas + fade untuk halaman penuh.
  static PageRouteBuilder<T> _slide<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 280),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (context, animation, secondary) => page,
      transitionsBuilder: (context, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  static PageRouteBuilder<T> _fade<T>(Widget page, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 240),
      pageBuilder: (context, animation, secondary) => page,
      transitionsBuilder: (context, animation, secondary, child) =>
          FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    );
  }
}

/// Argumen mode memasak.
class CookingArgs {
  const CookingArgs({required this.recipe, required this.servings});

  final Recipe recipe;
  final int servings;
}

/// Argumen daftar resep wilayah/provinsi.
class RegionArgs {
  const RegionArgs({required this.region, this.origin});

  final RecipeRegion region;
  final String? origin;
}