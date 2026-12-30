import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:core_utils/core_utils.dart';
import 'package:flutter_enterprise_starter/src/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormats(['en', 'hi']);
  runApp(const ProviderScope(child: EnterpriseApp()));
}
