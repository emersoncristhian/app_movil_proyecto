import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/workshop.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class WorkshopsScreen extends StatefulWidget {
  const WorkshopsScreen({super.key});

  @override
  State<WorkshopsScreen> createState() => _WorkshopsScreenState();
}

class _WorkshopsScreenState extends State<WorkshopsScreen> {
  String _selectedFilter = 'Talleres';
  final List<String> _quickFilters = ['Talleres', 'Repuestos', 'Confianza ★4.5+'];
  final TextEditingController _searchController = TextEditingController();

  void _showFilterModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Filtros de búsqueda', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white)),
                  IconButton(
                    icon: const Icon(Icons.close, color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Distancia máxima', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              Slider(
                value: 5,
                min: 1,
                max: 20,
                divisions: 19,
                label: '5 km',
                activeColor: AppColors.accentOrange,
                onChanged: (val) {},
              ),
              const SizedBox(height: 12),
              const Text('Calificación mínima', style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [3, 4, 4.5].map((stars) {
                  return ChoiceChip(
                    label: Text('★ $stars+'),
                    selected: stars == 4.5,
                    selectedColor: AppColors.accentOrange,
                    labelStyle: TextStyle(
                      color: stars == 4.5 ? const Color(0xFF160B00) : Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) {},
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),
              GlowingGradientButton(
                text: 'Aplicar filtros',
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final selectedWs = state.selectedWorkshop;

    return Scaffold(
      body: Stack(
        children: [
          // Styled Map Canvas simulation
          Container(
            color: const Color(0xFF0B0E14),
            child: CustomPaint(
              size: Size.infinite,
              painter: MapPainter(
                workshops: state.workshops,
                selectedId: selectedWs.id,
              ),
            ),
          ),

          // Interactive Tap Targets on Map
          ...state.workshops.map((ws) {
            final isSelected = ws.id == selectedWs.id;
            return Positioned(
              left: MediaQuery.of(context).size.width * ws.x - 20,
              top: MediaQuery.of(context).size.height * ws.y - 40,
              child: GestureDetector(
                onTap: () => state.selectWorkshop(ws),
                child: Column(
                  children: [
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceCard,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.accentOrange),
                          boxShadow: [
                            BoxShadow(color: AppColors.accentOrange.withOpacity(0.3), blurRadius: 10),
                          ],
                        ),
                        child: Text(
                          '${ws.name} · ★${ws.rating}',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                    const SizedBox(height: 4),
                    Icon(
                      Icons.location_on,
                      size: isSelected ? 42 : 32,
                      color: isSelected ? AppColors.accentOrange : (ws.hasParts ? AppColors.statusGreen : AppColors.accentOrange),
                    ),
                  ],
                ),
              ),
            );
          }),

          // User location pulsing dot
          Positioned(
            left: MediaQuery.of(context).size.width * 0.48 - 14,
            top: MediaQuery.of(context).size.height * 0.52 - 14,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.statusBlue.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.statusBlue,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2.5),
                  ),
                ),
              ),
            ),
          ),

          // Top Header, Search Bar & Quick Filter Chips
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F131A).withOpacity(0.95),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: TextField(
                            controller: _searchController,
                            decoration: const InputDecoration(
                              hintText: 'Buscar talleres o repuestos',
                              prefixIcon: Icon(Icons.search, color: AppColors.accentOrange, size: 22),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => _showFilterModal(context),
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.orangeGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: AppColors.accentOrange.withOpacity(0.35), blurRadius: 10),
                            ],
                          ),
                          child: const Icon(Icons.tune, color: Color(0xFF160B00), size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickFilters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final filter = _quickFilters[i];
                        final isSel = filter == _selectedFilter;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: isSel ? AppColors.orangeGradient : null,
                              color: isSel ? null : const Color(0xFF0F131A).withOpacity(0.95),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: isSel ? Colors.transparent : AppColors.cardBorder),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              filter,
                              style: TextStyle(
                                color: isSel ? const Color(0xFF160B00) : AppColors.textSecondary,
                                fontWeight: isSel ? FontWeight.w700 : FontWeight.w500,
                                fontSize: 12.5,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Workshop Card
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: CustomCard(
              padding: const EdgeInsets.all(18),
              borderColor: AppColors.cardBorderLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        selectedWs.name,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: (selectedWs.openNow ? AppColors.statusGreen : AppColors.textMuted).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          selectedWs.openNow ? 'Abierto' : 'Cerrado',
                          style: TextStyle(
                            color: selectedWs.openNow ? AppColors.statusGreen : AppColors.textMuted,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, color: AppColors.statusYellow, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        '${selectedWs.rating}',
                        style: const TextStyle(color: AppColors.statusYellow, fontWeight: FontWeight.w700, fontSize: 13),
                      ),
                      Text(
                        ' · ${selectedWs.distance} · ${selectedWs.category}',
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const StatusPill(label: 'Mecánica', color: AppColors.accentOrange),
                      const SizedBox(width: 8),
                      if (selectedWs.hasParts)
                        const StatusPill(label: 'Repuestos', color: AppColors.statusGreen),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: GlowingGradientButton(
                          height: 44,
                          text: 'Ver ruta',
                          icon: Icons.navigation_outlined,
                          onPressed: () {},
                        ),
                      ),
                      const SizedBox(width: 10),
                      Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceInput,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.phone_outlined, color: Colors.white, size: 20),
                          onPressed: () {},
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MapPainter extends CustomPainter {
  final List<Workshop> workshops;
  final String selectedId;

  MapPainter({required this.workshops, required this.selectedId});

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = const Color(0xFF0F141D);
    final roadPaint = Paint()
      ..color = const Color(0xFF1B222E)
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;

    final roadDashPaint = Paint()
      ..color = const Color(0xFF263040)
      ..strokeWidth = 1.5;

    // Background blocks (city blocks)
    canvas.drawRect(Rect.fromLTWH(20, 100, 100, 120), bgPaint);
    canvas.drawRect(Rect.fromLTWH(140, 100, 110, 140), bgPaint);
    canvas.drawRect(Rect.fromLTWH(270, 90, 100, 150), bgPaint);
    canvas.drawRect(Rect.fromLTWH(30, 260, 120, 150), bgPaint);
    canvas.drawRect(Rect.fromLTWH(170, 270, 120, 130), bgPaint);
    canvas.drawRect(Rect.fromLTWH(300, 260, 90, 140), bgPaint);
    canvas.drawRect(Rect.fromLTWH(20, 440, 110, 160), bgPaint);
    canvas.drawRect(Rect.fromLTWH(150, 430, 140, 150), bgPaint);
    canvas.drawRect(Rect.fromLTWH(310, 430, 80, 160), bgPaint);

    // Streets
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.55), Offset(size.width, size.height * 0.55), roadPaint);
    canvas.drawLine(Offset(size.width * 0.35, 0), Offset(size.width * 0.35, size.height), roadPaint);
    canvas.drawLine(Offset(size.width * 0.72, 0), Offset(size.width * 0.72, size.height), roadPaint);
    canvas.drawLine(Offset(0, size.height * 0.75), Offset(size.width, size.height * 0.2), roadPaint);

    // Dashed centerlines
    canvas.drawLine(Offset(0, size.height * 0.3), Offset(size.width, size.height * 0.3), roadDashPaint);
    canvas.drawLine(Offset(0, size.height * 0.55), Offset(size.width, size.height * 0.55), roadDashPaint);
    canvas.drawLine(Offset(size.width * 0.35, 0), Offset(size.width * 0.35, size.height), roadDashPaint);
    canvas.drawLine(Offset(size.width * 0.72, 0), Offset(size.width * 0.72, size.height), roadDashPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
