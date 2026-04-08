import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'appointment_form_screen.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  String? get ownerId => FirebaseAuth.instance.currentUser?.uid;

  String _formatDateTime(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final suffix = date.hour >= 12 ? 'PM' : 'AM';

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year} • $hour:$minute $suffix';
    }
    return 'Sin fecha';
  }

  Future<void> _deleteAppointment(BuildContext context, String docId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar cita'),
        content: const Text('¿Seguro que quieres eliminar esta cita?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(docId)
          .delete();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cita eliminada')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentOwnerId = ownerId;

    if (currentOwnerId == null || currentOwnerId.isEmpty) {
      return const Scaffold(
        body: Center(
          child: Text('Usuario no autenticado'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Agenda'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const AppointmentFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('ownerId', isEqualTo: currentOwnerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Error al cargar citas:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = [...(snapshot.data?.docs ?? [])];

          docs.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            final aTime = aData['appointmentDate'] ?? aData['createdAt'];
            final bTime = bData['appointmentDate'] ?? bData['createdAt'];

            DateTime aDate = DateTime(2000);
            DateTime bDate = DateTime(2000);

            if (aTime is Timestamp) aDate = aTime.toDate();
            if (bTime is Timestamp) bDate = bTime.toDate();

            return aDate.compareTo(bDate);
          });

          if (docs.isEmpty) {
            return const Center(
              child: Text('Aún no tienes citas'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final clientName =
                  data['clientName']?.toString() ?? 'Cliente sin nombre';
              final service =
                  data['service']?.toString() ?? 'Sin detalle';
              final dateText = _formatDateTime(data['appointmentDate']);
              final status =
                  data['status']?.toString() ?? 'pendiente';

              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  title: Text(
                    clientName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('$dateText\n$service\nEstado: $status'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _deleteAppointment(context, doc.id),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
