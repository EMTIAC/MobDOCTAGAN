import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import './widgets/new_treatment_sheet.dart';
import './widgets/treatment_calendar_view.dart';
import './widgets/treatment_entry_card.dart';

/// Treatment Journal Screen - Comprehensive medical treatment tracking
/// Enables patients to monitor treatments, medications, and progress with timeline/calendar views
class TreatmentJournal extends StatefulWidget {
  const TreatmentJournal({super.key});

  @override
  State<TreatmentJournal> createState() => _TreatmentJournalState();
}

class _TreatmentJournalState extends State<TreatmentJournal>
    with SingleTickerProviderStateMixin {
  // View mode toggle
  bool _isCalendarView = false;

  // Search and filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  DateTimeRange? _dateFilter;

  // Refresh indicator
  bool _isRefreshing = false;

  // Mock treatment data
  final List<Map<String, dynamic>> _treatments = [
    {
      "id": 1,
      "medicationName": "Amoxicilline",
      "dosage": "500mg",
      "frequency": "3 fois par jour",
      "timing": ["08:00", "14:00", "20:00"],
      "date": DateTime.now(),
      "completed": [true, true, false],
      "notes": "Prendre avec de la nourriture",
      "symptoms": "Légère amélioration de la toux",
      "progress": 67,
    },
    {
      "id": 2,
      "medicationName": "Paracétamol",
      "dosage": "1000mg",
      "frequency": "2 fois par jour",
      "timing": ["09:00", "21:00"],
      "date": DateTime.now().subtract(const Duration(days: 1)),
      "completed": [true, true],
      "notes": "En cas de fièvre",
      "symptoms": "Fièvre réduite à 37.2°C",
      "progress": 100,
    },
    {
      "id": 3,
      "medicationName": "Vitamine D",
      "dosage": "2000 UI",
      "frequency": "1 fois par jour",
      "timing": ["08:00"],
      "date": DateTime.now().subtract(const Duration(days: 2)),
      "completed": [true],
      "notes": "Supplément quotidien",
      "symptoms": "Énergie améliorée",
      "progress": 100,
    },
    {
      "id": 4,
      "medicationName": "Ibuprofène",
      "dosage": "400mg",
      "frequency": "3 fois par jour",
      "timing": ["08:00", "14:00", "20:00"],
      "date": DateTime.now().subtract(const Duration(days: 3)),
      "completed": [true, false, true],
      "notes": "Pour douleur articulaire",
      "symptoms": "Douleur réduite",
      "progress": 67,
    },
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // Filter treatments based on search and date
  List<Map<String, dynamic>> get _filteredTreatments {
    return _treatments.where((treatment) {
      // Search filter
      final matchesSearch =
          _searchQuery.isEmpty ||
          (treatment["medicationName"] as String).toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      // Date filter
      final matchesDate =
          _dateFilter == null ||
          ((treatment["date"] as DateTime).isAfter(_dateFilter!.start) &&
              (treatment["date"] as DateTime).isBefore(
                _dateFilter!.end.add(const Duration(days: 1)),
              ));

      return matchesSearch && matchesDate;
    }).toList();
  }

  // Group treatments by date
  Map<String, List<Map<String, dynamic>>> get _groupedTreatments {
    final Map<String, List<Map<String, dynamic>>> grouped = {};

    for (var treatment in _filteredTreatments) {
      final date = treatment["date"] as DateTime;
      final dateKey = DateFormat('yyyy-MM-dd').format(date);

      grouped[dateKey] = grouped[dateKey] ?? [];
      grouped[dateKey]!.add(treatment);
    }

    return grouped;
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    // Simulate sync with healthcare provider systems
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() => _isRefreshing = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Traitements synchronisés',
            style: Theme.of(context).snackBarTheme.contentTextStyle,
          ),
          backgroundColor: const Color(0xFF53AD31),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showNewTreatmentSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => NewTreatmentSheet(
        onSave: (treatmentData) {
          setState(() {
            _treatments.insert(0, {
              "id": _treatments.length + 1,
              ...treatmentData,
              "date": DateTime.now(),
            });
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Traitement ajouté avec succès',
                style: Theme.of(context).snackBarTheme.contentTextStyle,
              ),
              backgroundColor: const Color(0xFF53AD31),
            ),
          );
        },
      ),
    );
  }

  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Rechercher un traitement',
          style: Theme.of(context).dialogTheme.titleTextStyle,
        ),
        content: TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: 'Nom du médicament',
            prefixIcon: CustomIconWidget(
              iconName: 'search',
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              size: 24,
            ),
          ),
          onChanged: (value) {
            setState(() => _searchQuery = value);
          },
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
              });
              Navigator.pop(context);
            },
            child: const Text('Effacer'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  void _showDateFilterDialog() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _dateFilter,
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
    );

    if (picked != null) {
      setState(() => _dateFilter = picked);
    }
  }

  void _handleTreatmentEdit(Map<String, dynamic> treatment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Modification de ${treatment["medicationName"]}',
          style: Theme.of(context).snackBarTheme.contentTextStyle,
        ),
      ),
    );
  }

  void _handleTreatmentDelete(Map<String, dynamic> treatment) {
    setState(() {
      _treatments.removeWhere((t) => t["id"] == treatment["id"]);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Traitement supprimé',
          style: Theme.of(context).snackBarTheme.contentTextStyle,
        ),
        action: SnackBarAction(
          label: 'Annuler',
          onPressed: () {
            setState(() {
              _treatments.add(treatment);
              _treatments.sort(
                (a, b) =>
                    (b["date"] as DateTime).compareTo(a["date"] as DateTime),
              );
            });
          },
        ),
      ),
    );
  }

  void _handleTreatmentComplete(Map<String, dynamic> treatment) {
    setState(() {
      final index = _treatments.indexWhere((t) => t["id"] == treatment["id"]);
      if (index != -1) {
        _treatments[index]["progress"] = 100;
        _treatments[index]["completed"] = List.filled(
          (_treatments[index]["timing"] as List).length,
          true,
        );
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Traitement marqué comme terminé',
          style: Theme.of(context).snackBarTheme.contentTextStyle,
        ),
        backgroundColor: const Color(0xFF53AD31),
      ),
    );
  }

  void _handleAddNotes(Map<String, dynamic> treatment) {
    final TextEditingController notesController = TextEditingController(
      text: treatment["symptoms"] as String? ?? '',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Ajouter des notes',
          style: Theme.of(context).dialogTheme.titleTextStyle,
        ),
        content: TextField(
          controller: notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Symptômes, effets secondaires, observations...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                final index = _treatments.indexWhere(
                  (t) => t["id"] == treatment["id"],
                );
                if (index != -1) {
                  _treatments[index]["symptoms"] = notesController.text;
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Notes enregistrées',
                    style: Theme.of(context).snackBarTheme.contentTextStyle,
                  ),
                  backgroundColor: const Color(0xFF53AD31),
                ),
              );
            },
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Journal de traitements',
        variant: AppBarVariant.standard,
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: _isCalendarView ? 'view_list' : 'calendar_today',
              color: Theme.of(context).colorScheme.onSurface,
              size: 24,
            ),
            onPressed: () {
              setState(() => _isCalendarView = !_isCalendarView);
            },
            tooltip: _isCalendarView ? 'Vue chronologique' : 'Vue calendrier',
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'search',
              color: Theme.of(context).colorScheme.onSurface,
              size: 24,
            ),
            onPressed: _showSearchDialog,
            tooltip: 'Rechercher',
          ),
          IconButton(
            icon: CustomIconWidget(
              iconName: 'filter_list',
              color: _dateFilter != null
                  ? const Color(0xFF2072B8)
                  : Theme.of(context).colorScheme.onSurface,
              size: 24,
            ),
            onPressed: _showDateFilterDialog,
            tooltip: 'Filtrer par date',
          ),
        ],
      ),
      body: _isCalendarView
          ? TreatmentCalendarView(
              treatments: _treatments,
              onTreatmentTap: (treatment) {
                setState(() => _isCalendarView = false);
              },
            )
          : _buildTimelineView(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewTreatmentSheet,
        icon: CustomIconWidget(iconName: 'add', color: Colors.white, size: 24),
        label: Text(
          'Nouveau traitement',
          style: Theme.of(
            context,
          ).textTheme.labelLarge?.copyWith(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF53AD31),
      ),
      bottomNavigationBar: const CustomBottomBar(
        currentItem: BottomNavItem.home,
      ),
    );
  }

  Widget _buildTimelineView() {
    if (_filteredTreatments.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _handleRefresh,
      color: const Color(0xFF2072B8),
      child: ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        itemCount: _groupedTreatments.length,
        itemBuilder: (context, index) {
          final dateKey = _groupedTreatments.keys.elementAt(index);
          final treatments = _groupedTreatments[dateKey]!;
          final date = DateTime.parse(dateKey);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDateHeader(date),
              SizedBox(height: 1.h),
              ...treatments.map(
                (treatment) => Padding(
                  padding: EdgeInsets.only(bottom: 2.h),
                  child: TreatmentEntryCard(
                    treatment: treatment,
                    onEdit: () => _handleTreatmentEdit(treatment),
                    onDelete: () => _handleTreatmentDelete(treatment),
                    onComplete: () => _handleTreatmentComplete(treatment),
                    onAddNotes: () => _handleAddNotes(treatment),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildDateHeader(DateTime date) {
    final now = DateTime.now();
    final isToday =
        date.year == now.year && date.month == now.month && date.day == now.day;
    final isYesterday =
        date.year == now.year &&
        date.month == now.month &&
        date.day == now.day - 1;

    String dateText;
    if (isToday) {
      dateText = "Aujourd'hui";
    } else if (isYesterday) {
      dateText = "Hier";
    } else {
      dateText = DateFormat('EEEE d MMMM yyyy', 'fr_FR').format(date);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          CustomIconWidget(
            iconName: 'calendar_today',
            color: const Color(0xFF2072B8),
            size: 20,
          ),
          SizedBox(width: 2.w),
          Text(
            dateText,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF213244),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'medical_services',
              color: const Color(0xFF7A8590),
              size: 80,
            ),
            SizedBox(height: 3.h),
            Text(
              'Aucun traitement enregistré',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: const Color(0xFF213244),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 1.h),
            Text(
              'Commencez à suivre vos traitements en ajoutant votre premier médicament',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: const Color(0xFF7A8590)),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 4.h),
            ElevatedButton.icon(
              onPressed: _showNewTreatmentSheet,
              icon: CustomIconWidget(
                iconName: 'add',
                color: Colors.white,
                size: 24,
              ),
              label: const Text('Ajouter un traitement'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF53AD31),
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
