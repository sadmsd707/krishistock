import '../../core/constants/app_constants.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/reel_post.dart';
import '../../domain/entities/reservation.dart';
import '../../domain/entities/shop.dart';

class MockSeedData {
  MockSeedData._();

  static List<Shop> buildShops() => [
    const Shop(
      id: 'shop_raut',
      name: 'Raut Agro Agency',
      ownerName: 'Rajesh Raut',
      phone: '9822011223',
      address: 'Near Krushi Bazaar Gate, Sinnar Road',
      village: 'Sinnar, Nashik',
      licenseNo: 'MH-NSK-FERT-2022-0842',
      gstNo: '27AAACR5055K1Z8',
      verified: true,
      latitude: 19.8633, // Exactly ~2.0 km from default Sinnar (19.8453, 73.9977)
      longitude: 73.9977,
      openHour: 7,
      closeHour: 22,
      timingsLabel: '07:00 AM - 10:00 PM',
      licenseDocPath: 'verified://fertilizer_license_raut.jpg',
      gstDocPath: 'verified://shop_act_gst_raut.jpg',
    ),
    const Shop(
      id: 'shop_kisan',
      name: 'Kisan Seva Krishi Kendra',
      ownerName: 'Sandeep Deshmukh',
      phone: '9850123456',
      address: 'Main Market Chowk, Sinnar',
      village: 'Sinnar, Nashik',
      licenseNo: 'MH-NSK-FERT-2021-0419',
      gstNo: '27AADFK3412L1Z4',
      verified: true,
      latitude: 19.8552, // ~1.1 km
      longitude: 74.0008,
      openHour: 8,
      closeHour: 21,
      timingsLabel: '08:00 AM - 09:00 PM',
      licenseDocPath: 'verified://fertilizer_license_kisan.jpg',
      gstDocPath: 'verified://gst_kisan.jpg',
    ),
    const Shop(
      id: 'shop_mahalaxmi',
      name: 'Mahalaxmi Agro Traders',
      ownerName: 'Prakash Jadhav',
      phone: '9422288776',
      address: 'APMC Market Yard, Shop No. 14',
      village: 'Sinnar, Nashik',
      licenseNo: 'MH-NSK-PEST-2020-1129',
      gstNo: '27ABCPM8821R1Z2',
      verified: true,
      latitude: 19.8321, // ~3.8 km
      longitude: 74.0310,
      openHour: 8,
      closeHour: 20,
      timingsLabel: '08:00 AM - 08:00 PM',
      licenseDocPath: 'verified://license_mahalaxmi.jpg',
      gstDocPath: 'verified://gst_mahalaxmi.jpg',
    ),
    const Shop(
      id: 'shop_sahyadri',
      name: 'Sahyadri Beej Bhandar',
      ownerName: 'Vikram Pawar',
      phone: '9765432109',
      address: 'Nashik Highway Phata',
      village: 'Musalgaon, Sinnar',
      licenseNo: 'MH-NSK-SEED-2023-0194',
      gstNo: '27AAECS7821H1Z9',
      verified: true,
      latitude: 19.8891, // ~5.4 km
      longitude: 74.0221,
      openHour: 7,
      closeHour: 19,
      timingsLabel: '07:00 AM - 07:00 PM',
      licenseDocPath: 'verified://license_sahyadri.jpg',
      gstDocPath: 'verified://gst_sahyadri.jpg',
    ),
    const Shop(
      id: 'shop_greenfield',
      name: 'Greenfield Agro Mart',
      ownerName: 'Nitin Shinde',
      phone: '9921099887',
      address: 'College Road, Near Bus Stand',
      village: 'Niphad, Nashik',
      licenseNo: 'MH-NSK-AGRO-2022-0550',
      gstNo: '27AADCG9920M1Z1',
      verified: true,
      latitude: 20.0751,
      longitude: 74.1066,
      openHour: 8,
      closeHour: 21,
      timingsLabel: '08:00 AM - 09:00 PM',
      licenseDocPath: 'verified://license_greenfield.jpg',
      gstDocPath: 'verified://gst_greenfield.jpg',
    ),
    // Unverified shop to prove only verified shops are shown to farmers.
    const Shop(
      id: 'shop_unverified_demo',
      name: 'New Navnath Agro Store',
      ownerName: 'Mahesh Kale',
      phone: '9011223344',
      address: 'Panchavati Bypass',
      village: 'Sinnar, Nashik',
      licenseNo: 'MH-NSK-PEND-2026-0091',
      gstNo: '27PENDING9910Z1',
      verified: false,
      latitude: 19.8490,
      longitude: 73.9920,
      openHour: 8,
      closeHour: 20,
      timingsLabel: '08:00 AM - 08:00 PM',
    ),
  ];

