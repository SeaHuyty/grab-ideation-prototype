enum VehicleType { tukTuk, motorbike, car }

class Vehicle {
  const Vehicle({
    required this.name,
    required this.type,
    required this.price,
    required this.imageAsset,
  });

  final String name;
  final VehicleType type;

  /// Price in US dollars.
  final double price;

  /// Asset path of the photo. A placeholder icon shows if it is missing.
  final String imageAsset;
}
