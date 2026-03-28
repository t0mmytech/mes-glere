import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/soft_card.dart';
import '../providers/settings_provider.dart';

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  static const _languages = [
    ('fr', 'Français', '🇫🇷'),
    ('en', 'English', '🇬🇧'),
    ('es', 'Español', '🇪🇸'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLocale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Langue')),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: _languages.map((lang) {
            final isSelected = currentLocale == lang.$1;
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: SoftCard(
                onTap: () {
                  ref.read(localeProvider.notifier).setLocale(lang.$1);
                },
                color: isSelected
                    ? AppColors.rosePink.withOpacity(0.1)
                    : AppColors.surface,
                child: Row(
                  children: [
                    Text(lang.$3, style: const TextStyle(fontSize: 28)),
                    const SizedBox(width: AppSpacing.md),
                    Text(
                      lang.$2,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    if (isSelected)
                      const Icon(Icons.check_circle,
                          color: AppColors.rosePink),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
