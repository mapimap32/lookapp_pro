import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AppointmentFormScreen extends StatefulWidget {
  final String ownerId;
  final DateTime selectedDate;
  final String selectedTime;

  const AppointmentFormScreen({
    super.key,
    required this.ownerId,
    required this.selectedDate,
    required this.selectedTime,
  });

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final nameController = TextEditingController();
  final serviceController = TextEditingController();

  bool loading = false;

  Future<void> saveAppointment() async {
    final name = nameController.text.trim();
    final service = serviceController.text.trim();

    if (name.isEmpty || service.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance.collection('appointments').add({
        'ownerId': widget.ownerId,
        'clientName': name,
        'service': service,
        'date': Timestamp.fromDate(widget.selectedDate),
        'timeLabel': widget.selectedTime,
        'createdAt': Timestamp.now(),
      });

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cita agendada')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }

    setState(() => loading = false);
  }

  String formatDate() {
    return '${widget.selectedDate.day}/${widget.selectedDate.month}/${widget.selectedDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva cita')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ListTile(
              title: const Text('Fecha'),
              subtitle: Text(formatDate()),
            ),
            ListTile(
              title: const Text('Hora'),
              subtitle: Text(widget.selectedTime),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Cliente'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: serviceController,
              decoration: const InputDecoration(labelText: 'Servicio'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: loading ? null : saveAppointment,
              child: loading
                  ? const CircularProgressIndicator()
                  : const Text('Guardar cita'),
            ),
          ],
        ),
      ),
    );
  }
}