  static List<Product> buildProducts() => const [
    // SEEDS
    Product(
      id: 'prod_soybean_js335',
      name: 'JS-335 Soybean Seeds',
      brand: 'Mahabeej',
      category: ProductCategory.seed,
      subCategory: 'Soybean',
      packSize: '25 kg',
      unit: 'bag',
      barcode: '8901234560101',
      description: 'High germination certified soybean seeds tolerant to collar rot.',
      usageTip: 'Treat with Rhizobium + PSB culture before sowing at 30 kg/acre.',
    ),
    Product(
      id: 'prod_cotton_bt',
      name: 'Ajeet-155 Bt Cotton',
      brand: 'Ajeet Seeds',
      category: ProductCategory.seed,
      subCategory: 'Cotton',
      packSize: '475 g',
      unit: 'packet',
      barcode: '8901234560102',
      description: 'Bollgard-II hybrid cotton packet for irrigated & rainfed black soil.',
      usageTip: 'Keep 4x2 ft spacing; apply starter DAP at sowing.',
    ),
    Product(
      id: 'prod_wheat_lokwan',
      name: 'Lokwan Wheat Certified',
      brand: 'Mahabeej',
      category: ProductCategory.seed,
      subCategory: 'Wheat',
      packSize: '40 kg',
      unit: 'bag',
      barcode: '8901234560103',
      description: 'Bold golden grain rabi wheat variety with strong lodging resistance.',
      usageTip: 'Sow in November at 40 kg/acre with 20 cm row spacing.',
    ),
    Product(
      id: 'prod_onion_n53',
      name: 'N-53 Red Onion Seeds',
      brand: 'NHRDF',
      category: ProductCategory.seed,
      subCategory: 'Onion',
      packSize: '500 g',
      unit: 'packet',
      barcode: '8901234560104',
      description: 'True-to-type kharif & rangda red onion seeds with uniform bulb size.',
      usageTip: 'Prepare raised nursery beds and treat with Carbendazim.',
    ),
    Product(
      id: 'prod_tomato_abhinav',
      name: 'Abhinav Hybrid Tomato',
      brand: 'Syngenta',
      category: ProductCategory.seed,
      subCategory: 'Vegetables',
      packSize: '10 g',
      unit: 'packet',
      barcode: '8901234560105',
      description: 'Firm transportable tomato hybrid with high TYLCV tolerance.',
      usageTip: 'Transplant 25-day seedlings at 4x1.5 ft with drip mulching.',
    ),

    // FERTILIZERS
    Product(
      id: 'prod_urea',
      name: 'IFFCO Neem Coated Urea',
      brand: 'IFFCO',
      category: ProductCategory.fertilizer,
      subCategory: 'Urea',
      packSize: '45 kg',
      unit: 'bag',
      barcode: '8901234560011',
      description: '46% Nitrogen neem-coated slow-release granular urea bag.',
      usageTip: 'Apply in split doses after light irrigation for max nitrogen uptake.',
    ),
    Product(
      id: 'prod_dap',
      name: 'IFFCO DAP 18-46-0',
      brand: 'IFFCO',
      category: ProductCategory.fertilizer,
      subCategory: 'DAP',
      packSize: '50 kg',
      unit: 'bag',
      barcode: '8901234560012',
      description: '18% Nitrogen & 46% Phosphorus basal dose for strong root growth.',
      usageTip: 'Mix in soil 3-4 cm deep at sowing; avoid direct seed contact.',
    ),
    Product(
      id: 'prod_npk_191919',
      name: 'Mahadhan NPK 19:19:19',
      brand: 'Mahadhan',
      category: ProductCategory.fertilizer,
      subCategory: 'NPK',
      packSize: '25 kg',
      unit: 'bag',
      barcode: '8901234560013',
      description: '100% water soluble balanced NPK for drip fertigation & foliar spray.',
      usageTip: 'Use 5 g/litre foliar spray or 3 kg/acre through drip during vegetative stage.',
    ),
    Product(
      id: 'prod_organic_prom',
      name: 'PROM Organic Manure',
      brand: 'KrishiBio',
      category: ProductCategory.fertilizer,
      subCategory: 'Organic',
      packSize: '50 kg',
      unit: 'bag',
      barcode: '8901234560014',
      description: 'Phosphate-rich organic manure that improves soil carbon & microbial life.',
      usageTip: 'Broadcast 2 bags/acre during final land preparation.',
    ),
    Product(
      id: 'prod_zinc',
      name: 'Chelated Zinc EDTA 12%',
      brand: 'Aries Agro',
      category: ProductCategory.fertilizer,
      subCategory: 'Micronutrients',
      packSize: '1 kg',
      unit: 'packet',
      barcode: '8901234560015',
      description: 'Quickly corrects zinc deficiency and yellowing in young leaves.',
      usageTip: 'Mix 1 g/litre of water and spray evenly during cool morning hours.',
    ),

    // PESTICIDES
    Product(
      id: 'prod_confidor',
      name: 'Bayer Confidor',
      brand: 'Bayer',
      category: ProductCategory.pesticide,
      subCategory: 'Insecticides',
      packSize: '100 ml',
      unit: 'bottle',
      barcode: '8901234560028',
      description: 'Imidacloprid 17.8% SL systemic insecticide for aphids, jassids, thrips.',
      usageTip: 'Mix 0.5 ml/litre of water; avoid spraying during peak bee activity.',
    ),
    Product(
      id: 'prod_amistar',
      name: 'Syngenta Amistar Top',
      brand: 'Syngenta',
      category: ProductCategory.pesticide,
      subCategory: 'Fungicides',
      packSize: '200 ml',
      unit: 'bottle',
      barcode: '8901234560029',
      description: 'Broad-spectrum fungicide for blight, purple blotch, and powdery mildew.',
      usageTip: 'Spray 1 ml/litre prophylactically after heavy dew or rainfall.',
    ),
    Product(
      id: 'prod_neem_oil',
      name: 'Neem Guard 1500 PPM',
      brand: 'Godrej Agro',
      category: ProductCategory.pesticide,
      subCategory: 'Bio-Control',
      packSize: '1 L',
      unit: 'bottle',
      barcode: '8901234560030',
      description: 'Organic azadirachtin bio-pesticide safe for beneficial pollinators.',
      usageTip: 'Use 3 ml/litre at early pest appearance.',
    ),
    Product(
      id: 'prod_gaucho',
      name: 'Bayer Gaucho Seed Treat',
      brand: 'Bayer',
      category: ProductCategory.pesticide,
      subCategory: 'Seed Treat',
      packSize: '100 ml',
      unit: 'bottle',
      barcode: '8901234560031',
      description: 'Protects germinating seedlings from early sucking pests for 25 days.',
      usageTip: 'Coat 5 ml per kg of seed gently and shade-dry before sowing.',
    ),
    Product(
      id: 'prod_ulala',
      name: 'UPL Ulala Sucking Pest',
      brand: 'UPL',
      category: ProductCategory.pesticide,
      subCategory: 'Sucking Pest',
      packSize: '80 g',
      unit: 'packet',
      barcode: '8901234560032',
      description: 'Flonicamid 50% WG selective control for whitefly & jassids in cotton/chilli.',
      usageTip: 'Dissolve 60-80 g in 150-200 L water per acre.',
    ),

    // HERBICIDES
    Product(
      id: 'prod_stomp',
      name: 'Pendimethalin 30% (Stomp)',
      brand: 'BASF',
      category: ProductCategory.herbicide,
      subCategory: 'Pre-Emergent',
      packSize: '1 L',
      unit: 'bottle',
      barcode: '8901234560041',
      description: 'Pre-emergence weedicide stopping grassy & broadleaf weeds for 35 days.',
      usageTip: 'Spray within 48 hours of sowing on moist soil.',
    ),
    Product(
      id: 'prod_pursuit',
      name: 'BASF Pursuit Herbicide',
      brand: 'BASF',
      category: ProductCategory.herbicide,
      subCategory: 'Post-Emergent',
      packSize: '250 ml',
      unit: 'bottle',
      barcode: '8901234560042',
      description: 'Early post-emergence weed control specifically safe for soybean crop.',
      usageTip: 'Spray at 15-20 days after sowing when weeds are 2-3 leaf stage.',
    ),
    Product(
      id: 'prod_roundup',
      name: 'Roundup Glyphosate 41%',
      brand: 'Bayer',
      category: ProductCategory.herbicide,
      subCategory: 'Glyphosate',
      packSize: '1 L',
      unit: 'bottle',
      barcode: '8901234560043',
      description: 'Non-selective systemic herbicide for bunds and pre-sowing land clearing.',
      usageTip: 'Use clean water (8-10 ml/L) and spray only on green weeds away from crop.',
    ),
    Product(
      id: 'prod_targa',
      name: 'Targa Super Selective',
      brand: 'Dhanuka',
      category: ProductCategory.herbicide,
      subCategory: 'Selective',
      packSize: '500 ml',
      unit: 'bottle',
      barcode: '8901234560044',
      description: 'Selective post-emergent grass killer for onion, soybean & cotton.',
      usageTip: 'Apply 2 ml/litre when grassy weeds are actively growing.',
    ),
    Product(
      id: 'prod_24d',
      name: '2,4-D Amine Broadleaf',
      brand: 'UPL',
      category: ProductCategory.herbicide,
      subCategory: 'Broadleaf',
      packSize: '500 ml',
      unit: 'bottle',
      barcode: '8901234560045',
      description: 'Controls tough broadleaf weeds in wheat, maize, and sugarcane.',
      usageTip: 'Avoid drift onto neighbouring cotton or vegetable plots.',
    ),
  ];

