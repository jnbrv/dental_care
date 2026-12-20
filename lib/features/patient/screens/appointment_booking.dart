import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../data/models/appointment.dart';
import '../../../data/models/user.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/appointment_repository.dart';

import '../../../data/models/dental_services.dart';
import '../../../data/repositories/service_repository.dart';
import '../../../shared/widgets/app_alert.dart';
import '../widgets/patient_header.dart';

class AppointmentBookingScreen extends StatefulWidget {
  final ValueChanged<int> onNavigate;
  final VoidCallback onSignOut;

  const AppointmentBookingScreen({
    super.key,
    required this.onNavigate,
    required this.onSignOut,
  });

  @override
  State<AppointmentBookingScreen> createState() =>
      _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final ServiceRepository _serviceRepository = ServiceRepository();
  final AppointmentRepository _appointmentRepository = AppointmentRepository();
  final AuthRepository _authRepository = AuthRepository();

  bool _isSubmitting = false;
  int _currentStep = 0;

  final Set<String> _selectedServiceIds = {};

  DateTime _displayedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

  DateTime? _selectedDate;
  String? _selectedTime;

  static const Color teal = Color(0xFF087E8B);
  static const Color darkTeal = Color(0xFF164B52);

  static const List<String> _availableTimes = [
    '08:00 AM',
    '10:00 AM',
    '12:00 PM',
    '02:00 PM',
    '04:00 PM',
  ];

