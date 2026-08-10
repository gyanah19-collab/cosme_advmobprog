import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/theme_provider.dart';
import '../widgets/custom_text.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final colorScheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [colorScheme.primary, colorScheme.tertiary],
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  themeProvider.isDark
                      ? Icons.dark_mode_rounded
                      : Icons.light_mode_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomText(
                      text: 'Appearance',
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 4),
                    CustomText(
                      text: themeProvider.isDark
                          ? 'Dark mode is enabled'
                          : 'Light mode is enabled',
                      fontSize: 12.5,
                      color: Colors.white.withValues(alpha: 0.84),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: SwitchListTile.adaptive(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Icon(Icons.contrast_rounded, color: colorScheme.primary),
            title: const CustomText(
              text: 'Dark mode',
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
            subtitle: CustomText(
              text: 'Use a darker theme throughout the application.',
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
            ),
            value: themeProvider.isDark,
            onChanged: themeProvider.setDarkMode,
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.api_rounded,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CustomText(
                        text: 'Lab Activity 2: API',
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                      ),
                      const SizedBox(height: 5),
                      CustomText(
                        text:
                            'The article list is curated from the selected real-world sources. Opening a detail page requests live normalized source metadata through the configured metadata API, with a saved fallback when the network is unavailable.',
                        fontSize: 12,
                        color: colorScheme.onSurfaceVariant,
                        height: 1.48,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(17),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.copyright_rounded, color: colorScheme.primary),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomText(
                    text:
                        'The app does not copy full third-party articles. It displays short summaries and metadata, then opens the original publisher for the complete content.',
                    fontSize: 12,
                    height: 1.48,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
