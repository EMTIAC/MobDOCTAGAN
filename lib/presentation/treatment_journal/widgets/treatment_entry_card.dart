import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Treatment entry card with swipe actions and progress tracking
class TreatmentEntryCard extends StatelessWidget {
  final Map<String, dynamic> treatment;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onComplete;
  final VoidCallback onAddNotes;

  const TreatmentEntryCard({
    super.key,
    required this.treatment,
    required this.onEdit,
    required this.onDelete,
    required this.onComplete,
    required this.onAddNotes,
  });

  @override
  Widget build(BuildContext context) {
    final progress = treatment["progress"] as int;
    final isCompleted = progress == 100;
    final timing = treatment["timing"] as List;
    final completed = treatment["completed"] as List<bool>;

    return Slidable(
      key: ValueKey(treatment["id"]),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        children: [
          SlidableAction(
            onPressed: (context) => onEdit(),
            backgroundColor: const Color(0xFF2072B8),
            foregroundColor: Colors.white,
            icon: Icons.edit_rounded,
            label: 'Modifier',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (context) => onAddNotes(),
            backgroundColor: const Color(0xFF53AD31),
            foregroundColor: Colors.white,
            icon: Icons.note_add_rounded,
            label: 'Notes',
            borderRadius: BorderRadius.circular(12),
          ),
          SlidableAction(
            onPressed: (context) => onComplete(),
            backgroundColor: const Color(0xFFF59E0B),
            foregroundColor: Colors.white,
            icon: Icons.check_circle_rounded,
            label: 'Terminé',
            borderRadius: BorderRadius.circular(12),
          ),
        ],
      ),
      child: GestureDetector(
        onLongPress: () {
          _showContextMenu(context);
        },
        child: Container(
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with medication name and progress
              Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? const Color(0xFF53AD31).withValues(alpha: 0.1)
                      : const Color(0xFF2072B8).withValues(alpha: 0.1),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            treatment["medicationName"] as String,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF213244),
                                ),
                          ),
                          SizedBox(height: 0.5.h),
                          Text(
                            '${treatment["dosage"]} • ${treatment["frequency"]}',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: const Color(0xFF7A8590)),
                          ),
                        ],
                      ),
                    ),
                    _buildProgressIndicator(progress, isCompleted),
                  ],
                ),
              ),

              // Dosage timing checkboxes
              Padding(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Horaires de prise',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: const Color(0xFF7A8590),
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Wrap(
                      spacing: 2.w,
                      runSpacing: 1.h,
                      children: List.generate(timing.length, (index) {
                        return _buildTimeCheckbox(
                          timing[index] as String,
                          completed[index],
                          () {
                            // Toggle completion status
                          },
                        );
                      }),
                    ),
                  ],
                ),
              ),

              // Notes section
              if (treatment["notes"] != null &&
                  (treatment["notes"] as String).isNotEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Container(
                    padding: EdgeInsets.all(3.w),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        CustomIconWidget(
                          iconName: 'info_outline',
                          color: const Color(0xFF2072B8),
                          size: 20,
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Text(
                            treatment["notes"] as String,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: const Color(0xFF213244)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Symptoms section
              if (treatment["symptoms"] != null &&
                  (treatment["symptoms"] as String).isNotEmpty)
                Padding(
                  padding: EdgeInsets.all(4.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CustomIconWidget(
                            iconName: 'assignment',
                            color: const Color(0xFF53AD31),
                            size: 20,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Observations',
                            style: Theme.of(context).textTheme.labelMedium
                                ?.copyWith(color: const Color(0xFF7A8590)),
                          ),
                        ],
                      ),
                      SizedBox(height: 1.h),
                      Text(
                        treatment["symptoms"] as String,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF213244),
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

  Widget _buildProgressIndicator(int progress, bool isCompleted) {
    return Container(
      width: 60,
      height: 60,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: 60,
            height: 60,
            child: CircularProgressIndicator(
              value: progress / 100,
              strokeWidth: 6,
              backgroundColor: const Color(0xFFF8FAFC),
              valueColor: AlwaysStoppedAnimation<Color>(
                isCompleted ? const Color(0xFF53AD31) : const Color(0xFF2072B8),
              ),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$progress%',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: isCompleted
                      ? const Color(0xFF53AD31)
                      : const Color(0xFF2072B8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeCheckbox(String time, bool isChecked, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isChecked
              ? const Color(0xFF53AD31).withValues(alpha: 0.1)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isChecked
                ? const Color(0xFF53AD31)
                : const Color(0xFFE8EDF3),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: isChecked ? 'check_circle' : 'radio_button_unchecked',
              color: isChecked
                  ? const Color(0xFF53AD31)
                  : const Color(0xFF7A8590),
              size: 20,
            ),
            SizedBox(width: 2.w),
            Text(
              time,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: isChecked
                    ? const Color(0xFF53AD31)
                    : const Color(0xFF213244),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showContextMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(height: 2.h),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE8EDF3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 2.h),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'edit',
                  color: const Color(0xFF2072B8),
                  size: 24,
                ),
                title: const Text('Modifier'),
                onTap: () {
                  Navigator.pop(context);
                  onEdit();
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'note_add',
                  color: const Color(0xFF53AD31),
                  size: 24,
                ),
                title: const Text('Ajouter des notes'),
                onTap: () {
                  Navigator.pop(context);
                  onAddNotes();
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'content_copy',
                  color: const Color(0xFF7A8590),
                  size: 24,
                ),
                title: const Text('Dupliquer'),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              ListTile(
                leading: CustomIconWidget(
                  iconName: 'delete',
                  color: const Color(0xFFEF4444),
                  size: 24,
                ),
                title: const Text('Supprimer'),
                onTap: () {
                  Navigator.pop(context);
                  onDelete();
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        ),
      ),
    );
  }
}
