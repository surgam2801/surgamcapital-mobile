import 'package:flutter/material.dart';

import '../../../core/widgets/app_shell.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key, required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return AppShell(
      title: title,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(content, style: Theme.of(context).textTheme.bodyLarge)],
      ),
    );
  }
}
