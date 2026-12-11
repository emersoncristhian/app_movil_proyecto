import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../auth/login_screen.dart';
import '../garage/documents_screen.dart';
import '../notifications/notifications_screen.dart';
import '../services/expenses_fuel_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _showEditProfileModal(BuildContext context, AppState state) {
    final nameCtrl = TextEditingController(text: state.userName);
    final emailCtrl = TextEditingController(text: state.userEmail);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Datos personales',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: const InputDecoration(hintText: 'Nombre completo')),
              const SizedBox(height: 12),
              TextField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(hintText: 'Correo electrónico'),
              ),
              const SizedBox(height: 20),
              GlowingGradientButton(
                text: saving ? 'Guardando...' : 'Guardar datos',
                onPressed: saving
                    ? () {}
                    : () async {
                        setModalState(() => saving = true);
                        final err = await state.updateProfile(
                          fullName: nameCtrl.text,
                          email: emailCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        setModalState(() => saving = false);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Perfil actualizado'),
                            backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUnitsModal(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Unidades de medida',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ListTile(
              title: const Text('Kilómetros (km)', style: TextStyle(color: Colors.white)),
              trailing: state.distanceUnit == 'km'
                  ? const Icon(Icons.check_circle, color: AppColors.accentOrange)
                  : null,
              onTap: () {
                state.setDistanceUnit('km');
                Navigator.pop(ctx);
              },
            ),
            ListTile(
              title: const Text('Millas (mi)', style: TextStyle(color: Colors.white)),
              trailing: state.distanceUnit == 'mi'
                  ? const Icon(Icons.check_circle, color: AppColors.accentOrange)
                  : null,
              onTap: () {
                state.setDistanceUnit('mi');
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showNotificationsModal(BuildContext context, AppState state) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (_, setModalState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Notificaciones',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Alertas de mantenimiento', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Avisar cuando un servicio esté próximo o vencido', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                value: state.notificationsEnabled,
                activeThumbColor: AppColors.accentOrange,
                onChanged: (val) {
                  state.setNotificationsEnabled(val);
                  setModalState(() {});
                },
              ),
              const SizedBox(height: 12),
              GlowingGradientButton(
                text: 'Ver centro de notificaciones',
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showPasswordModal(BuildContext context, AppState state) {
    final currentCtrl = TextEditingController();
    final nextCtrl = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (modalCtx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Seguridad y contraseña',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Contraseña actual'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nextCtrl,
                obscureText: true,
                decoration: const InputDecoration(hintText: 'Nueva contraseña (mín. 6 caracteres)'),
              ),
              const SizedBox(height: 20),
              GlowingGradientButton(
                text: saving ? 'Actualizando...' : 'Cambiar contraseña',
                onPressed: saving
                    ? () {}
                    : () async {
                        setModalState(() => saving = true);
                        final err = await state.changePassword(
                          currentPassword: currentCtrl.text,
                          newPassword: nextCtrl.text,
                        );
                        if (!ctx.mounted) return;
                        setModalState(() => saving = false);
                        Navigator.pop(ctx);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? 'Contraseña actualizada correctamente'),
                            backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
                          ),
                        );
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showHelpModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Centro de ayuda y soporte',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            const Text(
              '• Actualiza tu kilometraje en Mi Garage para recalcular alertas automáticamente.\n'
              '• Si tienes una falla en ruta, abre la pestaña Talleres para ver los más cercanos por GPS y trazar ruta en Google Maps.\n'
              '• Si conoces un taller local que no aparece aún, regístralo con el botón + en Talleres.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 16),
            const Text(
              'Contacto: soporte@motokm.app',
              style: TextStyle(color: AppColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            GlowingGradientButton(
              text: 'Entendido',
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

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
                        BoxShadow(color: AppColors.accentOrange.withValues(alpha: 0.4), blurRadius: 15),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      state.userInitials,
                      style: const TextStyle(color: Color(0xFF160B00), fontSize: 22, fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          state.userName,
                          style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          state.userEmail.isNotEmpty ? state.userEmail : 'Sin correo',
                          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showEditProfileModal(context, state),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceCard,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.cardBorder),
                      ),
                      child: const Icon(Icons.edit_outlined, color: AppColors.accentOrange, size: 18),
                    ),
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
                    _buildTile(Icons.person_outline, 'Datos personales', () => _showEditProfileModal(context, state)),
                    _buildDivider(),
                    _buildTile(
                      Icons.speed,
                      'Unidades de medida',
                      () => _showUnitsModal(context, state),
                      trailingText: state.distanceUnit,
                    ),
                    _buildDivider(),
                    _buildTile(
                      Icons.notifications_outlined,
                      'Notificaciones',
                      () => _showNotificationsModal(context, state),
                      trailingText: state.notificationsEnabled ? 'Activadas' : 'Pausadas',
                    ),
                    _buildDivider(),
                    _buildTile(Icons.lock_outline, 'Seguridad y contraseña', () => _showPasswordModal(context, state)),
                    _buildDivider(),
                    _buildTile(
                      Icons.badge_outlined,
                      'Documentos legales (SOAT)',
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentsScreen())),
                    ),
                    _buildDivider(),
                    _buildTile(
                      Icons.local_gas_station_outlined,
                      'Gastos, combustible y reporte',
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpensesFuelScreen())),
                    ),
                    _buildDivider(),
                    _buildTile(Icons.help_outline, 'Centro de ayuda y soporte', () => _showHelpModal(context)),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Cerrar sesión
              CustomCard(
                onTap: () async {
                  await context.read<AppState>().logout();
                  if (!context.mounted) return;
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
