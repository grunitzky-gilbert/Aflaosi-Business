import 'package:business/Home%20Screens/aboutUs.dart';
import 'package:business/Home%20Screens/forgot_password.dart';
import 'package:flutter/material.dart';
import 'package:business/Home%20Screens/landing_page.dart';
import 'package:business/authentication/login.dart';
import 'package:business/authentication/register.dart';
import 'package:business/Home%20Screens/deleteAccount.dart';


class AppRouter {
  static Route onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
        return LandingPage.route();
      case '/AflaosiBusinessAboutPage':
        return AflaosiBusinessAboutPage.route();
      case '/ForgotPasswordPage':
        return ForgotPasswordPage.route();
      case "/deleteAccount":
        return deleteAccount.route();
      case '/loginScreen':
        return LoginScreen.route();
      case '/RegisterScreen':
        return RegisterScreen.route();
      default:
        return LandingPage.route();
    }
  }

  static Route _errorRoute() {
    return LandingPage.route();
  }
}
