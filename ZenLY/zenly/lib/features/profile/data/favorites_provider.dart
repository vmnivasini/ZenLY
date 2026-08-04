import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/supabase_provider.dart';

final favoritesProvider = AsyncNotifierProvider<FavoritesNotifier, Set<String>>(
  () {
    return FavoritesNotifier();
  },
);

class FavoritesNotifier extends AsyncNotifier<Set<String>> {
  @override
  Future<Set<String>> build() async {
    final supabase = ref.watch(supabaseProvider);
    final user = supabase.auth.currentUser;

    if (user == null) {
      return {};
    }

    final response = await supabase
        .from('favorites')
        .select('workspace_id')
        .eq('user_id', user.id);

    return (response as List)
        .map((row) => row['workspace_id'] as String)
        .toSet();
  }

  Future<void> toggleFavorite(String workspaceId) async {
    final supabase = ref.read(supabaseProvider);
    final user = supabase.auth.currentUser;

    if (user == null) return;

    final currentState = state.value ?? {};

    try {
      if (currentState.contains(workspaceId)) {
        // Optimistic update
        state = AsyncData({...currentState}..remove(workspaceId));

        // Delete from database
        await supabase.from('favorites').delete().match({
          'user_id': user.id,
          'workspace_id': workspaceId,
        });
      } else {
        // Optimistic update
        state = AsyncData({...currentState, workspaceId});

        // Insert into database
        await supabase.from('favorites').insert({
          'user_id': user.id,
          'workspace_id': workspaceId,
        });
      }
    } catch (e) {
      // Revert on error
      state = AsyncData(currentState);
      rethrow;
    }
  }
}
