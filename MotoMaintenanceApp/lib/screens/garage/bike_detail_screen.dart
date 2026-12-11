import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/motorcycle.dart';
import '../../models/service_item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'documents_screen.dart';

class BikeDetailScreen extends StatefulWidget {
  final Motorcycle bike;

  const BikeDetailScreen({super.key, required this.bike});

  @override
  State<BikeDetailScreen> createState() => _BikeDetailScreenState();
}

class _BikeDetailScreenState extends State<BikeDetailScreen> {
  final _kmController = TextEditingController();
  bool _updating = false;

  @override
  void dispose() {
    _kmController.dispose();
    super.dispose();
  }

  Future<void> _handleUpdateKm() async {
    final newKm = int.tryParse(_kmController.text.trim());
    if (newKm == null || newKm < 0) return;

    setState(() => _updating = true);
    final error = await context.read<AppState>().updateBikeKm(widget.bike.id, newKm);
    if (!mounted) return;
    setState(() => _updating = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.statusRed),
      );
      return;
    }

    _kmController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Kilometraje actualizado y alertas recalculadas!'),
        backgroundColor: AppColors.statusGreen,
      ),
    );
  }

  Future<void> _handleChangePhoto(Motorcycle currentBike) async {
    final picked = await pickBikePhotoDataUrl();
    if (picked == null || !mounted) return;
    final state = context.read<AppState>();
    final uploadedUrl = await state.uploadBikePhoto(picked);
    if (!mounted) return;
    final err = await state.updateBike(
      bikeId: currentBike.id,
      photoUrl: uploadedUrl,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(err ?? 'Foto actualizada'),
        backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
      ),
    );
  }

  void _showEditBikeModal(Motorcycle currentBike) {
    final brandCtrl = TextEditingController(text: currentBike.brand);
    final modelCtrl = TextEditingController(text: currentBike.model);
    final yearCtrl = TextEditingController(text: '${currentBike.year}');
    final plateCtrl = TextEditingController(text: currentBike.plate);
    bool saving = false;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (modalCtx, setModalState) {
            return Padding(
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
                    'Editar motocicleta',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  TextField(controller: brandCtrl, decoration: const InputDecoration(hintText: 'Marca')),
                  const SizedBox(height: 12),
                  TextField(controller: modelCtrl, decoration: const InputDecoration(hintText: 'Modelo')),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: yearCtrl,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(hintText: 'Año'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(controller: plateCtrl, decoration: const InputDecoration(hintText: 'Placa')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  GlowingGradientButton(
                    text: saving ? 'Guardando...' : 'Guardar cambios',
                    onPressed: saving
                        ? () {}
                        : () async {
                            setModalState(() => saving = true);
                            final err = await context.read<AppState>().updateBike(
                                  bikeId: currentBike.id,
                                  brand: brandCtrl.text.trim(),
                                  model: modelCtrl.text.trim(),
                                  year: int.tryParse(yearCtrl.text.trim()),
                                  plate: plateCtrl.text.trim(),
                                );
                            if (!ctx.mounted) return;
                            setModalState(() => saving = false);
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(err ?? 'Motocicleta actualizada'),
                                backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
                              ),
                            );
                          },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _confirmDeleteBike(Motorcycle currentBike) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text('Eliminar moto', style: TextStyle(color: Colors.white)),
        content: Text(
          '¿Seguro que deseas eliminar ${currentBike.fullName} y todo su historial?',
          style: const TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar', style: TextStyle(color: AppColors.textMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar', style: TextStyle(color: AppColors.statusRed)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final err = await context.read<AppState>().deleteBike(currentBike.id);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(err), backgroundColor: AppColors.statusRed),
      );
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${currentBike.fullName} eliminada'),
        backgroundColor: AppColors.statusGreen,
      ),
    );
  }

  Future<void> _handleServiceAction(ServiceItem srv) async {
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
            const SizedBox(height: 6),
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

    if (!mounted || action == null) return;
    final state = context.read<AppState>();
    final err = action == 'complete'
        ? await state.completeService(srv.id)
        : await state.deleteService(srv.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          err ?? (action == 'complete' ? 'Servicio completado' : 'Servicio eliminado'),
        ),
        backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final currentBike = state.bikes.firstWhere(
      (b) => b.id == widget.bike.id,
      orElse: () => widget.bike,
    );
    final bikeServices = state.servicesForBike(currentBike.id);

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
            onPressed: () => _showEditBikeModal(currentBike),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.statusRed),
            onPressed: () => _confirmDeleteBike(currentBike),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Big Photo Card
            GestureDetector(
              onTap: () => _handleChangePhoto(currentBike),
              child: Container(
                width: double.infinity,
                height: 180,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: const Color(0xFF181C26),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.cardBorder),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    BikePhotoView(photoUrl: currentBike.photoUrl, iconSize: 90),
                    Positioned(
                      right: 14,
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1117),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.accentOrange.withValues(alpha: 0.6),
                          ),
                        ),
                        child: const Icon(Icons.camera_alt_outlined, color: AppColors.accentOrange, size: 18),
                      ),
                    ),
                  ],
                ),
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
                    state.formatDistanceValue(currentBike.currentKm),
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
                        onPressed: _updating ? null : _handleUpdateKm,
                        child: Text(
                          _updating ? '...' : 'Actualizar',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentBike.lastUpdated,
                    style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            CustomCard(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DocumentsScreen(bike: currentBike)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: const Row(
                children: [
                  Icon(Icons.badge_outlined, color: AppColors.accentOrange),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Documentos legales (SOAT / Revisión)',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.accentOrange),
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

            if (bikeServices.isEmpty)
              const CustomCard(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Text(
                  'Sin alertas activas para esta moto.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            else
              ...bikeServices.map((srv) {
                final color = srv.status == ServiceStatus.vencido
                    ? AppColors.statusRed
                    : srv.status == ServiceStatus.revisionCercana
                        ? AppColors.statusYellow
                        : AppColors.statusGreen;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: CustomCard(
                    onTap: () => _handleServiceAction(srv),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    child: Row(
                      children: [
                        Icon(Icons.circle, size: 10, color: color),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(srv.title, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.white)),
                        ),
                        Text(srv.statusLabel, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 11.5)),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
