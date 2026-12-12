import '../../core/constants/app_constants.dart';

class ReelPost {
  const ReelPost({
    required this.id,
    required this.shopId,
    required this.productId,
    required this.category,
    required this.subCategory,
    required this.type,
    required this.title,
    required this.caption,
    required this.offerBadge,
    required this.cropTag,
    required this.createdAt,
    required this.likes,
    this.isLiked = false,
    this.durationSeconds = 24,
    this.localMediaPath,
    this.videoScriptSteps = const [],
  });

  final String id;
  final String shopId;
  final String productId;
  final ProductCategory category;
  final String subCategory;
  final FeedPostType type;
  final String title;
  final String caption;
  final String offerBadge;
  final String cropTag;
  final DateTime createdAt;
  final int likes;
  final bool isLiked;
  final int durationSeconds;
  final String? localMediaPath;
  final List<String> videoScriptSteps;

  ReelPost copyWith({
    String? id,
    String? shopId,
    String? productId,
    ProductCategory? category,
    String? subCategory,
    FeedPostType? type,
    String? title,
    String? caption,
    String? offerBadge,
    String? cropTag,
    DateTime? createdAt,
    int? likes,
    bool? isLiked,
    int? durationSeconds,
    String? localMediaPath,
    List<String>? videoScriptSteps,
  }) {
    return ReelPost(
      id: id ?? this.id,
      shopId: shopId ?? this.shopId,
      productId: productId ?? this.productId,
      category: category ?? this.category,
      subCategory: subCategory ?? this.subCategory,
      type: type ?? this.type,
      title: title ?? this.title,
      caption: caption ?? this.caption,
      offerBadge: offerBadge ?? this.offerBadge,
      cropTag: cropTag ?? this.cropTag,
      createdAt: createdAt ?? this.createdAt,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      localMediaPath: localMediaPath ?? this.localMediaPath,
      videoScriptSteps: videoScriptSteps ?? this.videoScriptSteps,
    );
  }
}
