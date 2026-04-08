import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class AppointmentFormScreen extends StatefulWidget {
  const AppointmentFormScreen({super.key});

  @override
  State<AppointmentFormScreen> createState() => _AppointmentFormScreenState();
}

class _AppointmentFormScreenState extends State<AppointmentFormScreen> {
  final user = FirebaseAuth.instance.currentUser;

  final TextEditingController clientController = TextEditingController();
  final TextEditingController serviceController = TextEditingController();

  Future<void> saveAppointment() async {
    if (user == null) return;

    if (clientController.text.isEmpty || serviceController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Completa todos los campos')),
      );
      return;
    }

    await FirebaseFirestore.instance.collection('appointments').add({
      'clientName': clientController.text,
      'service': serviceController.text,
      'ownerId': user!.uid,
      'createdAt': Timestamp.now(),
    });

    Navigator.pop(context);
  }

  @override
  void dispose() {
    clientController.dispose();
    serviceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Cita')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: clientController,
              decoration: const InputDecoration(labelText: 'Cliente'),
            ),
            TextField(
              controller: serviceController,
              decoration: const InputDecoration(labelText: 'Servicio'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveAppointment,
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
