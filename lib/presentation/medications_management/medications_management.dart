import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/add_medication_dialog.dart';
import './widgets/medication_card_widget.dart';
import 'widgets/add_medication_dialog.dart';
import 'widgets/medication_card_widget.dart';

/// Medications Management Screen
/// Comprehensive prescription tracking and medication adherence monitoring
class MedicationsManagement extends StatefulWidget {
  const MedicationsManagement({super.key});

  @override
  State<MedicationsManagement> createState() => _MedicationsManagementState();
}

class _MedicationsManagementState extends State<MedicationsManagement> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedFilter = 'Tous';
  final List<String> _filterOptions = [
    'Tous',
    'Actifs',
    'À renouveler',
    'En pause',
  ];

  // Mock medication data
  List<Map<String, dynamic>> _medications = [
    {
      'id': '1',
      'name': 'Paracétamol',
      'dosage': '500mg',
      'frequency': '3 fois par jour',
      'remaining': 25,
      'nextDose': 'Dans 2h',
      'adherence': 95.0,
      'identifier': 'PA',
    },
    {
      'id': '2',
      'name': 'Ibuprofène',
      'dosage': '400mg',
      'frequency': '2 fois par jour',
      'remaining': 8,
      'nextDose': 'Dans 5h',
      'adherence': 88.0,
      'identifier': 'IB',
    },
    {
      'id': '3',
      'name': 'Amoxicilline',
      'dosage': '1g',
      'frequency': '2 fois par jour',
      'remaining': 14,
      'nextDose': 'Demain 9h',
      'adherence': 100.0,
      'identifier': 'AM',
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showAddMedicationDialog() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AddMedicationDialog(),
    );

    if (result != null) {
      setState(() {
        _medications.add({
          'id': DateTime.now().toString(),
          'name': result['name'],
          'dosage': result['dosage'],
          'frequency': result['frequency'],
          'remaining': result['quantity'],
          'nextDose': 'Aujourd\'hui',
          'adherence': 100.0,
          'identifier': result['name'].substring(0, 2).toUpperCase(),
        });
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Médicament ajouté avec succès',
              style: GoogleFonts.inter(fontSize: 14),
            ),
            backgroundColor: const Color(0xFF53AD31),
          ),
        );
      }
    }
  }

  void _handleTakeNow(String medicationId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Dose enregistrée',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF53AD31),
      ),
    );
  }

  void _handleSkipDose(String medicationId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Dose sautée', style: GoogleFonts.inter(fontSize: 14)),
        backgroundColor: const Color(0xFFEF4444),
      ),
    );
  }

  void _handleAddNotes(String medicationId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Ajouter une note',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF213244),
          ),
        ),
        content: TextField(
          decoration: InputDecoration(
            hintText: 'Saisir une note...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.inter(color: const Color(0xFF7A8590)),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Note enregistrée',
                    style: GoogleFonts.inter(fontSize: 14),
                  ),
                  backgroundColor: const Color(0xFF2072B8),
                ),
              );
            },
            child: Text(
              'Enregistrer',
              style: GoogleFonts.inter(color: const Color(0xFF2072B8)),
            ),
          ),
        ],
      ),
    );
  }

  void _handleRefillRequest(String medicationId) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Demande de renouvellement envoyée',
          style: GoogleFonts.inter(fontSize: 14),
        ),
        backgroundColor: const Color(0xFF2072B8),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Médicaments',
          style: GoogleFonts.inter(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF213244),
          ),
        ),
        actions: [
          IconButton(
            onPressed: () {
              // Show search functionality
            },
            icon: const Icon(Icons.search),
            color: const Color(0xFF213244),
          ),
          IconButton(
            onPressed: () {
              // Show filter options
              _showFilterDialog();
            },
            icon: const Icon(Icons.filter_list),
            color: const Color(0xFF213244),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.delayed(const Duration(seconds: 1));
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Synchronisé avec succès',
                  style: GoogleFonts.inter(fontSize: 14),
                ),
                backgroundColor: const Color(0xFF53AD31),
              ),
            );
          }
        },
        child: ListView.builder(
          padding: EdgeInsets.symmetric(vertical: 2.h),
          itemCount: _medications.length,
          itemBuilder: (context, index) {
            final medication = _medications[index];
            return MedicationCardWidget(
              medicationName: medication['name'],
              dosageStrength: medication['dosage'],
              frequency: medication['frequency'],
              remainingQuantity: medication['remaining'],
              nextDoseTime: medication['nextDose'],
              adherencePercentage: medication['adherence'],
              pillIdentifier: medication['identifier'],
              onTakeNow: () => _handleTakeNow(medication['id']),
              onSkipDose: () => _handleSkipDose(medication['id']),
              onAddNotes: () => _handleAddNotes(medication['id']),
              onRefillRequest: () => _handleRefillRequest(medication['id']),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMedicationDialog,
        backgroundColor: const Color(0xFF2072B8),
        icon: const Icon(Icons.add),
        label: Text(
          'Ajouter',
          style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Filtrer par',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF213244),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: _filterOptions.map((option) {
            return RadioListTile<String>(
              title: Text(option),
              value: option,
              groupValue: _selectedFilter,
              onChanged: (value) {
                setState(() {
                  _selectedFilter = value!;
                });
                Navigator.pop(context);
              },
              activeColor: const Color(0xFF2072B8),
            );
          }).toList(),
        ),
      ),
    );
  }
}