  static List<InventoryItem> buildInventory(DateTime now) {
    final items = <InventoryItem>[];
    void add(String id, String shopId, String productId, int stock, double price, int minsAgo) {
      items.add(
        InventoryItem(
          id: id,
          shopId: shopId,
          productId: productId,
          totalStock: stock,
          price: price,
          updatedAt: now.subtract(Duration(minutes: minsAgo)),
        ),
      );
    }

    // Raut Agro Agency (2.0 km) -> Urea has totalStock 42 - 2 active hold = 40 live bags at Rs 266, updated 2 min ago!
    add('inv_raut_urea', 'shop_raut', 'prod_urea', 42, 266, 2);
    add('inv_raut_dap', 'shop_raut', 'prod_dap', 24, 1350, 14);
    add('inv_raut_npk', 'shop_raut', 'prod_npk_191919', 18, 1410, 35);
    add('inv_raut_confidor', 'shop_raut', 'prod_confidor', 10, 315, 5);
    add('inv_raut_amistar', 'shop_raut', 'prod_amistar', 14, 685, 22);
    add('inv_raut_soybean', 'shop_raut', 'prod_soybean_js335', 30, 2450, 40);
    add('inv_raut_onion', 'shop_raut', 'prod_onion_n53', 16, 890, 19);
    add('inv_raut_roundup', 'shop_raut', 'prod_roundup', 22, 410, 12);
    add('inv_raut_targa', 'shop_raut', 'prod_targa', 12, 745, 55);
    add('inv_raut_stomp', 'shop_raut', 'prod_stomp', 9, 480, 48);

    // Kisan Seva Krishi Kendra (1.1 km)
    add('inv_kisan_urea', 'shop_kisan', 'prod_urea', 18, 270, 9);
    add('inv_kisan_dap', 'shop_kisan', 'prod_dap', 12, 1365, 27);
    add('inv_kisan_organic', 'shop_kisan', 'prod_organic_prom', 35, 610, 18);
    add('inv_kisan_zinc', 'shop_kisan', 'prod_zinc', 28, 335, 11);
    add('inv_kisan_cotton', 'shop_kisan', 'prod_cotton_bt', 45, 864, 6);
    add('inv_kisan_tomato', 'shop_kisan', 'prod_tomato_abhinav', 20, 540, 30);
    add('inv_kisan_confidor', 'shop_kisan', 'prod_confidor', 16, 325, 15);
    add('inv_kisan_neem', 'shop_kisan', 'prod_neem_oil', 25, 430, 42);
    add('inv_kisan_pursuit', 'shop_kisan', 'prod_pursuit', 14, 580, 20);

    // Mahalaxmi Agro Traders (3.8 km)
    add('inv_maha_urea', 'shop_mahalaxmi', 'prod_urea', 55, 265, 28);
    add('inv_maha_dap', 'shop_mahalaxmi', 'prod_dap', 32, 1340, 50);
    add('inv_maha_wheat', 'shop_mahalaxmi', 'prod_wheat_lokwan', 40, 1920, 16);
    add('inv_maha_soybean', 'shop_mahalaxmi', 'prod_soybean_js335', 22, 2420, 24);
    add('inv_maha_gaucho', 'shop_mahalaxmi', 'prod_gaucho', 15, 485, 31);
    add('inv_maha_ulala', 'shop_mahalaxmi', 'prod_ulala', 19, 510, 13);
    add('inv_maha_roundup', 'shop_mahalaxmi', 'prod_roundup', 0, 398, 65);
    add('inv_maha_24d', 'shop_mahalaxmi', 'prod_24d', 26, 240, 44);

    // Sahyadri Beej Bhandar (5.4 km)
    add('inv_sahy_soybean', 'shop_sahyadri', 'prod_soybean_js335', 48, 2390, 8);
    add('inv_sahy_cotton', 'shop_sahyadri', 'prod_cotton_bt', 60, 855, 19);
    add('inv_sahy_onion', 'shop_sahyadri', 'prod_onion_n53', 28, 865, 25);
    add('inv_sahy_wheat', 'shop_sahyadri', 'prod_wheat_lokwan', 35, 1950, 75);
    add('inv_sahy_npk', 'shop_sahyadri', 'prod_npk_191919', 22, 1395, 33);
    add('inv_sahy_amistar', 'shop_sahyadri', 'prod_amistar', 8, 695, 60);
    add('inv_sahy_stomp', 'shop_sahyadri', 'prod_stomp', 17, 470, 12);

    // Greenfield Agro Mart (Niphad)
    add('inv_green_urea', 'shop_greenfield', 'prod_urea', 80, 266, 17);
    add('inv_green_tomato', 'shop_greenfield', 'prod_tomato_abhinav', 34, 525, 21);
    add('inv_green_targa', 'shop_greenfield', 'prod_targa', 20, 750, 39);
    add('inv_green_confidor', 'shop_greenfield', 'prod_confidor', 24, 310, 14);

    // Unverified shop (should NOT show to farmers until verified)
    add('inv_unv_urea', 'shop_unverified_demo', 'prod_urea', 50, 250, 3);

    return items;
  }

