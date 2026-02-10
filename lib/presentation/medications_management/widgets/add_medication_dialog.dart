import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../core/app_export.dart';

/// Add Medication Dialog
/// Allows users to add new medication with barcode scanner and manual entry options
class AddMedicationDialog extends StatefulWidget {
  const AddMedicationDialog({super.key});

  @override
  State<AddMedicationDialog> createState() => _AddMedicationDialogState();
}

class _AddMedicationDialogState extends State<AddMedicationDialog> {
  final _formKey = GlobalKey<FormState>();
  final _medicationNameController = TextEditingController();
  final _dosageController = TextEditingController();
  final _frequencyController = TextEditingController();
  final _quantityController = TextEditingController();

  String _selectedFrequency = 'Quotidien';
  final List<String> _frequencyOptions = [
    'Quotidien',
    'Deux fois par jour',
    'Trois fois par jour',
    'Hebdomadaire',
    'Au besoin',
  ];

  @override
  void dispose() {
    _medicationNameController.dispose();
    _dosageController.dispose();
    _frequencyController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _handleBarcodeScan() {
    // Simulate barcode scan
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Scanner de code-barres en cours...',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleSave() {
    if (_formKey.currentState!.validate()) {
      // Return medication data
      Navigator.pop(context, {
        'name': _medicationNameController.text,
        'dosage': _dosageController.text,
        'frequency': _selectedFrequency,
        'quantity': int.parse(_quantityController.text),
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: BoxConstraints(maxHeight: 80.h),
        padding: EdgeInsets.all(5.w),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Nouveau médicament',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF213244),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      color: const Color(0xFF7A8590),
                    ),
                  ],
                ),
                SizedBox(height: 2.h),

                // Barcode scan button
                OutlinedButton.icon(
                  onPressed: _handleBarcodeScan,
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Scanner le code-barres'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2072B8),
                    side: const BorderSide(color: Color(0xFF2072B8)),
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),

                // Divider with text
                Row(
                  children: [
                    const Expanded(child: Divider(color: Color(0xFF7A8590))),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: Text(
                        'ou saisir manuellement',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: const Color(0xFF7A8590),
                        ),
                      ),
                    ),
                    const Expanded(child: Divider(color: Color(0xFF7A8590))),
                  ],
                ),
                SizedBox(height: 2.h),

                // Medication name
                Text(
                  'Nom du médicament',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF213244),
                  ),
                ),
                SizedBox(height: 1.h),
                TextFormField(
                  controller: _medicationNameController,
                  decoration: InputDecoration(
                    hintText: 'Ex: Paracétamol',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Champ obligatoire' : null,
                ),
                SizedBox(height: 2.h),

                // Dosage
                Text(
                  'Dosage',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF213244),
                  ),
                ),
                SizedBox(height: 1.h),
                TextFormField(
                  controller: _dosageController,
                  decoration: InputDecoration(
                    hintText: 'Ex: 500mg',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                  ),
                  validator: (value) =>
                      value?.isEmpty ?? true ? 'Champ obligatoire' : null,
                ),
                SizedBox(height: 2.h),

                // Frequency
                Text(
                  'Fréquence',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF213244),
                  ),
                ),
                SizedBox(height: 1.h),
                DropdownButtonFormField<String>(
                  value: _selectedFrequency,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                  ),
                  items: _frequencyOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    setState(() {
                      _selectedFrequency = newValue!;
                    });
                  },
                ),
                SizedBox(height: 2.h),

                // Quantity
                Text(
                  'Quantité',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: const Color(0xFF213244),
                  ),
                ),
                SizedBox(height: 1.h),
                TextFormField(
                  controller: _quantityController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    hintText: 'Ex: 30',
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 2.h,
                    ),
                  ),
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Champ obligatoire';
                    if (int.tryParse(value!) == null) return 'Nombre invalide';
                    return null;
                  },
                ),
                SizedBox(height: 3.h),

                // Save button
                ElevatedButton(
                  onPressed: _handleSave,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2072B8),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 2.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Ajouter le médicament',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
