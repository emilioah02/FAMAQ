/// Interfaz del repositorio de Clientes
/// Define el contrato para operaciones CRUD de clientes
library;

import '../entities/client.dart';

abstract class ClientRepository {
  /// Obtiene todos los clientes
  Future<List<Client>> getAll();

  /// Obtiene un cliente por ID
  Future<Client?> getById(String id);

  /// Busca clientes por nombre o empresa
  Future<List<Client>> search(String query);

  /// Filtra clientes por segmento
  Future<List<Client>> getBySegment(ClientSegment segment);

  /// Crea un nuevo cliente
  Future<Client> create(Client client);

  /// Actualiza un cliente existente
  Future<Client> update(Client client);

  /// Elimina un cliente por ID
  Future<void> delete(String id);

  /// Obtiene los clientes más recientes
  Future<List<Client>> getRecent({int limit = 5});

  /// Sincroniza clientes locales con el servidor (si aplica)
  Future<void> syncToCloud();

  /// Stream de cambios en clientes (para UI reactiva)
  Stream<List<Client>> watchAll();
}
