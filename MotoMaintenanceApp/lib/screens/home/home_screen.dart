import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motorcycle.dart';
import '../../models/service_item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/sos_sheet.dart';
import '../garage/add_bike_screen.dart';
import '../garage/documents_screen.dart';
import '../notifications/notifications_screen.dart';
import '../services/add_service_screen.dart';
import '../services/expenses_fuel_screen.dart';
import '../services/service_history_screen.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onTabChange;

  const HomeScreen({super.key, required this.onTabChange});

  void _showBikeSelector(BuildContext context) {
    final state = context.read<AppState>();
    if (state.bikes.isEmpty) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddBikeScreen()),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final selected = state.selectedBike;
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Selecciona tu vehículo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
              ),
              const SizedBox(height: 16),
              ...state.bikes.map((bike) {
                final isSelected = selected?.id == bike.id;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.accentOrange.withValues(alpha: 0.15)
                          : AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.two_wheeler,
                      color: isSelected ? AppColors.accentOrange : AppColors.textSecondary,
                    ),
                  ),
                  title: Text(bike.fullName, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                  subtitle: Text('${bike.year} · ${bike.currentKm} km', style: const TextStyle(color: AppColors.textMuted)),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle, color: AppColors.accentOrange)
                      : null,
                  onTap: () {
                    state.selectBike(bike);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  String _formatKm(int km) =>
      km.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},');

  Future<void> _showServiceActions(BuildContext context, ServiceItem srv) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(srv.title, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(srv.subtitle, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.check_circle_outline, color: AppColors.statusGreen),
              title: const Text('Marcar como completado', style: TextStyle(color: Colors.white)),
              onTap: () => Navigator.pop(ctx, 'complete'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.statusRed),
              title: const Text('Eliminar recordatorio', style: TextStyle(color: AppColors.statusRed)),
              onTap: () => Navigator.pop(ctx, 'delete'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted || action == null) return;
    final state = context.read<AppState>();
    final err = action == 'complete'
        ? await state.completeService(srv.id)
        : await state.deleteService(srv.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ?? (action == 'complete' ? 'Servicio marcado como completado' : 'Servicio eliminado'),
        ),
        backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final Motorcycle? bike = state.selectedBike;
    final bikeServices = bike == null ? <ServiceItem>[] : state.servicesForBike(bike.id);

    final firstName = state.userName.trim().split(RegExp(r'\s+')).first;
    final alDiaCount = bikeServices.where((s) => s.status == ServiceStatus.alDia).length;
    final revisionCount =
        bikeServices.where((s) => s.status == ServiceStatus.revisionCercana).length;
    final vencidoCount = bikeServices.where((s) => s.status == ServiceStatus.vencido).length;

    final urgentService = bikeServices.cast<ServiceItem?>().firstWhere(
          (s) => s?.status == ServiceStatus.vencido,
          orElse: () => bikeServices.cast<ServiceItem?>().firstWhere(
                (s) => s?.status == ServiceStatus.revisionCercana,
                orElse: () => null,
              ),
        );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: state.loadUserData,
          color: AppColors.accentOrange,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'PANEL DE MANTENIMIENTO',
                          style: TextStyle(
                            color: AppColors.accentOrange,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.4,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Hola, $firstName',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        Stack(
                          children: [
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                                );
                              },
                              icon: const Icon(Icons.notifications_outlined, color: Colors.white, size: 26),
                            ),
                            if (state.unreadNotificationsCount > 0)
                              Positioned(
                                right: 10,
                                top: 10,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: AppColors.statusRed,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        GestureDetector(
                          onTap: () => onTabChange(4),
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: AppColors.orangeGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentOrange.withValues(alpha: 0.4),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              state.userInitials,
                              style: const TextStyle(
                                color: Color(0xFF160B00),
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                ...() {
                  final activeSos = state.sosRequests
                      .where((s) => s.status != 'Resuelta' && s.status != 'Cancelada')
                      .toList();
                  if (activeSos.isEmpty) return <Widget>[];
                  final sos = activeSos.first;
                  final isOnWay = sos.status == 'En camino';
                  final statusColor = isOnWay ? AppColors.statusGreen : AppColors.statusRed;
                  return <Widget>[
                    CustomCard(
                      onTap: () => showSosEmergencySheet(context),
                      borderColor: statusColor.withValues(alpha: 0.6),
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              isOnWay ? Icons.directions_bike_rounded : Icons.sos_rounded,
                              color: statusColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'SOS Activo · ${sos.status}',
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  sos.responderName.isNotEmpty
                                      ? '${sos.issueType} · ${sos.responderName}'
                                      : '${sos.issueType} · ${sos.locationLabel.isNotEmpty ? sos.locationLabel : sos.bikeLabel}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.textMuted),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ];
                }(),

                if (bike == null)
                  CustomCard(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AddBikeScreen()),
                      );
                    },
                    padding: const EdgeInsets.all(20),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.add_circle_outline, color: AppColors.accentOrange, size: 26),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Agrega tu primera moto',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Registra tu moto para llevar el control de servicios y kilometraje.',
                                style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.accentOrange),
                      ],
                    ),
                  )
                else ...[
                  // Vehicle Selector Dropdown Card
                  CustomCard(
                    onTap: () => _showBikeSelector(context),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.two_wheeler, color: AppColors.accentOrange, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                bike.fullName,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${bike.year} · ${state.formatDistanceValue(bike.currentKm)}',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: AppColors.accentOrange),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Urgent / Near Alert Card (dinámica según servicios reales)
                  if (urgentService != null) ...[
                    _buildAlertBanner(urgentService, bike),
                    const SizedBox(height: 20),
                  ],

                  // Resumen Estados (3 Cards)
                  Row(
                    children: [
                      Expanded(
                        child: _buildCountCard('$alDiaCount', 'Al día', AppColors.statusGreen),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCountCard('$revisionCount', 'Revisión', AppColors.statusYellow),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildCountCard('$vencidoCount', 'Vencido', AppColors.statusRed),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Accesos rápidos: SOS Ruta, Documentos, Combustible
                  Row(
                    children: [
                      Expanded(
                        child: CustomCard(
                          onTap: () => showSosEmergencySheet(context),
                          borderColor: AppColors.statusRed.withValues(alpha: 0.45),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: const Column(
                            children: [
                              Icon(Icons.sos, color: AppColors.statusRed, size: 22),
                              SizedBox(height: 4),
                              Text('SOS Ruta', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomCard(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => DocumentsScreen(bike: bike)),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: const Column(
                            children: [
                              Icon(Icons.badge_outlined, color: AppColors.statusYellow, size: 22),
                              SizedBox(height: 4),
                              Text('Documentos', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CustomCard(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ExpensesFuelScreen()),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                          child: const Column(
                            children: [
                              Icon(Icons.local_gas_station, color: AppColors.accentOrange, size: 22),
                              SizedBox(height: 4),
                              Text('Combustible', style: TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w700)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Servicios Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 4,
                            height: 18,
                            decoration: BoxDecoration(
                              gradient: AppColors.orangeGradient,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Servicios',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const ServiceHistoryScreen()),
                          );
                        },
                        child: const Text(
                          'Ver historial ›',
                          style: TextStyle(color: AppColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (bikeServices.isEmpty)
                    CustomCard(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const AddServiceScreen()),
                        );
                      },
                      padding: const EdgeInsets.all(18),
                      child: const Row(
                        children: [
                          Icon(Icons.build_circle_outlined, color: AppColors.accentOrange),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Sin recordatorios activos. Toca aquí para registrar un servicio.',
                              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...bikeServices.map((srv) {
                      Color iconColor;
                      IconData icon;
                      Color badgeColor;

                      switch (srv.status) {
                        case ServiceStatus.vencido:
                          iconColor = AppColors.statusRed;
                          icon = Icons.error_outline;
                          badgeColor = AppColors.statusRed;
                          break;
                        case ServiceStatus.revisionCercana:
                          iconColor = AppColors.statusYellow;
                          icon = Icons.water_drop_outlined;
                          badgeColor = AppColors.statusYellow;
                          break;
                        case ServiceStatus.alDia:
                        case ServiceStatus.completado:
                          iconColor = AppColors.statusGreen;
                          icon = Icons.flash_on;
                          badgeColor = AppColors.statusGreen;
                          break;
                      }

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: CustomCard(
                          onTap: () => _showServiceActions(context, srv),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: iconColor.withValues(alpha: 0.13),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(icon, color: iconColor, size: 20),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      srv.title,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      srv.subtitle,
                                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                                    ),
                                  ],
                                ),
                              ),
                              StatusPill(
                                label: srv.statusLabel,
                                color: badgeColor,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAlertBanner(ServiceItem srv, Motorcycle bike) {
    final isOverdue = srv.status == ServiceStatus.vencido;
    final color = isOverdue ? AppColors.statusRed : AppColors.statusYellow;
    final ratio = srv.dueKm > 0 ? (bike.currentKm / srv.dueKm).clamp(0.0, 1.0) : 1.0;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppColors.amberCardGradient,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: color.withValues(alpha: 0.45),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                ),
                child: Icon(
                  isOverdue ? Icons.error_outline : Icons.access_time_filled,
                  color: color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isOverdue ? 'MANTENIMIENTO VENCIDO' : 'REVISIÓN CERCANA',
                      style: TextStyle(
                        color: color,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      srv.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            srv.subtitle,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: ratio,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.2),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${_formatKm(bike.currentKm)} km',
                style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.w600),
              ),
              Text(
                '${_formatKm(srv.dueKm)} km',
                style: const TextStyle(color: AppColors.textSecondary, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCountCard(String count, String label, Color color) {
    return CustomCard(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        children: [
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 20,
            height: 3,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 6),
          Text(label, style: const TextStyle(color: AppColors.textSecondary, fontSize: 11)),
        ],
      ),
    );
  }
}
