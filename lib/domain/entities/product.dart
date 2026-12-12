import '../../core/constants/app_constants.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.category,
    required this.subCategory,
    required this.packSize,
    required this.unit,
    required this.barcode,
    required this.description,
    required this.usageTip,
    this.imageAssetTag = '',
  });

  final String id;
  final String name;
  final String brand;
  final ProductCategory category;
  final String subCategory;
  final String packSize;
  final String unit;
  final String barcode;
  final String description;
  final String usageTip;
  final String imageAssetTag;

  String get displayTitle => '$name ($packSize)';

  Product copyWith({
    String? id,
    String? name,
    String? brand,
    ProductCategory? category,
    String? subCategory,
    String? packSize,
    String? unit,
    String? barcode,
    String? description,
    String? usageTip,
    String? imageAssetTag,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      packSize: packSize ?? this.packSize,
      unit: unit ?? this.unit,
      barcode: barcode ?? this.barcode,
      description: description ?? this.description,
      usageTip: usageTip ?? this.usageTip,
      imageAssetTag: imageAssetTag ?? this.imageAssetTag,
    );
  }
}
