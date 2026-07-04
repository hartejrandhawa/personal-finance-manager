import 'package:flutter/material.dart';

class ActionIconButton extends StatelessWidget {
  final String iconPath;
  final String label;
  final VoidCallback onPressed;
  final TextStyle? labelStyle;

  const ActionIconButton({
    super.key,
    required this.iconPath,
    required this.label,
    required this.onPressed,
    this.labelStyle,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        fixedSize: const Size(150, 150),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            iconPath,
            width: 86,
            height: 86,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.broken_image, size: 86);
            },
          ),
          SizedBox(
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: labelStyle ?? Theme.of(context).textTheme.labelLarge,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
