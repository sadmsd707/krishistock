import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_storage/firebase_storage.dart';

import '../../core/constants/app_constants.dart';
import '../../core/utils/code_generator.dart';
import '../../domain/entities/reservation.dart';

/// Production Firebase data access layer matching the required Firestore schema:
/// - `users/{userId}`
/// - `shops/{shopId}` (ownerName, licenseNo, gstNo, verified, location GeoPoint, timings)
/// - `products/{productId}` (category: seed/fertilizer/pesticide/herbicide)
/// - `inventory/{shopId}_{productId}` (shopId, productId, stock, price, updatedAt)
/// - `reservations/{reservationId}` (farmerId, shopId, productId, qty, code, status, validTill)
/// - `posts/{postId}` (reels/posts)
class FirestoreSchema {
  FirestoreSchema._();

  static const String users = 'users';
  static const String shops = 'shops';
  static const String products = 'products';
  static const String inventory = 'inventory';
  static const String reservations = 'reservations';
  static const String stockHolds = 'stockHolds';
  static const String posts = 'posts';
}

class FirebaseBackendService {
  FirebaseBackendService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
    FirebaseStorage? storage,
    FirebaseMessaging? messaging,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _db = firestore ?? FirebaseFirestore.instance,
       _storage = storage ?? FirebaseStorage.instance,
       _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  final FirebaseStorage _storage;
  final FirebaseMessaging _messaging;

  /// Sends phone OTP and supports Android auto-retrieval (`verificationCompleted`).
  Future<void> verifyPhoneNumber({
    required String tenDigitPhone,
    required void Function(PhoneAuthCredential credential) onAutoVerified,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(FirebaseAuthException error) onFailed,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$tenDigitPhone',
      timeout: const Duration(seconds: 60),
      verificationCompleted: onAutoVerified,
      verificationFailed: onFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  /// Registers FCM token on the user/shop document for reservation alerts.
  Future<String?> registerFcmToken({String? shopId}) async {
    await _messaging.requestPermission(alert: true, badge: true, sound: true);
    final token = await _messaging.getToken();
    final uid = _auth.currentUser?.uid;
    if (token != null && uid != null) {
      await _db.collection(FirestoreSchema.users).doc(uid).set({
        'fcmToken': token,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (shopId != null) {
        await _db.collection(FirestoreSchema.shops).doc(shopId).set({
          'fcmToken': token,
        }, SetOptions(merge: true));
      }
    }
    return token;
  }

  /// Uploads license/GST photo or reel media to Firebase Storage.
  Future<String> uploadFile({
    required File file,
    required String storagePath,
  }) async {
    final ref = _storage.ref(storagePath);
    await ref.putFile(file);
    return ref.getDownloadURL();
  }

  /// Atomic Firestore Transaction for reserving stock:
  /// Prevents two farmers from holding the same bags simultaneously.
  /// Live stock = total stock minus sum of active non-expired holds.
  Future<Reservation> createAtomicReservation({
    required String farmerId,
    required String farmerName,
    required String farmerPhone,
    required String shopId,
    required String productId,
    required int qty,
  }) async {
    final invDocId = '${shopId}_$productId';
    final invRef = _db.collection(FirestoreSchema.inventory).doc(invDocId);
    final shopRef = _db.collection(FirestoreSchema.shops).doc(shopId);
    final resRef = _db.collection(FirestoreSchema.reservations).doc();

    final activeQuerySnap = await _db
        .collection(FirestoreSchema.reservations)
        .where('shopId', isEqualTo: shopId)
        .where('productId', isEqualTo: productId)
        .where('status', isEqualTo: ReservationStatus.active.firestoreValue)
        .get();

    return _db.runTransaction<Reservation>((tx) async {
      final shopSnap = await tx.get(shopRef);
      if (!shopSnap.exists || shopSnap.data()?['verified'] != true) {
        throw StateError('Only verified shops accept reservations.');
      }

      final invSnap = await tx.get(invRef);
      if (!invSnap.exists) {
        throw StateError('Product inventory record not found.');
      }

      final invData = invSnap.data()!;
      final totalStock = (invData['stock'] as num?)?.toInt() ?? 0;
      final unitPrice = (invData['price'] as num?)?.toDouble() ?? 0.0;

      final now = DateTime.now();
      var activeHeld = 0;
      for (final doc in activeQuerySnap.docs) {
        final freshHold = await tx.get(doc.reference);
        final data = freshHold.data();
        if (data == null) continue;
        final status = data['status'] as String?;
        final validTillTs = data['validTill'] as Timestamp?;
        if (status == ReservationStatus.active.firestoreValue &&
            validTillTs != null &&
            validTillTs.toDate().isAfter(now)) {
          activeHeld += (data['qty'] as num?)?.toInt() ?? 0;
        }
      }

      final liveStock = totalStock - activeHeld;
      if (qty <= 0 || qty > liveStock) {
        throw StateError('Insufficient live stock ($liveStock available).');
      }

      final code = CodeGenerator.generate4DigitCode();
      final validTill = now.add(AppConstants.holdDuration);

      tx.set(resRef, {
        'farmerId': farmerId,
        'farmerName': farmerName,
        'farmerPhone': farmerPhone,
        'shopId': shopId,
        'productId': productId,
        'qty': qty,
        'unitPrice': unitPrice,
        'code': code,
        'status': ReservationStatus.active.firestoreValue,
        'createdAt': Timestamp.fromDate(now),
        'validTill': Timestamp.fromDate(validTill),
      });

      return Reservation(
        id: resRef.id,
        farmerId: farmerId,
        farmerName: farmerName,
        farmerPhone: farmerPhone,
        shopId: shopId,
        productId: productId,
        qty: qty,
        unitPrice: unitPrice,
        code: code,
        status: ReservationStatus.active,
        createdAt: now,
        validTill: validTill,
      );
    });
  }

  /// Atomic handover verification: checks 4-digit booking code and deducts
  /// reserved bags from `inventory.stock` while marking reservation `completed`.
  Future<void> handoverReservationTransaction({
    required String reservationId,
    required String enteredCode,
  }) async {
    final resRef = _db.collection(FirestoreSchema.reservations).doc(reservationId);
    await _db.runTransaction<void>((tx) async {
      final resSnap = await tx.get(resRef);
      if (!resSnap.exists) throw StateError('Reservation not found');
      final data = resSnap.data()!;
      if (data['status'] != ReservationStatus.active.firestoreValue) {
        throw StateError('Reservation is not active');
      }
      if (data['code'] != enteredCode.trim()) {
        throw ArgumentError('Booking code mismatch');
      }
      final shopId = data['shopId'] as String;
      final productId = data['productId'] as String;
      final qty = (data['qty'] as num).toInt();

      final invRef =
          _db.collection(FirestoreSchema.inventory).doc('${shopId}_$productId');
      final invSnap = await tx.get(invRef);
      if (invSnap.exists) {
        final currentStock = (invSnap.data()?['stock'] as num?)?.toInt() ?? 0;
        final nextStock = (currentStock - qty).clamp(0, 999999);
        tx.update(invRef, {
          'stock': nextStock,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      tx.update(resRef, {
        'status': ReservationStatus.completed.firestoreValue,
        'completedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}
