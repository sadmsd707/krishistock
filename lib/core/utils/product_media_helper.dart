import '../constants/app_constants.dart';
import '../../domain/entities/product.dart';

/// Maps products, sub-categories, and categories to bundled product artwork.
class ProductMediaHelper {
  ProductMediaHelper._();

  static const String seedSoybean = 'assets/images/products/seed_soybean.jpg';
  static const String seedCotton = 'assets/images/products/seed_cotton.jpg';
  static const String seedWheat = 'assets/images/products/seed_wheat.jpg';
  static const String seedOnion = 'assets/images/products/seed_onion.jpg';
  static const String seedTomato = 'assets/images/products/seed_tomato.jpg';
  static const String seedMaize = 'assets/images/products/seed_maize.jpg';
  static const String seedPulses = 'assets/images/products/seed_pulses.jpg';
  static const String fertilizerBag = 'assets/images/products/fertilizer_urea.jpg';
  static const String fertilizerNpk = 'assets/images/products/fertilizer_npk.jpg';
  static const String fertilizerOrganic =
      'assets/images/products/fertilizer_organic.jpg';
  static const String pesticideBottle = 'assets/images/products/pesticide_bottle.jpg';
  static const String herbicideBottle = 'assets/images/products/herbicide_bottle.jpg';

  static String assetForProduct(Product product) {
    if (product.imageAssetTag.startsWith('assets/')) {
      return product.imageAssetTag;
    }
    return assetForCategoryAndSub(product.category, product.subCategory);
  }

  static String assetForCategoryAndSub(
    ProductCategory category,
    String subCategory,
  ) {
    final sub = subCategory.trim().toLowerCase();
    switch (category) {
      case ProductCategory.seed:
        switch (sub) {
          case 'soybean':
            return seedSoybean;
          case 'cotton':
            return seedCotton;
          case 'wheat':
            return seedWheat;
          case 'onion':
            return seedOnion;
          case 'vegetables':
            return seedTomato;
          case 'other':
            return seedPulses;
          default:
            return seedMaize;
        }
      case ProductCategory.fertilizer:
        switch (sub) {
          case 'npk':
          case 'micronutrients':
          case 'other':
            return fertilizerNpk;
          case 'organic':
            return fertilizerOrganic;
          default:
            return fertilizerBag;
        }
      case ProductCategory.pesticide:
        if (sub == 'bio-control') return fertilizerOrganic;
        return pesticideBottle;
      case ProductCategory.herbicide:
        return herbicideBottle;
    }
  }
}
