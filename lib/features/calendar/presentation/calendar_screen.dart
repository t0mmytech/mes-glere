import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/extensions/datetime_ext.dart';
import '../../../core/router/app_router.dart';
import '../providers/calendar_provider.dart';
import '../../logging/domain/daily_log.dart';

class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calendarState = ref.watch(calendarProvider);

    return Scaffold(
      body: SafeArea(
        child: calendarState.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppColors.rosePink),
          ),
          error: (e, _) => Center(child: Text('Erreur: $e')),
          data: (data) => _CalendarContent(data: data),
        ),
      ),
    );
  }
}

class _CalendarContent extends StatefulWidget {
  final CalendarData data;

  const _CalendarContent({required this.data});

  @override
  State<_CalendarContent> createState() => _CalendarContentState();
}

class _CalendarContentState extends State<_CalendarContent> {
  late DateTime _focusedDay;
  DateTime? _selectedDay;

  @override
  void initState() {
    super.initState();
    _focusedDay = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Text(
            'Calendrier',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        TableCalendar(
          firstDay: DateTime.now().subtract(const Duration(days: 365)),
          lastDay: DateTime.now().add(const Duration(days: 90)),
          focusedDay: _focusedDay,
          selectedDayPredicate: (day) =>
              _selectedDay != null && isSameDay(_selectedDay!, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              _selectedDay = selectedDay;
              _focusedDay = focusedDay;
            });
            // Navigate to daily log
            context.push(
                '${AppRoutes.dailyLog}/${selectedDay.dateOnly.toDateString()}');
          },
          onPageChanged: (focusedDay) {
            _focusedDay = focusedDay;
          },
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: AppColors.rosePink.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            selectedDecoration: const BoxDecoration(
              color: AppColors.rosePink,
              shape: BoxShape.circle,
            ),
            todayTextStyle: const TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.bold,
            ),
            defaultTextStyle: const TextStyle(color: AppColors.textPrimary),
            weekendTextStyle: const TextStyle(color: AppColors.textSecondary),
            outsideTextStyle: const TextStyle(color: AppColors.textLight),
          ),
          headerStyle: HeaderStyle(
            titleCentered: true,
            formatButtonVisible: false,
            titleTextStyle:
                Theme.of(context).textTheme.titleLarge ?? const TextStyle(),
            leftChevronIcon:
                const Icon(Icons.chevron_left, color: AppColors.rosePink),
            rightChevronIcon:
                const Icon(Icons.chevron_right, color: AppColors.rosePink),
          ),
          calendarBuilders: CalendarBuilders(
            markerBuilder: (context, date, events) {
              final markers = <Widget>[];
              final normalized = date.dateOnly;

              // Check if this day has flow logged
              if (widget.data.flowDays.contains(normalized)) {
                markers.add(_buildMarker(AppColors.menstrualRed));
              }

              // Check if in fertile window
              if (widget.data.fertileDays.contains(normalized)) {
                markers.add(_buildMarker(AppColors.fertileGreen));
              }

              // Check if ovulation day
              if (widget.data.ovulationDay != null &&
                  normalized.isSameDay(widget.data.ovulationDay!)) {
                markers.add(_buildMarker(AppColors.ovulationPeach));
              }

              // Check predicted period days
              if (widget.data.predictedPeriodDays.contains(normalized)) {
                markers.add(_buildMarker(
                    AppColors.menstrualRed.withOpacity(0.4)));
              }

              if (markers.isEmpty) return null;

              return Positioned(
                bottom: 2,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: markers,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        // Legend
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _LegendItem(color: AppColors.menstrualRed, label: 'Règles'),
              _LegendItem(color: AppColors.fertileGreen, label: 'Fertile'),
              _LegendItem(color: AppColors.ovulationPeach, label: 'Ovulation'),
              _LegendItem(
                color: AppColors.menstrualRed.withOpacity(0.4),
                label: 'Prévu',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMarker(Color color) {
    return Container(
      width: 7,
      height: 7,
      margin: const EdgeInsets.symmetric(horizontal: 1),
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
