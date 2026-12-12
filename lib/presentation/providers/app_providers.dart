import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../data/mock/mock_backend_store.dart';
import '../../domain/entities/app_user.dart';

final repositoryProvider = ChangeNotifierProvider<MockBackendStore>(
  (ref) => MockBackendStore(),
);

/// 1-second ticker for live reservation countdowns and automatic 3-hour expiry.
final clockTickerProvider = StreamProvider<DateTime>((ref) {
  final store = ref.watch(repositoryProvider);
  return Stream.periodic(const Duration(seconds: 1), (_) {
    store.expireStaleReservations();
    return DateTime.now();
  });
});

class SessionState {
  const SessionState({
    this.user,
    this.selectedMode = UserMode.farmer,
    this.locationName = 'Sinnar, Nashik',
    this.latitude = 19.8453,
    this.longitude = 73.9977,
  });

  final AppUser? user;
  final UserMode selectedMode;
  final String locationName;
  final double latitude;
  final double longitude;

  bool get isLoggedIn => user != null;
  bool get isGuest => user?.isGuest ?? true;

  SessionState copyWith({
    AppUser? user,
    bool clearUser = false,
    UserMode? selectedMode,
    String? locationName,
    double? latitude,
    double? longitude,
  }) {
    return SessionState(
      user: clearUser ? null : (user ?? this.user),
      selectedMode: selectedMode ?? this.selectedMode,
      locationName: locationName ?? this.locationName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }
}

class SessionNotifier extends StateNotifier<SessionState> {
  SessionNotifier(this._store) : super(const SessionState());

  final MockBackendStore _store;

  void selectMode(UserMode mode) {
    state = state.copyWith(selectedMode: mode);
  }

  void updateLocation({
    required String name,
    required double latitude,
    required double longitude,
  }) {
    final updatedUser = state.user?.copyWith(
      village: name,
      latitude: latitude,
      longitude: longitude,
    );
    state = state.copyWith(
      locationName: name,
      latitude: latitude,
      longitude: longitude,
      user: updatedUser,
    );
  }

  Future<AppUser> loginWithPhone({
    required String phone,
    required UserMode mode,
    String? name,
  }) async {
    final user = await _store.signInWithPhone(
      phone: phone,
      mode: mode,
      name: name,
      village: state.locationName,
      latitude: state.latitude,
      longitude: state.longitude,
    );
    state = state.copyWith(
      user: user,
      selectedMode: mode,
    );
    return user;
  }

  Future<AppUser> browseAsGuest() async {
    final guest = await _store.continueAsGuest(
      latitude: state.latitude,
      longitude: state.longitude,
      village: state.locationName,
    );
    state = state.copyWith(
      user: guest,
      selectedMode: UserMode.farmer,
    );
    return guest;
  }

  Future<void> switchMode(UserMode nextMode) async {
    final current = state.user;
    if (current == null) {
      state = state.copyWith(selectedMode: nextMode);
      return;
    }
    if (nextMode == UserMode.seller) {
      final sellerUser = await _store.signInWithPhone(
        phone: current.isGuest ? '9822011223' : current.phone,
        mode: UserMode.seller,
        name: 'Rajesh Raut',
        village: state.locationName,
        latitude: state.latitude,
        longitude: state.longitude,
      );
      state = state.copyWith(user: sellerUser, selectedMode: UserMode.seller);
    } else {
      final farmerUser = await _store.signInWithPhone(
        phone: current.phone.isEmpty ? '9876543210' : current.phone,
        mode: UserMode.farmer,
        name: 'Suresh Deshpande',
        village: state.locationName,
        latitude: state.latitude,
        longitude: state.longitude,
      );
      state = state.copyWith(user: farmerUser, selectedMode: UserMode.farmer);
    }
  }

  Future<void> updateProfile({
    required String name,
    required String village,
  }) async {
    final current = state.user;
    if (current == null) return;
    final updated = current.copyWith(
      name: name.trim(),
      village: village.trim(),
    );
    await _store.updateUserProfile(updated);
    state = state.copyWith(
      user: updated,
      locationName: village.trim().isNotEmpty ? village.trim() : state.locationName,
    );
  }

  Future<void> logout() async {
    await _store.logout();
    state = state.copyWith(clearUser: true);
  }
}

final sessionProvider = StateNotifierProvider<SessionNotifier, SessionState>(
  (ref) => SessionNotifier(ref.watch(repositoryProvider)),
);

final farmerTabProvider = StateProvider<int>((ref) => 0);

final selectedSubCategoryProvider =
    StateProvider.family<String, ProductCategory>((ref, category) => 'all');

final sellerTabProvider = StateProvider<int>((ref) => 0);
