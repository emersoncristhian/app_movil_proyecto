import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motorcycle.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class BikeDetailScreen extends StatefulWidget {
  final Motorcycle bike;

  const BikeDetailScreen({super.key, required this.bike});

  @override
  State<BikeDetailScreen> createState() => _BikeDetailScreenState();
}

class _BikeDetailScreenState extends State<BikeDetailScreen> {
  final _kmController = TextEditingController();

  @override
  void dispose() {
    _kmController.dispose();
    super.dispose();
  }

  void _handleUpdateKm() {
    final newKm = int.tryParse(_kmController.text.trim());
    if (newKm != null && newKm > 0) {
      context.read<AppState>().updateBikeKm(widget.bike.id, newKm);
      _kmController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Kilometraje actualizado correctamente!'),
          backgroundColor: AppColors.statusGreen,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentBike = state.bikes.firstWhere(
      (b) => b.id == widget.bike.id,
      orElse: () => widget.bike,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          currentBike.fullName,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.accentOrange),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big Photo Card
            Container(
              width: double.infinity,
              height: 180,
              decoration: BoxDecoration(
                color: const Color(0xFF181C26),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.two_wheeler,
                    size: 90,
                    color: Color(0xFF7A8494),
                  ),
                  Positioned(
                    right: 14,
                    bottom: 14,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E1117),
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.accentOrange.withOpacity(0.6)),
                      ),
                      child: const Icon(Icons.camera_alt_outlined, color: AppColors.accentOrange, size: 18),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Especificaciones Grid 2x2
            Row(
              children: [
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MARCA', style: TextStyle(color: AppColors.accentOrange, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text(currentBike.brand, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('MODELO', style: TextStyle(color: AppColors.accentOrange, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text(currentBike.model, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AÑO', style: TextStyle(color: AppColors.accentOrange, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text('${currentBike.year}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('PLACA', style: TextStyle(color: AppColors.accentOrange, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
                        const SizedBox(height: 4),
                        Text(currentBike.plate, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Actualizador de Kilometraje
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Kilometraje actual',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${currentBike.currentKm.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]},')} km',
                    style: const TextStyle(
                      color: AppColors.accentOrange,
                      fontSize: 30,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _kmController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Nueva lectura (km)',
                            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentOrange,
                          foregroundColor: const Color(0xFF160B00),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _handleUpdateKm,
                        child: const Text('Actualizar', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Última actualización: hoy, 09:41',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Estado de Servicios
            Row(
              children: [
                Container(width: 4, height: 18, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 8),
                const Text(
                  'Estado de servicios',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 14),

            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: const Row(
                children: [
                  Icon(Icons.circle, size: 10, color: AppColors.statusRed),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Pastillas de freno', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                  Text('VENCIDO', style: TextStyle(color: AppColors.statusRed, fontWeight: FontWeight.w700, fontSize: 11.5)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            CustomCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: const Row(
                children: [
                  Icon(Icons.circle, size: 10, color: AppColors.statusYellow),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Cambio de aceite', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                  ),
                  Text('REVISIÓN CERCANA', style: TextStyle(color: AppColors.statusYellow, fontWeight: FontWeight.w700, fontSize: 11.5)),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