  void _nextStep() {
    if (_currentStep == 0 && _selectedServiceIds.isEmpty) {
      return;
    }

    if (_currentStep == 1 && (_selectedDate == null || _selectedTime == null)) {
      return;
    }

    if (_currentStep < 2) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    } else {
      Navigator.maybePop(context);
    }
  }

  void _toggleService(String serviceId) {
    setState(() {
      if (_selectedServiceIds.contains(serviceId)) {
        _selectedServiceIds.remove(serviceId);
      } else {
        _selectedServiceIds.add(serviceId);
      }
    });
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = date;
      _selectedTime = null;
    });
  }

  void _changeMonth(int difference) {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + difference,
      );
    });
  }

  bool get _canContinue {
    if (_currentStep == 0) {
      return _selectedServiceIds.isNotEmpty;
    }

    if (_currentStep == 1) {
      return _selectedDate != null && _selectedTime != null;
    }

    return true;
  }

  Future<void> _submitBooking(List<DentalService> selectedServices) async {
    if (_selectedDate == null || _selectedTime == null) {
      AppAlert.feature(
        context,
        title: 'Incomplete appointment',
        message: 'Please select an appointment date and time.',
      );
      return;
    }

    if (selectedServices.isEmpty) {
      AppAlert.feature(
        context,
        title: 'No services selected',
        message: 'Please select at least one dental service.',
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      AppAlert.feature(
        context,
        title: 'Sign in required',
        message: 'Please sign in again before booking.',
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    // The patient's name and mobile number live in their Firestore profile,
    // not in the Firebase Auth user (which has no phone number and no display
    // name for email sign-ups). Read the saved profile so Reception Staff get
    // real contact details.
    UserModel? profile;

    try {
      profile = await _authRepository.getUserProfile(user.uid);
    } catch (_) {
      profile = null;
    }

    if (!mounted) return;

    if (profile == null) {
      setState(() {
        _isSubmitting = false;
      });

      AppAlert.feature(
        context,
        title: 'Could not load your profile',
        message: 'Please check your connection and try again.',
      );
      return;
    }

    if (profile.mobileNumber.trim().isEmpty) {
      setState(() {
        _isSubmitting = false;
      });

      AppAlert.feature(
        context,
        title: 'Add your mobile number',
        message:
            'The clinic needs a mobile number to contact you. '
            'Please add it in your profile, then book again.',
      );
      widget.onNavigate(4);
      return;
    }

    final appointment = AppointmentModel(
      id: '',
      patientId: user.uid,
      patientName: profile.fullName.isEmpty ? 'Patient' : profile.fullName,
      patientEmail: profile.email.isEmpty ? (user.email ?? '') : profile.email,
      patientMobileNumber: profile.mobileNumber.trim(),
      serviceIds: selectedServices.map((service) => service.id).toList(),
      serviceNames: selectedServices.map((service) => service.name).toList(),
      serviceDurations: selectedServices
          .map((service) => service.duration)
          .toList(),
      appointmentDate: _selectedDate!,
      appointmentTime: _selectedTime!,
      status: AppointmentStatus.pending,
      staffNote: '',
    );

    try {
      await _appointmentRepository.bookAppointment(appointment);

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF00BC9B),
                  size: 55,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Appointment submitted!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF13313C),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Your appointment request has been sent to the clinic. '
                  'Please wait for confirmation.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF405B65),
                    height: 1.5,
                  ),
                ),
              ],
            ),
          );
        },
      );

      // Automatically close the success dialog after four seconds.
      Future.delayed(const Duration(seconds: 4), () {
        if (!mounted) return;

        Navigator.of(context, rootNavigator: true).pop();

        widget.onNavigate(2);
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      AppAlert.feature(
        context,
        title: 'Booking unsuccessful',
        message: error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DentalService>>(
      stream: _serviceRepository.getActiveServices(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const PatientHeader(),
              const SizedBox(height: 180),
              const Center(child: CircularProgressIndicator(color: teal)),
            ],
          );
        }

        if (snapshot.hasError) {
          return ListView(
            padding: EdgeInsets.zero,
            children: [
              const PatientHeader(),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load dental services.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          );
        }

        final services = snapshot.data ?? [];
        final selectedServices = services
            .where((service) => _selectedServiceIds.contains(service.id))
            .toList();

        return ListView(
          padding: EdgeInsets.zero,
          children: [
            const PatientHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Book an appointment',
                    style: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF13313C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _stepDescription,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF405B65),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildProgressIndicator(),
                  const SizedBox(height: 22),
                  if (_currentStep == 0) _buildServiceSelection(services),
                  if (_currentStep == 1) _buildDateTimeSelection(),
                  if (_currentStep == 2) _buildReview(selectedServices),
                  const SizedBox(height: 20),
                  _buildNavigationButtons(selectedServices),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String get _stepDescription {
    switch (_currentStep) {
      case 0:
        return 'Choose the dental services you need.';
      case 1:
        return 'Choose a date and time that works for you.';
      default:
        return 'Review your appointment details before continuing.';
    }
  }

  // ------------------------------------------------------------
  // PROGRESS INDICATOR
  // ------------------------------------------------------------

  Widget _buildProgressIndicator() {
    final steps = ['Service', 'Date & time', 'Review'];

    return Row(
      children: List.generate(steps.length, (index) {
        final isActive = index == _currentStep;
        final isCompleted = index < _currentStep;

        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
              color: isActive || isCompleted ? teal : const Color(0xFFE8F3F4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${index + 1}  ${steps[index]}',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: isActive || isCompleted ? Colors.white : darkTeal,
              ),
            ),
          ),
        );
      }),
    );
  }

  // ------------------------------------------------------------
  // STEP 1: SELECT SERVICES
  // ------------------------------------------------------------

  Widget _buildServiceSelection(List<DentalService> services) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Select dental services'),
        const SizedBox(height: 5),
        const Text(
          'You may select more than one service.',
          style: TextStyle(fontSize: 13, color: Colors.black54),
        ),
        const SizedBox(height: 16),

        if (services.isEmpty)
          _emptyMessage('No dental services are currently available.')
        else
          ...services.map((service) {
            final isSelected = _selectedServiceIds.contains(service.id);

            return GestureDetector(
              onTap: () => _toggleService(service.id),
              child: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFE8F8F5) : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? teal : const Color(0xFFE0EAEA),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected ? Icons.check_circle : Icons.circle_outlined,
                      color: isSelected ? teal : Colors.grey,
                      size: 23,
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            service.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: darkTeal,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            service.description,
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: Colors.black54,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Icon(
                                Icons.access_time,
                                size: 14,
                                color: teal,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                service.duration,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: teal,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

        const SizedBox(height: 8),

        if (_selectedServiceIds.isNotEmpty)
          _selectionSummary(
            '${_selectedServiceIds.length} service(s) selected',
          ),
      ],
    );
  }

  // ------------------------------------------------------------
  // STEP 2: DATE AND TIME
  // ------------------------------------------------------------

  Widget _buildDateTimeSelection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2EBEC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Select a date & time'),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM yyyy').format(_displayedMonth),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: darkTeal,
                  fontSize: 14,
                ),
              ),
              Row(
                children: [
                  _monthButton(
                    Icons.chevron_left,
                    () => _changeMonth(-1),
                    disabled: _isCurrentMonth,
                  ),
                  const SizedBox(width: 8),
                  _monthButton(Icons.chevron_right, () => _changeMonth(1)),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          _buildCalendar(),

          const SizedBox(height: 22),

          if (_selectedDate != null) ...[
            Text(
              DateFormat('EEEE, MMMM d').format(_selectedDate!),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: darkTeal,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Available times',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            StreamBuilder<Map<String, int>>(
              stream: _appointmentRepository.watchSlotBookingCountsForDate(
                _selectedDate!,
              ),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Unable to load appointment availability.',
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: teal),
                  );
                }

                final counts = snapshot.data ?? {};

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _availableTimes.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 2.5,
                  ),
                  itemBuilder: (context, index) {
                    final time = _availableTimes[index];
                    final isSelected = _selectedTime == time;

                    final isFull = (counts[time] ?? 0) >= 5;
                    final isDisabled = isFull || _isTimePassed(time);

                    return InkWell(
                      onTap: isDisabled
                          ? null
                          : () {
                              setState(() {
                                _selectedTime = time;
                              });
                            },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? const Color(0xFF00BC9B)
                              : isDisabled
                              ? const Color(0xFFF1F5F6)
                              : const Color(0xFFE8F8F3),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? const Color(0xFF00BC9B)
                                : const Color(0xFFB9DFD5),
                          ),
                        ),
                        child: Text(
                          isFull ? '$time\nFully booked' : time,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : isDisabled
                                ? Colors.grey
                                : darkTeal,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 14),
            const Text(
              'All times are displayed in the clinic local time.',
              style: TextStyle(fontSize: 11, color: Colors.black54),
            ),
          ] else
            const Text(
              'Please select a date to view available times.',
              style: TextStyle(fontSize: 12, color: Colors.black54),
            ),
        ],
      ),
    );
  }

  bool _isTimePassed(String time) {
    if (_selectedDate == null) return false;

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);

    if (!DateUtils.isSameDay(_selectedDate, today)) {
      return false;
    }

    final parsedTime = DateFormat('hh:mm a').parse(time);

    final selectedDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      parsedTime.hour,
      parsedTime.minute,
    );

    return !selectedDateTime.isAfter(now);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _displayedMonth.year == now.year &&
        _displayedMonth.month == now.month;
  }

  Widget _monthButton(
    IconData icon,
    VoidCallback onPressed, {
    bool disabled = false,
  }) {
    return SizedBox(
      width: 37,
      height: 37,
      child: OutlinedButton(
        onPressed: disabled ? null : onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: const BorderSide(color: teal),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(25),
          ),
        ),
        child: Icon(icon, color: teal, size: 20),
      ),
    );
  }

  Widget _buildCalendar() {
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);

    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;

    // Monday is the first day of the week.
    final leadingDays = firstDay.weekday - 1;

    final totalCells = leadingDays + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final cellCount = rows * 7;

    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Column(
      children: [
        Row(
          children: weekdays.map((day) {
            return Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    day,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF53676B),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cellCount,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisSpacing: 5,
            crossAxisSpacing: 3,
            childAspectRatio: 1,
          ),
          itemBuilder: (context, index) {
            final day = index - leadingDays + 1;

            if (day < 1 || day > daysInMonth) {
              return const SizedBox.shrink();
            }

            final date = DateTime(
              _displayedMonth.year,
              _displayedMonth.month,
              day,
            );

            final today = DateUtils.dateOnly(DateTime.now());

            final isPast = date.isBefore(today);
            final isSunday = date.weekday == DateTime.sunday;
            final isDisabled = isPast || isSunday;
            final isSelected =
                _selectedDate != null &&
                DateUtils.isSameDay(date, _selectedDate);

            return InkWell(
              onTap: isDisabled ? null : () => _selectDate(date),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFDDF8F0)
                      : Colors.transparent,
                  border: isSelected
                      ? Border.all(color: const Color(0xFF08B99B), width: 1.5)
                      : null,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Text(
                  '$day',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: isDisabled
                        ? Colors.grey.shade300
                        : isSelected
                        ? darkTeal
                        : const Color(0xFF394B4E),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // STEP 3: REVIEW
  // ------------------------------------------------------------

  Widget _buildReview(List<DentalService> selectedServices) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFE2EBEC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionTitle('Review your appointment'),
          const SizedBox(height: 8),
          const Text(
            'Please check your selections before confirming.',
            style: TextStyle(color: Colors.black54, fontSize: 12),
          ),
          const SizedBox(height: 22),

          _reviewHeading(Icons.medical_services_outlined, 'Selected services'),

          const SizedBox(height: 10),

          ...selectedServices.map((service) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, color: teal, size: 17),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.name,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: darkTeal,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          service.duration,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          const Divider(height: 26),

          _reviewHeading(Icons.calendar_month, 'Appointment date'),
          const SizedBox(height: 8),
          Text(
            _selectedDate == null
                ? 'No date selected'
                : DateFormat('EEEE, MMMM d, yyyy').format(_selectedDate!),
            style: const TextStyle(
              fontSize: 14,
              color: darkTeal,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 20),

          _reviewHeading(Icons.access_time, 'Appointment time'),
          const SizedBox(height: 8),
          Text(
            _selectedTime ?? 'No time selected',
            style: const TextStyle(
              fontSize: 14,
              color: darkTeal,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F8F3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Your appointment request will be reviewed by our clinic team. '
              'The clinic will confirm your appointment.',
              style: TextStyle(fontSize: 12, height: 1.5, color: darkTeal),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reviewHeading(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: teal, size: 19),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: darkTeal,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // BOTTOM NAVIGATION BUTTONS
  // ------------------------------------------------------------

  Widget _buildNavigationButtons(List<DentalService> selectedServices) {
    return Container(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _previousStep,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 48),
                foregroundColor: teal,
                side: const BorderSide(color: teal),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                _currentStep == 0 ? 'Cancel' : 'Previous',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: _canContinue && !_isSubmitting
                  ? (_currentStep == 2
                        ? () => _submitBooking(selectedServices)
                        : _nextStep)
                  : null,
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: teal,
                disabledBackgroundColor: const Color(0xFFDCE9E9),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.grey,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: Text(
                _isSubmitting
                    ? 'Submitting...'
                    : _currentStep == 2
                    ? 'Confirm Booking'
                    : 'Next',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // SHARED WIDGETS
  // ------------------------------------------------------------

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: darkTeal,
      ),
    );
  }

  Widget _selectionSummary(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F8F3),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: darkTeal,
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 35),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.black54),
        ),
      ),
    );
  }
}
