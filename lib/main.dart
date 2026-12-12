// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.
// Proprietary & Confidential - Licensed exclusively to Shivshambhu Enterprises.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'data/firebase/firebase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await FirebaseConfig.tryInitialize();
  runApp(const ProviderScope(child: KrishistockApp()));
}
