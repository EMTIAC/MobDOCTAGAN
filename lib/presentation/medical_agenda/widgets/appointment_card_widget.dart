import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Appointment card widget with swipe actions
/// Displays appointment details with doctor info and actions
class AppointmentCardWidget extends StatelessWidget {
  final Map<String, dynamic> appointment;
  final VoidCallback? onReschedule;
  final VoidCallback? onCancel;
  final VoidCallback? onAddNotes;
  final VoidCallback? onTap;
  final VoidCallback? onDirections;

  const AppointmentCardWidget({
    super.key,
    required this.appointment,
    this.onReschedule,
    this.onCancel,
    this.onAddNotes,
    this.onTap,
    this.onDirections,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final doctorName = appointment['doctorName'] as String? ?? 'Docteur';
    final specialty = appointment['specialty'] as String? ?? 'Spécialité';
    final time = appointment['time'] as String? ?? '00:00';
    final location = appointment['location'] as String? ?? 'Lieu';
    final type = appointment['type'] as String? ?? 'Consultation';
    final doctorPhoto = appointment['doctorPhoto'] as String? ?? '';
    final doctorPhotoLabel =
        appointment['doctorPhotoLabel'] as String? ?? 'Photo du médecin';
    final isVideoConsultation =
        appointment['isVideoConsultation'] as bool? ?? false;
    final canJoinVideo = appointment['canJoinVideo'] as bool? ?? false;

    Color typeColor = AppTheme.primaryLight;
    if (type == 'Suivi') {
      typeColor = AppTheme.secondaryLight;
    } else if (type == 'Urgence') {
      typeColor = AppTheme.errorLight;
    }

    return Slidable(
      key: ValueKey(appointment['id']),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) => onReschedule?.call(),
            backgroundColor: AppTheme.warningLight,
            foregroundColor: Colors.white,
            icon: Icons.schedule_rounded,
            label: 'Reporter',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (context) => onCancel?.call(),
            backgroundColor: AppTheme.errorLight,
            foregroundColor: Colors.white,
            icon: Icons.cancel_rounded,
            label: 'Annuler',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (context) => onAddNotes?.call(),
            backgroundColor: AppTheme.primaryLight,
            foregroundColor: Colors.white,
            icon: Icons.note_add_rounded,
            label: 'Notes',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.cardColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: const Color(0x0F213244),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (doctorPhoto.isNotEmpty)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: CustomImageWidget(
                        imageUrl: doctorPhoto,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                        semanticLabel: doctorPhotoLabel,
                      ),
                    )
                  else
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryLight.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomIconWidget(
                        iconName: 'person',
                        color: AppTheme.primaryLight,
                        size: 32,
                      ),
                    ),
                  SizedBox(width: 3.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          doctorName,
                          style: GoogleFonts.inter(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.textPrimaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          specialty,
                          style: GoogleFonts.inter(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                            color: AppTheme.textSecondaryLight,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 3.w,
                      vertical: 0.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: typeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      type,
                      style: GoogleFonts.inter(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w500,
                        color: typeColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'access_time',
                    color: AppTheme.primaryLight,
                    size: 18,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    time,
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimaryLight,
                    ),
                  ),
                  if (isVideoConsultation) ...[
                    SizedBox(width: 3.w),
                    CustomIconWidget(
                      iconName: 'videocam',
                      color: AppTheme.secondaryLight,
                      size: 18,
                    ),
                    SizedBox(width: 1.w),
                    Text(
                      'Vidéo',
                      style: GoogleFonts.inter(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.secondaryLight,
                      ),
                    ),
                  ],
                ],
              ),
              SizedBox(height: 1.h),
              Row(
                children: [
                  CustomIconWidget(
                    iconName: 'location_on',
                    color: AppTheme.textSecondaryLight,
                    size: 18,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      location,
                      style: GoogleFonts.inter(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w400,
                        color: AppTheme.textSecondaryLight,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (onDirections != null)
                    IconButton(
                      onPressed: onDirections,
                      icon: CustomIconWidget(
                        iconName: 'directions',
                        color: AppTheme.primaryLight,
                        size: 20,
                      ),
                      tooltip: 'Itinéraire',
                    ),
                ],
              ),
              if (canJoinVideo) ...[
                SizedBox(height: 2.h),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Rejoindre la consultation vidéo',
                            style: GoogleFonts.inter(fontSize: 14.sp),
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: CustomIconWidget(
                      iconName: 'videocam',
                      color: Colors.white,
                      size: 20,
                    ),
                    label: Text(
                      'Rejoindre la consultation',
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.secondaryLight,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
