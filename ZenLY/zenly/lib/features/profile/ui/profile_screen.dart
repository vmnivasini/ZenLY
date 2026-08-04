import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/supabase_provider.dart';
import '../../auth/data/auth_service.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final futureProfile = ref
        .watch(authServiceProvider)
        .getCurrentUserProfile();
    final user = ref.watch(supabaseProvider).auth.currentUser;
    String? avatarUrl = user?.userMetadata?['avatar_url'] as String?;
    // Request a larger image from Google (default is often 96px)
    if (avatarUrl != null && avatarUrl.contains('googleusercontent.com')) {
      avatarUrl = avatarUrl.replaceAll(RegExp(r'=s\d+-c'), '=s400-c');
    }

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: futureProfile,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(
              child: CircularProgressIndicator(color: AppTheme.deepRose),
            );
          }
          final profile = snapshot.data;
          final name = profile?['full_name'] ?? 'Unknown User';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: ClipOval(
                  child: Container(
                    width: 110,
                    height: 110,
                    color: AppTheme.lightPink,
                    child: avatarUrl != null
                        ? Image.network(
                            avatarUrl,
                            fit: BoxFit.contain,
                            width: 110,
                            height: 110,
                          )
                        : Icon(
                            Icons.person,
                            size: 55,
                            color: AppTheme.deepRose,
                          ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              Card(
                child: ListTile(
                  leading: Icon(Icons.settings, color: AppTheme.lavender),
                  title: const Text('Settings'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/settings'),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.help, color: AppTheme.lavender),
                  title: const Text('Help & Support'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
