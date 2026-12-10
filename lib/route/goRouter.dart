import 'package:business/Home%20Screens/aboutUs.dart';
import 'package:business/Home%20Screens/deleteAccount.dart';
import 'package:business/Home%20Screens/forgot_password.dart';
import 'package:business/Home%20Screens/landing_page.dart';
import 'package:business/authentication/login.dart';
import 'package:business/authentication/register.dart';
import 'package:business/doc/FAQPage.dart';
import 'package:flutter/material.dart';
// Keep all your screen and model imports here
import 'package:get/get.dart';
import 'package:go_router/go_router.dart';
import 'package:business/Home%20Screens/landing_page.dart';
import 'package:business/Home%20Screens/contactUs.dart';


class AppRouter {
  static final GoRouter appRouter = GoRouter(
    navigatorKey: Get.key, // Links GoRouter with GetX overlays
    initialLocation: '/',
    routes: <RouteBase>[
      // 1. Home Route
      GoRoute(
        path: '/',
        builder: (BuildContext context, GoRouterState state) {
          // Instantiate your home screen widget here
          return LandingPage();
        },
      ),

      // 2. Share Route (Handles query parameters)
      GoRoute(
        path: '/AflaosiBusinessAboutPage',
        builder: (BuildContext context, GoRouterState state) {
          return AflaosiBusinessAboutPage();
        },
      ),

      //business share
      GoRoute(
        path: '/ForgotPasswordPage',
        builder: (BuildContext context, GoRouterState state) {
          return ForgotPasswordPage();
        },
      ),

      // 3. Agent Share Route
      GoRoute(
        path: '/deleteAccount',
        builder: (BuildContext context, GoRouterState state) {
          return deleteAccount();
        },
      ),

      // 4. Store Routes (Path and Query Styles)
      GoRoute(
        path: '/loginScreen',
        builder: (BuildContext context, GoRouterState state) {
          return LoginScreen();
        },
      ),

      // 5. Product Routes (Path and Query Styles)
      GoRoute(
        path: '/RegisterScreen',
        builder: (BuildContext context, GoRouterState state) {
          return RegisterScreen();
        },
      ),
      GoRoute(
        path: '/businessRefer',
        builder: (context, state) {
          final agentCode = state.uri.queryParameters['agentCode'];
          return RegisterScreen(agentCode: agentCode);
        },
      ),

      GoRoute(
        path: '/questions',
        builder: (BuildContext context, GoRouterState state) => const FAQPage(),
      ),
      GoRoute(
        path: '/FAQPage',
        builder: (BuildContext context, GoRouterState state) => const FAQPage(),
      ),
      GoRoute(
        path: '/AboutUsPage',
        builder: (BuildContext context, GoRouterState state) =>
            const AflaosiBusinessAboutPage(),
      ),
      GoRoute(
        path: '/contact',
        builder: (BuildContext context, GoRouterState state) =>
            const contact(),
      ),
    ],

    // Fallback / Error Page
    errorBuilder: (BuildContext context, GoRouterState state) {
      return LandingPage();
    },
  );
}
