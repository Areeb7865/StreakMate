import 'package:flutter/material.dart';
import '../theme/diary_theme.dart';

class DiaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final bool isPrimary;
  final IconData? icon;

  const DiaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isPrimary = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? DiaryTheme.primaryAccent : Colors.white,
          foregroundColor: isPrimary ? Colors.white : DiaryTheme.textMain,
          elevation: isPrimary ? 4 : 2,
          shadowColor: Colors.black.withOpacity(0.2),
          side: isPrimary ? null : const BorderSide(color: Color(0xFFE0E0E0)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20, color: isPrimary ? Colors.white : DiaryTheme.primaryAccent),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.w600,
                color: isPrimary ? Colors.white : DiaryTheme.textMain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
