// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

import '../../core/config/env_config.dart';

class PnvResult {
  const PnvResult({
    required this.phoneNumber,
    required this.token,
  });

  final String phoneNumber;
  final String token;
}

/// Bridges Flutter to Android's native Firebase Phone Number Verification (FPNV)
/// SDK via MethodChannel and exchanges the verified carrier JWT with our
/// `verifyPnvLogin` Cloud Function to mint a Firebase Custom Auth token.
class FirebasePnvService {
  FirebasePnvService({FirebaseAuth? auth}) : _authOverride = auth;

  static const MethodChannel _channel = MethodChannel('com.krishistock/pnv');

  final FirebaseAuth? _authOverride;

  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  bool get isPlatformEligible =>
      !kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      EnvConfig.enableFpnv;

  Future<bool> isCarrierVerificationSupported() async {
    if (!isPlatformEligible) return false;
    try {
      final supported = await _channel.invokeMethod<bool>('isSupported', {
        if (EnvConfig.fpnvTestToken.isNotEmpty)
          'testToken': EnvConfig.fpnvTestToken,
      });
      return supported ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<PnvResult> requestVerifiedPhoneNumber() async {
    final map = await _channel.invokeMapMethod<String, dynamic>(
      'verifyPhoneNumber',
      {
        if (EnvConfig.fpnvTestToken.isNotEmpty)
          'testToken': EnvConfig.fpnvTestToken,
      },
    );
    final phone = (map?['phoneNumber'] as String?) ?? '';
    final token = (map?['token'] as String?) ?? '';
    if (phone.isEmpty || token.isEmpty) {
      throw StateError('Empty Firebase PNV response.');
    }
    return PnvResult(phoneNumber: phone, token: token);
  }

  /// Exchanges the carrier JWT with the `verifyPnvLogin` Cloud Function and
  /// signs into FirebaseAuth using the minted Custom Token.
  Future<String> signInWithCarrierVerification() async {
    final endpoint = EnvConfig.fpnvVerifyEndpoint;
    if (endpoint.isEmpty) {
      throw StateError(
        'FPNV_VERIFY_ENDPOINT is not configured in .env.',
      );
    }

    final pnv = await requestVerifiedPhoneNumber();
    final resp = await http.post(
      Uri.parse(endpoint),
      headers: const {'Content-Type': 'application/json'},
      body: jsonEncode({'pnvToken': pnv.token}),
    );

    if (resp.statusCode != 200) {
      throw StateError('PNV server verification failed (${resp.statusCode}): ${resp.body}');
    }

    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    final customToken = data['customToken'] as String?;
    final verifiedPhone = (data['phoneNumber'] as String?) ?? pnv.phoneNumber;
    if (customToken == null || customToken.isEmpty) {
      throw StateError('Server did not return a customToken.');
    }

    await _auth.signInWithCustomToken(customToken);
    return verifiedPhone;
  }
}
