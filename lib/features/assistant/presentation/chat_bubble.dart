import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';

/// One chat message: the user's on the right, replies on the left.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.text, required this.fromUser});

  final String text;
  final bool fromUser;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(maxWidth: 320),
    margin: const EdgeInsets.only(top: 8),
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    decoration: BoxDecoration(
      color: fromUser ? AppColors.blue : AppColors.surface,
      border: fromUser ? null : Border.all(color: AppColors.border),
      borderRadius: BorderRadius.circular(16),
    ),
    child: Text(
      text,
      style: TextStyle(color: fromUser ? AppColors.onBlue : null),
    ),
  );
}
