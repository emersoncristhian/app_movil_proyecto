import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../auth/login_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final totalSpent = state.history.fold<double>(0.0, (sum, s) => sum + s.cost);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ScreenHeader(title: 'Perfil'),
              const SizedBox(height: 10),

              // Cabecera Perfil
              Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      gradient: AppColors.orangeGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(color: AppColors.accentOrange.withOpacity(0.4), blurRadius: 15),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: const Text(
                      'CR',
                      style: TextStyle(color: Color(0xFF160B00), fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Carlos Ramírez',
                          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'carlos.r@mail.com',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: const Icon(Icons.edit_outlined, color: AppColors.accentOrange, size: 18),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Estadísticas (Motos, Servicios, Gastado)
              CustomCard(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          Text('${state.bikes.length}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          const Text('Motos', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 32, color: AppColors.cardBorder),
                    Expanded(
                      child: Column(
                        children: [
                          Text('${state.history.length}', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          const Text('Servicios', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(width: 1, height: 32, color: AppColors.cardBorder),
                    Expanded(
                      child: Column(
                        children: [
                          Text('\$${totalSpent.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.accentOrange, fontSize: 18, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 2),
                          const Text('Invertido', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              // Opciones
              Row(
                children: [
                  Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 8),
                  const Text('Configuración', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                ],
              ),
              const SizedBox(height: 14),

              CustomCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    _buildTile(Icons.person_outline, 'Datos personales', () {}),
                    _buildDivider(),
                    _buildTile(Icons.speed, 'Unidades de medida', () {}, trailingText: 'km'),
                    _buildDivider(),
                    _buildTile(Icons.notifications_outlined, 'Notificaciones', () {}, trailingText: 'Activadas'),
                    _buildDivider(),
                    _buildTile(Icons.lock_outline, 'Seguridad y contraseña', () {}),
                    _buildDivider(),
                    _buildTile(Icons.help_outline, 'Centro de ayuda y soporte', () {}),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Cerrar sesión
              CustomCard(
                onTap: () {
                  context.read<AppState>().logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout, color: AppColors.statusRed, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Cerrar sesión',
                      style: TextStyle(color: AppColors.statusRed, fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTile(IconData icon, String title, VoidCallback onTap, {String? trailingText}) {
    return ListTile(
      onTap: onTap,
      leading: Icon(icon, color: AppColors.accentOrange, size: 22),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 14.5, fontWeight: FontWeight.w600)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(trailingText, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
            const SizedBox(width: 6),
          ],
          const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.textMuted),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Container(height: 1, color: AppColors.cardBorder);
  }
}
