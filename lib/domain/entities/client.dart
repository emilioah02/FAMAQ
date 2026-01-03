/// Entidad Cliente para el sistema de cotizaciones FAMAQ
/// Representa un cliente/prospecto del negocio
library;

enum ClientSegment {
  agricultor('Agricultor'),
  distribuidor('Distribuidor'),
  empresa('Empresa Agrícola'),
  gobierno('Gobierno'),
  otro('Otro');

  final String displayName;
  const ClientSegment(this.displayName);
}

class Client {
  final String id;
  final String name;
  final String? company;
  final String phone;
  final String email;
  final ClientSegment segment;
  final String? address;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isSynced;

  const Client({
    required this.id,
    required this.name,
    this.company,
    required this.phone,
    required this.email,
    required this.segment,
    this.address,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.isSynced = false,
  });

  Client copyWith({
    String? id,
    String? name,
    String? company,
    String? phone,
    String? email,
    ClientSegment? segment,
    String? address,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return Client(
      id: id ?? this.id,
      name: name ?? this.name,
      company: company ?? this.company,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      segment: segment ?? this.segment,
      address: address ?? this.address,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'company': company,
        'phone': phone,
        'email': email,
        'segment': segment.name,
        'address': address,
        'notes': notes,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'isSynced': isSynced,
      };

  factory Client.fromJson(Map<String, dynamic> json) => Client(
        id: json['id'] as String,
        name: json['name'] as String,
        company: json['company'] as String?,
        phone: json['phone'] as String,
        email: json['email'] as String,
        segment: ClientSegment.values.firstWhere(
          (e) => e.name == json['segment'],
          orElse: () => ClientSegment.otro,
        ),
        address: json['address'] as String?,
        notes: json['notes'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
        isSynced: json['isSynced'] as bool? ?? false,
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Client && id == other.id;

  @override
  int get hashCode => id.hashCode;
}
