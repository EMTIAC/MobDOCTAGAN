import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/appointment_bottom_sheet_widget.dart';
import './widgets/appointment_card_widget.dart';
import './widgets/calendar_view_widget.dart';
import './widgets/new_appointment_dialog_widget.dart';

/// Medical Agenda Screen
/// Provides comprehensive appointment management with calendar integration
class MedicalAgenda extends StatefulWidget {
  const MedicalAgenda({super.key});

  @override
  State<MedicalAgenda> createState() => _MedicalAgendaState();
}

class _MedicalAgendaState extends State<MedicalAgenda> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  bool _isCalendarView = true;
  bool _isRefreshing = false;

  // Mock appointments data
  final Map<DateTime, List<Map<String, dynamic>>> _appointments = {};

  @override
  void initState() {
    super.initState();
    _initializeAppointments();
  }

  void _initializeAppointments() {
    final now = DateTime.now();

    // Normalize dates to remove time component
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    final nextWeek = DateTime(now.year, now.month, now.day + 7);
    final nextMonth = DateTime(now.year, now.month + 1, now.day);

    _appointments[today] = [
      {
        'id': 1,
        'doctorName': 'Dr. Marie Dubois',
        'specialty': 'Cardiologue',
        'time': '09:00',
        'location': 'Clinique Médicale, 123 Rue de la Santé, 75013 Paris',
        'type': 'Consultation',
        'date': today,
        'doctorPhoto':
            'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        'doctorPhotoLabel':
            'Photo professionnelle d\'une femme médecin aux cheveux bruns courts portant une blouse blanche',
        'isVideoConsultation': false,
        'canJoinVideo': false,
        'preparationNotes': 'Apporter les résultats des analyses sanguines',
      },
      {
        'id': 2,
        'doctorName': 'Dr. Jean Martin',
        'specialty': 'Généraliste',
        'time': '14:30',
        'location': 'Cabinet Médical Martin, 45 Avenue des Champs, 75008 Paris',
        'type': 'Suivi',
        'date': today,
        'doctorPhoto':
            'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        'doctorPhotoLabel':
            'Photo professionnelle d\'un homme médecin aux cheveux gris portant une blouse blanche',
        'isVideoConsultation': true,
        'canJoinVideo': true,
        'preparationNotes':
            'Consultation vidéo - Préparer la liste des symptômes',
      },
    ];

    _appointments[tomorrow] = [
      {
        'id': 3,
        'doctorName': 'Dr. Sophie Laurent',
        'specialty': 'Dermatologue',
        'time': '10:00',
        'location':
            'Centre Dermatologique, 78 Boulevard Saint-Germain, 75006 Paris',
        'type': 'Consultation',
        'date': tomorrow,
        'doctorPhoto':
            'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        'doctorPhotoLabel':
            'Photo professionnelle d\'une femme médecin blonde portant une blouse blanche',
        'isVideoConsultation': false,
        'canJoinVideo': false,
        'preparationNotes': 'Examen de contrôle annuel',
      },
    ];

    _appointments[nextWeek] = [
      {
        'id': 4,
        'doctorName': 'Dr. Pierre Rousseau',
        'specialty': 'Orthopédiste',
        'time': '15:00',
        'location':
            'Hôpital Saint-Louis, 1 Avenue Claude Vellefaux, 75010 Paris',
        'type': 'Urgence',
        'date': nextWeek,
        'doctorPhoto':
            'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        'doctorPhotoLabel':
            'Photo professionnelle d\'un homme médecin aux cheveux noirs portant une blouse blanche',
        'isVideoConsultation': false,
        'canJoinVideo': false,
        'preparationNotes': 'Consultation urgente pour douleur au genou',
      },
    ];

    _appointments[nextMonth] = [
      {
        'id': 5,
        'doctorName': 'Dr. Claire Moreau',
        'specialty': 'Ophtalmologue',
        'time': '11:30',
        'location': 'Cabinet d\'Ophtalmologie, 56 Rue de Rivoli, 75004 Paris',
        'type': 'Suivi',
        'date': nextMonth,
        'doctorPhoto':
            'https://cdn.pixabay.com/photo/2015/03/04/22/35/avatar-659652_640.png',
        'doctorPhotoLabel':
            'Photo professionnelle d\'une femme médecin aux cheveux roux portant une blouse blanche',
        'isVideoConsultation': false,
        'canJoinVideo': false,
        'preparationNotes': 'Contrôle de la vue annuel',
      },
    ];
  }

  List<Map<String, dynamic>> _getUpcomingAppointments() {
    final now = DateTime.now();
    final List<Map<String, dynamic>> upcoming = [];

    _appointments.forEach((date, appointments) {
      if (date.isAfter(now) ||
          date.isAtSameMomentAs(DateTime(now.year, now.month, now.day))) {
        upcoming.addAll(appointments);
      }
    });

    upcoming.sort((a, b) {
      final dateA = a['date'] as DateTime;
      final dateB = b['date'] as DateTime;
      return dateA.compareTo(dateB);
    });

    return upcoming;
  }

  void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    setState(() {
      _selectedDay = selectedDay;
      _focusedDay = focusedDay;
    });

    final normalizedDay = DateTime(
      selectedDay.year,
      selectedDay.month,
      selectedDay.day,
    );
    final dayAppointments = _appointments[normalizedDay] ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AppointmentBottomSheetWidget(
        selectedDate: selectedDay,
        appointments: dayAppointments,
        onReschedule: _handleReschedule,
        onCancel: _handleCancel,
        onAddNotes: _handleAddNotes,
        onDirections: _handleDirections,
      ),
    );
  }

  void _handleReschedule(Map<String, dynamic> appointment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reporter le rendez-vous avec ${appointment['doctorName']}',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _handleCancel(Map<String, dynamic> appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Annuler le rendez-vous',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir annuler ce rendez-vous avec ${appointment['doctorName']} ?',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Non', style: GoogleFonts.inter(fontSize: 14.sp)),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                final date = appointment['date'] as DateTime;
                final normalizedDate = DateTime(
                  date.year,
                  date.month,
                  date.day,
                );
                _appointments[normalizedDate]?.removeWhere(
                  (a) => a['id'] == appointment['id'],
                );
                if (_appointments[normalizedDate]?.isEmpty ?? false) {
                  _appointments.remove(normalizedDate);
                }
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Rendez-vous annulé',
                    style: GoogleFonts.inter(fontSize: 14.sp),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorLight,
            ),
            child: Text(
              'Oui, annuler',
              style: GoogleFonts.inter(fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _handleAddNotes(Map<String, dynamic> appointment) {
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Ajouter des notes',
          style: GoogleFonts.inter(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: TextField(
          controller: notesController,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Entrez vos notes pour ce rendez-vous...',
            hintStyle: GoogleFonts.inter(fontSize: 14.sp),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler', style: GoogleFonts.inter(fontSize: 14.sp)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Notes ajoutées',
                    style: GoogleFonts.inter(fontSize: 14.sp),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Enregistrer',
              style: GoogleFonts.inter(fontSize: 14.sp),
            ),
          ),
        ],
      ),
    );
  }

  void _handleDirections(Map<String, dynamic> appointment) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Ouvrir l\'itinéraire vers ${appointment['location']}',
          style: GoogleFonts.inter(fontSize: 14.sp),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleRefresh() async {
    setState(() => _isRefreshing = true);

    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isRefreshing = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Agenda synchronisé',
            style: GoogleFonts.inter(fontSize: 14.sp),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  void _showNewAppointmentDialog() {
    showDialog(
      context: context,
      builder: (context) => NewAppointmentDialogWidget(
        onAppointmentCreated: (appointment) {
          setState(() {
            final date = appointment['date'] as DateTime;
            final normalizedDate = DateTime(date.year, date.month, date.day);

            if (_appointments[normalizedDate] == null) {
              _appointments[normalizedDate] = [];
            }
            _appointments[normalizedDate]!.add(appointment);
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Rendez-vous créé avec succès',
                style: GoogleFonts.inter(fontSize: 14.sp),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: CustomAppBar(
        title: 'Agenda médical',
        variant: AppBarVariant.standard,
        actions: [
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Rechercher un rendez-vous',
                    style: GoogleFonts.inter(fontSize: 14.sp),
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: CustomIconWidget(
              iconName: 'search',
              color: AppTheme.textPrimaryLight,
              size: 24,
            ),
            tooltip: 'Rechercher',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(
                          value: true,
                          label: Text(
                            'Calendrier',
                            style: GoogleFonts.inter(fontSize: 13.sp),
                          ),
                          icon: CustomIconWidget(
                            iconName: 'calendar_month',
                            color: _isCalendarView
                                ? Colors.white
                                : AppTheme.primaryLight,
                            size: 20,
                          ),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text(
                            'Liste',
                            style: GoogleFonts.inter(fontSize: 13.sp),
                          ),
                          icon: CustomIconWidget(
                            iconName: 'list',
                            color: !_isCalendarView
                                ? Colors.white
                                : AppTheme.primaryLight,
                            size: 20,
                          ),
                        ),
                      ],
                      selected: {_isCalendarView},
                      onSelectionChanged: (Set<bool> newSelection) {
                        setState(() => _isCalendarView = newSelection.first);
                      },
                      style: ButtonStyle(
                        backgroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.selected)) {
                            return AppTheme.primaryLight;
                          }
                          return AppTheme.surfaceLight;
                        }),
                        foregroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.selected)) {
                            return Colors.white;
                          }
                          return AppTheme.primaryLight;
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _isCalendarView ? _buildCalendarView() : _buildListView(),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showNewAppointmentDialog,
        icon: CustomIconWidget(iconName: 'add', color: Colors.white, size: 24),
        label: Text(
          'Nouveau',
          style: GoogleFonts.inter(
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentItem: BottomNavItem.home,
        onItemTapped: (item) {
          if (item == BottomNavItem.home) {
            Navigator.pushReplacementNamed(context, '/home-dashboard');
          }
        },
      ),
    );
  }

  Widget _buildCalendarView() {
    return SingleChildScrollView(
      child: Column(
        children: [
          CalendarViewWidget(
            focusedDay: _focusedDay,
            selectedDay: _selectedDay,
            appointments: _appointments,
            onDaySelected: _onDaySelected,
            onPageChanged: (focusedDay) {
              setState(() => _focusedDay = focusedDay);
            },
          ),
          SizedBox(height: 2.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Row(
              children: [
                Text(
                  'Prochains rendez-vous',
                  style: GoogleFonts.inter(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimaryLight,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 1.h),
          ..._getUpcomingAppointments().take(3).map((appointment) {
            return AppointmentCardWidget(
              appointment: appointment,
              onReschedule: () => _handleReschedule(appointment),
              onCancel: () => _handleCancel(appointment),
              onAddNotes: () => _handleAddNotes(appointment),
              onDirections: () => _handleDirections(appointment),
            );
          }),
          SizedBox(height: 10.h),
        ],
      ),
    );
  }

  Widget _buildListView() {
    final upcomingAppointments = _getUpcomingAppointments();

    if (upcomingAppointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'event_busy',
              color: AppTheme.textSecondaryLight,
              size: 64,
            ),
            SizedBox(height: 2.h),
            Text(
              'Aucun rendez-vous à venir',
              style: GoogleFonts.inter(
                fontSize: 16.sp,
                fontWeight: FontWeight.w500,
                color: AppTheme.textSecondaryLight,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.only(top: 1.h, bottom: 10.h),
      itemCount: upcomingAppointments.length,
      itemBuilder: (context, index) {
        final appointment = upcomingAppointments[index];
        return AppointmentCardWidget(
          appointment: appointment,
          onReschedule: () => _handleReschedule(appointment),
          onCancel: () => _handleCancel(appointment),
          onAddNotes: () => _handleAddNotes(appointment),
          onDirections: () => _handleDirections(appointment),
        );
      },
    );
  }
}
