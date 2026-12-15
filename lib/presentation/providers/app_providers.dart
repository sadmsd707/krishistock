import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../data/firebase/firebase_config.dart';
import '../../data/firebase/firestore_krishistock_repository.dart';
import '../../data/mock/mock_backend_store.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/krishistock_repository.dart';

final repositoryProvider = ChangeNotifierProvider<KrishistockRepository>((ref) {
  if (FirebaseConfig.isFirebaseInitialized) {
    return FirestoreKrishistockRepository()..startSync();
  }
  return MockBackendStore();
});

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
  SessionNotifier(this._repo) : super(const SessionState());

  final KrishistockRepository _repo;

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

  Future<AppUser> loginFarmer({
    required String username,
    required String password,
  }) async {
    final user = await _repo.loginFarmer(
      username: username,
      password: password,
      village: state.locationName,
      latitude: state.latitude,
      longitude: state.longitude,
    );
    state = state.copyWith(
      user: user,
      selectedMode: UserMode.farmer,
      locationName: user.village.isNotEmpty ? user.village : state.locationName,
      latitude: user.latitude,
      longitude: user.longitude,
    );
    return user;
  }

  Future<AppUser> registerFarmer({
    required String username,
    required String password,
    required String name,
    required String phone,
    required String village,
  }) async {
    final user = await _repo.registerFarmer(
      username: username,
      password: password,
      name: name,
      phone: phone,
      village: village,
      latitude: state.latitude,
      longitude: state.longitude,
    );
    state = state.copyWith(
      user: user,
      selectedMode: UserMode.farmer,
      locationName: user.village,
    );
    return user;
  }

  Future<AppUser> loginShopkeeper({
    required String username,
    required String password,
  }) async {
    final user = await _repo.loginShopkeeper(
      username: username,
      password: password,
      village: state.locationName,
      latitude: state.latitude,
      longitude: state.longitude,
    );
    state = state.copyWith(
      user: user,
      selectedMode: UserMode.seller,
    );
    return user;
  }

  Future<AppUser> browseAsGuest() async {
    final guest = await _repo.continueAsGuest(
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
    state = state.copyWith(
      user: current.copyWith(mode: nextMode),
      selectedMode: nextMode,
    );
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
    await _repo.updateUserProfile(updated);
    state = state.copyWith(
      user: updated,
      locationName: village.trim().isNotEmpty ? village.trim() : state.locationName,
    );
  }

  Future<void> logout() async {
    await _repo.logout();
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
