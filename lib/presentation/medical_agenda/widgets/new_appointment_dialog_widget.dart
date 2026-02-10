import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Dialog widget for creating new appointments
/// Provides doctor selection, time slot picker, and appointment type
class NewAppointmentDialogWidget extends StatefulWidget {
  final Function(Map<String, dynamic>) onAppointmentCreated;

  const NewAppointmentDialogWidget({
    super.key,
    required this.onAppointmentCreated,
  });

  @override
  State<NewAppointmentDialogWidget> createState() =>
      _NewAppointmentDialogWidgetState();
}

class _NewAppointmentDialogWidgetState
    extends State<NewAppointmentDialogWidget> {
  String? selectedDoctor;
  String? selectedTimeSlot;
  String selectedType = 'Consultation';
  DateTime selectedDate = DateTime.now();

  final List<Map<String, dynamic>> doctors = [
    {
      'id': 1,
      'name': 'Dr. Marie Dubois',
      'specialty': 'Cardiologue',
      'photo':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'photoLabel':
          'Photo professionnelle d\'une femme médecin aux cheveux bruns courts portant une blouse blanche',
    },
    {
      'id': 2,
      'name': 'Dr. Jean Martin',
      'specialty': 'Généraliste',
      'photo':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'photoLabel':
          'Photo professionnelle d\'un homme médecin aux cheveux gris portant une blouse blanche',
    },
    {
      'id': 3,
      'name': 'Dr. Sophie Laurent',
      'specialty': 'Dermatologue',
      'photo':
          'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
      'photoLabel':
          'Photo professionnelle d\'une femme médecin blonde portant une blouse blanche',
    },
  ];

  final List<String> timeSlots = [
    '08:00',
    '09:00',
    '10:00',
    '11:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
  ];

  final List<String> appointmentTypes = ['Consultation', 'Suivi', 'Urgence'];

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: BoxConstraints(maxHeight: 80.h),
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Nouveau rendez-vous',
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
            SizedBox(height: 2.h),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sélectionner un médecin',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    ...doctors.map((doctor) {
                      final isSelected = selectedDoctor == doctor['name'];
                      return InkWell(
                        onTap: () => setState(
                          () => selectedDoctor = doctor['name'] as String,
                        ),
                        child: Container(
                          margin: EdgeInsets.only(bottom: 1.h),
                          padding: EdgeInsets.all(3.w),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.primaryLight.withValues(alpha: 0.12)
                                : AppTheme.surfaceLight,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.primaryLight
                                  : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: CustomImageWidget(
                                  imageUrl: doctor['photo'] as String,
                                  width: 40,
                                  height: 40,
                                  fit: BoxFit.cover,
                                  semanticLabel: doctor['photoLabel'] as String,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      doctor['name'] as String,
                                      style: GoogleFonts.inter(
                                        fontSize: 14.sp,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.textPrimaryLight,
                                      ),
                                    ),
                                    Text(
                                      doctor['specialty'] as String,
                                      style: GoogleFonts.inter(
                                        fontSize: 12.sp,
                                        fontWeight: FontWeight.w400,
                                        color: AppTheme.textSecondaryLight,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (isSelected)
                                CustomIconWidget(
                                  iconName: 'check_circle',
                                  color: AppTheme.primaryLight,
                                  size: 24,
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                    SizedBox(height: 2.h),
                    Text(
                      'Type de rendez-vous',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      children: appointmentTypes.map((type) {
                        final isSelected = selectedType == type;
                        Color typeColor = AppTheme.primaryLight;
                        if (type == 'Suivi') {
                          typeColor = AppTheme.secondaryLight;
                        } else if (type == 'Urgence') {
                          typeColor = AppTheme.errorLight;
                        }

                        return ChoiceChip(
                          label: Text(type),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setState(() => selectedType = type);
                            }
                          },
                          selectedColor: typeColor.withValues(alpha: 0.12),
                          labelStyle: GoogleFonts.inter(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w500,
                            color: isSelected
                                ? typeColor
                                : AppTheme.textSecondaryLight,
                          ),
                          side: BorderSide(
                            color: isSelected
                                ? typeColor
                                : AppTheme.textSecondaryLight.withValues(
                                    alpha: 0.3,
                                  ),
                          ),
                        );
                      }).toList(),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Créneaux disponibles',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.textPrimaryLight,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.h,
                      children: timeSlots.map((slot) {
                        final isSelected = selectedTimeSlot == slot;
                        return InkWell(
                          onTap: () => setState(() => selectedTimeSlot = slot),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4.w,
                              vertical: 1.h,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryLight
                                  : AppTheme.surfaceLight,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isSelected
                                    ? AppTheme.primaryLight
                                    : AppTheme.textSecondaryLight.withValues(
                                        alpha: 0.3,
                                      ),
                              ),
                            ),
                            child: Text(
                              slot,
                              style: GoogleFonts.inter(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : AppTheme.textPrimaryLight,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: selectedDoctor != null && selectedTimeSlot != null
                    ? () {
                        final doctor = doctors.firstWhere(
                          (d) => d['name'] == selectedDoctor,
                        );
                        final newAppointment = {
                          'id': DateTime.now().millisecondsSinceEpoch,
                          'doctorName': selectedDoctor,
                          'specialty': doctor['specialty'],
                          'time': selectedTimeSlot,
                          'location':
                              'Clinique Médicale, 123 Rue de la Santé, Paris',
                          'type': selectedType,
                          'date': selectedDate,
                          'doctorPhoto': doctor['photo'],
                          'doctorPhotoLabel': doctor['photoLabel'],
                          'isVideoConsultation': false,
                          'canJoinVideo': false,
                        };
                        widget.onAppointmentCreated(newAppointment);
                        Navigator.pop(context);
                      }
                    : null,
                child: Text(
                  'Confirmer le rendez-vous',
                  style: GoogleFonts.inter(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
