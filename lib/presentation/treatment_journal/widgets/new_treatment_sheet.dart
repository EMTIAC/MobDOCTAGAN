import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Bottom sheet for adding new treatment entries
class NewTreatmentSheet extends StatefulWidget {
  final Function(Map<String, dynamic>) onSave;

  const NewTreatmentSheet({super.key, required this.onSave});

  @override
  State<NewTreatmentSheet> createState() => _NewTreatmentSheetState();
}

class _NewTreatmentSheetState extends State<NewTreatmentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _medicationController = TextEditingController();
  final _dosageController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedFrequency = '1 fois par jour';
  final List<String> _frequencies = [
    '1 fois par jour',
    '2 fois par jour',
    '3 fois par jour',
    '4 fois par jour',
    'Toutes les 4 heures',
    'Toutes les 6 heures',
    'Toutes les 8 heures',
    'Toutes les 12 heures',
  ];

  List<String> _selectedTimes = ['08:00'];

  @override
  void dispose() {
    _medicationController.dispose();
    _dosageController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _addTimeSlot() {
    showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: const Color(0xFF2072B8)),
          ),
          child: child!,
        );
      },
    ).then((time) {
      if (time != null) {
        final timeString =
            '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
        if (!_selectedTimes.contains(timeString)) {
          setState(() {
            _selectedTimes.add(timeString);
            _selectedTimes.sort();
          });
        }
      }
    });
  }

  void _removeTimeSlot(String time) {
    if (_selectedTimes.length > 1) {
      setState(() {
        _selectedTimes.remove(time);
      });
    }
  }

  void _saveTreatment() {
    if (_formKey.currentState!.validate()) {
      final treatmentData = {
        "medicationName": _medicationController.text,
        "dosage": _dosageController.text,
        "frequency": _selectedFrequency,
        "timing": _selectedTimes,
        "completed": List.filled(_selectedTimes.length, false),
        "notes": _notesController.text,
        "symptoms": "",
        "progress": 0,
      };

      widget.onSave(treatmentData);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8EDF3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),

                  // Title
                  Text(
                    'Nouveau traitement',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF213244),
                    ),
                  ),
                  SizedBox(height: 3.h),

                  // Medication name
                  TextFormField(
                    controller: _medicationController,
                    decoration: InputDecoration(
                      labelText: 'Nom du médicament',
                      hintText: 'Ex: Amoxicilline',
                      prefixIcon: CustomIconWidget(
                        iconName: 'medical_services',
                        color: const Color(0xFF2072B8),
                        size: 24,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le nom du médicament';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 2.h),

                  // Dosage
                  TextFormField(
                    controller: _dosageController,
                    decoration: InputDecoration(
                      labelText: 'Dosage',
                      hintText: 'Ex: 500mg',
                      prefixIcon: CustomIconWidget(
                        iconName: 'science',
                        color: const Color(0xFF2072B8),
                        size: 24,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer le dosage';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 2.h),

                  // Frequency picker
                  DropdownButtonFormField<String>(
                    value: _selectedFrequency,
                    decoration: InputDecoration(
                      labelText: 'Fréquence',
                      prefixIcon: CustomIconWidget(
                        iconName: 'schedule',
                        color: const Color(0xFF2072B8),
                        size: 24,
                      ),
                    ),
                    items: _frequencies.map((frequency) {
                      return DropdownMenuItem(
                        value: frequency,
                        child: Text(frequency),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedFrequency = value!;
                      });
                    },
                  ),
                  SizedBox(height: 2.h),

                  // Time slots
                  Text(
                    'Horaires de prise',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: const Color(0xFF213244),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Wrap(
                    spacing: 2.w,
                    runSpacing: 1.h,
                    children: [
                      ..._selectedTimes.map(
                        (time) => Chip(
                          label: Text(time),
                          deleteIcon: CustomIconWidget(
                            iconName: 'close',
                            color: const Color(0xFF7A8590),
                            size: 18,
                          ),
                          onDeleted: () => _removeTimeSlot(time),
                          backgroundColor: const Color(
                            0xFF2072B8,
                          ).withValues(alpha: 0.1),
                        ),
                      ),
                      ActionChip(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CustomIconWidget(
                              iconName: 'add',
                              color: const Color(0xFF2072B8),
                              size: 18,
                            ),
                            SizedBox(width: 1.w),
                            const Text('Ajouter'),
                          ],
                        ),
                        onPressed: _addTimeSlot,
                        backgroundColor: const Color(0xFFF8FAFC),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),

                  // Notes
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      labelText: 'Notes (optionnel)',
                      hintText: 'Instructions particulières...',
                      prefixIcon: Padding(
                        padding: EdgeInsets.only(bottom: 8.h),
                        child: CustomIconWidget(
                          iconName: 'note',
                          color: const Color(0xFF2072B8),
                          size: 24,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 3.h),

                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Annuler'),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _saveTreatment,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF53AD31),
                          ),
                          child: const Text('Enregistrer'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 2.h),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
