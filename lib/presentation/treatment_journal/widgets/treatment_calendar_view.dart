import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Calendar view for treatment visualization
class TreatmentCalendarView extends StatefulWidget {
  final List<Map<String, dynamic>> treatments;
  final Function(Map<String, dynamic>) onTreatmentTap;

  const TreatmentCalendarView({
    super.key,
    required this.treatments,
    required this.onTreatmentTap,
  });

  @override
  State<TreatmentCalendarView> createState() => _TreatmentCalendarViewState();
}

class _TreatmentCalendarViewState extends State<TreatmentCalendarView> {
  CalendarFormat _calendarFormat = CalendarFormat.month;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  Map<DateTime, List<Map<String, dynamic>>> _getTreatmentsByDate() {
    final Map<DateTime, List<Map<String, dynamic>>> treatmentMap = {};

    for (var treatment in widget.treatments) {
      final date = treatment["date"] as DateTime;
      final normalizedDate = DateTime(date.year, date.month, date.day);

      treatmentMap[normalizedDate] = treatmentMap[normalizedDate] ?? [];
      treatmentMap[normalizedDate]!.add(treatment);
    }

    return treatmentMap;
  }

  List<Map<String, dynamic>> _getTreatmentsForDay(DateTime day) {
    final normalizedDay = DateTime(day.year, day.month, day.day);
    return _getTreatmentsByDate()[normalizedDay] ?? [];
  }

  @override
  Widget build(BuildContext context) {
    final treatmentsByDate = _getTreatmentsByDate();

    return Column(
      children: [
        // Calendar
        Container(
          margin: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F213244),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: TableCalendar(
            firstDay: DateTime.now().subtract(const Duration(days: 365)),
            lastDay: DateTime.now().add(const Duration(days: 365)),
            focusedDay: _focusedDay,
            calendarFormat: _calendarFormat,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            eventLoader: _getTreatmentsForDay,
            locale: 'fr_FR',
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: const Color(0xFF2072B8).withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: const BoxDecoration(
                color: Color(0xFF2072B8),
                shape: BoxShape.circle,
              ),
              markerDecoration: const BoxDecoration(
                color: Color(0xFF53AD31),
                shape: BoxShape.circle,
              ),
              markersMaxCount: 3,
              outsideDaysVisible: false,
            ),
            headerStyle: HeaderStyle(
              formatButtonVisible: true,
              titleCentered: true,
              formatButtonShowsNext: false,
              formatButtonDecoration: BoxDecoration(
                color: const Color(0xFF2072B8).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              formatButtonTextStyle: const TextStyle(
                color: Color(0xFF2072B8),
                fontWeight: FontWeight.w500,
              ),
              titleTextStyle: Theme.of(
                context,
              ).textTheme.titleMedium!.copyWith(fontWeight: FontWeight.w600),
            ),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
          ),
        ),

        // Selected day treatments
        if (_selectedDay != null)
          Expanded(
            child: _buildDayTreatments(_getTreatmentsForDay(_selectedDay!)),
          )
        else
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CustomIconWidget(
                    iconName: 'calendar_today',
                    color: const Color(0xFF7A8590),
                    size: 60,
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    'Sélectionnez une date',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: const Color(0xFF7A8590),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDayTreatments(List<Map<String, dynamic>> treatments) {
    if (treatments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'event_busy',
              color: const Color(0xFF7A8590),
              size: 60,
            ),
            SizedBox(height: 2.h),
            Text(
              'Aucun traitement ce jour',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: const Color(0xFF7A8590)),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      itemCount: treatments.length,
      itemBuilder: (context, index) {
        final treatment = treatments[index];
        final progress = treatment["progress"] as int;
        final isCompleted = progress == 100;

        return Container(
          margin: EdgeInsets.only(bottom: 2.h),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F213244),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: EdgeInsets.all(4.w),
            leading: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isCompleted
                    ? const Color(0xFF53AD31).withValues(alpha: 0.1)
                    : const Color(0xFF2072B8).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: CustomIconWidget(
                  iconName: isCompleted ? 'check_circle' : 'medical_services',
                  color: isCompleted
                      ? const Color(0xFF53AD31)
                      : const Color(0xFF2072B8),
                  size: 28,
                ),
              ),
            ),
            title: Text(
              treatment["medicationName"] as String,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 0.5.h),
                Text(
                  '${treatment["dosage"]} • ${treatment["frequency"]}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                SizedBox(height: 1.h),
                LinearProgressIndicator(
                  value: progress / 100,
                  backgroundColor: const Color(0xFFF8FAFC),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isCompleted
                        ? const Color(0xFF53AD31)
                        : const Color(0xFF2072B8),
                  ),
                ),
              ],
            ),
            trailing: Text(
              '$progress%',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: isCompleted
                    ? const Color(0xFF53AD31)
                    : const Color(0xFF2072B8),
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () => widget.onTreatmentTap(treatment),
          ),
        );
      },
    );
  }
}
