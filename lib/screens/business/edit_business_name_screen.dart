import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class EditBusinessNameScreen extends StatefulWidget {
  const EditBusinessNameScreen({super.key});

  @override
  State<EditBusinessNameScreen> createState() =>
      _EditBusinessNameScreenState();
}

class _EditBusinessNameScreenState extends State<EditBusinessNameScreen> {
  final controller = TextEditingController();
  bool loading = true;
  bool saving = false;

  String get ownerId => FirebaseAuth.instance.currentUser?.uid ?? '';

  @override
  void initState() {
    super.initState();
    _loadName();
  }

  Future<void> _loadName() async {
    final doc = await FirebaseFirestore.instance
        .collection('owners')
        .doc(ownerId)
        .get();

    final data = doc.data();
    controller.text = data?['name'] ?? 'Mi Negocio';

    setState(() {
      loading = false;
    });
  }

  Future<void> _save() async {
    if (controller.text.trim().isEmpty) return;

    setState(() {
      saving = true;
    });

    await FirebaseFirestore.instance
        .collection('owners')
        .doc(ownerId)
        .update({
      'name': controller.text.trim(),
    });

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nombre del negocio'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Nombre',
                hintText: 'Ej. Barbería Miguel',
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: saving ? null : _save,
                child: saving
                    ? const CircularProgressIndicator()
                    : const Text('Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
