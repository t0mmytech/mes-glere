import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/pastel_button.dart';
import '../../../shared/widgets/soft_card.dart';
import '../providers/subscription_provider.dart';

class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subState = ref.watch(subscriptionProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Abonnement')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.lg),
            // Header icon
            Container(
              width: 100,
              height: 100,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppColors.primaryGradient,
              ),
              child: const Icon(
                Icons.star_rounded,
                size: 48,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'My Cycle',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              '1,49 € / mois',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.rosePink,
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Features list
            _FeatureItem(
              icon: Icons.loop_rounded,
              title: 'Suivi complet du cycle',
              description: 'Prédictions précises et personnalisées',
            ),
            _FeatureItem(
              icon: Icons.bar_chart_rounded,
              title: 'Statistiques détaillées',
              description: 'Graphiques et tendances de vos cycles',
            ),
            _FeatureItem(
              icon: Icons.notifications_rounded,
              title: 'Notifications intelligentes',
              description: 'Rappels règles, pilule et fertilité',
            ),
            _FeatureItem(
              icon: Icons.eco_rounded,
              title: 'Suivi de fertilité',
              description: 'Fenêtre fertile et ovulation',
            ),
            _FeatureItem(
              icon: Icons.lock_rounded,
              title: 'Protection des données',
              description: 'PIN + Biométrie, données locales uniquement',
            ),

            const SizedBox(height: AppSpacing.xl),

            // Subscribe button
            SizedBox(
              width: double.infinity,
              child: PastelButton(
                label: subState.isSubscribed
                    ? 'Abonnement actif'
                    : 'S\'abonner - 1,49 €/mois',
                onPressed: subState.isSubscribed
                    ? null
                    : () {
                        ref
                            .read(subscriptionProvider.notifier)
                            .subscribe();
                      },
              ),
            ),
            const SizedBox(height: AppSpacing.md),

            // Restore purchase
            TextButton(
              onPressed: () {
                ref.read(subscriptionProvider.notifier).restorePurchase();
              },
              child: const Text(
                'Restaurer l\'achat',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            ),

            const SizedBox(height: AppSpacing.md),
            Text(
              'L\'abonnement se renouvelle automatiquement. '
              'Vous pouvez l\'annuler à tout moment dans les '
              'paramètres de votre store.',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.rosePink.withOpacity(0.1),
            ),
            child: Icon(icon, color: AppColors.rosePink, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: Theme.of(context).textTheme.titleMedium),
                Text(description,
                    style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
