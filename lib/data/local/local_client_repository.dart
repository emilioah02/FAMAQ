/// Implementación local del repositorio de clientes
/// Almacena datos en memoria (para plantilla MVP)
library;

import 'dart:async';
import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';

class LocalClientRepository implements ClientRepository {
  final List<Client> _clients = [];
  final _controller = StreamController<List<Client>>.broadcast();

  LocalClientRepository() {
    _initializeSampleData();
  }

  void _initializeSampleData() {
    final now = DateTime.now();
    _clients.addAll([
      Client(
        id: 'client-001',
        name: 'Juan Pérez García',
        company: 'Agrícola El Mezquite',
        phone: '+52 449 123 4567',
        email: 'juan.perez@elmezquite.com',
        segment: ClientSegment.agricultor,
        address: 'Carretera Aguascalientes-Zacatecas Km 15',
        notes: 'Cliente frecuente, interesado en sembradoras',
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now.subtract(const Duration(days: 5)),
      ),
      Client(
        id: 'client-002',
        name: 'María Rodríguez',
        company: 'Distribuidora Agro Norte',
        phone: '+52 614 987 6543',
        email: 'mrodriguez@agronorte.mx',
        segment: ClientSegment.distribuidor,
        address: 'Blvd. Ortiz Mena 1234, Chihuahua',
        createdAt: now.subtract(const Duration(days: 60)),
        updatedAt: now.subtract(const Duration(days: 10)),
      ),
      Client(
        id: 'client-003',
        name: 'Roberto Hernández',
        company: 'Rancho San Miguel',
        phone: '+52 477 555 1234',
        email: 'rhernandez@ranchosanmiguel.com',
        segment: ClientSegment.empresa,
        address: 'León, Guanajuato',
        notes: 'Flota grande de maquinaria, potencial para línea completa',
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now.subtract(const Duration(days: 2)),
      ),
    ]);
    _notifyListeners();
  }

  void _notifyListeners() {
    _controller.add(List.unmodifiable(_clients));
  }

  @override
  Future<List<Client>> getAll() async {
    return List.unmodifiable(_clients);
  }

  @override
  Future<Client?> getById(String id) async {
    try {
      return _clients.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<Client>> search(String query) async {
    final lowerQuery = query.toLowerCase();
    return _clients.where((c) {
      return c.name.toLowerCase().contains(lowerQuery) ||
          (c.company?.toLowerCase().contains(lowerQuery) ?? false) ||
          c.email.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  @override
  Future<List<Client>> getBySegment(ClientSegment segment) async {
    return _clients.where((c) => c.segment == segment).toList();
  }

  @override
  Future<Client> create(Client client) async {
    final newClient = client.copyWith(
      id: 'client-${DateTime.now().millisecondsSinceEpoch}',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _clients.add(newClient);
    _notifyListeners();
    return newClient;
  }

  @override
  Future<Client> update(Client client) async {
    final index = _clients.indexWhere((c) => c.id == client.id);
    if (index == -1) {
      throw Exception('Cliente no encontrado: ${client.id}');
    }
    final updated = client.copyWith(updatedAt: DateTime.now());
    _clients[index] = updated;
    _notifyListeners();
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    _clients.removeWhere((c) => c.id == id);
    _notifyListeners();
  }

  @override
  Future<List<Client>> getRecent({int limit = 5}) async {
    final sorted = List<Client>.from(_clients)
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sorted.take(limit).toList();
  }

  @override
  Future<void> syncToCloud() async {
    // Stub: En producción, sincronizaría con Firestore
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Stream<List<Client>> watchAll() => _controller.stream;

  void dispose() {
    _controller.close();
  }
}