  static List<Reservation> buildReservations(DateTime now) => [
    // Active hold at Raut Agro Agency (2 bags Urea -> leaves 42 - 2 = 40 live bags!)
    Reservation(
      id: 'res_seed_1',
      farmerId: 'farmer_patil',
      farmerName: 'Ganesh Patil',
      farmerPhone: '9823456789',
      shopId: 'shop_raut',
      productId: 'prod_urea',
      qty: 2,
      unitPrice: 266,
      code: '4829',
      status: ReservationStatus.active,
      createdAt: now.subtract(const Duration(minutes: 24)),
      validTill: now.add(const Duration(hours: 2, minutes: 36)),
    ),
    // Active hold for default logged-in demo farmer
    Reservation(
      id: 'res_seed_2',
      farmerId: 'farmer_demo',
      farmerName: 'Suresh Deshpande',
      farmerPhone: '9876543210',
      shopId: 'shop_kisan',
      productId: 'prod_cotton_bt',
      qty: 3,
      unitPrice: 864,
      code: '7314',
      status: ReservationStatus.active,
      createdAt: now.subtract(const Duration(minutes: 18)),
      validTill: now.add(const Duration(hours: 2, minutes: 42)),
    ),
    // Completed hold for demo farmer
    Reservation(
      id: 'res_seed_3',
      farmerId: 'farmer_demo',
      farmerName: 'Suresh Deshpande',
      farmerPhone: '9876543210',
      shopId: 'shop_raut',
      productId: 'prod_confidor',
      qty: 2,
      unitPrice: 315,
      code: '2190',
      status: ReservationStatus.completed,
      createdAt: now.subtract(const Duration(days: 2, hours: 3)),
      validTill: now.subtract(const Duration(days: 2)),
    ),
    // Expired hold for demo farmer
    Reservation(
      id: 'res_seed_4',
      farmerId: 'farmer_demo',
      farmerName: 'Suresh Deshpande',
      farmerPhone: '9876543210',
      shopId: 'shop_mahalaxmi',
      productId: 'prod_dap',
      qty: 2,
      unitPrice: 1340,
      code: '5904',
      status: ReservationStatus.expired,
      createdAt: now.subtract(const Duration(days: 4, hours: 5)),
      validTill: now.subtract(const Duration(days: 4, hours: 2)),
    ),
  ];

