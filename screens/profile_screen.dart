import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/qr_repository.dart';
import '../theme/app_theme.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        final repository = QRRepository.instance;
        // final user = snapshot.data;

        // final isSignedIn = user != null;
        // final userName =
        //     user?.displayName?.trim().isNotEmpty == true
        //         ? user!.displayName!
        //         : 'Guest User';

        // final email = user?.email ?? '';
User? user =
    FirebaseAuth.instance.currentUser;

final isSignedIn = user != null;

final userName =
    (user?.displayName != null &&
            user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : (user?.email
                ?.split('@')
                .first ??
            'Guest User');

final email = user?.email ?? '';
        return Scaffold(
          backgroundColor: const Color(0xFFF8F9FA),
          appBar: AppBar(
            title: const Text('Profile'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
            children: [
              Center(
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: AppTheme.blueLight,
                  child: Text(
                    userName[0].toUpperCase(),
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.blue,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Center(
                child: Text(
                  userName,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
              ),

              const SizedBox(height: 4),

              Center(
                child: Text(
                  isSignedIn
                      ? email
                      : 'Sign in with name and email',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: () => _showSignIn(context),
                icon: Icon(
                  isSignedIn
                      ? Icons.edit_outlined
                      : Icons.login,
                ),
                label: Text(
                  isSignedIn
                      ? 'Account'
                      : 'Sign in',
                ),
              ),

              const SizedBox(height: 24),

              Row(
                children: [
                  _StatCard(
                    value:
                        repository.totalCount.toString(),
                    label: 'Saved QRs',
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    value: repository
                        .favouriteCount
                        .toString(),
                    label: 'Favourites',
                  ),
                  const SizedBox(width: 10),
                  _StatCard(
                    value: repository.scannedCount
                        .toString(),
                    label: 'Scans',
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(height: 1),
              const SizedBox(height: 8),

              _MenuItem(
                icon: Icons.person_outline,
                iconColor: AppTheme.primaryDark,
                iconBg: AppTheme.primaryLight,
                label: isSignedIn
                    ? 'Account'
                    : 'Sign in',
                onTap: () =>
                    _showSignIn(context),
              ),

              _MenuItem(
                icon:
                    Icons.cloud_upload_outlined,
                iconColor: AppTheme.blue,
                iconBg: AppTheme.blueLight,
                label: 'Cloud backup',
                onTap: () => _showInfo(
                  context,
                  'Cloud backup',
                  'All QR photos and data can be synced using Firebase.',
                ),
              ),

              _MenuItem(
                icon: Icons.lock_outline,
                iconColor:
                    AppTheme.primaryDark,
                iconBg:
                    AppTheme.primaryLight,
                label: 'Privacy & security',
                onTap: () => _showInfo(
                  context,
                  'Privacy & security',
                  'Your account is secured using Firebase Authentication.',
                ),
              ),

              _MenuItem(
                icon: Icons.palette_outlined,
                iconColor: AppTheme.amber,
                iconBg:
                    AppTheme.amberLight,
                label: 'Appearance',
                onTap: () =>
                    _showAppearance(context),
              ),

              if (isSignedIn) ...[
                const SizedBox(height: 8),
                const Divider(height: 1),
                const SizedBox(height: 8),

                _MenuItem(
                  icon: Icons.logout,
                  iconColor: AppTheme.red,
                  iconBg:
                      AppTheme.redLight,
                  label: 'Log out',
                  labelColor:
                      AppTheme.red,
                  showArrow: false,
                  onTap: () =>
                      _confirmLogout(
                    context,
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Future<void> _showSignIn(
      BuildContext context) async {
    final formKey =
        GlobalKey<FormState>();

    final nameCtrl =
        TextEditingController();
    final emailCtrl =
        TextEditingController();
    final passwordCtrl =
        TextEditingController();

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(20),
          ),
          title: const Text(
            'Sign in',
          ),
          content: SizedBox(
            width: 350,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,
                children: [
                  TextFormField(
                    controller:
                        nameCtrl,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Full name',
                    ),
                    validator:
                        (value) {
                      if (value ==
                              null ||
                          value
                              .trim()
                              .isEmpty) {
                        return 'Enter your name';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(
                      height: 12),

                  TextFormField(
                    controller:
                        emailCtrl,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Email',
                    ),
                    validator:
                        (value) {
                      if (value ==
                              null ||
                          !value.contains(
                              '@')) {
                        return 'Enter valid email';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(
                      height: 12),

                  TextFormField(
                    controller:
                        passwordCtrl,
                    obscureText:
                        true,
                    decoration:
                        const InputDecoration(
                      labelText:
                          'Password',
                    ),
                    validator:
                        (value) {
                      if (value ==
                              null ||
                          value.length <
                              6) {
                        return 'Minimum 6 characters';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(
                      dialogContext),
              child:
                  const Text('Cancel'),
            ),

            ElevatedButton(
              onPressed: () async {
                if (!(formKey
                        .currentState
                        ?.validate() ??
                    false)) return;

                try {
                  UserCredential
                      credential =
                      await FirebaseAuth
                          .instance
                          .createUserWithEmailAndPassword(
                    email:
                        emailCtrl.text
                            .trim(),
                    password:
                        passwordCtrl
                            .text
                            .trim(),
                  );

                  // await credential
                  //     .user
                  //     ?.updateDisplayName(
                  //   nameCtrl.text
                  //       .trim(),
                  // );

                  // await FirebaseAuth
                  //     .instance
                  //     .currentUser
                  //     ?.reload();

await credential.user?.updateDisplayName(
  nameCtrl.text.trim(),
);

// force refresh user
await credential.user?.reload();

User? updatedUser =
    FirebaseAuth.instance.currentUser;

updatedUser = FirebaseAuth.instance.currentUser;
                  if (dialogContext
                      .mounted) {
                    Navigator.pop(
                        dialogContext);

                    ScaffoldMessenger.of(
                            context)
                        .showSnackBar(
                      const SnackBar(
                        content: Text(
                          'Signed in successfully',
                        ),
                      ),
                    );
                  }
                } on FirebaseAuthException catch (
                    e) {
                  if (e.code ==
                      'email-already-in-use') {
                    try {
                      await FirebaseAuth
                          .instance
                          .signInWithEmailAndPassword(
                        email:
                            emailCtrl
                                .text
                                .trim(),
                        password:
                            passwordCtrl
                                .text
                                .trim(),
                      );

                      if (dialogContext
                          .mounted) {
                        Navigator.pop(
                            dialogContext);

                        ScaffoldMessenger.of(
                                context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Logged in successfully',
                            ),
                          ),
                        );
                      }
                    } catch (_) {
                      ScaffoldMessenger.of(
                              context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Wrong password',
                          ),
                        ),
                      );
                    }
                  }
                }
              },
              child: const Text(
                  'Continue'),
            ),
          ],
        );
      },
    );
  }

  void _showInfo(
    BuildContext context,
    String title,
    String message,
  ) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: Text(message),
      ),
    );
  }

  void _showAppearance(
      BuildContext context) {}

  void _confirmLogout(
      BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title:
            const Text('Log out?'),
        content: const Text(
          'Are you sure you want to log out?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(context),
            child:
                const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await FirebaseAuth
                  .instance
                  .signOut();

              if (context.mounted) {
                Navigator.pop(context);

                ScaffoldMessenger.of(
                        context)
                    .showSnackBar(
                  const SnackBar(
                    content:
                        Text('Signed out'),
                  ),
                );
              }
            },
            child:
                const Text('Logout'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;

  const _StatCard({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.borderColor, width: 0.5),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String label;
  final Color labelColor;
  final VoidCallback onTap;
  final bool showArrow;

  const _MenuItem({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.label,
    this.labelColor = Colors.black87,
    required this.onTap,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: iconColor, size: 18),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 15, color: labelColor),
              ),
            ),
            if (showArrow)
              const Icon(
                Icons.chevron_right,
                size: 20,
                color: AppTheme.textTertiary,
              ),
          ],
        ),
      ),
    );
  }
}
