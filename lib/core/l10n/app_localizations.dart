import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        AppLocalizations(const Locale('en'));
  }

  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('hi'),
    Locale('mr'),
  ];

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  String get lang => locale.languageCode;

  String _tr(String en, String hi, String mr) {
    switch (lang) {
      case 'hi':
        return hi;
      case 'mr':
        return mr;
      default:
        return en;
    }
  }

  // App & Modes
  String get appTitle => 'Krishistock';
  String get tagline => _tr(
    'Live Agro Stock & Hold Near You',
    'आपके पास के कृषि केंद्र का लाइव स्टॉक',
    'तुमच्या जवळील कृषी केंद्रातील थेट साठा',
  );
  String get farmerMode => _tr('Farmer', 'किसान', 'शेतकरी');
  String get sellerMode => _tr('Seller (Shop)', 'विक्रेता (दुकान)', 'विक्रेता (दुकान)');
  String get iAmFarmer => _tr('I am a Farmer', 'मैं किसान हूँ', 'मी शेतकरी आहे');
  String get iAmSeller => _tr('I am a Shopkeeper', 'मैं दुकानदार हूँ', 'मी दुकानदार आहे');
  String get switchToSeller => _tr('Switch to Seller App', 'विक्रेता ऐप पर जाएं', 'विक्रेता अ‍ॅपवर जा');
  String get switchToFarmer => _tr('Switch to Farmer App', 'किसान ऐप पर जाएं', 'शेतकरी अ‍ॅपवर जा');

  // Auth & Location
  String get loginTitle => _tr('Farmer Login', 'किसान लॉगिन', 'शेतकरी लॉगिन');
  String get createAccountTitle => _tr(
    'Create Farmer Account',
    'नया किसान खाता बनाएं',
    'नवीन शेतकरी खाते तयार करा',
  );
  String get sellerLoginTitle => _tr(
    'Shopkeeper Login',
    'दुकानदार लॉगिन',
    'दुकानदार लॉगिन',
  );
  String get usernameLabel => _tr('Username', 'यूज़रनेम', 'युझरनेम');
  String get passwordLabel => _tr('Password', 'पासवर्ड', 'पासवर्ड');
  String get fullNameLabel => _tr('Full Name', 'पूरा नाम', 'पूर्ण नाव');
  String get locationVillageLabel => _tr(
    'Village / Location',
    'गाँव / स्थान',
    'गाव / ठिकाण',
  );
  String get loginButton => _tr('Login', 'लॉगिन करें', 'लॉगिन करा');
  String get createAccountButton => _tr(
    'Create Account',
    'खाता बनाएं',
    'खाते तयार करा',
  );
  String get loginAsShopkeeper => _tr(
    'Login as Shopkeeper',
    'दुकानदार के रूप में लॉगिन करें',
    'दुकानदार म्हणून लॉगिन करा',
  );
  String get dontHaveAccountCreateNew => _tr(
    "Don't have an account? Create new",
    'खाता नहीं है? नया बनाएं',
    'खाते नाही? नवीन तयार करा',
  );
  String get alreadyHaveAccountLogin => _tr(
    'Already have an account? Login',
    'पहले से खाता है? लॉगिन करें',
    'आधीच खाते आहे का? लॉगिन करा',
  );
  String get enterMobileHint => _tr(
    '10-digit Phone Number',
    '10 अंकों का मोबाइल नंबर',
    '१० अंकी मोबाईल नंबर',
  );
  String get invalidMobile => _tr(
    'Please enter a valid 10-digit mobile number',
    'कृपया सही 10 अंकों का मोबाइल नंबर डालें',
    'कृपया बरोबर १० अंकी मोबाईल नंबर टाका',
  );
  String get enterNameError => _tr(
    'Please enter your full name',
    'कृपया अपना पूरा नाम लिखें',
    'कृपया तुमचे पूर्ण नाव टाका',
  );
  String get enterLocationError => _tr(
    'Please enter your village / location',
    'कृपया अपना गाँव / स्थान लिखें',
    'कृपया तुमचे गाव / ठिकाण टाका',
  );
  String get browseWithoutLogin => _tr(
    'Browse without login',
    'बिना लॉगिन के देखें',
    'लॉगिन न करता पहा',
  );
  String get loginRequiredToReserve => _tr(
    'Login or create account to reserve stock',
    'स्टॉक बुक करने के लिए लॉगिन या नया खाता बनाएं',
    'साठा राखीव ठेवण्यासाठी लॉगिन करा किंवा नवीन खाते बनवा',
  );
  String get yourLocation => _tr('Your Location', 'आपका स्थान', 'तुमचे ठिकाण');
  String get detectGps => _tr('Auto-detect via GPS', 'GPS से स्थान पहचानें', 'GPS ने ठिकाण शोधा');
  String get changeLocation => _tr('Change', 'बदलें', 'बदला');
  String get selectVillage => _tr('Select Village / Taluka', 'गाँव / तहसील चुनें', 'गाव / तालुका निवडा');
  String get customVillageHint => _tr(
    'Or type your village name',
    'या अपने गाँव का नाम लिखें',
    'किंवा तुमच्या गावाचे नाव लिहा',
  );
  String get useThisLocation => _tr('Use This Location', 'यह स्थान चुनें', 'हे ठिकाण वापरा');
  String get gpsDetected => _tr('GPS location updated', 'GPS स्थान अपडेट हुआ', 'GPS ठिकाण अपडेट झाले');
  String get gpsPermissionDenied => _tr(
    'GPS permission unavailable — select village below',
    'GPS अनुमति उपलब्ध नहीं — नीचे से गाँव चुनें',
    'GPS परवानगी नाही — खालील यादीतून गाव निवडा',
  );

  // Farmer Bottom Nav Tabs (exact 5 tabs)
  String get tabSeeds => _tr('Seeds', 'बीज', 'बियाणे');
  String get tabFertilizers => _tr('Fertilizers', 'खाद', 'खते');
  String get tabPesticides => _tr('Pesticides', 'कीटनाशक', 'कीटकनाशके');
  String get tabHerbicides => _tr('Herbicides', 'खरपतवार', 'तणनाशके');
  String get tabNearbyShops => _tr('Nearby Shops', 'पास की दुकानें', 'जवळची दुकाने');

  // Top Bar & Search
  String get searchByNeed => _tr(
    'Search by need (e.g. Urea, Confidor)',
    'जरूरत के हिसाब से खोजें (जैसे यूरिया, कॉन्फिडोर)',
    'गरजेनुसार शोधा (उदा. युरिया, कॉन्फिडोर)',
  );
  String get myHolds => _tr('My Holds', 'मेरी बुकिंग', 'माझी बुकिंग');
  String get profile => _tr('Profile', 'प्रोफ़ाइल', 'प्रोफाइल');

  // Subcategories & Feed
  String get all => _tr('All', 'सभी', 'सर्व');
  String subCategoryLabel(String key) {
    switch (key) {
      case 'all':
        return all;
      case 'Soybean':
        return _tr('Soybean', 'सोयाबीन', 'सोयाबीन');
      case 'Cotton':
        return _tr('Cotton', 'कपास', 'कापूस');
      case 'Wheat':
        return _tr('Wheat', 'गेहूँ', 'गहू');
      case 'Onion':
        return _tr('Onion', 'प्याज', 'कांदा');
      case 'Vegetables':
        return _tr('Vegetables', 'सब्जियाँ', 'भाजीपाला');
      case 'Urea':
        return _tr('Urea', 'यूरिया', 'युरिया');
      case 'DAP':
        return _tr('DAP', 'डी.ए.पी.', 'डी.ए.पी.');
      case 'NPK':
        return _tr('NPK', 'एन.पी.के.', 'एन.पी.के.');
      case 'Organic':
        return _tr('Organic', 'जैविक', 'सेंद्रिय');
      case 'Micronutrients':
        return _tr('Micronutrients', 'सूक्ष्म पोषक', 'सूक्ष्म अन्नद्रव्ये');
      case 'Insecticides':
        return _tr('Insecticides', 'कीटनाशक', 'कीटकनाशक');
      case 'Fungicides':
        return _tr('Fungicides', 'फफूंदनाशक', 'बुरशीनाशक');
      case 'Bio-Control':
        return _tr('Bio-Control', 'जैव नियंत्रण', 'जैविक नियंत्रण');
      case 'Seed Treat':
        return _tr('Seed Treat', 'बीज उपचार', 'बियाणे प्रक्रिया');
      case 'Sucking Pest':
        return _tr('Sucking Pest', 'रस चूसक कीट', 'रस शोषक कीड');
      case 'Pre-Emergent':
        return _tr('Pre-Emergent', 'उगने से पहले', 'उगवणीपूर्वी');
      case 'Post-Emergent':
        return _tr('Post-Emergent', 'उगने के बाद', 'उगवणीनंतर');
      case 'Glyphosate':
        return _tr('Glyphosate', 'ग्लाइफोसेट', 'ग्लायफोसेट');
      case 'Selective':
        return _tr('Selective', 'चयनात्मक', 'निवडक');
      case 'Broadleaf':
        return _tr('Broadleaf', 'चौड़ी पत्ती', 'रुंद पानांचे तण');
      case 'Other':
        return _tr('Other', 'अन्य', 'इतर');
      default:
        return key;
    }
  }

  String categoryLabel(ProductCategory category) {
    switch (category) {
      case ProductCategory.seed:
        return tabSeeds;
      case ProductCategory.fertilizer:
        return tabFertilizers;
      case ProductCategory.pesticide:
        return tabPesticides;
      case ProductCategory.herbicide:
        return tabHerbicides;
    }
  }

  String get verifiedDealer => _tr('Verified Dealer', 'सत्यापित विक्रेता', 'प्रमाणित विक्रेता');
  String get licenseVerified => _tr('License Verified', 'लाइसेंस सत्यापित', 'परवाना प्रमाणित');
  String get pendingVerification => _tr('Pending Approval', 'अनुमोदन लंबित', 'मंजुरी प्रलंबित');
  String get shopOffer => _tr('Shop Offer', 'दुकान ऑफर', 'दुकान ऑफर');
  String get newArrival => _tr('New Stock', 'नया स्टॉक', 'नवीन साठा');
  String get farmingTip => _tr('Farming Tip', 'खेती सलाह', 'शेती सल्ला');
  String get reserve => _tr('Reserve', 'बुक करें', 'राखीव ठेवा');
  String get outOfStock => _tr('Out of Stock', 'स्टॉक खत्म', 'साठा संपला');
  String get openNow => _tr('Open Now', 'अभी खुला है', 'आता सुरू आहे');
  String get closedNow => _tr('Closed', 'बंद है', 'बंद आहे');

  String bagsAvailable(int count, String unit) {
    if (count <= 0) return outOfStock;
    return _tr(
      '$count $unit available',
      '$count $unit उपलब्ध',
      '$count $unit उपलब्ध',
    );
  }

  String unitLabel(String unit, {int count = 2}) {
    final singular = count == 1;
    switch (unit.toLowerCase()) {
      case 'bag':
      case 'bags':
        return _tr(singular ? 'bag' : 'bags', 'बोरी', 'बॅग');
      case 'bottle':
      case 'bottles':
        return _tr(singular ? 'bottle' : 'bottles', 'बोतल', 'बाटली');
      case 'packet':
      case 'packets':
        return _tr(singular ? 'packet' : 'packets', 'पैकेट', 'पॅकेट');
      default:
        return unit;
    }
  }

  // Time helpers
  String get justNow => _tr('Updated just now', 'अभी अपडेट हुआ', 'आत्ताच अपडेट झाले');
  String minsAgo(int mins) => _tr(
    'Updated $mins min ago',
    '$mins मिनट पहले अपडेट',
    '$mins मिनिटांपूर्वी अपडेट',
  );
  String hoursAgo(int hours) => _tr(
    'Updated ${hours}h ago',
    '$hours घंटे पहले अपडेट',
    '$hours तासांपूर्वी अपडेट',
  );
  String daysAgo(int days) => _tr(
    'Updated ${days}d ago',
    '$days दिन पहले अपडेट',
    '$days दिवसांपूर्वी अपडेट',
  );

  // Product & Shops list
  String get shopsSellingThis => _tr(
    'Verified Shops Near You',
    'आपके पास की सत्यापित दुकानें',
    'तुमच्या जवळची प्रमाणित दुकाने',
  );
  String get filterNearest => _tr('Nearest', 'सबसे पास', 'सर्वात जवळ');
  String get filterLowestPrice => _tr('Lowest Price', 'सबसे कम दाम', 'सर्वात कमी दर');
  String get filterInStockOnly => _tr('In-Stock Only', 'केवल उपलब्ध', 'फक्त साठा असलेले');
  String get liveStock => _tr('Live Stock', 'लाइव स्टॉक', 'थेट साठा');
  String get distance => _tr('Distance', 'दूरी', 'अंतर');
  String get price => _tr('Price', 'दाम', 'दर');
  String get shopsShort => _tr('Shops', 'दुकानें', 'दुकाने');

  // Shop Detail & Hold
  String get owner => _tr('Owner', 'मालिक', 'मालक');
  String get licenseNo => _tr('License No', 'लाइसेंस नंबर', 'परवाना क्र.');
  String get timings => _tr('Timings', 'समय', 'वेळ');
  String get googleMapsDirections => _tr(
    'Google Maps Directions',
    'गूगल मैप्स से रास्ता देखें',
    'गुगल मॅप्सवरून रस्ता पहा',
  );
  String get holdStockTitle => _tr(
    'Reserve / Hold Stock',
    'स्टॉक बुक (होल्ड) करें',
    'साठा राखीव ठेवा',
  );
  String get selectQuantity => _tr('Select Quantity', 'मात्रा चुनें', 'प्रमाण निवडा');
  String get totalPayable => _tr('Pay at shop', 'दुकान पर भुगतान', 'दुकानात द्यायची रक्कम');
  String get reserveNow => _tr('Reserve Stock', 'स्टॉक बुक करें', 'साठा राखीव ठेवा');
  String get holdAutoExpireNote => _tr(
    'Holds auto-expire after 3 hours and unclaimed stock returns to the shop.',
    'बुकिंग 3 घंटे बाद अपने आप समाप्त हो जाती है और स्टॉक वापस दुकान को मिल जाता है।',
    'बुकिंग ३ तासांनंतर आपोआप रद्द होते आणि साठा पुन्हा दुकानात जमा होतो.',
  );
  String reservedConfirmation(int qty, String unit, String farmerName, String validTillStr) {
    return _tr(
      '$qty $unit reserved for $farmerName, valid till $validTillStr',
      '$farmerName के लिए $qty $unit बुक, $validTillStr तक मान्य',
      '$farmerName यांच्यासाठी $qty $unit राखीव, $validTillStr पर्यंत वैध',
    );
  }
  String get bookingCode => _tr('Booking Code', 'बुकिंग कोड', 'बुकिंग कोड');
  String get timeLeft => _tr('Time Left', 'बचा समय', 'शिल्लक वेळ');
  String get shopAlertSent => _tr(
    'SMS & push alert sent to shopkeeper!',
    'दुकानदार को SMS और नोटिफिकेशन भेजा गया!',
    'दुकानदाराला SMS आणि सूचना पाठवली आहे!',
  );

  String get viewShop => _tr('View shop', 'दुकान देखें', 'दुकान पहा');

  // My Holds
  String get activeHolds => _tr('Active', 'सक्रिय', 'सक्रिय');
  String get completedHolds => _tr('Completed', 'पूर्ण', 'पूर्ण');
  String get expiredHolds => _tr('Expired', 'समाप्त', 'मुदत संपलेली');
  String get cancelledHolds => _tr('Cancelled', 'रद्द', 'रद्द');
  String get cancelHold => _tr('Cancel Hold', 'बुकिंग रद्द करें', 'बुकिंग रद्द करा');
  String get cancelHoldConfirm => _tr(
    'Cancel this reservation and release bags back to the shop?',
    'क्या आप यह बुकिंग रद्द करना चाहते हैं?',
    'ही बुकिंग रद्द करून साठा दुकानाला परत करायचा का?',
  );
  String get noHoldsHere => _tr(
    'No reservations in this section yet.',
    'यहाँ अभी कोई बुकिंग नहीं है।',
    'येथे अद्याप कोणतीही बुकिंग नाही.',
  );

  // Profile
  String get farmerName => _tr('Farmer Name', 'किसान का नाम', 'शेतकऱ्याचे नाव');
  String get village => _tr('Village / Town', 'गाँव / शहर', 'गाव / शहर');
  String get language => _tr('App Language', 'ऐप की भाषा', 'अ‍ॅपची भाषा');
  String get logout => _tr('Logout', 'लॉगआउट', 'लॉगआउट');
  String get saveProfile => _tr('Save Changes', 'बदलाव सहेजें', 'बदल जतन करा');
  String get guestUser => _tr('Guest Browser', 'अतिथि उपयोगकर्ता', 'पाहुणे वापरकर्ता');
  String get loginNow => _tr('Login with Mobile', 'मोबाइल से लॉगिन करें', 'मोबाईलने लॉगिन करा');

  // Seller App (3 tabs: Stock | Reservations | Verification)
  String get tabStock => _tr('Stock', 'स्टॉक', 'साठा');
  String get tabReservations => _tr('Reservations', 'बुकिंग', 'बुकिंग');
  String get tabVerification => _tr('Verification', 'सत्यापन', 'पडताळणी');

  String get scanBarcode => _tr('Scan Barcode', 'बारकोड स्कैन', 'बारकोड स्कॅन');
  String get addProduct => _tr('Add Product', 'नया उत्पाद जोड़ें', 'नवीन उत्पादन जोडा');
  String get postOffer => _tr('Post Offer', 'ऑफर पोस्ट करें', 'ऑफर पोस्ट करा');
  String get editPrice => _tr('Edit Price', 'दाम बदलें', 'दर बदला');
  String get handedOver => _tr('Handed Over', 'ग्राहक को दिया', 'ग्राहकास दिले');
  String get verifyCodeToHandover => _tr(
    'Enter 4-digit Booking Code from farmer',
    'किसान का 4 अंकों का बुकिंग कोड डालें',
    'शेतकऱ्याचा ४ अंकी बुकिंग कोड टाका',
  );
  String get invalidBookingCode => _tr(
    'Booking code does not match!',
    'बुकिंग कोड मेल नहीं खाया!',
    'बुकिंग कोड जुळत नाही!',
  );
  String get handoverSuccess => _tr(
    'Handed over! Stock updated.',
    'सामान दे दिया गया! स्टॉक अपडेट हो गया।',
    'माल सुपूर्द केला! साठा अपडेट झाला.',
  );

  // Seller Verification
  String get legalVerificationTitle => _tr(
    'Shop Legal Verification',
    'दुकान का कानूनी सत्यापन',
    'दुकानाची कायदेशीर पडताळणी',
  );
  String get fertilizerLicenseLabel => _tr(
    'Fertilizer / Seed License Number',
    'खाद / बीज लाइसेंस नंबर',
    'खत / बियाणे परवाना क्रमांक',
  );
  String get gstOrShopActLabel => _tr(
    'Shop Act / GST Registration Number',
    'शॉप एक्ट / जीएसटी नंबर',
    'शॉप अ‍ॅक्ट / GST नोंदणी क्रमांक',
  );
  String get uploadDocumentPhoto => _tr(
    'Upload Document Photo',
    'दस्तावेज़ की फोटो अपलोड करें',
    'कागदपत्राचा फोटो अपलोड करा',
  );
  String get submitForVerification => _tr(
    'Submit for Verification',
    'सत्यापन के लिए भेजें',
    'पडताळणीसाठी पाठवा',
  );

  // Copyright & License
  String get copyrightNotice => _tr(
    '© 2026 Shivshambhu Enterprises',
    '© 2026 शिवशंभू एंटरप्राइजेज',
    '© २०२६ शिवशंभू एंटरप्रायझेस',
  );
  String get licensedToOwner => _tr(
    'All copyrights & license reserved to Shivshambhu Enterprises',
    'सर्वाधिकार एवं लाइसेंस शिवशंभू एंटरप्राइजेज के पास सुरक्षित',
    'सर्व कॉपीराइट आणि परवाना हक्क शिवशंभू एंटरप्रायझेसकडे राखीव',
  );
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) =>
      ['en', 'hi', 'mr'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(AppLocalizations(locale));
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
