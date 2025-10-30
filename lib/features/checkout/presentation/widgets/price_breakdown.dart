import 'package:flutter/material.dart';

class PriceBreakdown extends StatelessWidget {
  const PriceBreakdown({
    super.key,
    required this.subtotal,
    this.discount = 0,
    this.shipping = 0,
    this.tax = 0,
    required this.total,
    this.currency = '\$ ',
  });

  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final double total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget entry({
      required IconData icon,
      required String label,
      required String value,
      Color? valueColor,
      bool bold = false,
    }) {
      final Color iconBg = theme.colorScheme.surfaceVariant.withOpacity(0.6);
      final TextStyle baseStyle = (bold
              ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
              : theme.textTheme.bodyMedium) ??
          const TextStyle();
      final Color resolvedColor = valueColor ?? baseStyle.color ?? theme.colorScheme.onSurface;
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: iconBg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: baseStyle),
            ),
            Text(
              value,
              style: baseStyle.copyWith(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                color: resolvedColor,
              ),
            ),
          ],
        ),
      );
    }

    final String subtotalText = '${currency}${subtotal.toStringAsFixed(2)}';
    final String discountText = '-${currency}${discount.toStringAsFixed(2)}';
    final String shippingText = shipping == 0
        ? 'Free'
        : '${currency}${shipping.toStringAsFixed(2)}';
    final String taxText = '${currency}${tax.toStringAsFixed(2)}';
    final String totalText = '${currency}${total.toStringAsFixed(2)}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        entry(
          icon: Icons.shopping_bag_outlined,
          label: 'Subtotal',
          value: subtotalText,
        ),
        if (discount > 0)
          entry(
            icon: Icons.local_offer_outlined,
            label: 'Discount',
            value: discountText,
            valueColor: Colors.green.shade600,
          ),
        entry(
          icon: Icons.local_shipping_outlined,
          label: 'Shipping',
          value: shippingText,
          valueColor: shipping == 0 ? Colors.green.shade600 : null,
        ),
        entry(
          icon: Icons.receipt_long_outlined,
          label: 'Tax',
          value: taxText,
        ),
        const Divider(height: 28),
        entry(
          icon: Icons.payments_outlined,
          label: 'Total',
          value: totalText,
          bold: true,
        ),
      ],
    );
  }
}
