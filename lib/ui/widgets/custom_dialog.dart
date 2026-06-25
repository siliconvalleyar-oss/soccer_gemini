import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../themes/typography.dart';

class CustomDialog extends StatelessWidget {
  final String title;
  final Widget content;
  final List<Widget> actions;

  const CustomDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.cardBg.withOpacity(0.95),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.accentNeonGreen.withOpacity(0.3), width: 2.0),
          boxShadow: [
            BoxShadow(
              color: AppTheme.accentNeonGreen.withOpacity(0.15),
              blurRadius: 15,
              spreadRadius: 2,
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Title
            Text(
              title.toUpperCase(),
              style: AppTypography.titleMedium.copyWith(
                color: AppTheme.accentNeonGreen,
                letterSpacing: 1.2,
              ),
              textAlign: Center,
            ),
            const SizedBox(height: 8),
            Container(
              width: 60,
              height: 3,
              decoration: BoxDecoration(
                gradient: AppTheme.neonGreenCyan,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(height: 20),

            // Content
            Flexible(child: SingleChildScrollView(child: content)),
            const SizedBox(height: 24),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: actions.map((widget) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: widget,
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
