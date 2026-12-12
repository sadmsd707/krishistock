import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/distance_utils.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../core/widgets/verified_badge.dart';
import '../../../domain/repositories/krishistock_repository.dart';
import '../../providers/app_providers.dart';
import 'shop_detail_hold_screen.dart';

class ReelsScreen extends ConsumerStatefulWidget {
  const ReelsScreen({super.key});

  @override
  ConsumerState<ReelsScreen> createState() => _ReelsScreenState();
}

class _ReelsScreenState extends ConsumerState<ReelsScreen> {
  final PageController _pageCtrl = PageController();
  int _activeIndex = 0;

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);

    final reels = repo.getAllReels(
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );

    return Scaffold(
      backgroundColor: AppColors.reelBackdrop,
      body: Stack(
        children: [
          if (reels.isEmpty)
            const Center(
              child: Text(
                'No reels available',
                style: TextStyle(color: Colors.white),
              ),
            )
          else
            PageView.builder(
              controller: _pageCtrl,
              scrollDirection: Axis.vertical,
              itemCount: reels.length,
              onPageChanged: (idx) => setState(() => _activeIndex = idx),
              itemBuilder: (context, index) {
                final entry = reels[index];
                return _ReelPageItem(
                  entry: entry,
                  isActive: index == _activeIndex,
                  onLike: () => repo.toggleLikePost(entry.post.id),
                  onShare: () async {
                    final text =
                        '${entry.post.title} at ${entry.shop.name} (${DistanceUtils.formatKm(entry.distanceKm)}) on Krishistock!';
                    try {
                      await Share.share(text);
                    } catch (_) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(text)),
                        );
                      }
                    }
                  },
                  onViewShop: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => ShopDetailHoldScreen(
                          shopId: entry.shop.id,
                          initialProductId: entry.product.id,
                        ),
                      ),
                    );
                  },
                );
              },
            ),

          // Top Back Overlay
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  Material(
                    color: AppColors.charcoal.withValues(alpha: 0.7),
                    shape: const CircleBorder(),
                    child: IconButton(
                      tooltip: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.charcoal.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.play_circle_filled_rounded,
                          size: 18,
                          color: AppColors.amber,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.reels,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReelPageItem extends StatefulWidget {
  const _ReelPageItem({
    required this.entry,
    required this.isActive,
    required this.onLike,
    required this.onShare,
    required this.onViewShop,
  });

  final FeedEntry entry;
  final bool isActive;
  final VoidCallback onLike;
  final VoidCallback onShare;
  final VoidCallback onViewShop;

  @override
  State<_ReelPageItem> createState() => _ReelPageItemState();
}

class _ReelPageItemState extends State<_ReelPageItem> {
  Timer? _timer;
  double _progress = 0.0;
  bool _paused = false;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant _ReelPageItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _progress = 0.0;
      _paused = false;
      _syncTicker();
    }
  }

  void _syncTicker() {
    _timer?.cancel();
    if (!widget.isActive) return;
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) {
      if (!mounted || _paused) return;
      setState(() {
        _progress += 0.015;
        if (_progress >= 1.0) _progress = 0.0;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final post = widget.entry.post;
    final shop = widget.entry.shop;
    final product = widget.entry.product;
    final steps = post.videoScriptSteps.isEmpty
        ? [post.title, post.caption]
        : post.videoScriptSteps;
    final stepIdx = ((_progress * steps.length).floor()).clamp(
      0,
      steps.length - 1,
    );

    return GestureDetector(
      onTap: () => setState(() => _paused = !_paused),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF203421),
              Color(0xFF172217),
              Color(0xFF121812),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Animated Video Showcase Stage
              Center(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 68, 86, 150),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AgroProductArt(
                        category: product.category,
                        brand: product.brand,
                        packSize: product.packSize,
                        badgeText: post.offerBadge,
                        height: 210,
                      ),
                      const SizedBox(height: 18),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 280),
                        child: Container(
                          key: ValueKey(stepIdx),
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.cardBg.withValues(alpha: 0.94),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.lightGreen,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Step ${stepIdx + 1} / ${steps.length}',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryGreen,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      post.cropTag,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.end,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.amberDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                steps[stepIdx],
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.charcoal,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (_paused)
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: AppColors.charcoal.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Colors.white,
                      size: 46,
                    ),
                  ),
                ),

              // Right-side Reel Action Rail (Like, Share, View Shop)
              Positioned(
                right: 12,
                bottom: 112,
                child: Column(
                  children: [
                    _ReelActionButton(
                      icon: post.isLiked
                          ? Icons.thumb_up_alt_rounded
                          : Icons.thumb_up_off_alt_rounded,
                      label: '${post.likes}',
                      color: post.isLiked ? AppColors.amber : Colors.white,
                      onTap: widget.onLike,
                    ),
                    const SizedBox(height: 16),
                    _ReelActionButton(
                      icon: Icons.share_rounded,
                      label: l10n.share,
                      color: Colors.white,
                      onTap: widget.onShare,
                    ),
                    const SizedBox(height: 16),
                    _ReelActionButton(
                      icon: Icons.storefront_rounded,
                      label: l10n.viewShop,
                      color: AppColors.amber,
                      onTap: widget.onViewShop,
                    ),
                  ],
                ),
              ),

              // Bottom Shop + Caption + View Shop CTA
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Wrap(
                                spacing: 8,
                                runSpacing: 4,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: [
                                  Text(
                                    shop.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const VerifiedBadge(compact: true),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                post.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        FilledButton(
                          onPressed: widget.onViewShop,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                          child: Text(l10n.viewShop),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: _progress,
                        minHeight: 4,
                        backgroundColor: Colors.white24,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.amber,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReelActionButton extends StatelessWidget {
  const _ReelActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: AppColors.charcoal.withValues(alpha: 0.65),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: Icon(icon, color: color, size: 25),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
