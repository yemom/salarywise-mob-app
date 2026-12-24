import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:salarywise_ai/app/app.dart';

void main() async {
  // Ensure Flutter bindings are initialized before accessing services.
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize core services (database, notifications, connectivity, security).
  await initializeServices();

  runApp(
    const ProviderScope(
      child: SalaryWiseApp(),
    ),
  );
}

