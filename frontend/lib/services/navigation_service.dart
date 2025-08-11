import 'package:flutter/material.dart';
import '../routes/routes.dart';

class Nav {
  // Go to a new route
  static Future<T?> go<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamed<T>(context, routeName, arguments: arguments);
  }

  // Replace current route
  static Future<T?> replace<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushReplacementNamed<T, void>(
      context,
      routeName,
      arguments: arguments,
    );
  }

  // Clear all routes and go to new route
  static Future<T?> clearAndGo<T extends Object?>(
    BuildContext context,
    String routeName, {
    Object? arguments,
  }) {
    return Navigator.pushNamedAndRemoveUntil<T>(
      context,
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  // Go back
  static void back<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) {
    Navigator.pop<T>(context, result);
  }

  // Go back to specific route
  static void backTo(
    BuildContext context,
    String routeName,
  ) {
    Navigator.popUntil(
      context,
      (route) => route.settings.name == routeName,
    );
  }

  // Check if can go back
  static bool canGoBack(BuildContext context) {
    return Navigator.canPop(context);
  }
}
