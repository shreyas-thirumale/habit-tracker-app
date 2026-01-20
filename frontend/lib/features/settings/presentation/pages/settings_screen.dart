import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'dart:io';
import '../../../../providers/theme_provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../base.dart';
import '../../../../shared_components/bottom_nav_bar.dart';
import '../../../../shared_components/profile_picture_selector.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/navigation_service.dart';
import '../../../../services/profile_picture_service.dart';
import '../../../../routes/routes.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String? name;
  String? email;
  String? selectedProfilePicture;
  bool isLoading = true;
  bool dailyNotifications = true;
  bool habitReminders = true;
  // Remove local darkMode, use provider instead
  TimeOfDay habitReminderTime = const TimeOfDay(hour: 21, minute: 0);
  double _turn = 0;
  double _expandIt = 85;
  final _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchProfilePicture();
    _nameController.addListener(() {
      setState(() {});
    });
  }

  // Robustly resolve name and email from Firestore, handling nulls and types
  Future<void> _fetchProfile() async {
    try {
      final user = AuthService.user;
      if (user != null) {
        final doc = await AuthService.userDoc.get();
        final data = doc.exists ? doc.data() as Map<String, dynamic>? : null;
        String? resolvedName;
        
        if (data != null) {
          final n = data['name'];
          final dn = data['displayName'];
          
          if (n is String && n.trim().isNotEmpty) {
            resolvedName = n;
          } else if (dn is String && dn.trim().isNotEmpty) {
            resolvedName = dn;
          } else {
            resolvedName = '';
          }
        } else {
          resolvedName = '';
        }
        
        setState(() {
          name = resolvedName;
          email = user.email;
          isLoading = false;
          _nameController.text = name ?? '';
        });
      }
    } catch (e) {
      print('Error fetching profile: $e');
      setState(() {
        name = '';
        email = AuthService.user?.email ?? '';
        selectedProfilePicture = null;
        isLoading = false;
      });
    }
  }

  // Fetch the selected profile picture
  Future<void> _fetchProfilePicture() async {
    try {
      final selectedPicture = await ProfilePictureService.getSelectedProfilePicture();
      setState(() {
        selectedProfilePicture = selectedPicture;
      });
    } catch (e) {
      print('Error fetching profile picture: $e');
    }
  }

  bool get _nameChanged => _nameController.text.trim() != (name ?? '').trim();

  Future<void> _saveName() async {
    final newName = _nameController.text.trim();
    if (newName.isEmpty || newName == name) return;
    setState(() => isLoading = true);
    try {
      final userDoc = AuthService.userDoc;
      await userDoc.update({'name': newName});
      setState(() {
        name = newName;
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to update name: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _onBackToHome(BuildContext context) {
    Nav.clearAndGo(context, Routes.home);
  }

  void _onNavTap(int index) {
    if (index == 4) return; // Already on Profile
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
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? const Color(0xFF1A1F2E)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.brightness == Brightness.dark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              ProfilePictureSelector(
                                selectedPicture: selectedProfilePicture,
                                radius: 26,
                                showEditIcon: true,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Name: ${(name != null && name!.trim().isNotEmpty) ? name : "Not set"}',
                                      style: theme.textTheme.bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      'Email: ${(email != null && email!.trim().isNotEmpty) ? email : "Not set"}',
                                      style: theme.textTheme.bodyMedium,
                                    ),
                                  ],
                                ),
                              ),
                              AnimatedRotation(
                                duration: Duration(milliseconds: 150),
                                turns: _turn,
                                child: IconButton(
                                  onPressed: () {
                                    setState(() {
                                      _turn = _turn == 0.25 ? 0.0 : 0.25;
                                      _expandIt = (_expandIt == 300) ? 85 : 300;
                                    });
                                  },
                                  icon: Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                    size: 28,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          // Expanded content below the row
                          if (_expandIt == 300)
                            Padding(
                              padding: const EdgeInsets.only(top: 18.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TextField(
                                    controller: _nameController,
                                    decoration: InputDecoration(
                                      label: Text('Change Name'),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Colors.grey,
                                          width: 1.5,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: const BorderSide(
                                          color: Colors.grey,
                                          width: 1.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Center(
                                    child: ElevatedButton(
                                      onPressed: _nameChanged
                                          ? _saveName
                                          : null,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _nameChanged
                                            ? Colors.purple
                                            : Colors.purple[100],
                                        foregroundColor: _nameChanged
                                            ? Colors.white
                                            : Colors.purple[300],
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 32,
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        elevation: _nameChanged ? 2 : 0,
                                      ),
                                      child: Text('Save'),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<DocumentSnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('users')
                          .doc(FirebaseAuth.instance.currentUser!.uid)
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final coachName = (() {
                          try {
                            final coachRaw = snapshot.data?.get('coach');
                            if (coachRaw is String &&
                                coachRaw.trim().isNotEmpty) {
                              return coachRaw;
                            }
                          } catch (_) {}
                          return 'No coach selected';
                        })();

                        return Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 16,
                          ),
                          decoration: BoxDecoration(
                            color: theme.brightness == Brightness.dark
                                ? const Color(0xFF1A1F2E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: theme.brightness == Brightness.dark
                                  ? Colors.grey.shade800
                                  : Colors.grey.shade200,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Coach Persona',
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              Text(
                                coachName,
                                style: Theme.of(context).textTheme.bodyLarge
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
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
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: theme.brightness == Brightness.dark
                            ? const Color(0xFF1A1F2E)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: theme.brightness == Brightness.dark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Daily Notifications',
                                style: theme.textTheme.bodyLarge,
                              ),
                              Switch(
                                value: dailyNotifications,
                                onChanged: (val) =>
                                    setState(() => dailyNotifications = val),
                                activeColor: theme.colorScheme.primary,
                              ),
                            ],
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Habit Reminders',
                                style: theme.textTheme.bodyLarge,
                              ),
                              Row(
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
                            ],
                          ),
                        ],
                      ),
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
                    SizedBox(
                      width: double.infinity,
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.2),
                              blurRadius: 15,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                            child: ElevatedButton(
                              onPressed: () async {
                                final theme = Theme.of(context);
                                // First confirmation dialog
                                final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (BuildContext context) {
                              return BackdropFilter(
                                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                child: Dialog(
                                  backgroundColor: Colors.transparent,
                                  insetPadding: const EdgeInsets.all(16),
                                  child: Container(
                                    constraints: const BoxConstraints(maxWidth: 400),
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.15),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Colors.white.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 15,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(24),
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Reset Progress',
                                            style: theme.textTheme.headlineSmall?.copyWith(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                            ),
                                          ),
                                          const SizedBox(height: 16),
                                          Text(
                                            'Are you sure you want to reset all your progress and data? This action cannot be undone.',
                                            style: theme.textTheme.bodyMedium?.copyWith(
                                              color: Colors.white70,
                                            ),
                                          ),
                                          const SizedBox(height: 24),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              TextButton(
                                                onPressed: () => Navigator.of(context).pop(false),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.white70,
                                                ),
                                                child: const Text('Cancel'),
                                              ),
                                              const SizedBox(width: 12),
                                              TextButton(
                                                onPressed: () => Navigator.of(context).pop(true),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.red,
                                                ),
                                                child: const Text('Reset'),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          );

                          if (confirmed == true) {
                            // Second confirmation dialog
                            final finalConfirmed = await showDialog<bool>(
                              context: context,
                              builder: (BuildContext context) {
                                return BackdropFilter(
                                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                  child: Dialog(
                                    backgroundColor: Colors.transparent,
                                    insetPadding: const EdgeInsets.all(16),
                                    child: Container(
                                      constraints: const BoxConstraints(maxWidth: 400),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 1.5,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 15,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.all(24),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Final Confirmation',
                                              style: theme.textTheme.headlineSmall?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'This will reset all your data and sign you out. Are you absolutely sure?',
                                              style: theme.textTheme.bodyMedium?.copyWith(
                                                color: Colors.white70,
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                TextButton(
                                                  onPressed: () => Navigator.of(context).pop(false),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor: Colors.white70,
                                                  ),
                                                  child: const Text('Cancel'),
                                                ),
                                                const SizedBox(width: 12),
                                                TextButton(
                                                  onPressed: () => Navigator.of(context).pop(true),
                                                  style: TextButton.styleFrom(
                                                    foregroundColor: Colors.red,
                                                  ),
                                                  child: const Text('Yes, Reset & Sign Out'),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );

                            if (finalConfirmed == true) {
                              try {
                                // Show loading indicator with glass UI
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return BackdropFilter(
                                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                                      child: Dialog(
                                        backgroundColor: Colors.transparent,
                                        child: Container(
                                          padding: const EdgeInsets.all(24),
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(
                                              color: Colors.white.withOpacity(0.3),
                                              width: 1.5,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const CircularProgressIndicator(),
                                              const SizedBox(width: 16),
                                              Text(
                                                'Resetting data and signing out...',
                                                style: theme.textTheme.bodyMedium?.copyWith(
                                                  color: Colors.white,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                );

                                // Get current user
                                final user = FirebaseAuth.instance.currentUser;
                                if (user != null) {
                                  // Reset user data in Firestore
                                  await FirebaseFirestore.instance
                                      .collection('users')
                                      .doc(user.uid)
                                      .update({
                                        'habits': [],
                                        'lastCompletedDate': null,
                                        'onboardingComplete': false,
                                        'goal': null,
                                        'approach': null,
                                        'timeline': null,
                                        'coach': null,
                                        'coachType': null,
                                        'resetAt': FieldValue.serverTimestamp(),
                                      });
                                }

                                // Close loading dialog
                                if (mounted) {
                                  Navigator.of(context).pop();

                                  // Show success message briefly
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Data reset successfully. Signing out...',
                                      ),
                                      backgroundColor: Colors.green,
                                      duration: Duration(seconds: 2),
                                    ),
                                  );

                                  // Wait a moment then sign out
                                  await Future.delayed(
                                    const Duration(seconds: 2),
                                  );

                                  if (mounted) {
                                    // Sign out and navigate to login
                                    await FirebaseAuth.instance.signOut();
                                    Navigator.pushNamedAndRemoveUntil(
                                      context,
                                      '/login',
                                      (route) => false,
                                    );
                                  }
                                }
                              } catch (e) {
                                // Close loading dialog
                                if (mounted) {
                                  Navigator.of(context).pop();

                                  // Show error message
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Error resetting data: ${e.toString()}',
                                      ),
                                      backgroundColor: Colors.red,
                                      duration: Duration(seconds: 3),
                                    ),
                                  );
                                }
                              }
                            }
                          }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red.withOpacity(0.15),
                                foregroundColor: Colors.red[400],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(20),
                                  side: BorderSide(
                                    color: Colors.red.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                textStyle: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                                elevation: 0,
                              ),
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.refresh, size: 20),
                                  SizedBox(width: 8),
                                  Text('Reset Progress and Data'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () async {
                          await FirebaseAuth.instance.signOut();
                          if (!mounted) return;
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            '/login',
                            (route) => false,
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(28),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          textStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                          elevation: 0,
                        ),
                        child: const Text('Sign Out'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
