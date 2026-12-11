import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../models/motorcycle.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class DocumentsScreen extends StatelessWidget {
  final Motorcycle? bike;

  const DocumentsScreen({super.key, this.bike});

  void _showAddDocumentModal(BuildContext context, AppState state) {
    String selectedType = 'SOAT';
    final types = [
      'SOAT',
      'Revisión Técnica',
      'Tarjeta de Propiedad',
      'Licencia',
      'Otro',
    ];
    final numberCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    DateTime expiresOn = DateTime.now().add(const Duration(days: 180));
    String? bikeId = bike?.id ?? state.selectedBike?.id;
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
                  'Registrar documento',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: selectedType,
                  dropdownColor: AppColors.surfaceDark,
                  decoration: const InputDecoration(hintText: 'Tipo de documento'),
                  items: types
                      .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(color: Colors.white))))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => selectedType = v);
                  },
                ),
                const SizedBox(height: 12),
                if (state.bikes.isNotEmpty) ...[
                  DropdownButtonFormField<String?>(
                    initialValue: bikeId,
                    dropdownColor: AppColors.surfaceDark,
                    decoration: const InputDecoration(hintText: 'Moto asociada'),
                    items: [
                      const DropdownMenuItem<String?>(
                        value: null,
                        child: Text('General / Conductor', style: TextStyle(color: Colors.white)),
                      ),
                      ...state.bikes.map(
                        (b) => DropdownMenuItem<String?>(
                          value: b.id,
                          child: Text(b.fullName, style: const TextStyle(color: Colors.white)),
                        ),
                      ),
                    ],
                    onChanged: (v) => setModalState(() => bikeId = v),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: numberCtrl,
                  decoration: const InputDecoration(hintText: 'Número / Póliza (opcional)'),
                ),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: modalCtx,
                      initialDate: expiresOn,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2040),
                    );
                    if (picked != null) {
                      setModalState(() => expiresOn = picked);
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInput,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.event, color: AppColors.accentOrange, size: 18),
                        const SizedBox(width: 10),
                        Text(
                          'Vence: ${DateFormat('yyyy-MM-dd').format(expiresOn)}',
                          style: const TextStyle(color: Colors.white, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(hintText: 'Notas (opcional)'),
                ),
                const SizedBox(height: 20),
                GlowingGradientButton(
                  text: saving ? 'Guardando...' : 'Guardar documento',
                  onPressed: saving
                      ? () {}
                      : () async {
                          setModalState(() => saving = true);
                          final err = await state.addDocument(
                            motorcycleId: bikeId,
                            docType: selectedType,
                            docNumber: numberCtrl.text.trim(),
                            expiresOn: DateFormat('yyyy-MM-dd').format(expiresOn),
                            notes: notesCtrl.text.trim(),
                          );
                          if (!ctx.mounted) return;
                          setModalState(() => saving = false);
                          Navigator.pop(ctx);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err ?? 'Documento guardado'),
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final docs = bike != null ? state.documentsForBike(bike!.id) : state.documents;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          bike != null ? 'Documentos · ${bike!.model}' : 'Documentos legales',
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.accentOrange,
        foregroundColor: const Color(0xFF160B00),
        shape: const CircleBorder(),
        onPressed: () => _showAddDocumentModal(context, state),
        child: const Icon(Icons.add, size: 28),
      ),
      body: docs.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.badge_outlined, size: 52, color: AppColors.accentOrange),
                    const SizedBox(height: 12),
                    const Text(
                      'Sin documentos registrados',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Guarda tu SOAT, Revisión Técnica o Licencia para recibir alertas antes de vencer.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
                    ),
                    const SizedBox(height: 18),
                    GlowingGradientButton(
                      width: 220,
                      height: 46,
                      text: 'Agregar documento',
                      onPressed: () => _showAddDocumentModal(context, state),
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              itemCount: docs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, i) {
                final doc = docs[i];
                final days = doc.daysLeft;
                final color = doc.isExpired
                    ? AppColors.statusRed
                    : doc.isExpiringSoon
                        ? AppColors.statusYellow
                        : AppColors.statusGreen;
                final statusLabel = doc.isExpired
                    ? 'VENCIDO'
                    : doc.isExpiringSoon
                        ? 'EN $days DÍAS'
                        : 'VIGENTE';

                return CustomCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.14),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.description_outlined, color: color, size: 22),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              doc.docType,
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 15),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${doc.bikeName}${doc.docNumber.isNotEmpty ? ' · ${doc.docNumber}' : ''}',
                              style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Vence: ${doc.expiresOn}',
                              style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          StatusPill(label: statusLabel, color: color),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: AppColors.textMuted, size: 18),
                            onPressed: () => state.deleteDocument(doc.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
