import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lookapp_pro/features/appointments/presentation/appointments_screen.dart';
import 'package:lookapp_pro/features/clients/presentation/clients_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
  }

  void _goToClients(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ClientsScreen(),
      ),
    );
  }

  void _goToAgenda(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AppointmentsScreen(),
      ),
    );
  }

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Widget _buildCard({
    required BuildContext context,
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 90,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: Row(
          children: [
            Icon(icon, size: 30),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const Icon(Icons.arrow_forward_ios_rounded, size: 18),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: AppBar(
        title: const Text('LookApp Pro'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Cerrar sesión',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF1F1C2C), Color(0xFF6C5CE7)],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bienvenido a LookApp Pro',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Controla clientes, agenda y promociones.',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _buildCard(
              context: context,
              title: 'Nueva Cita',
              icon: Icons.add_circle_outline_rounded,
              onTap: () => _showMessage(context, 'Nueva cita próximamente'),
              color: const Color(0xFF00A896),
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              title: 'Clientes',
              icon: Icons.people_alt_rounded,
              onTap: () => _goToClients(context),
              color: const Color(0xFF6C5CE7),
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              title: 'Agenda',
              icon: Icons.calendar_month_rounded,
              onTap: () => _goToAgenda(context),
              color: const Color(0xFFFF2D55),
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              title: 'Promociones',
              icon: Icons.campaign_rounded,
              onTap: () => _showMessage(context, 'Promociones próximamente'),
              color: const Color(0xFFFF8C42),
            ),
            const SizedBox(height: 12),
            _buildCard(
              context: context,
              title: 'Resumen',
              icon: Icons.bar_chart_rounded,
              onTap: () => _showMessage(context, 'Resumen próximamente'),
              color: const Color(0xFF3A86FF),
            ),
          ],
        ),
      ),
    );
  }
}