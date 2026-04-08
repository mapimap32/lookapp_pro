import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../screens/add_client_screen.dart';
import 'client_detail_screen.dart';

class ClientsScreen extends StatelessWidget {
  final String? ownerId;

  const ClientsScreen({super.key, this.ownerId});

  String? get resolvedOwnerId {
    return ownerId ?? FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Widget build(BuildContext context) {
    final currentOwnerId = resolvedOwnerId;

    if (currentOwnerId == null || currentOwnerId.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Clientes')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddClientScreen(ownerId: currentOwnerId),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('clients')
            .where('ownerId', isEqualTo: currentOwnerId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = [...snapshot.data!.docs];

          docs.sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            final aTime = aData['createdAt'];
            final bTime = bData['createdAt'];

            DateTime aDate = DateTime(2000);
            DateTime bDate = DateTime(2000);

            if (aTime is Timestamp) aDate = aTime.toDate();
            if (bTime is Timestamp) bDate = bTime.toDate();

            return bDate.compareTo(aDate);
          });

          if (docs.isEmpty) {
            return const Center(child: Text('No hay clientes'));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final name = data['name'] ?? 'Sin nombre';
              final phone = data['phone'] ?? 'Sin teléfono';

              return ListTile(
                title: Text(name),
                subtitle: Text(phone),
              );
            },
          );
        },
      ),
    );
  }
}
