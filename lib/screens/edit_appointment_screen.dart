import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditAppointmentScreen extends StatefulWidget {
  final String docId;
  final DateTime selectedDate;
  final String selectedTime;
  final String clientName;
  final String phone;
  final String service;
  final String notes;

  const EditAppointmentScreen({
    super.key,
    required this.docId,
    required this.selectedDate,
    required this.selectedTime,
    required this.clientName,
    required this.phone,
    required this.service,
    required this.notes,
  });

  @override
  State<EditAppointmentScreen> createState() => _EditAppointmentScreenState();
}

class _EditAppointmentScreenState extends State<EditAppointmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _clientController;
  late TextEditingController _phoneController;
  late TextEditingController _serviceController;
  late TextEditingController _notesController;

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _clientController = TextEditingController(text: widget.clientName);
    _phoneController = TextEditingController(text: widget.phone);
    _serviceController = TextEditingController(text: widget.service);
    _notesController = TextEditingController(text: widget.notes);
  }

  @override
  void dispose() {
    _clientController.dispose();
    _phoneController.dispose();
    _serviceController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _dateText(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  InputDecoration _input(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      filled: true,
    );
  }

  Future<void> _updateAppointment() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
    });

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(widget.docId)
          .update({
        'clientName': _clientController.text.trim(),
        'phone': _phoneController.text.trim(),
        'service': _serviceController.text.trim(),
        'notes': _notesController.text.trim(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cita actualizada correctamente')),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al actualizar la cita: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar cita'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF7F5AF0), Color(0xFF2CB67D)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cita seleccionada',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${_dateText(widget.selectedDate)} • ${widget.selectedTime}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _clientController,
                    decoration: _input('Nombre del cliente', Icons.person),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Ingresa el nombre' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: _input('Teléfono', Icons.phone),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Ingresa el teléfono' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _serviceController,
                    decoration: _input('Servicio', Icons.design_services),
                    validator: (value) =>
                        value == null || value.trim().isEmpty ? 'Ingresa el servicio' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: _input('Notas', Icons.notes),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _updateAppointment,
                      child: _saving
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text(
                              'Guardar cambios',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
