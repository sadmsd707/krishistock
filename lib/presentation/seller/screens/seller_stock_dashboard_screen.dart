import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_localizations.dart';
import '../../../core/utils/product_media_helper.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/widgets/agro_product_art.dart';
import '../../../core/widgets/quantity_stepper.dart';
import '../../../data/firebase/firebase_config.dart';
import '../../../domain/repositories/krishistock_repository.dart';
import '../../providers/app_providers.dart';

class SellerStockDashboardScreen extends ConsumerWidget {
  const SellerStockDashboardScreen({super.key, required this.shopId});

  final String shopId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final repo = ref.watch(repositoryProvider);
    final session = ref.watch(sessionProvider);
    ref.watch(clockTickerProvider);

    final items = repo.getInventoryForShop(
      shopId: shopId,
      farmerLat: session.latitude,
      farmerLng: session.longitude,
    );
    final activeHolds = repo
        .getReservationsForShop(shopId)
        .where((r) => r.effectiveStatus() == ReservationStatus.active)
        .toList();

    // Group products into the 4 categories: Seeds, Fertilizers, Pesticides, Herbicides
    final grouped = <ProductCategory, List<ProductShopOffer>>{
      for (final cat in ProductCategory.values) cat: [],
    };
    for (final offer in items) {
      grouped[offer.product.category]?.add(offer);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 30),
      children: [
        // Quick Seller Action Toolbar: Barcode Scanner, Add Product, Post Offer
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => _openBarcodeScanner(context, ref),
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 20),
                label: Text(
                  l10n.scanBarcode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _openPostOfferSheet(context, ref, items),
                icon: const Icon(Icons.campaign_outlined, size: 21),
                label: Text(
                  l10n.postOffer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _openAddProductSheet(context, ref),
          icon: const Icon(Icons.add_box_outlined),
          label: Text(l10n.addProduct),
        ),
        if (items.isEmpty ||
            (FirebaseConfig.isFirebaseInitialized && items.length < 40)) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.amberSoft,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.amber),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  items.isEmpty
                      ? 'Your live shop inventory is empty.'
                      : 'Starter catalog update (${items.length}/40 stocked).',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.charcoal,
                  ),
                ),
                const SizedBox(height: 6),
                FilledButton.icon(
                  onPressed: () async {
                    await repo.seedStarterCatalogForShop(shopId);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Loaded starter agro catalog & stock!'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.auto_awesome_rounded),
                  label: const Text('Load Starter Agro Catalog (40 Products)'),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),

        // 4 Category Stock Sections
        ...ProductCategory.values.map((category) {
          final catItems = grouped[category] ?? const [];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _iconForCat(category),
                        color: AppColors.primaryGreen,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${l10n.categoryLabel(category)} (${catItems.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                if (catItems.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'No items in ${l10n.categoryLabel(category)} yet. Tap "${l10n.addProduct}".',
                        style: const TextStyle(color: AppColors.mutedText),
                      ),
                    ),
                  )
                else
                  ...catItems.map((offer) {
                    final heldQty = activeHolds
                        .where((r) => r.productId == offer.product.id)
                        .fold<int>(0, (sum, r) => sum + r.qty);

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AgroProductArt(
                                    category: offer.product.category,
                                    brand: offer.product.brand,
                                    packSize: offer.product.packSize,
                                    imageAsset:
                                        ProductMediaHelper.assetForProduct(
                                      offer.product,
                                    ),
                                    subCategory: offer.product.subCategory,
                                    compact: true,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          offer.product.displayTitle,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w800,
                                            color: AppColors.charcoal,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          '${offer.product.brand} • ${l10n.subCategoryLabel(offer.product.subCategory)}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.mutedText,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Price Edit Chip
                                  InkWell(
                                    onTap: () => _openEditPriceDialog(
                                      context,
                                      ref,
                                      offer,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 6,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.amberLight,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.amber.withValues(
                                            alpha: 0.4,
                                          ),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            '₹${offer.inventory.price.toStringAsFixed(0)}/${offer.product.unit}',
                                            style: const TextStyle(
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.amberDark,
                                            ),
                                          ),
                                          const SizedBox(width: 5),
                                          const Icon(
                                            Icons.edit_rounded,
                                            size: 15,
                                            color: AppColors.amberDark,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Live: ${offer.liveStock} ${l10n.unitLabel(offer.product.unit)}',
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: offer.liveStock > 0
                                                ? AppColors.primaryGreen
                                                : AppColors.errorRed,
                                          ),
                                        ),
                                        if (heldQty > 0)
                                          Text(
                                            'Total: ${offer.inventory.totalStock}  •  Held: $heldQty',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.amberDark,
                                            ),
                                          ),
                                        const SizedBox(height: 2),
                                        Text(
                                          TimeUtils.formatUpdatedAgo(
                                            offer.inventory.updatedAt,
                                            l10n,
                                          ),
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.mutedText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  QuantityStepper(
                                    compact: true,
                                    value: offer.liveStock,
                                    min: 0,
                                    max: 99999,
                                    onDecrement: offer.liveStock > 0
                                        ? () {
                                            repo.updateStockDelta(
                                              shopId: shopId,
                                              productId: offer.product.id,
                                              delta: -1,
                                            );
                                          }
                                        : null,
                                    onIncrement: () {
                                      repo.updateStockDelta(
                                        shopId: shopId,
                                        productId: offer.product.id,
                                        delta: 1,
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          );
        }),
      ],
    );
  }

  IconData _iconForCat(ProductCategory cat) {
    switch (cat) {
      case ProductCategory.seed:
        return Icons.eco_rounded;
      case ProductCategory.fertilizer:
        return Icons.grass_rounded;
      case ProductCategory.pesticide:
        return Icons.bug_report_rounded;
      case ProductCategory.herbicide:
        return Icons.yard_rounded;
    }
  }

  Future<void> _openEditPriceDialog(
    BuildContext context,
    WidgetRef ref,
    ProductShopOffer offer,
  ) async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(
      text: offer.inventory.price.toStringAsFixed(0),
    );
    final saved = await showDialog<double>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${l10n.editPrice} • ${offer.product.name}'),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: InputDecoration(
            prefixText: '₹ ',
            labelText: '${l10n.price} / ${offer.product.unit}',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final parsed = double.tryParse(ctrl.text.trim());
              if (parsed != null && parsed > 0) {
                Navigator.of(ctx).pop(parsed);
              }
            },
            child: Text(l10n.saveProfile),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (saved != null) {
      await ref.read(repositoryProvider).updatePrice(
            shopId: shopId,
            productId: offer.product.id,
            newPrice: saved,
          );
    }
  }

  Future<void> _openBarcodeScanner(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _BarcodeShipmentSheet(shopId: shopId),
    );
  }

  Future<void> _openAddProductSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AddProductSheet(shopId: shopId),
    );
  }

  Future<void> _openPostOfferSheet(
    BuildContext context,
    WidgetRef ref,
    List<ProductShopOffer> items,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PostOfferSheet(shopId: shopId, items: items),
    );
  }
}

