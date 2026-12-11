import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/motorcycle.dart';
import '../models/notification_item.dart';
import '../models/service_item.dart';
import '../models/spare_part.dart';
import '../models/workshop.dart';

class AppState extends ChangeNotifier {
  static const _tokenKey = 'motokm_token';
  static const _unitKey = 'motokm_distance_unit';
  static const _notifPrefKey = 'motokm_notif_enabled';

  final http.Client _http;
  String? _token;

  AppState({http.Client? httpClient}) : _http = httpClient ?? http.Client() {
    unawaited(_bootstrap());
  }

  bool get isConfigured => true;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String _userName = 'Motociclista';
  String get userName => _userName;

  String _userEmail = '';
  String get userEmail => _userEmail;

  String _distanceUnit = 'km';
  String get distanceUnit => _distanceUnit;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  String formatDistanceValue(int km) {
    final value = _distanceUnit == 'mi' ? (km * 0.621371).round() : km;
    final formatted = value.toString().replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]},',
        );
    return '$formatted $_distanceUnit';
  }

  Future<void> setDistanceUnit(String unit) async {
    _distanceUnit = unit == 'mi' ? 'mi' : 'km';
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_unitKey, _distanceUnit);
    } catch (_) {}
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_notifPrefKey, enabled);
    } catch (_) {}
  }

  String get userInitials {
    final parts = _userName.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return 'MK';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
      };

  Future<void> _bootstrap() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _distanceUnit = prefs.getString(_unitKey) ?? 'km';
      _notificationsEnabled = prefs.getBool(_notifPrefKey) ?? true;
      final saved = prefs.getString(_tokenKey);
      if (saved != null && saved.isNotEmpty) {
        _token = saved;
        final res = await _http.get(_uri('/api/auth/me'), headers: _headers);
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          _applyUser(data['user'] as Map<String, dynamic>);
          _isLoggedIn = true;
          await loadUserData();
          notifyListeners();
          return;
        }
        await prefs.remove(_tokenKey);
        _token = null;
      }
      await loadCatalogData();
    } catch (_) {
      // Ignora en tests de widgets o cuando el servidor aún no inicia
    }
  }

  void _applyUser(Map<String, dynamic> user) {
    _userName = (user['full_name'] as String?)?.trim().isNotEmpty == true
        ? user['full_name'] as String
        : (user['email'] as String?)?.split('@').first ?? 'Motociclista';
    _userEmail = user['email'] as String? ?? '';
  }

  Future<void> _saveToken(String token) async {
    _token = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
    } catch (_) {}
  }

  Future<void> _clearToken() async {
    _token = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
    } catch (_) {}
  }

  void _clearUserData() {
    _userName = 'Motociclista';
    _userEmail = '';
    _bikes.clear();
    _selectedBike = null;
    _services.clear();
    _history.clear();
    _notifications.clear();
  }

  String _extractError(http.Response res, String fallback) {
    try {
      final decoded = jsonDecode(res.body) as Map<String, dynamic>;
      return decoded['error'] as String? ?? fallback;
    } catch (_) {
      return fallback;
    }
  }

  Future<String?> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _http.post(
        _uri('/api/auth/login'),
        headers: _headers,
        body: jsonEncode({'email': email.trim(), 'password': password}),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'Correo o contraseña incorrectos.');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      await _saveToken(data['token'] as String);
      _applyUser(data['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      await loadUserData();
      return null;
    } catch (e) {
      return 'No se pudo conectar con ${ApiConfig.baseUrl}: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<({String? error, bool needsEmailConfirmation})> register(
    String fullName,
    String email,
    String password,
  ) async {
    _isLoading = true;
    notifyListeners();
    try {
      final res = await _http.post(
        _uri('/api/auth/register'),
        headers: _headers,
        body: jsonEncode({
          'full_name': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'account_type': 'Motociclista',
        }),
      );
      if (res.statusCode != 201 && res.statusCode != 200) {
        return (
          error: _extractError(res, 'No se pudo crear la cuenta.'),
          needsEmailConfirmation: false,
        );
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      await _saveToken(data['token'] as String);
      _applyUser(data['user'] as Map<String, dynamic>);
      _isLoggedIn = true;
      await loadUserData();
      return (error: null, needsEmailConfirmation: false);
    } catch (e) {
      return (
        error: 'No se pudo conectar con ${ApiConfig.baseUrl}: $e',
        needsEmailConfirmation: false,
      );
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _clearToken();
    _isLoggedIn = false;
    _clearUserData();
    notifyListeners();
  }

  // Motorcycles (My Garage)
  final List<Motorcycle> _bikes = [];
  List<Motorcycle> get bikes => _bikes;

  Motorcycle? _selectedBike;
  Motorcycle? get selectedBike {
    if (_bikes.isEmpty) return null;
    if (_selectedBike == null || !_bikes.any((b) => b.id == _selectedBike!.id)) {
      _selectedBike = _bikes.first;
    }
    return _selectedBike;
  }

  void selectBike(Motorcycle bike) {
    _selectedBike = bike;
    notifyListeners();
  }

  // Services (active/pending alerts) & Past History (completed)
  final List<ServiceItem> _services = [];
  List<ServiceItem> get services => _services;

  final List<ServiceItem> _history = [];
  List<ServiceItem> get history => _history;

  List<ServiceItem> servicesForBike(String bikeId) =>
      _services.where((s) => s.bikeId == bikeId).toList();

  // Notifications
  final List<NotificationItem> _notifications = [];
  List<NotificationItem> get notifications => _notifications;

  int get unreadNotificationsCount =>
      _notifications.where((n) => !n.isRead).length;

  Future<void> loadUserData() async {
    if (_token == null || _token!.isEmpty) return;

    _isLoading = true;
    notifyListeners();
    try {
      final results = await Future.wait([
        _http.get(_uri('/api/bikes'), headers: _headers),
        _http.get(_uri('/api/services'), headers: _headers),
        _http.get(_uri('/api/notifications'), headers: _headers),
      ]);

      if (results[0].statusCode == 200) {
        final data = jsonDecode(results[0].body) as Map<String, dynamic>;
        final bikesRows = (data['bikes'] as List<dynamic>).cast<Map<String, dynamic>>();
        _bikes
          ..clear()
          ..addAll(bikesRows.map(Motorcycle.fromMap));
      }

      final bikeById = {for (final b in _bikes) b.id: b};

      if (results[1].statusCode == 200) {
        final data = jsonDecode(results[1].body) as Map<String, dynamic>;
        final serviceRows = (data['services'] as List<dynamic>).cast<Map<String, dynamic>>();
        _services.clear();
        _history.clear();
        for (final row in serviceRows) {
          final bike = bikeById[row['motorcycle_id']];
          final item = ServiceItem.fromMap(
            row,
            bikeName: bike?.fullName ?? 'Moto',
            bikeCurrentKm: bike?.currentKm ?? (row['recorded_km'] as num?)?.toInt() ?? 0,
          );
          if (item.status == ServiceStatus.completado) {
            _history.add(item);
          } else {
            _services.add(item);
          }
        }
      }

      if (results[2].statusCode == 200) {
        final data = jsonDecode(results[2].body) as Map<String, dynamic>;
        final notifRows = (data['notifications'] as List<dynamic>).cast<Map<String, dynamic>>();
        _notifications
          ..clear()
          ..addAll(notifRows.map(NotificationItem.fromMap));
      }

      if (_bikes.isNotEmpty) {
        _selectedBike = _bikes.firstWhere(
          (b) => b.id == _selectedBike?.id,
          orElse: () => _bikes.first,
        );
      } else {
        _selectedBike = null;
      }

      await loadCatalogData();
    } catch (_) {
      // Mantiene estado actual si falla temporalmente
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCatalogData() async {
    try {
      final results = await Future.wait([
        _http.get(_uri('/api/workshops'), headers: _headers),
        _http.get(_uri('/api/parts'), headers: _headers),
      ]);

      if (results[0].statusCode == 200) {
        final data = jsonDecode(results[0].body) as Map<String, dynamic>;
        final wsRows = (data['workshops'] as List<dynamic>).cast<Map<String, dynamic>>();
        _workshops
          ..clear()
          ..addAll(
            List.generate(
              wsRows.length,
              (i) => Workshop.fromMap(wsRows[i], index: i),
            ),
          );

        if (_workshops.isNotEmpty) {
          _selectedWorkshop = _workshops.firstWhere(
            (w) => w.id == _selectedWorkshop?.id,
            orElse: () => _workshops.first,
          );
        } else {
          _selectedWorkshop = null;
        }
      }

      if (results[1].statusCode == 200) {
        final data = jsonDecode(results[1].body) as Map<String, dynamic>;
        final partRows = (data['parts'] as List<dynamic>).cast<Map<String, dynamic>>();
        _parts
          ..clear()
          ..addAll(partRows.map(SparePart.fromMap));
      }

      notifyListeners();
    } catch (_) {
      // Mantiene catálogo actual si el servidor no responde
    }
  }

  Future<String?> addBike({
    required String brand,
    required String model,
    required int year,
    required String plate,
    required int currentKm,
    String? photoUrl,
  }) async {
    try {
      final res = await _http.post(
        _uri('/api/bikes'),
        headers: _headers,
        body: jsonEncode({
          'brand': brand,
          'model': model,
          'year': year,
          'plate': plate,
          'current_km': currentKm,
          'photo_url': ?photoUrl,
        }),
      );
      if (res.statusCode != 201 && res.statusCode != 200) {
        return _extractError(res, 'No se pudo guardar vehículo.');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final bike = Motorcycle.fromMap(data['bike'] as Map<String, dynamic>);
      _bikes.insert(0, bike);
      _selectedBike = bike;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Error al guardar vehículo: $e';
    }
  }

  Future<String?> updateBike({
    required String bikeId,
    String? brand,
    String? model,
    int? year,
    String? plate,
    String? photoUrl,
  }) async {
    try {
      final res = await _http.patch(
        _uri('/api/bikes/$bikeId'),
        headers: _headers,
        body: jsonEncode({
          'brand': ?brand,
          'model': ?model,
          'year': ?year,
          'plate': ?plate,
          'photo_url': ?photoUrl,
        }),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo actualizar vehículo.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al actualizar vehículo: $e';
    }
  }

  Future<String?> deleteBike(String bikeId) async {
    try {
      final res = await _http.delete(_uri('/api/bikes/$bikeId'), headers: _headers);
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo eliminar vehículo.');
      }
      _bikes.removeWhere((b) => b.id == bikeId);
      if (_selectedBike?.id == bikeId) {
        _selectedBike = _bikes.isNotEmpty ? _bikes.first : null;
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al eliminar vehículo: $e';
    }
  }

  Future<String?> completeService(
    String serviceId, {
    double? cost,
    String? notes,
  }) async {
    try {
      final res = await _http.patch(
        _uri('/api/services/$serviceId'),
        headers: _headers,
        body: jsonEncode({
          'status': 'Completado',
          'cost': ?cost,
          'notes': ?notes,
        }),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo completar el servicio.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al completar servicio: $e';
    }
  }

  Future<String?> deleteService(String serviceId) async {
    try {
      final res = await _http.delete(_uri('/api/services/$serviceId'), headers: _headers);
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo eliminar el servicio.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al eliminar servicio: $e';
    }
  }

  Future<String?> updateProfile({
    required String fullName,
    required String email,
  }) async {
    try {
      final res = await _http.patch(
        _uri('/api/auth/me'),
        headers: _headers,
        body: jsonEncode({
          'full_name': fullName.trim(),
          'email': email.trim(),
        }),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo actualizar perfil.');
      }
      final data = jsonDecode(res.body) as Map<String, dynamic>;
      _applyUser(data['user'] as Map<String, dynamic>);
      notifyListeners();
      return null;
    } catch (e) {
      return 'Error al actualizar perfil: $e';
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      final res = await _http.patch(
        _uri('/api/auth/me'),
        headers: _headers,
        body: jsonEncode({
          'current_password': currentPassword,
          'new_password': newPassword,
        }),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo cambiar la contraseña.');
      }
      return null;
    } catch (e) {
      return 'Error al cambiar contraseña: $e';
    }
  }

  Future<String?> updateBikeKm(String bikeId, int newKm) async {
    try {
      final res = await _http.patch(
        _uri('/api/bikes/$bikeId'),
        headers: _headers,
        body: jsonEncode({'current_km': newKm}),
      );
      if (res.statusCode != 200) {
        return _extractError(res, 'No se pudo actualizar kilometraje.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al actualizar kilometraje: $e';
    }
  }

  Future<String?> addService({
    required Motorcycle bike,
    required String title,
    required String category,
    required ServiceStatus status,
    required int recordedKm,
    required int dueKm,
    required double cost,
    required DateTime serviceDate,
    required String notes,
  }) async {
    try {
      final isoDate = serviceDate.toIso8601String().split('T').first;
      final res = await _http.post(
        _uri('/api/services'),
        headers: _headers,
        body: jsonEncode({
          'motorcycle_id': bike.id,
          'title': title,
          'category': category,
          'status': ServiceItem.statusToDb(status),
          'due_km': dueKm,
          'recorded_km': recordedKm,
          'cost': cost,
          'service_date': isoDate,
          'notes': notes,
        }),
      );
      if (res.statusCode != 201 && res.statusCode != 200) {
        return _extractError(res, 'No se pudo registrar servicio.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al registrar servicio: $e';
    }
  }

  Future<String?> requestQuote(SparePart part, StoreOffer offer) async {
    try {
      final res = await _http.post(
        _uri('/api/quotes'),
        headers: _headers,
        body: jsonEncode({
          'part_id': part.id,
          'part_name': part.name,
          'stores_count': part.storesCount,
          'best_price': offer.price,
          'store_name': offer.storeName,
        }),
      );
      if (res.statusCode != 201 && res.statusCode != 200) {
        return _extractError(res, 'No se pudo enviar cotización.');
      }
      await loadUserData();
      return null;
    } catch (e) {
      return 'Error al enviar cotización: $e';
    }
  }

  Future<void> markNotificationAsRead(String id) async {
    final idx = _notifications.indexWhere((n) => n.id == id);
    if (idx != -1) {
      _notifications[idx].isRead = true;
      notifyListeners();
    }
    try {
      await _http.patch(
        _uri('/api/notifications'),
        headers: _headers,
        body: jsonEncode({'id': id}),
      );
    } catch (_) {}
  }

  Future<void> markAllNotificationsAsRead() async {
    for (final n in _notifications) {
      n.isRead = true;
    }
    notifyListeners();
    try {
      await _http.patch(
        _uri('/api/notifications'),
        headers: _headers,
        body: jsonEncode({'all': true}),
      );
    } catch (_) {}
  }

  // Workshops
  final List<Workshop> _workshops = [];
  List<Workshop> get workshops => _workshops;

  String _detectedLocationLabel = '';
  String get detectedLocationLabel => _detectedLocationLabel;

  bool _isDiscoveringWorkshops = false;
  bool get isDiscoveringWorkshops => _isDiscoveringWorkshops;

  Workshop? _selectedWorkshop;
  Workshop? get selectedWorkshop {
    if (_workshops.isEmpty) return null;
    if (_selectedWorkshop == null || !_workshops.any((w) => w.id == _selectedWorkshop!.id)) {
      _selectedWorkshop = _workshops.first;
    }
    return _selectedWorkshop;
  }

  void selectWorkshop(Workshop ws) {
    _selectedWorkshop = ws;
    notifyListeners();
  }

  Future<void> discoverWorkshops({
    double? lat,
    double? lng,
    String? query,
  }) async {
    _isDiscoveringWorkshops = true;
    notifyListeners();
    try {
      final params = <String, String>{};
      if (lat != null && lng != null) {
        params['lat'] = lat.toString();
        params['lng'] = lng.toString();
      }
      if (query != null && query.trim().isNotEmpty) {
        params['q'] = query.trim();
      }

      final uri = _uri('/api/workshops/discover').replace(queryParameters: params);
      final res = await _http.get(uri, headers: _headers);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final loc = data['location'] as Map<String, dynamic>?;
        final label = (loc?['label'] as String?)?.trim() ?? '';
        if (label.isNotEmpty) {
          _detectedLocationLabel = label;
        }

        final wsRows = (data['workshops'] as List<dynamic>).cast<Map<String, dynamic>>();
        _workshops
          ..clear()
          ..addAll(
            List.generate(
              wsRows.length,
              (i) => Workshop.fromMap(wsRows[i], index: i),
            ),
          );

        if (_workshops.isNotEmpty) {
          _selectedWorkshop = _workshops.firstWhere(
            (w) => w.id == _selectedWorkshop?.id,
            orElse: () => _workshops.first,
          );
        } else {
          _selectedWorkshop = null;
        }
      }
    } catch (_) {
      // Mantiene talleres actuales si falla temporalmente
    } finally {
      _isDiscoveringWorkshops = false;
      notifyListeners();
    }
  }

  Future<String?> addWorkshop({
    required String name,
    required String city,
    required String address,
    String phone = '',
    String category = 'Mecánica general',
    bool hasParts = true,
    double? lat,
    double? lng,
  }) async {
    try {
      final res = await _http.post(
        _uri('/api/workshops'),
        headers: _headers,
        body: jsonEncode({
          'name': name.trim(),
          'city': city.trim(),
          'address': address.trim(),
          'phone': phone.trim(),
          'category': category.trim(),
          'has_parts': hasParts,
          'lat': lat,
          'lng': lng,
        }),
      );
      if (res.statusCode != 201 && res.statusCode != 200) {
        return _extractError(res, 'No se pudo registrar el taller.');
      }

      final data = jsonDecode(res.body) as Map<String, dynamic>;
      final ws = Workshop.fromMap(data['workshop'] as Map<String, dynamic>);
      _workshops.insert(0, ws);
      _selectedWorkshop = ws;
      notifyListeners();
      return null;
    } catch (e) {
      return 'Error al registrar taller: $e';
    }
  }

  // Spare Parts
  final List<SparePart> _parts = [];
  List<SparePart> get parts => _parts;
}
