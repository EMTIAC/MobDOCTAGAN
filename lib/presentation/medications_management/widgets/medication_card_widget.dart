import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';

/// Medication Card Widget
/// Displays individual medication information with dosage, schedule, and adherence tracking
class MedicationCardWidget extends StatelessWidget {
  final String medicationName;
  final String dosageStrength;
  final String frequency;
  final int remainingQuantity;
  final String nextDoseTime;
  final double adherencePercentage;
  final String pillIdentifier;
  final VoidCallback onTakeNow;
  final VoidCallback onSkipDose;
  final VoidCallback onAddNotes;
  final VoidCallback onRefillRequest;

  const MedicationCardWidget({
    super.key,
    required this.medicationName,
    required this.dosageStrength,
    required this.frequency,
    required this.remainingQuantity,
    required this.nextDoseTime,
    required this.adherencePercentage,
    required this.pillIdentifier,
    required this.onTakeNow,
    required this.onSkipDose,
    required this.onAddNotes,
    required this.onRefillRequest,
  });

  Color _getAdherenceColor() {
    if (adherencePercentage >= 90) return const Color(0xFF53AD31);
    if (adherencePercentage >= 70) return const Color(0xFFFFA500);
    return const Color(0xFFEF4444);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF213244).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Medication header
                Row(
                  children: [
                    // Pill identifier icon
                    Container(
                      width: 12.w,
                      height: 12.w,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2072B8).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          pillIdentifier,
                          style: GoogleFonts.inter(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF2072B8),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            medicationName,
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF213244),
                            ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            dosageStrength,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: const Color(0xFF7A8590),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 1.h,
                      ),
                      decoration: BoxDecoration(
                        color: remainingQuantity < 10
                            ? const Color(0xFFEF4444).withValues(alpha: 0.1)
                            : const Color(0xFF53AD31).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '$remainingQuantity restant${remainingQuantity > 1 ? "s" : ""}',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: remainingQuantity < 10
                              ? const Color(0xFFEF4444)
                              : const Color(0xFF53AD31),
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Frequency and next dose
                Container(
                  padding: EdgeInsets.all(3.w),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fréquence',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF7A8590),
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              frequency,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF213244),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 5.h,
                        color: const Color(0xFF7A8590).withValues(alpha: 0.2),
                      ),
                      SizedBox(width: 3.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Prochaine dose',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w400,
                                color: const Color(0xFF7A8590),
                              ),
                            ),
                            SizedBox(height: 0.5.h),
                            Text(
                              nextDoseTime,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFF2072B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 2.h),

                // Adherence progress
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Observance',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: const Color(0xFF7A8590),
                          ),
                        ),
                        Text(
                          '${adherencePercentage.toStringAsFixed(0)}%',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getAdherenceColor(),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 1.h),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: adherencePercentage / 100,
                        backgroundColor: const Color(0xFFF8FAFC),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          _getAdherenceColor(),
                        ),
                        minHeight: 1.h,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Action buttons
                Row(
                  children: [
                    Expanded(
                      child: _buildActionButton(
                        'Prendre',
                        Icons.check_circle_outline,
                        const Color(0xFF53AD31),
                        onTakeNow,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: _buildActionButton(
                        'Passer',
                        Icons.cancel_outlined,
                        const Color(0xFFEF4444),
                        onSkipDose,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    _buildIconButton(Icons.note_add_outlined, onAddNotes),
                    SizedBox(width: 2.w),
                    _buildIconButton(
                      Icons.local_pharmacy_outlined,
                      onRefillRequest,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 4.w),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        foregroundColor: color,
        elevation: 0,
        padding: EdgeInsets.symmetric(vertical: 1.5.h),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildIconButton(IconData icon, VoidCallback onPressed) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 5.w),
      color: const Color(0xFF7A8590),
      style: IconButton.styleFrom(
        backgroundColor: const Color(0xFFF8FAFC),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }
}
