import 'office_visit.dart';

class OfficeLocation {
  const OfficeLocation({
    required this.id,
    required this.name,
    required this.city,
    this.address = '',
    this.defaultDistanceKm = 0,
    this.defaultTransportMode = TransportMode.car,
    this.contactPerson = '',
    this.notes = '',
    this.isFavorite = false,
  });

  final String id;
  final String name;
  final String city;
  final String address;
  final double defaultDistanceKm;
  final TransportMode defaultTransportMode;
  final String contactPerson;
  final String notes;
  final bool isFavorite;

  OfficeLocation copyWith({
    String? id,
    String? name,
    String? city,
    String? address,
    double? defaultDistanceKm,
    TransportMode? defaultTransportMode,
    String? contactPerson,
    String? notes,
    bool? isFavorite,
  }) {
    return OfficeLocation(
      id: id ?? this.id,
      name: name ?? this.name,
      city: city ?? this.city,
      address: address ?? this.address,
      defaultDistanceKm: defaultDistanceKm ?? this.defaultDistanceKm,
      defaultTransportMode: defaultTransportMode ?? this.defaultTransportMode,
      contactPerson: contactPerson ?? this.contactPerson,
      notes: notes ?? this.notes,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'city': city,
    'address': address,
    'defaultDistanceKm': defaultDistanceKm,
    'defaultTransportMode': defaultTransportMode.name,
    'contactPerson': contactPerson,
    'notes': notes,
    'isFavorite': isFavorite,
  };

  factory OfficeLocation.fromJson(Map<String, dynamic> json) {
    return OfficeLocation(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Office',
      city: json['city'] as String? ?? '',
      address: json['address'] as String? ?? '',
      defaultDistanceKm:
          (json['defaultDistanceKm'] as num?)?.toDouble() ?? 0.0,
      defaultTransportMode: TransportMode.fromName(
        json['defaultTransportMode'] as String?,
      ),
      contactPerson: json['contactPerson'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      isFavorite: json['isFavorite'] as bool? ?? false,
    );
  }
}
