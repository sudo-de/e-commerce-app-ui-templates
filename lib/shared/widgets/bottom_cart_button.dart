import 'package:flutter/material.dart';

class BottomCartButton extends StatelessWidget {
  const BottomCartButton({
    super.key,
    required this.label,
    this.onPressed,
    this.secondaryAction,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget? secondaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: Row(
        children: [
          if (secondaryAction != null) ...[
            Flexible(child: secondaryAction!),
            const SizedBox(width: 12),
          ],
          Flexible(
            child: SizedBox(
              height: 56,
              child: ElevatedButton.icon(
                onPressed: onPressed,
                icon: const Icon(Icons.shopping_cart_rounded),
                label: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: const TextStyle(fontSize: 16),
                  elevation: 4,
                  shadowColor: theme.colorScheme.primary.withOpacity(0.4),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