  static List<ReelPost> buildPosts(DateTime now) => [
    // FERTILIZERS FEED
    ReelPost(
      id: 'post_urea_arrival',
      shopId: 'shop_raut',
      productId: 'prod_urea',
      category: ProductCategory.fertilizer,
      subCategory: 'Urea',
      type: FeedPostType.newArrival,
      title: 'Fresh IFFCO Neem Urea Truck Unloaded!',
      caption: '40 bags live stock at Govt MRP ₹266/bag. Hold your bags before visiting.',
      offerBadge: 'Govt MRP ₹266',
      cropTag: 'All Crops',
      createdAt: now.subtract(const Duration(minutes: 2)),
      likes: 64,
      durationSeconds: 22,
      videoScriptSteps: const [
        'Fresh IFFCO 45 kg Neem Coated Urea arrived today',
        'Slow-release nitrogen reduces wastage & boosts tillering',
        'Reserve up to your farm need in 1 tap from Krishistock',
      ],
    ),
    ReelPost(
      id: 'post_dap_offer',
      shopId: 'shop_mahalaxmi',
      productId: 'prod_dap',
      category: ProductCategory.fertilizer,
      subCategory: 'DAP',
      type: FeedPostType.offer,
      title: 'Basal Dose Combo Offer on IFFCO DAP',
      caption: 'Best wholesale rate ₹1,340/bag at APMC Market Yard. Hold for 3 hours.',
      offerBadge: 'Save ₹25/bag',
      cropTag: 'Soybean & Wheat',
      createdAt: now.subtract(const Duration(minutes: 45)),
      likes: 41,
      durationSeconds: 20,
      videoScriptSteps: const [
        'Apply DAP 3-4 cm below seed furrow during sowing',
        'Strong early root branching in black & medium soil',
        'Tap View Shop to lock today rate ₹1,340/bag',
      ],
    ),
    ReelPost(
      id: 'post_npk_tip',
      shopId: 'shop_raut',
      productId: 'prod_npk_191919',
      category: ProductCategory.fertilizer,
      subCategory: 'NPK',
      type: FeedPostType.farmingTip,
      title: 'Drip Fertigation Guide: NPK 19:19:19',
      caption: 'Boost vegetative canopy in onion & tomato using 3 kg/acre via drip.',
      offerBadge: 'Crop Tip',
      cropTag: 'Onion & Tomato',
      createdAt: now.subtract(const Duration(hours: 2)),
      likes: 53,
      durationSeconds: 26,
      videoScriptSteps: const [
        'Step 1: Dissolve 3 kg Mahadhan 19:19:19 in venturi tank',
        'Step 2: Run drip for 20 min before & 15 min after dosing',
        'Result: Uniform green foliage within 7 days',
      ],
    ),
    ReelPost(
      id: 'post_organic_prom',
      shopId: 'shop_kisan',
      productId: 'prod_organic_prom',
      category: ProductCategory.fertilizer,
      subCategory: 'Organic',
      type: FeedPostType.newArrival,
      title: 'Soil Health Booster: PROM Organic',
      caption: 'Improves water holding capacity in dryland plots. 35 bags ready.',
      offerBadge: 'Soil Health',
      cropTag: 'Organic Farming',
      createdAt: now.subtract(const Duration(hours: 3)),
      likes: 29,
      durationSeconds: 18,
      videoScriptSteps: const [
        'Builds organic carbon and helpful soil microbes',
        'Mix 2 bags per acre during harrow pass',
      ],
    ),
    ReelPost(
      id: 'post_zinc_tip',
      shopId: 'shop_kisan',
      productId: 'prod_zinc',
      category: ProductCategory.fertilizer,
      subCategory: 'Micronutrients',
      type: FeedPostType.farmingTip,
      title: 'Fix Yellow Leaves Fast with Zinc EDTA',
      caption: '1 g per litre foliar spray restores dark green leaf colour quickly.',
      offerBadge: '12% Chelated',
      cropTag: 'Maize & Onion',
      createdAt: now.subtract(const Duration(hours: 4)),
      likes: 37,
      durationSeconds: 19,
      videoScriptSteps: const [
        'Yellow interveinal stripes indicate Zinc deficiency',
        'Spray 1 g/L Chelated Zinc EDTA in early morning',
      ],
    ),

    // SEEDS FEED
    ReelPost(
      id: 'post_soybean_seed',
      shopId: 'shop_sahyadri',
      productId: 'prod_soybean_js335',
      category: ProductCategory.seed,
      subCategory: 'Soybean',
      type: FeedPostType.offer,
      title: 'Mahabeej JS-335 Certified Lot Ready',
      caption: '88% lab-tested germination! Special rate ₹2,390 per 25 kg bag.',
      offerBadge: '88% Germination',
      cropTag: 'Kharif Soybean',
      createdAt: now.subtract(const Duration(minutes: 15)),
      likes: 78,
      durationSeconds: 25,
      videoScriptSteps: const [
        'Always check lot number & germination tag on bag',
        'Do 24-hour ragdoll test at home before sowing',
        'Reserve your bags now at Sahyadri Beej Bhandar',
      ],
    ),
    ReelPost(
      id: 'post_cotton_seed',
      shopId: 'shop_kisan',
      productId: 'prod_cotton_bt',
      category: ProductCategory.seed,
      subCategory: 'Cotton',
      type: FeedPostType.newArrival,
      title: 'Ajeet-155 Bt Cotton Fresh Stock',
      caption: 'High boll weight hybrid in stock. Hold packets online before rush.',
      offerBadge: 'Top Hybrid',
      cropTag: 'Cotton',
      createdAt: now.subtract(const Duration(minutes: 32)),
      likes: 52,
      durationSeconds: 21,
      videoScriptSteps: const [
        'Ideal for medium to heavy irrigated black cotton soil',
        'Plant refuge non-Bt seed rows along border',
      ],
    ),
    ReelPost(
      id: 'post_onion_seed',
      shopId: 'shop_raut',
      productId: 'prod_onion_n53',
      category: ProductCategory.seed,
      subCategory: 'Onion',
      type: FeedPostType.farmingTip,
      title: 'N-53 Onion Nursery Raising Tips',
      caption: 'Fresh NHRDF sealed packets in stock. Avoid damping-off with raised beds.',
      offerBadge: 'NHRDF Certified',
      cropTag: 'Kharif Onion',
      createdAt: now.subtract(const Duration(hours: 2)),
      likes: 49,
      durationSeconds: 24,
      videoScriptSteps: const [
        'Make 15 cm raised nursery beds with good drainage',
        'Cover lightly with fine compost and neem cake',
      ],
    ),
    ReelPost(
      id: 'post_wheat_seed',
      shopId: 'shop_mahalaxmi',
      productId: 'prod_wheat_lokwan',
      category: ProductCategory.seed,
      subCategory: 'Wheat',
      type: FeedPostType.offer,
      title: 'Lokwan Wheat 40 kg Bag - ₹1,920',
      caption: 'Clean graded seed lot available at Mahalaxmi Agro Traders.',
      offerBadge: 'Graded Lot',
      cropTag: 'Rabi Wheat',
      createdAt: now.subtract(const Duration(hours: 5)),
      likes: 31,
      durationSeconds: 18,
      videoScriptSteps: const [
        'Optimal 40 kg/acre seed rate ensures thick earheads',
      ],
    ),
    ReelPost(
      id: 'post_tomato_seed',
      shopId: 'shop_greenfield',
      productId: 'prod_tomato_abhinav',
      category: ProductCategory.seed,
      subCategory: 'Vegetables',
      type: FeedPostType.newArrival,
      title: 'Syngenta Abhinav Tomato Hybrid',
      caption: 'High shelf-life fruit quality. 34 packets in stock at Niphad.',
      offerBadge: 'High Yield',
      cropTag: 'Vegetables',
      createdAt: now.subtract(const Duration(hours: 6)),
      likes: 44,
      durationSeconds: 20,
      videoScriptSteps: const [
        'Staking & drip irrigation doubles marketable grade-A fruits',
      ],
    ),

    // PESTICIDES FEED
    ReelPost(
      id: 'post_confidor_reel',
      shopId: 'shop_raut',
      productId: 'prod_confidor',
      category: ProductCategory.pesticide,
      subCategory: 'Insecticides',
      type: FeedPostType.offer,
      title: 'Stop Whitefly & Thrips with Bayer Confidor',
      caption: '10 bottles ready at ₹315/bottle. Genuine QR-verified Bayer pack.',
      offerBadge: 'QR Genuine',
      cropTag: 'Cotton & Chilli',
      createdAt: now.subtract(const Duration(minutes: 5)),
      likes: 92,
      durationSeconds: 28,
      videoScriptSteps: const [
        'Check curled leaves for aphids, jassids & whiteflies',
        'Mix 0.5 ml Confidor per litre — clean spray nozzle first',
        'Reserve at Raut Agro Agency and pick up within 3 hours',
      ],
    ),
    ReelPost(
      id: 'post_amistar_tip',
      shopId: 'shop_raut',
      productId: 'prod_amistar',
      category: ProductCategory.pesticide,
      subCategory: 'Fungicides',
      type: FeedPostType.farmingTip,
      title: 'Prevent Onion Purple Blotch Early',
      caption: 'Spray Syngenta Amistar Top 1 ml/L right after cloudy/rainy spells.',
      offerBadge: 'Blight Shield',
      cropTag: 'Onion & Tomato',
      createdAt: now.subtract(const Duration(hours: 1)),
      likes: 61,
      durationSeconds: 24,
      videoScriptSteps: const [
        'Purple sunken spots spread fast in high humidity',
        'Preventive spray saves up to 35% bulb weight',
      ],
    ),
    ReelPost(
      id: 'post_neem_bio',
      shopId: 'shop_kisan',
      productId: 'prod_neem_oil',
      category: ProductCategory.pesticide,
      subCategory: 'Bio-Control',
      type: FeedPostType.farmingTip,
      title: 'Safe Bio-Control with 1500 PPM Neem Oil',
      caption: 'Keep honeybees safe while repelling early caterpillars & mites.',
      offerBadge: 'Bee Safe',
      cropTag: 'All Crops',
      createdAt: now.subtract(const Duration(hours: 4)),
      likes: 38,
      durationSeconds: 18,
      videoScriptSteps: const [
        'Mix 3 ml/L in evening for longest residual action',
      ],
    ),

    // HERBICIDES FEED
    ReelPost(
      id: 'post_pursuit_reel',
      shopId: 'shop_kisan',
      productId: 'prod_pursuit',
      category: ProductCategory.herbicide,
      subCategory: 'Post-Emergent',
      type: FeedPostType.offer,
      title: 'Clean Soybean Fields with Pursuit',
      caption: 'Best 15-20 day post-emergent spray. 14 bottles live stock at ₹580.',
      offerBadge: 'Soybean Safe',
      cropTag: 'Soybean',
      createdAt: now.subtract(const Duration(minutes: 20)),
      likes: 57,
      durationSeconds: 23,
      videoScriptSteps: const [
        'Spray when soil has good moisture and weeds have 2-3 leaves',
        'Use flat-fan nozzle for even ground coverage',
      ],
    ),
    ReelPost(
      id: 'post_targa_arrival',
      shopId: 'shop_raut',
      productId: 'prod_targa',
      category: ProductCategory.herbicide,
      subCategory: 'Selective',
      type: FeedPostType.newArrival,
      title: 'Targa Super for Onion Grassy Weeds',
      caption: '500 ml pack at ₹745. Selective grass control without scorching onion.',
      offerBadge: 'Selective Action',
      cropTag: 'Onion & Soybean',
      createdAt: now.subtract(const Duration(minutes: 55)),
      likes: 43,
      durationSeconds: 21,
      videoScriptSteps: const [
        'Targets narrow-leaf grassy weeds cleanly in onion beds',
      ],
    ),
    ReelPost(
      id: 'post_stomp_tip',
      shopId: 'shop_sahyadri',
      productId: 'prod_stomp',
      category: ProductCategory.herbicide,
      subCategory: 'Pre-Emergent',
      type: FeedPostType.farmingTip,
      title: '48-Hour Rule for Pre-Emergent Stomp',
      caption: 'Spray Pendimethalin within 2 days of sowing for 35-day weed-free field.',
      offerBadge: '48h Window',
      cropTag: 'Cotton & Onion',
      createdAt: now.subtract(const Duration(hours: 3)),
      likes: 34,
      durationSeconds: 19,
      videoScriptSteps: const [
        'Moist soil forms an invisible barrier blocking weed germination',
      ],
    ),
  ];
}
