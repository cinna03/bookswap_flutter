import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final currentUser = authService.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: currentUser == null
          ? const Center(child: Text('Please log in to view settings'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Profile Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Profile',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          leading: const Icon(Icons.email),
                          title: const Text('Email'),
                          subtitle: Text(currentUser.email),
                        ),
                        if (currentUser.displayName != null)
                          ListTile(
                            leading: const Icon(Icons.person),
                            title: const Text('Display Name'),
                            subtitle: Text(currentUser.displayName!),
                          ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            currentUser.emailVerified
                                ? Icons.verified
                                : Icons.verified_user_outlined,
                            color: currentUser.emailVerified
                                ? Colors.green
                                : Colors.orange,
                          ),
                          title: const Text('Email Verification'),
                          subtitle: Text(
                            currentUser.emailVerified
                                ? 'Email verified'
                                : 'Email not verified',
                            style: TextStyle(
                              color: currentUser.emailVerified
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                          ),
                          trailing: !currentUser.emailVerified
                              ? TextButton(
                                  onPressed: () async {
                                    await authService.sendEmailVerification();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Verification email sent! Please check your inbox.',
                                          ),
                                          duration: Duration(seconds: 3),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Send Verification'),
                                )
                              : null,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Notifications Section
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Notifications',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SwitchListTile(
                          title: const Text('Enable Notifications'),
                          subtitle: const Text(
                            'Receive notifications about swap offers and messages',
                          ),
                          value: currentUser.notificationsEnabled,
                          onChanged: (value) async {
                            await authService.updateNotificationsPreference(
                              value,
                            );
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    value
                                        ? 'Notifications enabled'
                                        : 'Notifications disabled',
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Account Actions
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.refresh),
                        title: const Text('Refresh Profile'),
                        onTap: () async {
                          await authService.reloadUser();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Profile refreshed'),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.logout, color: Colors.red),
                        title: const Text(
                          'Log Out',
                          style: TextStyle(color: Colors.red),
                        ),
                        onTap: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Log Out'),
                              content: const Text(
                                'Are you sure you want to log out?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context, false),
                                  child: const Text('Cancel'),
                                ),
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context, true),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.red,
                                  ),
                                  child: const Text('Log Out'),
                                ),
                              ],
                            ),
                          );

                          if (confirm == true && context.mounted) {
                            await authService.signOut();
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

