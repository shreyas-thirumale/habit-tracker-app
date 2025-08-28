import 'package:flutter/material.dart';
import '../routes/routes.dart';
import 'package:frontend/services/navigation_service.dart';

class NavigationController {
  static void goToTab(BuildContext context, int index) {
    switch (index) {
      case 0:
        Nav.replace(context, Routes.home);
        break;
      case 1:
        Nav.replace(context, Routes.companion);
        break;
      case 2:
        Nav.replace(context, Routes.tracker);
        break;
      case 3:
        Nav.replace(context, Routes.friends);
        break;
      case 4:
        Nav.replace(context, Routes.settings);
        break;
      case 5:
        Nav.replace(context, Routes.chat);
        break;
    }
  }
}
