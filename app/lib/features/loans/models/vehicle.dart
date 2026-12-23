class Vehicle {
  const Vehicle({
    required this.name,
    required this.price,
    required this.imageAsset,
  });

  final String name;

  /// Price in US dollars.
  final double price;

  /// Asset path of the photo. A placeholder icon shows if it is missing.
  final String imageAsset;
}
