import 'package:flutter/material.dart';


class QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final bool isStats;

  const QuickActionButton({
    super.key,
    required this.label,
    required this.icon,
    this.onTap,
    this.isStats = true,
  });

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isLandscape = screenSize.width > screenSize.height;

    final double buttonHeight = isLandscape ? screenSize.height * 0.25 : screenSize.height * 0.18;
    final double iconSize = isLandscape ? 81 : 32;
    final double fontSize = isLandscape ? 36 : 16;
    final EdgeInsets padding = isLandscape
        ? const EdgeInsets.symmetric(vertical: 20, horizontal: 16)
        : const EdgeInsets.symmetric(vertical: 16, horizontal: 12);

    return Material(
      borderRadius: BorderRadius.circular(18),
      elevation: 6,
      child: InkWell(
        onTap: isStats ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          height: buttonHeight,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2196F3), Color(0xFF6DD5FA)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: padding,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: Colors.white, size: iconSize),
              const SizedBox(height: 6),
              Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displaySmall!.copyWith(
                  fontSize: fontSize,
                  fontWeight: FontWeight.w400,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}