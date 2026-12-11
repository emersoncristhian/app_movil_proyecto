import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'part_stores_screen.dart';

class PartsCatalogScreen extends StatefulWidget {
  const PartsCatalogScreen({super.key});

  @override
  State<PartsCatalogScreen> createState() => _PartsCatalogScreenState();
}

class _PartsCatalogScreenState extends State<PartsCatalogScreen> {
  String _selectedCategory = 'Todos';
  bool _filterByBike = false;
  final TextEditingController _searchController = TextEditingController();

  void _showBikeFilterPicker(BuildContext context, AppState state) {
    showModalBottomSheet(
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
            const Text(
              'Filtrar por motocicleta',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.apps, color: AppColors.accentOrange),
              title: const Text('Todas las motos', style: TextStyle(color: Colors.white)),
              trailing: !_filterByBike ? const Icon(Icons.check, color: AppColors.accentOrange) : null,
              onTap: () {
                setState(() => _filterByBike = false);
                Navigator.pop(ctx);
              },
            ),
            ...state.bikes.map((bike) {
              final selected = _filterByBike && state.selectedBike?.id == bike.id;
              return ListTile(
                leading: const Icon(Icons.two_wheeler, color: AppColors.accentOrange),
                title: Text(bike.fullName, style: const TextStyle(color: Colors.white)),
                trailing: selected ? const Icon(Icons.check, color: AppColors.accentOrange) : null,
                onTap: () {
                  state.selectBike(bike);
                  setState(() => _filterByBike = true);
                  Navigator.pop(ctx);
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Frenos', 'icon': Icons.disc_full_outlined, 'color': AppColors.statusRed},
    {'name': 'Motor', 'icon': Icons.build_circle_outlined, 'color': AppColors.statusYellow},
    {'name': 'Transmisión', 'icon': Icons.settings_outlined, 'color': AppColors.accentOrange},
    {'name': 'Eléctrico', 'icon': Icons.bolt_outlined, 'color': AppColors.statusBlue},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _searchController.text.trim().toLowerCase();

    final filteredParts = state.parts.where((p) {
      if (_selectedCategory != 'Todos' && p.category != _selectedCategory) {
        return false;
      }
      if (_filterByBike && state.selectedBike != null) {
        final comp = p.compatibility.toLowerCase();
        final bike = state.selectedBike!;
        final matchesBike = comp.contains('universal') ||
            comp.contains(bike.brand.toLowerCase()) ||
            comp.contains(bike.model.toLowerCase());
        if (!matchesBike) return false;
      }
      if (query.isNotEmpty) {
        return p.name.toLowerCase().contains(query) ||
            p.category.toLowerCase().contains(query) ||
            p.compatibility.toLowerCase().contains(query);
      }
      return true;
    }).toList();

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: state.loadCatalogData,
          color: AppColors.accentOrange,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'REPUESTOS PARA TU MOTO',
                          style: TextStyle(
                            color: AppColors.accentOrange,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2.4,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Repuestos',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    GestureDetector(
                      onTap: () => _showBikeFilterPicker(context, state),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.accentOrange.withValues(alpha: 0.13),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.accentOrange.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              _filterByBike ? (state.selectedBike?.model ?? 'Todas') : 'Todas',
                              style: const TextStyle(
                                color: AppColors.accentOrange,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.keyboard_arrow_down, color: AppColors.accentOrange, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Search Bar
                TextField(
                  controller: _searchController,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Buscar pastillas, filtros, bujías...',
                    prefixIcon: Icon(Icons.search, color: AppColors.accentOrange, size: 22),
                  ),
                ),
                const SizedBox(height: 22),

                // Categories Header
                Row(
                  children: [
                    Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    const Text('Categorías', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 14),

                // Categories Grid
                Row(
                  children: _categories.map((cat) {
                    final isSel = _selectedCategory == cat['name'];
                    final Color catColor = cat['color'];
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = isSel ? 'Todos' : cat['name'];
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          decoration: BoxDecoration(
                            color: isSel ? catColor.withValues(alpha: 0.18) : AppColors.surfaceCard,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSel ? catColor : AppColors.cardBorder,
                              width: isSel ? 1.5 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(cat['icon'], color: catColor, size: 26),
                              const SizedBox(height: 8),
                              Text(
                                cat['name'],
                                style: TextStyle(
                                  color: isSel ? Colors.white : AppColors.textSecondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Catalog List
                Row(
                  children: [
                    Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    const Text('Ofertas disponibles', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                  ],
                ),
                const SizedBox(height: 14),

                if (filteredParts.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        'No se encontraron repuestos disponibles.',
                        style: TextStyle(color: AppColors.textMuted),
                      ),
                    ),
                  )
                else
                  ...filteredParts.map((part) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CustomCard(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => PartStoresScreen(part: part),
                            ),
                          );
                        },
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFF181C26),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: AppColors.cardBorder),
                              ),
                              child: const Icon(Icons.settings, color: Color(0xFF7A8494), size: 28),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    part.name,
                                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5, color: Colors.white),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    part.compatibility,
                                    style: const TextStyle(color: AppColors.textSecondary, fontSize: 11.5),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${part.storesCount} tiendas disponibles',
                                    style: const TextStyle(color: AppColors.accentOrange, fontSize: 11, fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text('Desde', style: TextStyle(color: AppColors.textMuted, fontSize: 10.5)),
                                Text(
                                  '\$${part.bestPrice.toStringAsFixed(0)}',
                                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                                ),
                                const SizedBox(height: 4),
                                const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentOrange),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
