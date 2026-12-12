class Shop {
  const Shop({
    required this.id,
    required this.name,
    required this.ownerName,
    required this.phone,
    required this.address,
    required this.village,
    required this.licenseNo,
    required this.gstNo,
    required this.verified,
    required this.latitude,
    required this.longitude,
    required this.openHour,
    required this.closeHour,
    required this.timingsLabel,
    this.licenseDocPath,
    this.gstDocPath,
    this.fcmToken,
  });

  final String id;
  final String name;
  final String ownerName;
  final String phone;
  final String address;
  final String village;
  final String licenseNo;
  final String gstNo;
  final bool verified;
  final double latitude;
  final double longitude;
  final int openHour;
  final int closeHour;
  final String timingsLabel;
  final String? licenseDocPath;
  final String? gstDocPath;
  final String? fcmToken;

  bool isOpenNow([DateTime? now]) {
    final current = now ?? DateTime.now();
    return current.hour >= openHour && current.hour < closeHour;
  }

  Shop copyWith({
    String? id,
    String? name,
    String? ownerName,
    String? phone,
    String? address,
    String? village,
    String? licenseNo,
    String? gstNo,
    bool? verified,
    double? latitude,
    double? longitude,
    int? openHour,
    int? closeHour,
    String? timingsLabel,
    String? licenseDocPath,
    String? gstDocPath,
    String? fcmToken,
  }) {
    return Shop(
      id: id ?? this.id,
      name: name ?? this.name,
      ownerName: ownerName ?? this.ownerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      village: village ?? this.village,
      licenseNo: licenseNo ?? this.licenseNo,
      gstNo: gstNo ?? this.gstNo,
      verified: verified ?? this.verified,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      openHour: openHour ?? this.openHour,
      closeHour: closeHour ?? this.closeHour,
      timingsLabel: timingsLabel ?? this.timingsLabel,
      licenseDocPath: licenseDocPath ?? this.licenseDocPath,
      gstDocPath: gstDocPath ?? this.gstDocPath,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}
