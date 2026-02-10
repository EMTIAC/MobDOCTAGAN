import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';

/// Profile Section Widget
/// Reusable widget for displaying profile information sections
class ProfileSectionWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<ProfileFieldWidget> fields;
  final VoidCallback? onEdit;

  const ProfileSectionWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.fields,
    this.onEdit,
  });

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
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(2.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2072B8).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        icon,
                        color: const Color(0xFF2072B8),
                        size: 5.w,
                      ),
                    ),
                    SizedBox(width: 3.w),
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF213244),
                      ),
                    ),
                  ],
                ),
                if (onEdit != null)
                  IconButton(
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                    color: const Color(0xFF2072B8),
                  ),
              ],
            ),
            SizedBox(height: 2.h),

            // Fields
            ...fields.map(
              (field) => Padding(
                padding: EdgeInsets.only(bottom: 1.5.h),
                child: field,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Profile Field Widget
/// Displays individual profile field with label and value
class ProfileFieldWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool isHighlighted;

  const ProfileFieldWidget({
    super.key,
    required this.label,
    required this.value,
    this.isHighlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: const Color(0xFF7A8590),
          ),
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: isHighlighted
                ? const Color(0xFFEF4444)
                : const Color(0xFF213244),
          ),
        ),
      ],
    );
  }
}
