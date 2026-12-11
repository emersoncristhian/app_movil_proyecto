import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AddBikeScreen extends StatefulWidget {
  const AddBikeScreen({super.key});

  @override
  State<AddBikeScreen> createState() => _AddBikeScreenState();
}

class _AddBikeScreenState extends State<AddBikeScreen> {
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _yearController = TextEditingController(text: '2024');
  final _plateController = TextEditingController();
  final _kmController = TextEditingController(text: '0');
  String? _photoDataUrl;
  bool _saving = false;

  final List<String> _popularBrands = [
    'Yamaha', 'Honda', 'Bajaj', 'KTM', 'Suzuki', 'Kawasaki', 'BMW', 'Italika', 'Vento', 'Ducati'
  ];

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _yearController.dispose();
    _plateController.dispose();
    _kmController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    final brand = _brandController.text.trim();
    final model = _modelController.text.trim();
    if (brand.isEmpty || model.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor ingresa la marca y modelo')),
      );
      return;
    }

    setState(() => _saving = true);
    final state = context.read<AppState>();
    String? finalPhotoUrl = _photoDataUrl;
    if (finalPhotoUrl != null && finalPhotoUrl.startsWith('data:image/')) {
      finalPhotoUrl = await state.uploadBikePhoto(finalPhotoUrl);
    }
    if (!mounted) return;
    final error = await state.addBike(
          brand: brand,
          model: model,
          year: int.tryParse(_yearController.text.trim()) ?? 2024,
          plate: _plateController.text.trim().isNotEmpty ? _plateController.text.trim() : 'S/P',
          currentKm: int.tryParse(_kmController.text.trim()) ?? 0,
          photoUrl: finalPhotoUrl,
        );
    if (!mounted) return;
    setState(() => _saving = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.statusRed),
      );
      return;
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('¡$brand $model agregada a tu garage!'),
        backgroundColor: AppColors.statusGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Nuevo vehículo',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Add Photo Picker
            GestureDetector(
              onTap: () async {
                final picked = await pickBikePhotoDataUrl();
                if (picked != null && mounted) {
                  setState(() => _photoDataUrl = picked);
                }
              },
              child: Column(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1117),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.accentOrange.withValues(alpha: 0.6),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentOrange.withValues(alpha: 0.2),
                          blurRadius: 15,
                        ),
                      ],
                    ),
                    child: _photoDataUrl != null
                        ? BikePhotoView(photoUrl: _photoDataUrl, iconSize: 36)
                        : const Icon(Icons.camera_alt_outlined, color: AppColors.accentOrange, size: 36),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _photoDataUrl != null ? 'Cambiar foto' : 'Agregar foto',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'JPG o PNG · desde tu galería',
                    style: TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Form
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Marca',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _brandController,
                  decoration: InputDecoration(
                    hintText: 'Selecciona o escribe la marca',
                    suffixIcon: PopupMenuButton<String>(
                      icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.accentOrange),
                      onSelected: (val) => setState(() => _brandController.text = val),
                      itemBuilder: (_) => _popularBrands.map((b) => PopupMenuItem(value: b, child: Text(b))).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 18),

                const Text(
                  'Modelo',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _modelController,
                  decoration: const InputDecoration(
                    hintText: 'Ej. CB 250, R15, NS200, Duke...',
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Año',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _yearController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: '2024'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Kilometraje',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _kmController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(hintText: '0 km'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                const Text(
                  'Placa',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _plateController,
                  decoration: const InputDecoration(
                    hintText: 'Ej. 4F2H-8K (opcional)',
                  ),
                ),
                const SizedBox(height: 30),

                GlowingGradientButton(
                  text: _saving ? 'Guardando...' : 'Guardar vehículo',
                  onPressed: _saving ? () {} : _handleSave,
                ),
                const SizedBox(height: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
