import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/service_item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../notifications/notifications_screen.dart';
import '../services/service_history_screen.dart';

class HomeScreen extends StatelessWidget {
  final Function(int) onTabChange;

  const HomeScreen({super.key, required this.onTabChange});

  void _showBikeSelector(BuildContext context) {
    final state = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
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
                final isSelected = bike.id == state.selectedBike.id;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.accentOrange.withOpacity(0.15) : AppColors.surfaceCard,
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bike = state.selectedBike;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {},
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
                        const Text(
                          'Hola, Carlos 👋',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Bell with notification indicator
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
                        // Avatar
                        GestureDetector(
                          onTap: () => onTabChange(4), // Go to Profile tab
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              gradient: AppColors.orangeGradient,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.accentOrange.withOpacity(0.4),
                                  blurRadius: 10,
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Text(
                              'CR',
                              style: TextStyle(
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

                // Vehicle Selector Dropdown Card
                CustomCard(
                  onTap: () => _showBikeSelector(context),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.accentOrange.withOpacity(0.15),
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
                              '${bike.year} · ${bike.currentKm.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} km',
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

                // Urgent / Near Alert Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.amberCardGradient,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: AppColors.statusYellow.withOpacity(0.45),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.statusYellow.withOpacity(0.12),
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
                              color: AppColors.statusYellow.withOpacity(0.16),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.statusYellow.withOpacity(0.5)),
                            ),
                            child: const Icon(Icons.access_time_filled, color: AppColors.statusYellow, size: 20),
                          ),
                          const SizedBox(width: 12),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'REVISIÓN CERCANA',
                                style: TextStyle(
                                  color: AppColors.statusYellow,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 1.6,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Cambio de aceite',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Vence en 320 km · cada 5,000 km',
                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      ),
                      const SizedBox(height: 14),
                      // Progress Bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: 0.93,
                          minHeight: 8,
                          backgroundColor: AppColors.statusYellow.withOpacity(0.2),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.statusYellow),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('18,450 km', style: TextStyle(color: AppColors.statusYellow, fontSize: 11, fontWeight: FontWeight.w600)),
                          Text('18,770 km', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Resumen Estados (3 Cards)
                Row(
                  children: [
                    Expanded(
                      child: CustomCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            const Text(
                              '2',
                              style: TextStyle(
                                color: AppColors.statusGreen,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(width: 20, height: 3, decoration: BoxDecoration(color: AppColors.statusGreen, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(height: 6),
                            const Text('Al día', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            const Text(
                              '1',
                              style: TextStyle(
                                color: AppColors.statusYellow,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(width: 20, height: 3, decoration: BoxDecoration(color: AppColors.statusYellow, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(height: 6),
                            const Text('Revisión', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: CustomCard(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Column(
                          children: [
                            const Text(
                              '1',
                              style: TextStyle(
                                color: AppColors.statusRed,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(width: 20, height: 3, decoration: BoxDecoration(color: AppColors.statusRed, borderRadius: BorderRadius.circular(2))),
                            const SizedBox(height: 6),
                            const Text('Vencido', style: TextStyle(color: AppColors.textSecondary, fontSize: 11)),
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
                        Container(width: 4, height: 18, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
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

                // Service Items List
                ...state.services.map((srv) {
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
                    default:
                      iconColor = AppColors.statusGreen;
                      icon = Icons.flash_on;
                      badgeColor = AppColors.statusGreen;
                      break;
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: CustomCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.13),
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
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
