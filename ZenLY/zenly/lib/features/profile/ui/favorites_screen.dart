import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../data/favorites_provider.dart';
import '../../workspaces/data/workspace_repository.dart';
import '../../workspaces/ui/widgets/workspace_card.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final workspacesAsync = ref.watch(workspacesProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: favoritesAsync.when(
        data: (favoriteIds) {
          if (favoriteIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.favorite_border,
                    size: 64,
                    color: AppTheme.lightPink,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No favorites yet. Start exploring!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Color(0xFF6B6B6B),
                    ),
                  ),
                ],
              ),
            );
          }

          return workspacesAsync.when(
            data: (workspaces) {
              final favoriteWorkspaces = workspaces
                  .where((workspace) => favoriteIds.contains(workspace.id))
                  .toList();

              if (favoriteWorkspaces.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.favorite_border,
                        size: 64,
                        color: AppTheme.lightPink,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'No favorites yet. Start exploring!',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF6B6B6B),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                itemCount: favoriteWorkspaces.length,
                itemBuilder: (context, index) {
                  return WorkspaceCard(workspace: favoriteWorkspaces[index]);
                },
              );
            },
            loading: () => Center(
              child: CircularProgressIndicator(color: AppTheme.deepRose),
            ),
            error: (error, stack) =>
                Center(child: Text('Error loading workspaces: $error')),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: AppTheme.deepRose),
        ),
        error: (error, stack) =>
            Center(child: Text('Error loading favorites: $error')),
      ),
    );
  }
}
