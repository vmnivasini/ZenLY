import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/providers/theme_provider.dart';
import '../data/workspace_model.dart';
import '../../profile/data/favorites_provider.dart';

class WorkspaceDetailsScreen extends ConsumerWidget {
  final Workspace workspace;

  const WorkspaceDetailsScreen({super.key, required this.workspace});

  Future<void> _launchMaps() async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/?api=1&query=${workspace.lat},${workspace.lng}',
    );
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesProvider);
    final isFavorite = favoritesAsync.value?.contains(workspace.id) ?? false;
    final isDark = ref.watch(themeProvider) == ThemeMode.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF2D2D2D);
    final subtextColor = isDark ? Colors.white70 : Colors.grey[600]!;
    final accentColor = isDark ? AppTheme.softTeal : AppTheme.deepRose;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark
            ? AppTheme.darkSubtleGradient
            : AppTheme.subtleGradient,
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(workspace.name),
          actions: [
            IconButton(
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border,
                color: isFavorite ? accentColor : null,
              ),
              onPressed: () {
                ref
                    .read(favoritesProvider.notifier)
                    .toggleFavorite(workspace.id);
              },
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero image — full width
              if (workspace.photos.isEmpty)
                Container(
                  height: 280,
                  color: isDark
                      ? AppTheme.darkBlue.withValues(alpha: 0.5)
                      : AppTheme.lightPink.withValues(alpha: 0.5),
                  child: Icon(
                    Icons.image,
                    size: 64,
                    color: isDark ? AppTheme.oceanBlue : AppTheme.lavender,
                  ),
                )
              else
                SizedBox(
                  height: 280,
                  child: PageView.builder(
                    itemCount: workspace.photos.length,
                    itemBuilder: (context, index) {
                      return Image.network(
                        workspace.photos[index],
                        width: double.infinity,
                        fit: BoxFit.cover,
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          workspace.type.toUpperCase(),
                          style: TextStyle(
                            color: accentColor,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 24),
                            const SizedBox(width: 4),
                            Text(
                              workspace.averageRating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      workspace.address,
                      style: TextStyle(color: subtextColor, fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Details',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _DetailRow(
                      icon: Icons.volume_up,
                      label: 'Noise',
                      value: workspace.noiseLevel,
                      accentColor: accentColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    _DetailRow(
                      icon: Icons.people,
                      label: 'Crowd',
                      value:
                          '${workspace.currentCrowd} / ${workspace.seatingCapacity}',
                      accentColor: accentColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    _DetailRow(
                      icon: Icons.wifi,
                      label: 'WiFi',
                      value: '${workspace.internetSpeedMbps} Mbps',
                      accentColor: accentColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    _DetailRow(
                      icon: Icons.access_time,
                      label: 'Hours',
                      value: workspace.openingHours,
                      accentColor: accentColor,
                      textColor: textColor,
                      subtextColor: subtextColor,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'About',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      workspace.description,
                      style: TextStyle(
                        fontSize: 16,
                        height: 1.5,
                        color: subtextColor,
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _launchMaps,
          icon: const Icon(Icons.navigation),
          label: const Text('Navigate'),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color accentColor;
  final Color textColor;
  final Color subtextColor;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.accentColor,
    required this.textColor,
    required this.subtextColor,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: accentColor),
          const SizedBox(width: 16),
          Text(label, style: TextStyle(fontSize: 16, color: subtextColor)),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
