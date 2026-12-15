import '../../core/constants/app_constants.dart';

class AppUser {
  const AppUser({
    required this.id,
    this.username = '',
    required this.name,
    required this.phone,
    required this.village,
    required this.latitude,
    required this.longitude,
    required this.mode,
    this.isGuest = false,
    this.ownedShopId,
  });

  final String id;
  final String username;
  final String name;
  final String phone;
  final String village;
  final double latitude;
  final double longitude;
  final UserMode mode;
  final bool isGuest;
  final String? ownedShopId;

  AppUser copyWith({
    String? id,
    String? username,
    String? name,
    String? phone,
    String? village,
    double? latitude,
    double? longitude,
    UserMode? mode,
    bool? isGuest,
    String? ownedShopId,
  }) {
    return AppUser(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      village: village ?? this.village,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      mode: mode ?? this.mode,
      isGuest: isGuest ?? this.isGuest,
      ownedShopId: ownedShopId ?? this.ownedShopId,
    );
  }
}
