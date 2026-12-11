import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/workshop.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../../widgets/sos_sheet.dart';

class WorkshopsScreen extends StatefulWidget {
  const WorkshopsScreen({super.key});

  @override
  State<WorkshopsScreen> createState() => _WorkshopsScreenState();
}

class _WorkshopsScreenState extends State<WorkshopsScreen> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedFilter = 'Más cercanos';
  double _minRating = 0;
  double? _maxDistanceKm;

  Position? _currentPosition;
  Position? _lastDiscoveryPosition;
  bool _gpsLoading = false;
  String? _gpsStatusMessage;
  StreamSubscription<Position>? _positionSub;
  Timer? _searchDebounce;

  final List<String> _quickFilters = [
    'Más cercanos',
    'Abiertos ahora',
    'Repuestos',
    'Confianza ★4.5+',
  ];

  @override
  void initState() {
    super.initState();
    unawaited(_initLiveGps());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _positionSub?.cancel();
    _searchController.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _initLiveGps() async {
    if (!mounted) return;
    setState(() {
      _gpsLoading = true;
      _gpsStatusMessage = 'Obteniendo tu GPS en tiempo real...';
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (!mounted) return;
        setState(() {
          _gpsLoading = false;
          _gpsStatusMessage = 'GPS desactivado en el dispositivo';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        if (!mounted) return;
        setState(() {
          _gpsLoading = false;
          _gpsStatusMessage = 'Permiso de ubicación denegado';
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );
      if (!mounted) return;

      setState(() {
        _currentPosition = pos;
        _lastDiscoveryPosition = pos;
        _gpsLoading = false;
        _gpsStatusMessage = null;
      });
      _centerOnUser(pos);

      await context.read<AppState>().discoverWorkshops(
            lat: pos.latitude,
            lng: pos.longitude,
            query: _searchController.text,
          );

      await _positionSub?.cancel();
      _positionSub = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 15,
        ),
      ).listen((livePos) {
        if (!mounted) return;
        setState(() => _currentPosition = livePos);

        // Si el motociclista avanza > 5 km (otra ciudad/provincia), recargar talleres automáticamente
        if (_lastDiscoveryPosition != null) {
          final movedMeters = Geolocator.distanceBetween(
            _lastDiscoveryPosition!.latitude,
            _lastDiscoveryPosition!.longitude,
            livePos.latitude,
            livePos.longitude,
          );
          if (movedMeters >= 5000) {
            _lastDiscoveryPosition = livePos;
            unawaited(
              context.read<AppState>().discoverWorkshops(
                    lat: livePos.latitude,
                    lng: livePos.longitude,
                    query: _searchController.text,
                  ),
            );
          }
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _gpsLoading = false;
        _gpsStatusMessage = 'No se pudo obtener GPS';
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      final q = value.trim();
      if (q.isEmpty || q.length >= 2) {
        unawaited(
          context.read<AppState>().discoverWorkshops(
                lat: _currentPosition?.latitude,
                lng: _currentPosition?.longitude,
                query: q,
              ),
        );
      }
    });
  }

  void _centerOnUser(Position pos) {
    try {
      _mapController.move(LatLng(pos.latitude, pos.longitude), 13.5);
    } catch (_) {}
  }

  void _focusWorkshop(Workshop ws) {
    if (ws.lat != null && ws.lng != null) {
      try {
        _mapController.move(LatLng(ws.lat!, ws.lng!), 15.0);
      } catch (_) {}
    }
  }

  Future<void> _openGoogleMapsRoute(Workshop ws) async {
    final userLat = _currentPosition?.latitude;
    final userLng = _currentPosition?.longitude;

    Uri url;
    if (ws.lat != null && ws.lng != null) {
      final origin =
          userLat != null && userLng != null ? '&origin=$userLat,$userLng' : '';
      url = Uri.parse(
        'https://www.google.com/maps/dir/?api=1$origin&destination=${ws.lat},${ws.lng}&travelmode=driving',
      );
    } else {
      final query = Uri.encodeComponent('${ws.name}, ${ws.address}, ${ws.city}');
      url = Uri.parse('https://www.google.com/maps/search/?api=1&query=$query');
    }

    final launched = await launchUrl(url, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      _showInfoDialog(
        'Ruta hacia ${ws.name}',
        '${ws.address}${ws.city.isNotEmpty ? ', ${ws.city}' : ''}',
      );
    }
  }

  Future<void> _callWorkshop(Workshop ws) async {
    if (ws.phone.trim().isEmpty) {
      _showInfoDialog(ws.name, 'Este taller no tiene teléfono registrado.');
      return;
    }

    final telUri = Uri.parse('tel:${ws.phone.replaceAll(' ', '')}');
    final launched = await launchUrl(telUri);
    if (!launched && mounted) {
      _showInfoDialog('Teléfono de ${ws.name}', ws.phone);
    }
  }

  void _showInfoDialog(String title, String content) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceDark,
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(content, style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cerrar', style: TextStyle(color: AppColors.accentOrange)),
          ),
        ],
      ),
    );
  }

  void _showProvinceListModal(
    BuildContext context,
    List<Workshop> workshops,
    double? userLat,
    double? userLng,
  ) {
    final state = context.read<AppState>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, scrollController) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Talleres encontrados',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                            if (state.detectedLocationLabel.isNotEmpty)
                              Text(
                                state.detectedLocationLabel,
                                style: const TextStyle(color: AppColors.accentOrange, fontSize: 12),
                              ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: workshops.isEmpty
                        ? const Center(
                            child: Text(
                              'No se encontraron talleres en esta búsqueda.',
                              style: TextStyle(color: AppColors.textMuted),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollController,
                            itemCount: workshops.length,
                            separatorBuilder: (_, _) => const SizedBox(height: 10),
                            itemBuilder: (_, i) {
                              final ws = workshops[i];
                              final isSelected = ws.id == state.selectedWorkshop?.id;
                              return CustomCard(
                                onTap: () {
                                  state.selectWorkshop(ws);
                                  _focusWorkshop(ws);
                                  Navigator.pop(ctx);
                                },
                                borderColor: isSelected ? AppColors.accentOrange : null,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.accentOrange.withValues(alpha: 0.14),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.build_outlined, color: AppColors.accentOrange, size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            ws.name,
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14.5,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${ws.formattedDistanceFrom(userLat, userLng)} · ${ws.city.isNotEmpty ? ws.city : ws.address}',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    StatusPill(
                                      label: switch (ws.source) {
                                        'osm' => 'Mapa',
                                        'google' => 'Google',
                                        _ => 'MotoKm',
                                      },
                                      color: switch (ws.source) {
                                        'osm' => AppColors.statusBlue,
                                        'google' => AppColors.statusGreen,
                                        _ => AppColors.accentOrange,
                                      },
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showAddKnownWorkshopModal(BuildContext context) {
    final state = context.read<AppState>();
    final nameCtrl = TextEditingController();
    final addressCtrl = TextEditingController();
    final cityCtrl = TextEditingController(
      text: state.detectedLocationLabel.split(',').first.trim(),
    );
    final phoneCtrl = TextEditingController();
    bool hasParts = true;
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Registrar taller conocido',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: AppColors.textSecondary),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    Text(
                      _currentPosition != null
                          ? 'Se guardará en tu ubicación GPS actual (${_currentPosition!.latitude.toStringAsFixed(4)}, ${_currentPosition!.longitude.toStringAsFixed(4)})'
                          : 'Activa el GPS para guardar sus coordenadas exactas.',
                      style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(hintText: 'Nombre del taller (ej. Mecánica Don Pepe)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: addressCtrl,
                      decoration: const InputDecoration(hintText: 'Dirección o referencia en ruta'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: cityCtrl,
                            decoration: const InputDecoration(hintText: 'Provincia / Ciudad'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: phoneCtrl,
                            keyboardType: TextInputType.phone,
                            decoration: const InputDecoration(hintText: 'Teléfono'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Vende repuestos', style: TextStyle(color: Colors.white, fontSize: 14)),
                      value: hasParts,
                      activeThumbColor: AppColors.accentOrange,
                      onChanged: (v) => setModalState(() => hasParts = v),
                    ),
                    const SizedBox(height: 16),
                    GlowingGradientButton(
                      text: saving ? 'Guardando...' : 'Guardar taller en el mapa',
                      onPressed: saving
                          ? () {}
                          : () async {
                              if (nameCtrl.text.trim().isEmpty || addressCtrl.text.trim().isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Ingresa nombre y dirección del taller'),
                                    backgroundColor: AppColors.statusRed,
                                  ),
                                );
                                return;
                              }
                              setModalState(() => saving = true);
                              final err = await state.addWorkshop(
                                name: nameCtrl.text,
                                city: cityCtrl.text,
                                address: addressCtrl.text,
                                phone: phoneCtrl.text,
                                hasParts: hasParts,
                                lat: _currentPosition?.latitude,
                                lng: _currentPosition?.longitude,
                              );
                              if (!ctx.mounted) return;
                              setModalState(() => saving = false);
                              if (err != null) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(err), backgroundColor: AppColors.statusRed),
                                );
                                return;
                              }
                              Navigator.pop(ctx);
                              if (state.selectedWorkshop != null) {
                                _focusWorkshop(state.selectedWorkshop!);
                              }
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('¡Taller agregado al mapa!'),
                                  backgroundColor: AppColors.statusGreen,
                                ),
                              );
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showFilterModal(BuildContext context) {
    double tempRating = _minRating;
    double tempDistance = _maxDistanceKm ?? 50;
    bool limitDistance = _maxDistanceKm != null;

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Filtros de búsqueda',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Colors.white),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, color: AppColors.textSecondary),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Limitar por distancia máxima',
                      style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    value: limitDistance,
                    activeThumbColor: AppColors.accentOrange,
                    onChanged: (v) => setModalState(() => limitDistance = v),
                  ),
                  if (limitDistance) ...[
                    Text(
                      'Hasta ${tempDistance.round()} km',
                      style: const TextStyle(color: AppColors.accentOrange, fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    Slider(
                      value: tempDistance,
                      min: 1,
                      max: 150,
                      divisions: 149,
                      activeColor: AppColors.accentOrange,
                      onChanged: (val) => setModalState(() => tempDistance = val),
                    ),
                  ],
                  const SizedBox(height: 12),
                  const Text(
                    'Calificación mínima',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [0.0, 4.0, 4.5].map((stars) {
                      final isSelected = tempRating == stars;
                      return ChoiceChip(
                        label: Text(stars == 0 ? 'Todas' : '★ $stars+'),
                        selected: isSelected,
                        selectedColor: AppColors.accentOrange,
                        labelStyle: TextStyle(
                          color: isSelected ? const Color(0xFF160B00) : Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                        onSelected: (_) => setModalState(() => tempRating = stars),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  GlowingGradientButton(
                    text: 'Aplicar filtros',
                    onPressed: () {
                      setState(() {
                        _minRating = tempRating;
                        _maxDistanceKm = limitDistance ? tempDistance : null;
                      });
                      Navigator.pop(ctx);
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

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final query = _searchController.text.trim().toLowerCase();
    final userLat = _currentPosition?.latitude;
    final userLng = _currentPosition?.longitude;

    final filtered = state.workshops.where((ws) {
      if (_selectedFilter == 'Abiertos ahora' && !ws.openNow) return false;
      if (_selectedFilter == 'Repuestos' && !ws.hasParts) return false;
      if (_selectedFilter == 'Confianza ★4.5+' && ws.rating < 4.5) return false;
      if (_minRating > 0 && ws.rating < _minRating) return false;
      if (_maxDistanceKm != null) {
        final meters = ws.distanceMetersFrom(userLat, userLng);
        if (meters != null && meters > _maxDistanceKm! * 1000) return false;
      }
      if (query.isNotEmpty) {
        final match = ws.name.toLowerCase().contains(query) ||
            ws.category.toLowerCase().contains(query) ||
            ws.city.toLowerCase().contains(query) ||
            ws.address.toLowerCase().contains(query);
        // También muestra resultados que vinieron de la búsqueda en el servidor
        if (!match && ws.source != 'osm') return false;
      }
      return true;
    }).toList();

    if (userLat != null && userLng != null) {
      filtered.sort((a, b) {
        final da = a.distanceMetersFrom(userLat, userLng) ?? double.infinity;
        final db = b.distanceMetersFrom(userLat, userLng) ?? double.infinity;
        return da.compareTo(db);
      });
    }

    final Workshop? selectedWs = filtered.isEmpty
        ? null
        : filtered.firstWhere(
            (w) => w.id == state.selectedWorkshop?.id,
            orElse: () => filtered.first,
          );

    final LatLng initialCenter = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : (selectedWs?.lat != null && selectedWs?.lng != null
            ? LatLng(selectedWs!.lat!, selectedWs.lng!)
            : const LatLng(-15.5000, -70.1300));

    final markers = <Marker>[
      if (_currentPosition != null)
        Marker(
          point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          width: 34,
          height: 34,
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.statusBlue.withValues(alpha: 0.25),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: AppColors.statusBlue,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
              ),
            ),
          ),
        ),
      ...filtered.where((ws) => ws.lat != null && ws.lng != null).map((ws) {
        final isSelected = ws.id == selectedWs?.id;
        return Marker(
          point: LatLng(ws.lat!, ws.lng!),
          width: isSelected ? 190 : 42,
          height: isSelected ? 68 : 42,
          child: GestureDetector(
            onTap: () {
              state.selectWorkshop(ws);
              _focusWorkshop(ws);
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceCard,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.accentOrange),
                    ),
                    child: Text(
                      ws.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Icon(
                  Icons.location_on,
                  size: isSelected ? 38 : 30,
                  color: isSelected
                      ? AppColors.accentOrange
                      : (ws.source == 'motokm' ? AppColors.statusGreen : AppColors.accentOrange),
                ),
              ],
            ),
          ),
        );
      }),
    ];

    final gpsText = _gpsLoading || state.isDiscoveringWorkshops
        ? 'Buscando talleres en tu provincia...'
        : _currentPosition != null
            ? (state.detectedLocationLabel.isNotEmpty
                ? 'GPS · ${state.detectedLocationLabel}'
                : 'GPS en tiempo real')
            : (_gpsStatusMessage ?? 'Activar GPS');

    return Scaffold(
      body: Stack(
        children: [
          // Mapa real OpenStreetMap + GPS en tiempo real
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: initialCenter,
              initialZoom: 13.0,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.motokm.app',
              ),
              MarkerLayer(markers: markers),
            ],
          ),

          // Top Search Bar, GPS Pill & Filter Chips
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F131A).withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: _onSearchChanged,
                            decoration: InputDecoration(
                              hintText: 'Buscar taller conocido o provincia...',
                              prefixIcon: const Icon(Icons.search, color: AppColors.accentOrange, size: 22),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: const Icon(Icons.clear, color: AppColors.textMuted, size: 18),
                                      onPressed: () {
                                        _searchController.clear();
                                        _onSearchChanged('');
                                      },
                                    )
                                  : null,
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _showAddKnownWorkshopModal(context),
                        child: Container(
                          width: 48,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F131A).withValues(alpha: 0.95),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.accentOrange.withValues(alpha: 0.6)),
                          ),
                          child: const Icon(Icons.add_business_outlined, color: AppColors.accentOrange, size: 22),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        onTap: () => _showFilterModal(context),
                        child: Container(
                          width: 48,
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: AppColors.orangeGradient,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(color: AppColors.accentOrange.withValues(alpha: 0.35), blurRadius: 10),
                            ],
                          ),
                          child: const Icon(Icons.tune, color: Color(0xFF160B00), size: 22),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Filter Chips
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _quickFilters.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, i) {
                        final filter = _quickFilters[i];
                        final isSel = filter == _selectedFilter;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = filter),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              gradient: isSel ? AppColors.orangeGradient : null,
                              color: isSel ? null : const Color(0xFF0F131A).withValues(alpha: 0.95),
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
                  const SizedBox(height: 8),

                  // GPS Live Status Pill + Lista provincial + Ir al más cercano
                  Row(
                    children: [
                      Flexible(
                        child: GestureDetector(
                          onTap: _initLiveGps,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F131A).withValues(alpha: 0.92),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: (_currentPosition != null ? AppColors.statusGreen : AppColors.statusYellow)
                                    .withValues(alpha: 0.5),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _gpsLoading || state.isDiscoveringWorkshops
                                      ? Icons.gps_not_fixed
                                      : (_currentPosition != null ? Icons.gps_fixed : Icons.gps_off),
                                  size: 14,
                                  color: _currentPosition != null ? AppColors.statusGreen : AppColors.statusYellow,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    gpsText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: _currentPosition != null ? AppColors.statusGreen : AppColors.statusYellow,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (_currentPosition != null)
                        GestureDetector(
                          onTap: () => _centerOnUser(_currentPosition!),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F131A).withValues(alpha: 0.92),
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.cardBorder),
                            ),
                            child: const Icon(Icons.my_location, color: AppColors.statusBlue, size: 18),
                          ),
                        ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => _showProvinceListModal(context, filtered, userLat, userLng),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F131A).withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.accentOrange.withValues(alpha: 0.5)),
                          ),
                          child: Text(
                            'Lista (${filtered.length})',
                            style: const TextStyle(
                              color: AppColors.accentOrange,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () => showSosEmergencySheet(
                          context,
                          initialLat: userLat,
                          initialLng: userLng,
                          locationLabel: state.detectedLocationLabel,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: AppColors.statusRed,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Text(
                            'SOS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ],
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
            child: selectedWs == null
                ? CustomCard(
                    padding: const EdgeInsets.all(18),
                    borderColor: AppColors.cardBorderLight,
                    child: Row(
                      children: [
                        const Icon(Icons.store_mall_directory_outlined, color: AppColors.accentOrange),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Sin talleres para mostrar. Busca otro nombre o registra un taller conocido.',
                            style: TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                          ),
                        ),
                        TextButton(
                          onPressed: () => _showAddKnownWorkshopModal(context),
                          child: const Text('+ Agregar', style: TextStyle(color: AppColors.accentOrange)),
                        ),
                      ],
                    ),
                  )
                : CustomCard(
                    padding: const EdgeInsets.all(18),
                    borderColor: AppColors.cardBorderLight,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                selectedWs.name,
                                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Colors.white),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: (selectedWs.openNow ? AppColors.statusGreen : AppColors.textMuted)
                                    .withValues(alpha: 0.15),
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
                              selectedWs.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                color: AppColors.statusYellow,
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                              ),
                            ),
                            Expanded(
                              child: Text(
                                ' · ${selectedWs.formattedDistanceFrom(userLat, userLng)} · ${selectedWs.category}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: AppColors.textSecondary, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                        if (selectedWs.address.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            '${selectedWs.address}${selectedWs.city.isNotEmpty ? ' · ${selectedWs.city}' : ''}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: AppColors.textMuted, fontSize: 11.5),
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            StatusPill(
                              label: switch (selectedWs.source) {
                                'osm' => 'Mapa OSM',
                                'google' => 'Google Maps',
                                _ => 'MotoKm',
                              },
                              color: switch (selectedWs.source) {
                                'osm' => AppColors.statusBlue,
                                'google' => AppColors.statusGreen,
                                _ => AppColors.accentOrange,
                              },
                            ),
                            const SizedBox(width: 8),
                            if (selectedWs.hasParts)
                              const StatusPill(label: 'Repuestos', color: AppColors.statusGreen),
                            const Spacer(),
                            if (filtered.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  final nearest = filtered.first;
                                  state.selectWorkshop(nearest);
                                  _focusWorkshop(nearest);
                                },
                                child: const Text(
                                  'Más cercano ›',
                                  style: TextStyle(
                                    color: AppColors.accentOrange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            Expanded(
                              child: GlowingGradientButton(
                                height: 44,
                                text: 'Ver ruta GPS',
                                icon: Icons.navigation_outlined,
                                onPressed: () => _openGoogleMapsRoute(selectedWs),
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
                                onPressed: () => _callWorkshop(selectedWs),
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
