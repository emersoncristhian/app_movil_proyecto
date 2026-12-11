import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/service_item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AddServiceScreen extends StatefulWidget {
  const AddServiceScreen({super.key});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  String _selectedServiceType = 'Cambio de aceite';
  final List<String> _serviceTypes = [
    'Cambio de aceite',
    'Pastillas de freno',
    'Bujías',
    'Limpieza de cadena',
    'Filtro de aire',
    'Líquido de frenos',
    'Revisión general',
  ];

  ServiceStatus _selectedStatus = ServiceStatus.completado;
  DateTime _selectedDate = DateTime.now();
  late TextEditingController _kmController;
  final _costController = TextEditingController(text: '850.00');
  final _notesController = TextEditingController();
  bool _notifyBefore = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final bike = context.read<AppState>().selectedBike;
    _kmController = TextEditingController(text: '${bike?.currentKm ?? 0}');
  }

  @override
  void dispose() {
    _kmController.dispose();
    _costController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _handleSaveService() async {
    final state = context.read<AppState>();
    final bike = state.selectedBike;
    if (bike == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Primero agrega una moto en tu Garage'),
          backgroundColor: AppColors.statusRed,
        ),
      );
      return;
    }

    final km = int.tryParse(_kmController.text.trim()) ?? bike.currentKm;
    final cost = double.tryParse(_costController.text.trim()) ?? 0.0;

    String category = 'Otros';
    if (_selectedServiceType.contains('aceite')) category = 'Aceite';
    if (_selectedServiceType.contains('freno')) category = 'Frenos';
    if (_selectedServiceType.contains('Bujía')) category = 'Bujías';

    setState(() => _saving = true);
    final error = await state.addService(
      bike: bike,
      title: _selectedServiceType,
      category: category,
      status: _selectedStatus,
      recordedKm: km,
      dueKm: _selectedStatus == ServiceStatus.revisionCercana ? km + 500 : km,
      cost: cost,
      serviceDate: _selectedDate,
      notes: _notesController.text.trim(),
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
      const SnackBar(
        content: Text('¡Servicio registrado exitosamente!'),
        backgroundColor: AppColors.statusGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final bike = state.selectedBike;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Registrar servicio', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: bike == null
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Agrega primero una moto en Mi Garage para registrar servicios.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Bike selector card
                  CustomCard(
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.accentOrange.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.two_wheeler, color: AppColors.accentOrange, size: 22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(bike.fullName, style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 15)),
                              const Text('Vehículo seleccionado', style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            ],
                          ),
                        ),
                        const Icon(Icons.check, color: AppColors.statusGreen),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tipo de servicio
                  const Text('Tipo de servicio', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInput,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedServiceType,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceDark,
                        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.accentOrange),
                        items: _serviceTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type, style: const TextStyle(color: Colors.white, fontSize: 15)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedServiceType = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Estado
                  const Text('Estado del servicio', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceInput,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<ServiceStatus>(
                        value: _selectedStatus,
                        isExpanded: true,
                        dropdownColor: AppColors.surfaceDark,
                        icon: const Icon(Icons.keyboard_arrow_down, color: AppColors.accentOrange),
                        items: const [
                          DropdownMenuItem(
                            value: ServiceStatus.completado,
                            child: Text('Completado (Historial)', style: TextStyle(color: Colors.white, fontSize: 15)),
                          ),
                          DropdownMenuItem(
                            value: ServiceStatus.revisionCercana,
                            child: Text('Recordatorio · Revisión cercana', style: TextStyle(color: Colors.white, fontSize: 15)),
                          ),
                          DropdownMenuItem(
                            value: ServiceStatus.vencido,
                            child: Text('Alerta · Vencido', style: TextStyle(color: Colors.white, fontSize: 15)),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => _selectedStatus = val);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Fecha y Kilometraje
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Fecha', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            GestureDetector(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _selectedDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) setState(() => _selectedDate = picked);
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
                                    const Icon(Icons.calendar_today_outlined, color: AppColors.accentOrange, size: 18),
                                    const SizedBox(width: 8),
                                    Text(
                                      DateFormat('dd/MM/yyyy').format(_selectedDate),
                                      style: const TextStyle(color: Colors.white, fontSize: 14),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Kilometraje', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _kmController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                hintText: '18450',
                                suffixText: 'km',
                                suffixStyle: TextStyle(color: AppColors.textMuted),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Costo
                  const Text('Costo', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _costController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      prefixText: '\$ ',
                      prefixStyle: TextStyle(color: AppColors.accentOrange, fontWeight: FontWeight.w700, fontSize: 16),
                      suffixText: 'MXN',
                      suffixStyle: TextStyle(color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Notas
                  const Text('Notas', style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Aceite 10W-40 sintético completo, filtro nuevo instalado...',
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Toggle recordatorio
                  CustomCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Avisarme 500 km antes', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                        Switch(
                          value: _notifyBefore,
                          activeThumbColor: AppColors.accentOrange,
                          onChanged: (val) => setState(() => _notifyBefore = val),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  GlowingGradientButton(
                    text: _saving ? 'Guardando...' : 'Guardar servicio',
                    onPressed: _saving ? () {} : _handleSaveService,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
