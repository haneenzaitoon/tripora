import 'package:flutter/material.dart';

import '../theme.dart';

// Reusable Widget: بطاقة موحدة للرحلات والتفاصيل باستخدام نفس ألوان وثيم الفريق.
class TripPanel extends StatelessWidget {
  final Widget child;
  final Color color;

  const TripPanel({
    super.key,
    required this.child,
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 4, bottom: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: AppTheme.ink, width: 2),
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppTheme.hardShadow(),
      ),
      child: child,
    );
  }
}

// Reusable Widget: عرض رسالة خطأ مع زر Retry لإعادة تحميل البيانات.
class TripsError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const TripsError({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(message, textAlign: TextAlign.center),
            // زر Retry ينفذ دالة إعادة المحاولة القادمة من الشاشة.
            TextButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}
