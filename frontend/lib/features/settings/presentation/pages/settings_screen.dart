import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../base.dart';
import '../../../../shared_components/bottom_nav_bar.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/navigation_service.dart';
import '../../../../routes/routes.dart';
import '../widgets/action_button.dart';
import '../widgets/info_card.dart';
import '../widgets/profile_card.dart';
import '../widgets/toggle_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? name;
  String? email;
  bool isLoading = true;
  bool dailyNotifications = true;
  bool habitReminders = true;
  bool darkMode = false;
  TimeOfDay habitReminderTime = const TimeOfDay(hour: 21, minute: 0);

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    try {
      final user = AuthService.user;
      if (user != null) {
        final doc = await AuthService.userDoc.get();
        setState(() {
          final data = doc.data() as Map<String, dynamic>?;
          name = doc.exists
              ? (data?['name'] ?? data?['displayName'] ?? '')
              : '';
          email = user.email;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        name = '';
        email = AuthService.user?.email ?? '';
        isLoading = false;
      });
    }
  }

  void _onBackToHome(BuildContext context) =>
      Nav.clearAndGo(context, Routes.home);

  void _onNavTap(int index) {
    if (index == 4) return;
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
      case 5:
        Nav.replace(context, Routes.chat);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return BaseScreen(
      showAppBar: true,
      title: 'Settings',
      onBack: () => _onBackToHome(context),
      bottomNav: BottomNavBar(currentIndex: 4, onTap: _onNavTap),
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20.0,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 8),
                    Center(
                      child: Container(
                        width: 90,
                        height: 90,
                        decoration: BoxDecoration(
                          color: Colors.purple[50],
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.emoji_emotions,
                          size: 60,
                          color: Colors.purple,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ProfileCard(
                      title: 'Name: ${name ?? ""}',
                      subtitle: 'Email: ${email ?? ""}',
                      icon: Icons.person,
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(FirebaseAuth.instance.currentUser!.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        final coachName =
                            snapshot.data?.get('coach') ?? 'No coach selected';
                        return InfoCard(
                          label: 'Coach Persona',
                          value: coachName,
                        );
                      },
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Reminders',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ToggleCard(
                      label: 'Daily Notifications',
                      value: dailyNotifications,
                      onChanged: (val) =>
                          setState(() => dailyNotifications = val),
                    ),
                    const Divider(),
                    ToggleCard(
                      label: 'Habit Reminders',
                      value: habitReminders,
                      onChanged: (val) => setState(() => habitReminders = val),
                      trailing: Row(
                        children: [
                          Text(
                            '${habitReminderTime.format(context)}',
                            style: theme.textTheme.bodyLarge,
                          ),
                          Switch(
                            value: habitReminders,
                            onChanged: (val) =>
                                setState(() => habitReminders = val),
                            activeColor: theme.colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Theme',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ToggleCard(
                      label: 'Dark Mode',
                      value: darkMode,
                      onChanged: (val) => setState(() => darkMode = val),
                    ),
                    const SizedBox(height: 18),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Data',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ActionButton(
                      label: 'Reset Progress and Data',
                      icon: Icons.refresh,
                      onPressed: () async {
                        // Your original reset confirmation logic here
                      },
                      backgroundColor: Colors.red[50]!,
                      foregroundColor: Colors.red[700]!,
                    ),
                    const SizedBox(height: 28),
                    ActionButton(
                      label: 'Sign Out',
                      onPressed: () async {
                        await FirebaseAuth.instance.signOut();
                        if (!mounted) return;
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                          (route) => false,
                        );
                      },
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
