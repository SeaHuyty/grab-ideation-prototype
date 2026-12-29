enum VehicleType { tukTuk, motorbike, car }

class Vehicle {
  const Vehicle({
    required this.id,
    required this.name,
    required this.brand,
    required this.type,
    required this.price,
    required this.imageAsset,
  });

  /// Never changes and is never shown, such as "byd_m6".
  final String id;

  /// The full name, such as "BYD M6".
  final String name;

  /// The company that sells it, such as "BYD".
  final String brand;

  final VehicleType type;

  /// Price in US dollars.
  final double price;

  /// Asset path of the photo, or empty if there is none. An icon for [type]
  /// shows if it is missing.
  final String imageAsset;
}
