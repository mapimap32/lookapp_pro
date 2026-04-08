import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lookapp_pro/features/clients/presentation/clients_screen.dart';
import 'package:lookapp_pro/screens/auth/owner_login_screen.dart';
import 'package:lookapp_pro/screens/promotions_screen.dart';
import 'package:lookapp_pro/screens/client/client_agenda_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String get ownerId => FirebaseAuth.instance.currentUser?.uid ?? '';

  Future<void> _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    if (!context.mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const OwnerLoginScreen(),
      ),
      (route) => false,
    );
  }

  void open(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget card({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return SizedBox(
      height: 90,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 28),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = ownerId;

    if (id.isEmpty) {
      return const Scaffold(
        body: Center(child: Text('Usuario no autenticado')),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('LookApp Pro'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            card(
              title: 'Clientes',
              icon: Icons.people,
              color: const Color(0xFF2563EB),
              onTap: () => open(context, const ClientsScreen()),
            ),
            const SizedBox(height: 12),
            card(
              title: 'Agenda',
              icon: Icons.calendar_today,
              color: const Color(0xFFDC2626),
              onTap: () => open(
                context,
                ClientAgendaScreen(ownerId: id),
              ),
            ),
            const SizedBox(height: 12),
            card(
              title: 'Promociones',
              icon: Icons.campaign,
              color: const Color(0xFFF97316),
              onTap: () => open(context, const PromotionsScreen()),
            ),
          ],
        ),
      ),
    );
  }
}
