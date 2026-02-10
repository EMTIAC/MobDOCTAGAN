import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Message bubble widget for displaying chat messages
class MessageBubbleWidget extends StatelessWidget {
  final Map<String, dynamic> message;
  final bool isPatient;
  final VoidCallback? onLongPress;

  const MessageBubbleWidget({
    super.key,
    required this.message,
    required this.isPatient,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final isPriority = message["isPriority"] as bool? ?? false;
    final timestamp = message["timestamp"] as DateTime;
    final type = message["type"] as String? ?? "text";

    return GestureDetector(
      onLongPress: onLongPress,
      child: Padding(
        padding: EdgeInsets.only(bottom: 1.5.h),
        child: Row(
          mainAxisAlignment: isPatient
              ? MainAxisAlignment.end
              : MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!isPatient) ...[
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.lightTheme.colorScheme.primary.withValues(
                    alpha: 0.12,
                  ),
                ),
                child: Center(
                  child: CustomIconWidget(
                    iconName: 'person',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 18,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
            ],
            Flexible(
              child: Container(
                constraints: BoxConstraints(maxWidth: 75.w),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                decoration: BoxDecoration(
                  color: isPatient
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.lightTheme.colorScheme.surface,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(16),
                    topRight: const Radius.circular(16),
                    bottomLeft: Radius.circular(isPatient ? 16 : 4),
                    bottomRight: Radius.circular(isPatient ? 4 : 16),
                  ),
                  boxShadow: !isPatient
                      ? [
                          BoxShadow(
                            color: const Color(0x0F213244),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                  border: isPriority
                      ? Border.all(color: const Color(0xFFF59E0B), width: 2)
                      : null,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (type == 'image')
                      _buildImageAttachment()
                    else if (type == 'audio')
                      _buildAudioAttachment()
                    else if (type == 'document')
                      _buildDocumentAttachment()
                    else
                      Text(
                        message["content"] ?? "",
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: isPatient
                              ? Colors.white
                              : AppTheme.lightTheme.colorScheme.onSurface,
                          height: 1.5,
                        ),
                      ),
                    SizedBox(height: 0.5.h),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isPriority) ...[
                          CustomIconWidget(
                            iconName: 'priority_high',
                            color: isPatient
                                ? Colors.white.withValues(alpha: 0.7)
                                : const Color(0xFFF59E0B),
                            size: 14,
                          ),
                          SizedBox(width: 1.w),
                        ],
                        Text(
                          _formatTime(timestamp),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: isPatient
                                    ? Colors.white.withValues(alpha: 0.7)
                                    : AppTheme
                                          .lightTheme
                                          .colorScheme
                                          .onSurfaceVariant,
                                fontSize: 11,
                              ),
                        ),
                        if (isPatient) ...[
                          SizedBox(width: 1.w),
                          CustomIconWidget(
                            iconName: message["isRead"] == true
                                ? 'done_all'
                                : 'done',
                            color: message["isRead"] == true
                                ? const Color(0xFF53AD31)
                                : Colors.white.withValues(alpha: 0.7),
                            size: 14,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isPatient) SizedBox(width: 2.w),
          ],
        ),
      ),
    );
  }

  Widget _buildImageAttachment() {
    return Container(
      width: 60.w,
      height: 30.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.grey.shade200,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomIconWidget(
            iconName: 'image',
            color: AppTheme.lightTheme.colorScheme.primary,
            size: 48,
          ),
          SizedBox(height: 1.h),
          Text(
            "Photo médicale",
            style: TextStyle(
              color: AppTheme.lightTheme.colorScheme.onSurface,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioAttachment() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomIconWidget(
          iconName: 'play_arrow',
          color: isPatient
              ? Colors.white
              : AppTheme.lightTheme.colorScheme.primary,
          size: 32,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 4,
                decoration: BoxDecoration(
                  color:
                      (isPatient
                              ? Colors.white
                              : AppTheme.lightTheme.colorScheme.primary)
                          .withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: 0.4,
                  child: Container(
                    decoration: BoxDecoration(
                      color: isPatient
                          ? Colors.white
                          : AppTheme.lightTheme.colorScheme.primary,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 0.5.h),
              Text(
                "0:12",
                style: TextStyle(
                  color: isPatient
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDocumentAttachment() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color:
                (isPatient
                        ? Colors.white
                        : AppTheme.lightTheme.colorScheme.primary)
                    .withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: CustomIconWidget(
            iconName: 'insert_drive_file',
            color: isPatient
                ? Colors.white
                : AppTheme.lightTheme.colorScheme.primary,
            size: 24,
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Document médical",
                style: TextStyle(
                  color: isPatient
                      ? Colors.white
                      : AppTheme.lightTheme.colorScheme.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 0.5.h),
              Text(
                "PDF • 2.4 MB",
                style: TextStyle(
                  color: isPatient
                      ? Colors.white.withValues(alpha: 0.7)
                      : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return "${timestamp.day}/${timestamp.month} ${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";
    } else {
      return "${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}";
    }
  }
}
