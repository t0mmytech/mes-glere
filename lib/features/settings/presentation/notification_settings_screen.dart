import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../shared/widgets/soft_card.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends ConsumerState<NotificationSettingsScreen> {
  bool _periodReminder = true;
  int _periodDaysBefore = 2;
  bool _dailyLog = true;
  TimeOfDay _dailyLogTime = const TimeOfDay(hour: 20, minute: 0);
  bool _pillReminder = false;
  bool _fertilityAlert = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            // Period reminder
            SoftCard(
              child: Column(
                children: [
                  _NotifRow(
                    icon: Icons.water_drop_rounded,
                    title: 'Rappel des règles',
                    subtitle: '$_periodDaysBefore jours avant',
                    color: AppColors.menstrualRed,
                    value: _periodReminder,
                    onChanged: (v) =>
                        setState(() => _periodReminder = v),
                  ),
                  if (_periodReminder) ...[
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Jours avant'),
                          DropdownButton<int>(
                            value: _periodDaysBefore,
                            items: [1, 2, 3, 5, 7]
                                .map((d) => DropdownMenuItem(
                                      value: d,
                                      child: Text('$d jours'),
                                    ))
                                .toList(),
                            onChanged: (v) => setState(
                                () => _periodDaysBefore = v ?? 2),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Daily log
            SoftCard(
              child: Column(
                children: [
                  _NotifRow(
                    icon: Icons.edit_note_rounded,
                    title: 'Saisie quotidienne',
                    subtitle:
                        'Rappel à ${_dailyLogTime.format(context)}',
                    color: AppColors.lavender,
                    value: _dailyLog,
                    onChanged: (v) => setState(() => _dailyLog = v),
                  ),
                  if (_dailyLog) ...[
                    const Divider(),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Heure'),
                          TextButton(
                            onPressed: () async {
                              final time = await showTimePicker(
                                context: context,
                                initialTime: _dailyLogTime,
                              );
                              if (time != null) {
                                setState(() => _dailyLogTime = time);
                              }
                            },
                            child: Text(
                              _dailyLogTime.format(context),
                              style: const TextStyle(
                                  color: AppColors.rosePink),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Pill reminder
            SoftCard(
              child: _NotifRow(
                icon: Icons.medication_rounded,
                title: 'Rappel pilule',
                subtitle: 'Rappel quotidien',
                color: AppColors.peach,
                value: _pillReminder,
                onChanged: (v) => setState(() => _pillReminder = v),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Fertility alert
            SoftCard(
              child: _NotifRow(
                icon: Icons.eco_rounded,
                title: 'Alerte fertilité',
                subtitle: 'Début de la fenêtre fertile',
                color: AppColors.fertileGreen,
                value: _fertilityAlert,
                onChanged: (v) =>
                    setState(() => _fertilityAlert = v),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotifRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _NotifRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.15),
          ),
          child: Icon(icon, color: color, size: 20),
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
        Switch(
          value: value,
          onChanged: onChanged,
          activeColor: AppColors.rosePink,
        ),
      ],
    );
  }
}
