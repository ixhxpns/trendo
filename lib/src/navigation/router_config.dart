import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:trendo/src/domain/repositories/auth_repository.dart';
import 'package:trendo/src/navigation/router_links.dart';
import 'package:trendo/src/ui/screens/ai_stylist/ai_stylist_checking/ai_stylist_checking_screen.dart';
import 'package:trendo/src/ui/screens/ai_stylist/ai_stylist_outfit_check/ai_stylist_outfit_check_screen.dart';
import 'package:trendo/src/ui/screens/ai_stylist/ai_stylist_overview/ai_stylist_overview_screen.dart';
import 'package:trendo/src/ui/screens/auth/login/login_screen.dart';
import 'package:trendo/src/ui/screens/auth/registration/registration_screen.dart';
import 'package:trendo/src/ui/screens/auth/reset_password/code/reset_password_code_screen.dart';
import 'package:trendo/src/ui/screens/auth/reset_password/email/reset_password_email_screen.dart';
import 'package:trendo/src/ui/screens/auth/reset_password/password/reset_password_new_password_screen.dart';
import 'package:trendo/src/ui/screens/auth/welcome/welcome_screen.dart';
import 'package:trendo/src/ui/screens/home/home_screen.dart';
import 'package:trendo/src/ui/screens/inspiration/inspiration_details/inspiration_details_screen.dart';
import 'package:trendo/src/ui/screens/inspiration/overview/inspiration_overview_screen.dart';
import 'package:trendo/src/ui/screens/profile/child/create/create_child_profile_screen.dart';
import 'package:trendo/src/ui/screens/profile/outfits/profile_outfits_screen.dart';
import 'package:trendo/src/ui/screens/profile/overview/profile_overview_screen.dart';
import 'package:trendo/src/ui/screens/profile/preferences/finish/profile_preferences_finish_screen.dart';
import 'package:trendo/src/ui/screens/profile/preferences/overview/profile_preferences_overview_screen.dart';
import 'package:trendo/src/ui/screens/profile/preferences/step/profile_preferences_step_screen.dart';
import 'package:trendo/src/ui/screens/profile/preferences/start/profile_preferences_start_screen.dart';
import 'package:trendo/src/ui/screens/profile/statistic_details/profile_statistic_details_screen.dart';
import 'package:trendo/src/ui/screens/profile/switch_another_profile/switch_another_profile_screen.dart';
import 'package:trendo/src/ui/screens/saved_shopping_inspiration/saved_shopping_inspiration_screen.dart';
import 'package:trendo/src/ui/screens/settings/settings_screen.dart';
import 'package:trendo/src/ui/screens/shopping/category/shopping_category_screen.dart';
import 'package:trendo/src/ui/screens/shopping/overview/shopping_overview_screen.dart';
import 'package:trendo/src/ui/screens/splash_screen/splash_screen.dart';
import 'package:trendo/src/ui/screens/subscriptions/canseling_reason/subscription_canceling_reason_screen.dart';
import 'package:trendo/src/ui/screens/subscriptions/overview/subscriptions_overview_screen.dart';
import 'package:trendo/src/ui/screens/subscriptions/success/subscription_activating_success.dart';
import 'package:trendo/src/ui/screens/subscriptions/success/subscription_canceling_success.dart';
import 'package:trendo/src/ui/screens/wardrobe/new_item/wardrobe_new_item_screen.dart';
import 'package:trendo/src/ui/screens/wardrobe/item_details/wardrobe_item_details_screen.dart';
import 'package:trendo/src/ui/screens/wardrobe/new_item_form/wardrobe_new_item_form_screen.dart';
import 'package:trendo/src/ui/screens/wardrobe/new_outfit/wardrobe_new_outfit_screen.dart';
import 'package:trendo/src/ui/screens/wardrobe/outfit_details/wardrobe_outfit_details_screen.dart';
import 'package:trendo/src/ui/screens/wardrobe/overview/wardrobe_overview_screen.dart';

final class AppRouterConfig {
  const AppRouterConfig._();

  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _wardrobeNavigatorKey = GlobalKey<NavigatorState>();
  static final _inspirationNavigatorKey = GlobalKey<NavigatorState>();
  static final _aiStylistNavigatorKey = GlobalKey<NavigatorState>();
  static final _shoppingNavigatorKey = GlobalKey<NavigatorState>();
  static final _profileNavigatorKey = GlobalKey<NavigatorState>();

  static final List<String> _routesWithoutGuard = [
    AppRouterLinks.welcome.path,
    AppRouterLinks.login.path,
    AppRouterLinks.registration.path,
    AppRouterLinks.resetPassword.path,
    AppRouterLinks.aiStylist.path,
  ];

