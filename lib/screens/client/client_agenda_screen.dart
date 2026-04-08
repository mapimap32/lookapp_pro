import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../appointment_form_screen.dart';

class ClientAgendaScreen extends StatefulWidget {
  final String ownerId;

  const ClientAgendaScreen({
    super.key,
    required this.ownerId,
  });

  @override
  State<ClientAgendaScreen> createState() => _ClientAgendaScreenState();
}

class _ClientAgendaScreenState extends State<ClientAgendaScreen> {
  DateTime selectedDay = DateTime.now();
  bool loading = true;
  Set<String> occupiedHours = {};

  List<String> generateHours() {
    final hours = <String>[];
    for (int i = 9; i < 20; i++) {
      final hour = i > 12 ? i - 12 : i;
      final period = i >= 12 ? 'PM' : 'AM';
      hours.add('${hour.toString().padLeft(2, '0')}:00 $period');
    }
    return hours;
  }

  bool isPastHour(String hourLabel) {
    final now = DateTime.now();

    final isToday = selectedDay.year == now.year &&
        selectedDay.month == now.month &&
        selectedDay.day == now.day;

    if (!isToday) return false;

    try {
      final parts = hourLabel.split(' ');
      final time = parts[0];
      final period = parts[1];

      final timeParts = time.split(':');
      int hour = int.parse(timeParts[0]);

      if (period == 'PM' && hour != 12) hour += 12;
      if (period == 'AM' && hour == 12) hour = 0;

      final slotDateTime = DateTime(
        selectedDay.year,
        selectedDay.month,
        selectedDay.day,
        hour,
        0,
      );

      return slotDateTime.isBefore(now);
    } catch (_) {
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadHours();
  }

  Future<void> _loadHours() async {
    setState(() {
      loading = true;
    });

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('appointments')
          .where('ownerId', isEqualTo: widget.ownerId)
          .get();

      final start = DateTime(
        selectedDay.year,
        selectedDay.month,
        selectedDay.day,
      );
      final end = start.add(const Duration(days: 1));

      final occupied = <String>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final ts = data['date'];
        if (ts is! Timestamp) continue;
        final date = ts.toDate();

        if (!date.isBefore(start) && date.isBefore(end)) {
          final label = data['timeLabel'];
          if (label is String && label.isNotEmpty) {
            occupied.add(label);
          }
        }
      }

      if (!mounted) return;
      setState(() {
        occupiedHours = occupied;
        loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        occupiedHours = {};
        loading = false;
      });
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDay,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDay = picked;
      });
      _loadHours();
    }
  }

  @override
  Widget build(BuildContext context) {
    final hours = generateHours();

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF111827)),
        title: const Text(
          'Agenda',
          style: TextStyle(
            color: Color(0xFF111827),
            fontWeight: FontWeight.w800,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF2563EB),
                    Color(0xFF1D4ED8),
                  ],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 14,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.white24,
                    child: Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selecciona horario',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Revisa disponibilidad y agenda una cita.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF111827),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: const BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
                onPressed: _pickDate,
                icon: const Icon(Icons.date_range),
                label: Text(
                  'Fecha: ${selectedDay.day}/${selectedDay.month}/${selectedDay.year}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Horarios',
              style: TextStyle(
                color: Color(0xFF111827),
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            if (loading)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(child: CircularProgressIndicator()),
              )
            else
              ...hours.map((hour) {
                final isOccupied = occupiedHours.contains(hour);
                final isPast = isPastHour(hour);
                final isDisabled = isOccupied || isPast;

                Color borderColor;
                Color iconBg;
                Color statusColor;
                IconData leadingIcon;
                String statusText;

                if (isOccupied) {
                  borderColor = const Color(0xFFFCA5A5);
                  iconBg = const Color(0xFFFEE2E2);
                  statusColor = const Color(0xFFDC2626);
                  leadingIcon = Icons.block;
                  statusText = 'Ocupado';
                } else if (isPast) {
                  borderColor = const Color(0xFFD1D5DB);
                  iconBg = const Color(0xFFF3F4F6);
                  statusColor = const Color(0xFF6B7280);
                  leadingIcon = Icons.history;
                  statusText = 'Pasado';
                } else {
                  borderColor = const Color(0xFF86EFAC);
                  iconBg = const Color(0xFFDCFCE7);
                  statusColor = const Color(0xFF16A34A);
                  leadingIcon = Icons.check_circle;
                  statusText = 'Disponible';
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: borderColor),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: isDisabled
                          ? null
                          : () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AppointmentFormScreen(
                                    ownerId: widget.ownerId,
                                    selectedDate: selectedDay,
                                    selectedTime: hour,
                                  ),
                                ),
                              );
                              _loadHours();
                            },
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: iconBg,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                leadingIcon,
                                color: statusColor,
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    hour,
                                    style: const TextStyle(
                                      color: Color(0xFF111827),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    statusText,
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              isDisabled
                                  ? Icons.lock_outline
                                  : Icons.arrow_forward_ios,
                              size: 16,
                              color: isDisabled
                                  ? statusColor
                                  : const Color(0xFF6B7280),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}
