import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/motorcycle.dart';
import '../providers/app_state.dart';
import '../theme/app_theme.dart';
import 'common_widgets.dart';

Future<void> showSosEmergencySheet(
  BuildContext context, {
  double? initialLat,
  double? initialLng,
  String? locationLabel,
}) async {
  final state = context.read<AppState>();
  Motorcycle? selectedBike = state.selectedBike;
  String issueType = 'Pinchazo / Llanta';
  final issues = [
    'Pinchazo / Llanta',
    'Cadena rota o salida',
    'No enciende / Batería',
    'Falla de frenos',
    'Recalentamiento / Motor',
    'Sin combustible',
    'Otro problema en ruta',
  ];
  final notesCtrl = TextEditingController();
  double? lat = initialLat;
  double? lng = initialLng;
  bool sending = false;

  if (lat == null || lng == null) {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 5),
        ),
      );
      lat = pos.latitude;
      lng = pos.longitude;
    } catch (_) {}
  }

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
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
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.statusRed.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.sos, color: AppColors.statusRed, size: 24),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Auxilio mecánico SOS',
                          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Envía tu ubicación GPS exacta y el problema en ruta',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (state.bikes.isNotEmpty) ...[
                DropdownButtonFormField<String>(
                  initialValue: selectedBike?.id ?? state.bikes.first.id,
                  dropdownColor: AppColors.surfaceDark,
                  decoration: const InputDecoration(hintText: 'Moto'),
                  items: state.bikes
                      .map((b) => DropdownMenuItem(value: b.id, child: Text(b.fullName, style: const TextStyle(color: Colors.white))))
                      .toList(),
                  onChanged: (id) {
                    setModalState(() {
                      selectedBike = state.bikes.firstWhere((b) => b.id == id);
                    });
                  },
                ),
                const SizedBox(height: 12),
              ],
              DropdownButtonFormField<String>(
                initialValue: issueType,
                dropdownColor: AppColors.surfaceDark,
                decoration: const InputDecoration(hintText: '¿Qué sucedió?'),
                items: issues
                    .map((t) => DropdownMenuItem(value: t, child: Text(t, style: const TextStyle(color: Colors.white))))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setModalState(() => issueType = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: notesCtrl,
                maxLines: 2,
                decoration: const InputDecoration(hintText: 'Referencia (km de carretera, color de casco, etc.)'),
              ),
              const SizedBox(height: 10),
              Text(
                lat != null && lng != null
                    ? 'GPS listo: ${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}${locationLabel != null && locationLabel.isNotEmpty ? ' ($locationLabel)' : ''}'
                    : 'Sin GPS fijado (puedes enviar la solicitud igual)',
                style: TextStyle(
                  color: lat != null ? AppColors.statusGreen : AppColors.textMuted,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 16),
              GlowingGradientButton(
                text: sending ? 'Enviando SOS...' : 'Enviar alerta SOS a talleres',
                icon: Icons.warning_amber_rounded,
                onPressed: sending
                    ? () {}
                    : () async {
                        setModalState(() => sending = true);
                        final err = await state.sendSos(
                          bike: selectedBike,
                          issueType: issueType,
                          notes: notesCtrl.text.trim(),
                          lat: lat,
                          lng: lng,
                          locationLabel: locationLabel ?? state.detectedLocationLabel,
                        );
                        if (!ctx.mounted) return;
                        setModalState(() => sending = false);
                        Navigator.pop(ctx);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(err ?? '¡Alerta SOS enviada! Los talleres ya pueden ver tu ubicación.'),
                            backgroundColor: err != null ? AppColors.statusRed : AppColors.statusGreen,
                          ),
                        );
                      },
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.statusGreen),
                    foregroundColor: AppColors.statusGreen,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.chat_outlined, size: 18),
                  label: const Text('Compartir ubicación por WhatsApp'),
                  onPressed: () async {
                    final bikeTxt = selectedBike != null ? '${selectedBike!.fullName} (${selectedBike!.plate})' : 'mi moto';
                    final mapLink = (lat != null && lng != null)
                        ? ' https://maps.google.com/?q=$lat,$lng'
                        : '';
                    final msg = Uri.encodeComponent(
                      '¡Auxilio SOS MotoKm! Se malogró $bikeTxt ($issueType).${notesCtrl.text.trim().isNotEmpty ? ' Ref: ${notesCtrl.text.trim()}.' : ''} Mi ubicación:$mapLink',
                    );
                    await launchUrl(
                      Uri.parse('https://wa.me/?text=$msg'),
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
