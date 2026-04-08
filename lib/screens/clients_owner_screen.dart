import 'package:flutter/material.dart';
import '../features/clients/presentation/clients_screen.dart';

class ClientsOwnerScreen extends StatelessWidget {
  final String ownerId;

  const ClientsOwnerScreen({super.key, required this.ownerId});

  @override
  Widget build(BuildContext context) {
    return ClientsScreen(ownerId: ownerId);
  }
}