  static Future<String?> _routerGuard(BuildContext context, GoRouterState state) async {
    final authPageIndex = AppRouterConfig._routesWithoutGuard.indexWhere((path) => state.fullPath?.contains(path) ?? false);
    if (state.fullPath == '/' || authPageIndex != -1) {
      return null;
    }
    final token = await context.read<AuthRepository>().getAccessToken();
    if (token != null) {
      return null;
    }
    return AppRouterLinks.aiStylist.path;
  }

  static final GoRouter goRouter = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    redirect: AppRouterConfig._routerGuard,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.welcome.name,
        path: AppRouterLinks.welcome.path,
        builder: (context, state) => WelcomeScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.login.name,
        path: AppRouterLinks.login.path,
        builder: (context, state) => LoginScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.registration.name,
        path: AppRouterLinks.registration.path,
        builder: (context, state) => RegistrationScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.resetPassword.name,
        path: AppRouterLinks.resetPassword.path,
        builder: (context, state) => const ResetPasswordEmailScreen(),
        routes: [
          GoRoute(
            name: AppRouterLinks.resetPasswordCode.name,
            path: AppRouterLinks.resetPasswordCode.path,
            builder: (context, state) => const ResetPasswordCodeScreen(),
          ),
          GoRoute(
            name: AppRouterLinks.resetPasswordNewPassword.name,
            path: AppRouterLinks.resetPasswordNewPassword.path,
            builder: (context, state) => ResetPasswordNewPasswordScreen(),
          ),
        ],
      ),
      GoRoute(
        name: AppRouterLinks.profilePreferencesStart.name,
        path: AppRouterLinks.profilePreferencesStart.path,
        builder: (context, state) => const ProfilePreferencesStartScreen(),
        routes: [
          GoRoute(
            name: AppRouterLinks.profilePreferencesStep.name,
            path: AppRouterLinks.profilePreferencesStep.path,
            builder: (context, state) {
              final int step = int.tryParse(state.pathParameters['step']!) ?? 1;
              return ProfilePreferencesStepScreen(step: step);
            },
          ),
        ],
      ),
      GoRoute(
        name: AppRouterLinks.profilePreferencesFinish.name,
        path: AppRouterLinks.profilePreferencesFinish.path,
        builder: (context, state) => const ProfilePreferencesFinishScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => HomeScreen(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: AppRouterConfig._wardrobeNavigatorKey,
            routes: [
              GoRoute(
                name: AppRouterLinks.wardrobe.name,
                path: AppRouterLinks.wardrobe.path,
                builder: (context, state) => const WardrobeOverviewScreen(),
                routes: [
                  GoRoute(
                    name: AppRouterLinks.wardrobeItemDetails.name,
                    path: AppRouterLinks.wardrobeItemDetails.path,
                    builder: (context, state) {
                      final int itemId = int.tryParse(state.pathParameters['id']!) ?? 0;
                      return WardrobeItemDetailsScreen(itemId: itemId);
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: AppRouterConfig._inspirationNavigatorKey,
            routes: [
              GoRoute(
                name: AppRouterLinks.inspiration.name,
                path: AppRouterLinks.inspiration.path,
                builder: (context, state) => const InspirationOverviewScreen(),
                routes: [
                  GoRoute(
                    name: AppRouterLinks.inspirationDetails.name,
                    path: AppRouterLinks.inspirationDetails.path,
                    builder: (context, state) {
                      return InspirationDetailsScreen();
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: AppRouterConfig._aiStylistNavigatorKey,
            routes: [
              GoRoute(
                name: AppRouterLinks.aiStylist.name,
                path: AppRouterLinks.aiStylist.path,
                builder: (context, state) => const AiStylistOverviewScreen(),
                routes: [
                  GoRoute(
                    name: AppRouterLinks.aiStylistOutfitCheck.name,
                    path: AppRouterLinks.aiStylistOutfitCheck.path,
                    builder: (context, state) {
                      return AiStylistOutfitCheckScreen();
                    },
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: AppRouterConfig._shoppingNavigatorKey,
            routes: [
              GoRoute(name: AppRouterLinks.shopping.name, path: AppRouterLinks.shopping.path, builder: (context, state) => const ShoppingOverviewScreen(), routes: [
                GoRoute(
                  name: AppRouterLinks.shoppingCategory.name,
                  path: AppRouterLinks.shoppingCategory.path,
                  builder: (context, state) => const ShoppingCategoryScreen(),
                ),
              ]),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: AppRouterConfig._profileNavigatorKey,
            routes: [
              GoRoute(
                name: AppRouterLinks.profile.name,
                path: AppRouterLinks.profile.path,
                builder: (context, state) => const ProfileOverviewScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        name: AppRouterLinks.aiStylistChecking.name,
        path: AppRouterLinks.aiStylistChecking.path,
        builder: (context, state) => AiStylistCheckingScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.wardrobeNewItem.name,
        path: AppRouterLinks.wardrobeNewItem.path,
        builder: (context, state) => const WardrobeNewItemScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.wardrobeItemForm.name,
        path: AppRouterLinks.wardrobeItemForm.path,
        builder: (context, state) {
          final int? itemId = state.uri.queryParameters.containsKey('itemId') ? int.tryParse(state.uri.queryParameters['itemId']!) : null;
          return WardrobeNewItemFormScreen(itemId: itemId);
        },
      ),
      GoRoute(
        name: AppRouterLinks.wardrobeNewOutfit.name,
        path: AppRouterLinks.wardrobeNewOutfit.path,
        builder: (context, state) {
          final int? itemId = state.uri.queryParameters.containsKey('itemId') ? int.tryParse(state.uri.queryParameters['itemId']!) : null;
          final int? date = state.uri.queryParameters.containsKey('date') ? int.tryParse(state.uri.queryParameters['date']!) : null;
          return WardrobeNewOutfitScreen(itemId: itemId, date: date);
        },
      ),
      GoRoute(
        name: AppRouterLinks.wardrobeOutfitDetails.name,
        path: AppRouterLinks.wardrobeOutfitDetails.path,
        builder: (context, state) {
          final int? date = state.uri.queryParameters.containsKey('date') ? int.tryParse(state.uri.queryParameters['date']!) : null;
          return WardrobeOutfitDetailsScreen(date: date);
        },
      ),
      GoRoute(
        name: AppRouterLinks.profileOutfits.name,
        path: AppRouterLinks.profileOutfits.path,
        builder: (context, state) => const ProfileOutfitsScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.profileStatisticDetails.name,
        path: AppRouterLinks.profileStatisticDetails.path,
        builder: (context, state) => const ProfileStatisticDetailsScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.profileCreateChild.name,
        path: AppRouterLinks.profileCreateChild.path,
        builder: (context, state) => CreateChildProfileScreen(),
      ),
      GoRoute(
        name: AppRouterLinks.settings.name,
        path: AppRouterLinks.settings.path,
        builder: (context, state) => const SettingsScreen(),
        routes: [
          GoRoute(
            name: AppRouterLinks.profilePreferencesOverview.name,
            path: AppRouterLinks.profilePreferencesOverview.path,
            builder: (context, state) => const ProfilePreferencesOverviewScreen(),
          ),
          GoRoute(
            name: AppRouterLinks.subscriptions.name,
            path: AppRouterLinks.subscriptions.path,
            builder: (context, state) => const SubscriptionsOverviewScreen(),
            routes: [
              GoRoute(
                name: AppRouterLinks.subscriptionsActivating.name,
                path: AppRouterLinks.subscriptionsActivating.path,
                builder: (context, state) => const SubscriptionActivatingSuccess(),
              ),
              GoRoute(
                name: AppRouterLinks.subscriptionsCanceling.name,
                path: AppRouterLinks.subscriptionsCanceling.path,
                builder: (context, state) => const SubscriptionCancelingSuccess(),
              ),
              GoRoute(
                name: AppRouterLinks.subscriptionsReason.name,
                path: AppRouterLinks.subscriptionsReason.path,
                builder: (context, state) => const SubscriptionCancelingReasonScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        name: AppRouterLinks.savedShoppingInspiration.name,
        path: AppRouterLinks.savedShoppingInspiration.path,
        builder: (context, state) {
          final int? initialTabIndex = state.uri.queryParameters.containsKey('index') ? int.tryParse(state.uri.queryParameters['index']!) : null;
          return SavedShoppingInspirationScreen(initialIndex: initialTabIndex);
        },
      ),
      GoRoute(
        name: AppRouterLinks.switchAnotherProfile.name,
        path: AppRouterLinks.switchAnotherProfile.path,
        builder: (context, state) {
          final int? childId = state.uri.queryParameters.containsKey('childId') ? int.tryParse(state.uri.queryParameters['childId']!) : null;
          return SwitchToAnotherProfileScreen(childId: childId);
        },
      ),
    ],
  );
}
