import 'package:flutter/foundation.dart';
import '../models/motorcycle.dart';
import '../models/service_item.dart';
import '../models/workshop.dart';
import '../models/spare_part.dart';
import '../models/notification_item.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = true;
  bool get isLoggedIn => _isLoggedIn;

  void login(String email, String password) {
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  // Motorcycles (My Garage)
  final List<Motorcycle> _bikes = [
    Motorcycle(
      id: 'bike-1',
      brand: 'Yamaha',
      model: 'R6',
      year: 2021,
      plate: '4F2H-8K',
      currentKm: 18450,
      lastUpdated: 'Actualizado hoy',
      status: BikeStatus.revisionCercana,
    ),
    Motorcycle(
      id: 'bike-2',
      brand: 'Pulsar',
      model: 'NS200',
      year: 2023,
      plate: '7G8L-2M',
      currentKm: 6120,
      lastUpdated: 'Actualizado ayer',
      status: BikeStatus.alDia,
    ),
    Motorcycle(
      id: 'bike-3',
      brand: 'KTM',
      model: 'Duke 200',
      year: 2020,
      plate: '2J5N-9P',
      currentKm: 32780,
      lastUpdated: 'Actualizado hace 3 días',
      status: BikeStatus.vencido,
    ),
  ];

  List<Motorcycle> get bikes => _bikes;

  Motorcycle? _selectedBike;
  Motorcycle get selectedBike {
    _selectedBike ??= _bikes.first;
    return _selectedBike!;
  }

  void selectBike(Motorcycle bike) {
    _selectedBike = bike;
    notifyListeners();
  }

  void addBike(Motorcycle bike) {
    _bikes.add(bike);
    _selectedBike = bike;
    notifyListeners();
  }

  void updateBikeKm(String bikeId, int newKm) {
    final index = _bikes.indexWhere((b) => b.id == bikeId);
    if (index != -1) {
      _bikes[index].currentKm = newKm;
      notifyListeners();
    }
  }

  // Services
  final List<ServiceItem> _services = [
    ServiceItem(
      id: 'srv-1',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Pastillas de freno',
      subtitle: 'Vencida hace 12 días',
      status: ServiceStatus.vencido,
      dueKm: 18000,
      currentKm: 18450,
      cost: 1200.0,
      date: 'Vencido',
      category: 'Frenos',
    ),
    ServiceItem(
      id: 'srv-2',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Aceite y filtro',
      subtitle: 'Revisión en 320 km',
      status: ServiceStatus.revisionCercana,
      dueKm: 18770,
      currentKm: 18450,
      cost: 850.0,
      date: 'Próximo',
      category: 'Aceite',
    ),
    ServiceItem(
      id: 'srv-3',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Bujías',
      subtitle: 'Al día · 18,450 km',
      status: ServiceStatus.alDia,
      dueKm: 24000,
      currentKm: 18450,
      cost: 480.0,
      date: 'Al día',
      category: 'Bujías',
    ),
  ];

  List<ServiceItem> get services => _services;

  // Past History
  final List<ServiceItem> _history = [
    ServiceItem(
      id: 'hist-1',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Cambio de aceite',
      subtitle: 'Yamaha R6 · 15 mar 2026 · 18,000 km',
      status: ServiceStatus.completado,
      dueKm: 18000,
      currentKm: 18000,
      cost: 850.0,
      date: '15 mar 2026',
      notes: 'Aceite 10W-40 sintético completo, filtro nuevo.',
      category: 'Aceite',
    ),
    ServiceItem(
      id: 'hist-2',
      bikeId: 'bike-2',
      bikeName: 'Pulsar NS200',
      title: 'Pastillas de freno delanteras',
      subtitle: 'Pulsar NS200 · 2 mar 2026 · 6,000 km',
      status: ServiceStatus.completado,
      dueKm: 6000,
      currentKm: 6000,
      cost: 1200.0,
      date: '2 mar 2026',
      notes: 'Reemplazo de pastillas cerámicas delanteras.',
      category: 'Frenos',
    ),
    ServiceItem(
      id: 'hist-3',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Bujías iridium ×4',
      subtitle: 'Yamaha R6 · 28 feb 2026 · 17,500 km',
      status: ServiceStatus.completado,
      dueKm: 17500,
      currentKm: 17500,
      cost: 480.0,
      date: '28 feb 2026',
      notes: 'Calibración y cambio de 4 bujías.',
      category: 'Bujías',
    ),
    ServiceItem(
      id: 'hist-4',
      bikeId: 'bike-1',
      bikeName: 'Yamaha R6',
      title: 'Limpieza de cadena',
      subtitle: 'Yamaha R6 · 10 feb 2026 · 17,100 km',
      status: ServiceStatus.completado,
      dueKm: 17100,
      currentKm: 17100,
      cost: 250.0,
      date: '10 feb 2026',
      notes: 'Desengrasado profundo y lubricación Motul.',
      category: 'Otros',
    ),
  ];

  List<ServiceItem> get history => _history;

  void addService(ServiceItem service) {
    _history.insert(0, service);
    notifyListeners();
  }

  // Workshops
  final List<Workshop> _workshops = [
    Workshop(
      id: 'ws-1',
      name: 'MotoCenter HP',
      rating: 4.8,
      distance: '1.2 km',
      category: 'Mecánica general',
      address: 'Av. Insurgentes Sur 1420',
      phone: '+52 55 1234 5678',
      hasParts: true,
      openNow: true,
      x: 0.65,
      y: 0.38,
    ),
    Workshop(
      id: 'ws-2',
      name: 'Taller Especializado Yamaha',
      rating: 4.9,
      distance: '2.5 km',
      category: 'Concesionario y taller',
      address: 'Calle Durango 88',
      phone: '+52 55 9876 5432',
      hasParts: true,
      openNow: true,
      x: 0.25,
      y: 0.32,
    ),
    Workshop(
      id: 'ws-3',
      name: 'Refacciones & Frenos El Pistón',
      rating: 4.6,
      distance: '3.1 km',
      category: 'Solo refaccionaría',
      address: 'Calzada de Tlalpan 504',
      phone: '+52 55 4567 8901',
      hasParts: true,
      openNow: false,
      x: 0.52,
      y: 0.70,
    ),
  ];

  List<Workshop> get workshops => _workshops;

  Workshop? _selectedWorkshop;
  Workshop get selectedWorkshop {
    _selectedWorkshop ??= _workshops.first;
    return _selectedWorkshop!;
  }

  void selectWorkshop(Workshop ws) {
    _selectedWorkshop = ws;
    notifyListeners();
  }

  // Spare Parts
  final List<SparePart> _parts = [
    SparePart(
      id: 'part-1',
      name: 'Pastillas de freno sinterizadas',
      category: 'Frenos',
      compatibility: 'Yamaha R6 (2017-2023)',
      bestPrice: 650.0,
      storesCount: 4,
      offers: [
        StoreOffer(storeName: 'MotoStore Insurgentes', price: 650.0, distance: '1.2 km', inStock: true, rating: 4.9),
        StoreOffer(storeName: 'Refacciones Express', price: 690.0, distance: '2.5 km', inStock: true, rating: 4.7),
        StoreOffer(storeName: 'Brembo Oficial MX', price: 720.0, distance: '4.8 km', inStock: false, rating: 4.8),
      ],
    ),
    SparePart(
      id: 'part-2',
      name: 'Aceite 10W-40 4T Sintético 1L',
      category: 'Motor',
      compatibility: 'Universal multimarca',
      bestPrice: 280.0,
      storesCount: 6,
      offers: [
        StoreOffer(storeName: 'Lubricentro Central', price: 280.0, distance: '0.8 km', inStock: true, rating: 4.8),
        StoreOffer(storeName: 'MotoCenter HP', price: 295.0, distance: '1.2 km', inStock: true, rating: 4.9),
        StoreOffer(storeName: 'Taller El Rayo', price: 310.0, distance: '3.0 km', inStock: true, rating: 4.5),
      ],
    ),
    SparePart(
      id: 'part-3',
      name: 'Bujía NGK Laser Iridium CR9EIA-9',
      category: 'Motor',
      compatibility: 'Yamaha R6 / R1 / MT-09',
      bestPrice: 240.0,
      storesCount: 3,
      offers: [
        StoreOffer(storeName: 'Refaccionaria El Pistón', price: 240.0, distance: '3.1 km', inStock: true, rating: 4.6),
        StoreOffer(storeName: 'MotoStore Insurgentes', price: 260.0, distance: '1.2 km', inStock: true, rating: 4.9),
      ],
    ),
    SparePart(
      id: 'part-4',
      name: 'Cadena DID 525VX3 Gold 120L',
      category: 'Transmisión',
      compatibility: 'Motos deportivas 600cc+',
      bestPrice: 1850.0,
      storesCount: 2,
      offers: [
        StoreOffer(storeName: 'Racing Parts MX', price: 1850.0, distance: '5.2 km', inStock: true, rating: 4.9),
        StoreOffer(storeName: 'MotoCenter HP', price: 1950.0, distance: '1.2 km', inStock: true, rating: 4.8),
      ],
    ),
  ];

  List<SparePart> get parts => _parts;

  // Notifications
  final List<NotificationItem> _notifications = [
    NotificationItem(
      id: 'notif-1',
      title: '¡Servicio de frenos vencido!',
      description: 'Las pastillas de tu Yamaha R6 tienen un retraso de 12 días.',
      timeAgo: 'Hace 2 horas',
      type: NotificationType.alert,
    ),
    NotificationItem(
      id: 'notif-2',
      title: 'Cambio de aceite próximo',
      description: 'Faltan 320 km para el siguiente cambio de aceite.',
      timeAgo: 'Ayer',
      type: NotificationType.warning,
    ),
    NotificationItem(
      id: 'notif-3',
      title: 'Nueva cotización de repuesto',
      description: 'MotoStore respondió con el mejor precio para Pastillas de freno.',
      timeAgo: 'Hace 2 días',
      type: NotificationType.success,
    ),
  ];

  List<NotificationItem> get notifications => _notifications;

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  void markNotificationAsRead(String id) {
    final notif = _notifications.firstWhere((n) => n.id == id);
    notif.isRead = true;
    notifyListeners();
  }
}
