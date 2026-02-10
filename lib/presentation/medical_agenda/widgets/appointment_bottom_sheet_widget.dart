import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import './appointment_card_widget.dart';

/// Bottom sheet widget for displaying daily appointments
/// Shows all appointments for a selected date
class AppointmentBottomSheetWidget extends StatelessWidget {
  final DateTime selectedDate;
  final List<Map<String, dynamic>> appointments;
  final Function(Map<String, dynamic>) onReschedule;
  final Function(Map<String, dynamic>) onCancel;
  final Function(Map<String, dynamic>) onAddNotes;
  final Function(Map<String, dynamic>) onDirections;

  const AppointmentBottomSheetWidget({
    super.key,
    required this.selectedDate,
    required this.appointments,
    required this.onReschedule,
    required this.onCancel,
    required this.onAddNotes,
    required this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 1.h),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppTheme.textSecondaryLight.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Rendez-vous du ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
                    style: GoogleFonts.inter(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimaryLight,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: CustomIconWidget(
                    iconName: 'close',
                    color: AppTheme.textSecondaryLight,
                    size: 24,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          appointments.isEmpty
              ? Padding(
                  padding: EdgeInsets.symmetric(vertical: 4.h),
                  child: Column(
                    children: [
                      CustomIconWidget(
                        iconName: 'event_busy',
                        color: AppTheme.textSecondaryLight,
                        size: 48,
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Aucun rendez-vous ce jour',
                        style: GoogleFonts.inter(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w400,
                          color: AppTheme.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                )
              : Flexible(
                  child: ListView.builder(
                    shrinkWrap: true,
                    padding: EdgeInsets.only(bottom: 2.h),
                    itemCount: appointments.length,
                    itemBuilder: (context, index) {
                      final appointment = appointments[index];
                      return AppointmentCardWidget(
                        appointment: appointment,
                        onReschedule: () {
                          Navigator.pop(context);
                          onReschedule(appointment);
                        },
                        onCancel: () {
                          Navigator.pop(context);
                          onCancel(appointment);
                        },
                        onAddNotes: () {
                          Navigator.pop(context);
                          onAddNotes(appointment);
                        },
                        onDirections: () {
                          Navigator.pop(context);
                          onDirections(appointment);
                        },
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
}
