import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ExpensesFuelScreen extends StatelessWidget {
  const ExpensesFuelScreen({super.key});

  void _showAddFuelModal(BuildContext context, AppState state) {
    final bike = state.selectedBike;
    if (bike == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Agrega primero una moto en Mi Garage'),
          backgroundColor: AppColors.statusRed,
        ),
      );
      return;
    }

    String bikeId = bike.id;
    final kmCtrl = TextEditingController(text: '${bike.currentKm}');
    final litersCtrl = TextEditingController(text: '10');
    final costCtrl = TextEditingController(text: '200');
    final notesCtrl = TextEditingController();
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
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Registrar recarga de combustible',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: bikeId,
                  dropdownColor: AppColors.surfaceDark,
                  decoration: const InputDecoration(hintText: 'Moto'),
                  items: state.bikes
                      .map((b) => DropdownMenuItem(value: b.id, child: Text(b.fullName, style: const TextStyle(color: Colors.white))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => bikeId = v);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: kmCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Odómetro actual (km)'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: litersCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Litros (ej. 10.5)'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: costCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(hintText: 'Costo total'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(hintText: 'Notas (ej. Gasolina 95)'),
                ),
                const SizedBox(height: 20),
                GlowingGradientButton(
                  text: saving ? 'Guardando...' : 'Guardar recarga',
                  onPressed: saving
                      ? () {}
                      : () async {
                          setModalState(() => saving = true);
                          final err = await state.addFuelLog(
                            motorcycleId: bikeId,
                            odometerKm: int.tryParse(kmCtrl.text.trim()) ?? bike.currentKm,
                            liters: double.tryParse(litersCtrl.text.trim()) ?? 1.0,
                            totalCost: double.tryParse(costCtrl.text.trim()) ?? 0.0,
                            fillDate: DateTime.now(),
                            notes: notesCtrl.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          setModalState(() => saving = false);
                          Navigator.pop(ctx);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err ?? 'Recarga guardada'),
                              backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
                            ),
                          );
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _exportReport(BuildContext context, AppState state) async {
    final report = state.buildMaintenanceReportText(bike: state.selectedBike);
    await Clipboard.setData(ClipboardData(text: report));
    if (!context.mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: const Text('Hoja de vida copiada', style: TextStyle(color: Colors.white)),
        content: SingleChildScrollView(
          child: Text(
            report,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12, height: 1.4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: AppColors.accentOrange)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final totalServices = state.totalServicesSpent;
    final totalFuel = state.totalFuelSpent;
    final grandTotal = totalServices + totalFuel;
    final kmPerL = state.averageKmPerLiter(bikeId: state.selectedBike?.id);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Gastos y Combustible', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
        actions: [
          IconButton(
            tooltip: 'Exportar hoja de vida',
            icon: const Icon(Icons.ios_share, color: AppColors.accentOrange),
            onPressed: () => _exportReport(context, state),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentOrange,
        foregroundColor: const Color(0xFF160B00),
        shape: const CircleBorder(),
        onPressed: () => _showAddFuelModal(context, state),
        child: const Icon(Icons.local_gas_station, size: 24),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Resumen financiero
            CustomCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('INVERSIÓN TOTAL', style: TextStyle(color: AppColors.accentOrange, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 1.4)),
                  const SizedBox(height: 6),
                  Text(
                    '\$${grandTotal.toStringAsFixed(0)}',
                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Servicios', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                            Text('\$${totalServices.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.statusGreen, fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Combustible', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                            Text('\$${totalFuel.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.statusYellow, fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Rendimiento', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                            Text(
                              kmPerL != null ? '${kmPerL.toStringAsFixed(1)} km/L' : '—',
                              style: const TextStyle(color: AppColors.accentOrange, fontSize: 16, fontWeight: FontWeight.w700),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            GlowingGradientButton(
              height: 46,
              text: 'Exportar hoja de vida técnica',
              icon: Icons.description_outlined,
              onPressed: () => _exportReport(context, state),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 8),
                const Text('Recargas de combustible', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 14),

            if (state.fuelLogs.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(18),
                child: Text(
                  'Registra al menos 2 recargas de combustible para calcular tu rendimiento en km/L.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                ),
              )
            else
              ...state.fuelLogs.map((log) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CustomCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.statusYellow.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.local_gas_station, color: AppColors.statusYellow, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${log.bikeName} · ${log.liters.toStringAsFixed(1)} L',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14.5),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${log.fillDate} · ${state.formatDistanceValue(log.odometerKm)}',
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '\$${log.totalCost.toStringAsFixed(0)}',
                          style: const TextStyle(color: AppColors.accentOrange, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, color: AppColors.textMuted, size: 18),
                          onPressed: () => state.deleteFuelLog(log.id),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }
}
