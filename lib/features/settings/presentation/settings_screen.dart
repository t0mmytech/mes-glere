import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/soft_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Paramètres',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: AppSpacing.lg),

              // Subscription
              _SettingsTile(
                icon: Icons.star_rounded,
                title: 'Abonnement',
                subtitle: 'Gérer votre abonnement',
                color: AppColors.peach,
                onTap: () => context.push(AppRoutes.subscription),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Language
              _SettingsTile(
                icon: Icons.language_rounded,
                title: 'Langue',
                subtitle: 'Français, English, Español',
                color: AppColors.babyBlue,
                onTap: () => context.push(AppRoutes.settingsLanguage),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Notifications
              _SettingsTile(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                subtitle: 'Rappels et alertes',
                color: AppColors.lavender,
                onTap: () => context.push(AppRoutes.settingsNotifications),
              ),
              const SizedBox(height: AppSpacing.sm),

              // PIN
              _SettingsTile(
                icon: Icons.lock_rounded,
                title: 'Changer le code PIN',
                subtitle: 'Modifier votre code de sécurité',
                color: AppColors.rosePink,
                onTap: () => context.push(AppRoutes.settingsPin),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Biometric
              _BiometricTile(),
              const SizedBox(height: AppSpacing.xl),

              // About
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryGradient,
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'My Cycle',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      'Version 1.0.0',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Vos données restent sur votre appareil',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.fertileGreen,
                          ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.15),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(subtitle,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: AppColors.textLight),
        ],
      ),
    );
  }
}

class _BiometricTile extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SoftCard(
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.softMint.withOpacity(0.15),
            ),
            child: const Icon(Icons.fingerprint,
                color: AppColors.softMint, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Biométrie',
                    style: Theme.of(context).textTheme.titleMedium),
                Text('Empreinte / Face ID',
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
          Switch(
            value: false, // TODO: bind to settings provider
            onChanged: (value) {
              // TODO: toggle biometric
            },
            activeColor: AppColors.rosePink,
          ),
        ],
      ),
    );
  }
}
