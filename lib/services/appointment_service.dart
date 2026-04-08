import 'package:cloud_firestore/cloud_firestore.dart';

class AppointmentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _appointments => _firestore.collection('appointments');

  Future<void> createAppointment({
    required String clientName,
    required String phone,
    required String service,
    required DateTime date,
    required String timeLabel,
    String notes = '',
  }) async {
    await _appointments.add({
      'clientName': clientName,
      'phone': phone,
      'service': service,
      'date': Timestamp.fromDate(date),
      'timeLabel': timeLabel,
      'notes': notes,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getAppointmentsByDay(DateTime selectedDay) {
    final start = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
    final end = start.add(const Duration(days: 1));

    return _appointments
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('date', isLessThan: Timestamp.fromDate(end))
        .snapshots();
  }
}
