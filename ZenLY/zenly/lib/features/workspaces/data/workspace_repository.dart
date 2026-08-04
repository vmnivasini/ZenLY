import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/providers/supabase_provider.dart';
import 'workspace_model.dart';

final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  return WorkspaceRepository(ref.watch(supabaseProvider));
});

final workspacesProvider = FutureProvider.autoDispose<List<Workspace>>((
  ref,
) async {
  // Keep the provider alive so it doesn't get disposed between tab switches
  final link = ref.keepAlive();

  // Set up a timer to poll every 20 seconds
  final timer = Timer.periodic(const Duration(seconds: 20), (_) {
    ref.invalidateSelf();
  });

  // Cancel the timer when the provider is disposed
  ref.onDispose(() {
    timer.cancel();
    link.close();
  });

  final repository = ref.watch(workspaceRepositoryProvider);
  return repository.getWorkspaces();
});

class WorkspaceRepository {
  final SupabaseClient _supabase;

  WorkspaceRepository(this._supabase);

  Future<List<Workspace>> getWorkspaces() async {
    final response = await _supabase.from('workspaces').select();
    return (response as List).map((json) => Workspace.fromJson(json)).toList();
  }

  Future<Workspace> getWorkspaceById(String id) async {
    final response = await _supabase
        .from('workspaces')
        .select()
        .eq('id', id)
        .single();
    return Workspace.fromJson(response);
  }
}
