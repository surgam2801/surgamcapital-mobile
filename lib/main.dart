import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    ProviderScope(
      // Screens show errors at once, with their own Retry button.
      retry: (_, _) => null,
      child: const SurgamCapitalApp(),
    ),
  );
}