class _BarcodeShipmentSheet extends ConsumerStatefulWidget {
  const _BarcodeShipmentSheet({required this.shopId});

  final String shopId;

  @override
  ConsumerState<_BarcodeShipmentSheet> createState() =>
      _BarcodeShipmentSheetState();
}

class _BarcodeShipmentSheetState extends ConsumerState<_BarcodeShipmentSheet> {
  final TextEditingController _qtyCtrl = TextEditingController(text: '20');
  final TextEditingController _barcodeCtrl = TextEditingController();
  bool _handledScan = false;
  String? _statusMsg;
  bool _isError = false;

  @override
  void dispose() {
    _qtyCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _applyBarcode(String code) async {
    final qty = int.tryParse(_qtyCtrl.text.trim()) ?? 10;
    if (qty <= 0) return;
    try {
      final repo = ref.read(repositoryProvider);
      final prod = repo.findProductByBarcode(code);
      await repo.addStockByBarcode(
        shopId: widget.shopId,
        barcode: code,
        addedQty: qty,
      );
      if (!mounted) return;
      setState(() {
        _isError = false;
        _statusMsg =
            'Added +$qty ${prod?.unit ?? 'units'} to ${prod?.name ?? code}!';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isError = true;
        _statusMsg = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sampleProducts = ref.read(repositoryProvider).getAllProducts().take(4);

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.scanBarcode,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 190,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: kIsWeb
                      ? Container(
                          color: AppColors.lightGreen,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.all(16),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.qr_code_scanner_rounded,
                                size: 46,
                                color: AppColors.primaryGreen,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Camera scanner active on Android devices.\nUse shipment quick-scan or barcode entry below.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                        )
                      : MobileScanner(
                          onDetect: (capture) {
                            if (_handledScan) return;
                            final raw = capture.barcodes.firstOrNull?.rawValue;
                            if (raw != null && raw.isNotEmpty) {
                              _handledScan = true;
                              _barcodeCtrl.text = raw;
                              _applyBarcode(raw);
                            }
                          },
                          errorBuilder: (_, __, ___) => Container(
                            color: AppColors.lightGreen,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.all(14),
                            child: const Text(
                              'Camera unavailable. Enter or tap a sample box barcode below.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: AppColors.darkGreen,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 105,
                    child: TextField(
                      controller: _qtyCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Box Qty',
                        prefixText: '+',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _barcodeCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Barcode',
                        hintText: '8901234560011',
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _applyBarcode(_barcodeCtrl.text),
                    child: const Text('Add'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Quick Scan Demo Shipment Boxes:',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.mutedText,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: sampleProducts.map((p) {
                  return ActionChip(
                    label: Text('${p.name} (${p.barcode})'),
                    onPressed: () {
                      _barcodeCtrl.text = p.barcode;
                      _applyBarcode(p.barcode);
                    },
                  );
                }).toList(),
              ),
              if (_statusMsg != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _isError ? AppColors.errorBg : AppColors.lightGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _statusMsg!,
                    style: TextStyle(
                      color:
                          _isError ? AppColors.errorRed : AppColors.darkGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _AddProductSheet extends ConsumerStatefulWidget {
  const _AddProductSheet({required this.shopId});

  final String shopId;

  @override
  ConsumerState<_AddProductSheet> createState() => _AddProductSheetState();
}

class _AddProductSheetState extends ConsumerState<_AddProductSheet> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _packCtrl = TextEditingController(text: '25 kg');
  final _stockCtrl = TextEditingController(text: '15');
  final _priceCtrl = TextEditingController(text: '550');
  final _barcodeCtrl = TextEditingController();

  ProductCategory _category = ProductCategory.fertilizer;
  String _subCategory = 'Urea';
  String _unit = 'bag';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _brandCtrl.dispose();
    _packCtrl.dispose();
    _stockCtrl.dispose();
    _priceCtrl.dispose();
    _barcodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.trim().isEmpty) return;
    final stock = int.tryParse(_stockCtrl.text.trim()) ?? 10;
    final price = double.tryParse(_priceCtrl.text.trim()) ?? 500;

    await ref.read(repositoryProvider).addProductToShop(
          shopId: widget.shopId,
          name: _nameCtrl.text,
          brand: _brandCtrl.text,
          category: _category,
          subCategory: _subCategory,
          packSize: _packCtrl.text,
          unit: _unit,
          barcode: _barcodeCtrl.text,
          initialStock: stock,
          price: price,
          description: 'Added by verified shopkeeper',
        );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final subs = (AppConstants.subCategoriesByCategory[_category] ?? ['all'])
        .where((s) => s != 'all')
        .toList();
    if (!subs.contains(_subCategory) && subs.isNotEmpty) {
      _subCategory = subs.first;
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.addProduct,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<ProductCategory>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: ProductCategory.values.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text(l10n.categoryLabel(c)),
                  );
                }).toList(),
                onChanged: (c) {
                  if (c != null) {
                    setState(() {
                      _category = c;
                      _subCategory =
                          (AppConstants.subCategoriesByCategory[c] ?? ['all'])
                              .where((s) => s != 'all')
                              .first;
                    });
                  }
                },
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _subCategory,
                decoration: const InputDecoration(labelText: 'Sub-Category'),
                items: subs
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(l10n.subCategoryLabel(s)),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _subCategory = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Product Name'),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _brandCtrl,
                      decoration: const InputDecoration(labelText: 'Brand'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _packCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Pack Size',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Stock'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Price',
                        prefixText: '₹ ',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _unit,
                      decoration: const InputDecoration(labelText: 'Unit'),
                      items: const [
                        DropdownMenuItem(value: 'bag', child: Text('bag')),
                        DropdownMenuItem(
                          value: 'bottle',
                          child: Text('bottle'),
                        ),
                        DropdownMenuItem(
                          value: 'packet',
                          child: Text('packet'),
                        ),
                      ],
                      onChanged: (u) {
                        if (u != null) setState(() => _unit = u);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _barcodeCtrl,
                decoration: const InputDecoration(
                  labelText: 'Barcode (optional)',
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: _save,
                child: Text(l10n.addProduct),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PostOfferSheet extends ConsumerStatefulWidget {
  const _PostOfferSheet({required this.shopId, required this.items});

  final String shopId;
  final List<ProductShopOffer> items;

  @override
  ConsumerState<_PostOfferSheet> createState() => _PostOfferSheetState();
}

class _PostOfferSheetState extends ConsumerState<_PostOfferSheet> {
  final _titleCtrl = TextEditingController();
  final _captionCtrl = TextEditingController();
  final _badgeCtrl = TextEditingController(text: 'Today Offer');
  FeedPostType _type = FeedPostType.offer;
  late String _selectedProductId;
  String? _pickedMediaName;

  @override
  void initState() {
    super.initState();
    _selectedProductId =
        widget.items.isNotEmpty ? widget.items.first.product.id : 'prod_urea';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _captionCtrl.dispose();
    _badgeCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickMedia() async {
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(source: ImageSource.gallery);
      if (xfile != null && mounted) {
        setState(() => _pickedMediaName = xfile.name);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _pickedMediaName = 'shop_offer_media.jpg');
      }
    }
  }

  Future<void> _publish() async {
    if (_titleCtrl.text.trim().isEmpty) return;
    await ref.read(repositoryProvider).createShopPost(
          shopId: widget.shopId,
          productId: _selectedProductId,
          type: _type,
          title: _titleCtrl.text,
          caption: _captionCtrl.text.trim().isEmpty
              ? 'Live stock available at our shop today!'
              : _captionCtrl.text,
          offerBadge: _badgeCtrl.text,
          localMediaPath: _pickedMediaName,
        );
    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Published to Farmer Feed!'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: 18,
          right: 18,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.postOffer,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              if (widget.items.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: _selectedProductId,
                  decoration: const InputDecoration(labelText: 'Product'),
                  items: widget.items.map((o) {
                    return DropdownMenuItem(
                      value: o.product.id,
                      child: Text(o.product.displayTitle),
                    );
                  }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _selectedProductId = v);
                  },
                ),
              const SizedBox(height: 10),
              DropdownButtonFormField<FeedPostType>(
                value: _type,
                decoration: const InputDecoration(labelText: 'Post Type'),
                items: [
                  DropdownMenuItem(
                    value: FeedPostType.offer,
                    child: Text(l10n.shopOffer),
                  ),
                  DropdownMenuItem(
                    value: FeedPostType.newArrival,
                    child: Text(l10n.newArrival),
                  ),
                  DropdownMenuItem(
                    value: FeedPostType.farmingTip,
                    child: Text(l10n.farmingTip),
                  ),
                ],
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Headline',
                  hintText: 'Special Rate on Fresh Urea Lot',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _captionCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Farmer Note / Caption',
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _badgeCtrl,
                decoration: const InputDecoration(labelText: 'Offer Badge'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pickMedia,
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(
                  _pickedMediaName ?? 'Attach Product / Offer Photo',
                ),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _publish,
                child: Text(l10n.postOffer),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
