import 'package:flutter/material.dart';

import 'package:ecommerce_app/features/orders/presentation/widgets/order_progress_tracker.dart';
import 'package:ecommerce_app/features/checkout/presentation/widgets/price_breakdown.dart';

class CheckoutFlowPage extends StatefulWidget {
  const CheckoutFlowPage({super.key});

  @override
  State<CheckoutFlowPage> createState() => _CheckoutFlowPageState();
}

class _CheckoutFlowPageState extends State<CheckoutFlowPage> {
  final PageController _pageController = PageController();
  final TextEditingController _nameController =
      TextEditingController(text: 'Ashley Williams');
  final TextEditingController _addressController = TextEditingController(
    text: '3427 Market Street, San Francisco, CA 94105',
  );
  final TextEditingController _phoneController =
      TextEditingController(text: '+1 (415) 555-0198');
  final TextEditingController _cardNumberController =
      TextEditingController(text: '•••• 4242');
  final TextEditingController _expiryController =
      TextEditingController(text: '06 / 28');
  final TextEditingController _cvvController = TextEditingController(text: '•••');

  int _currentStep = 0;

  final List<String> _steps = const ['Address', 'Payment', 'Confirmation'];
  late final List<DeliveryOption> _deliveryOptions;
  late DeliveryOption _selectedDelivery;

  @override
  void initState() {
    super.initState();
    _deliveryOptions = const [
      DeliveryOption(
        id: 'express',
        title: 'Express',
        eta: 'Tue 4 Jun',
        description: '1-2 business days',
        cost: 12,
      ),
      DeliveryOption(
        id: 'standard',
        title: 'Standard',
        eta: 'Thu 6 Jun',
        description: '3-5 business days',
        cost: 0,
      ),
      DeliveryOption(
        id: 'pickup',
        title: 'Store pickup',
        eta: 'Ready in 2 hrs',
        description: 'Downtown San Francisco',
        cost: 0,
      ),
    ];
    _selectedDelivery = _deliveryOptions[1];
  }

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  void _goToStep(int index) {
    setState(() => _currentStep = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _goNext() {
    if (_currentStep < _steps.length - 1) {
      _goToStep(_currentStep + 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully!')),
      );
    }
  }

  void _goBack() {
    if (_currentStep > 0) {
      _goToStep(_currentStep - 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(54),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: (_currentStep + 1) / _steps.length,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    _steps.length,
                    (index) => Column(
                      children: [
                        Text(
                          _steps[index],
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: index == _currentStep
                                ? theme.colorScheme.primary
                                : theme.textTheme.bodySmall?.color,
                            fontWeight:
                                index == _currentStep ? FontWeight.w600 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          _AddressStep(
            nameController: _nameController,
            addressController: _addressController,
            phoneController: _phoneController,
            deliveryOptions: _deliveryOptions,
            selected: _selectedDelivery,
            onChanged: (option) => setState(() => _selectedDelivery = option),
          ),
          _PaymentStep(
            cardNumberController: _cardNumberController,
            expiryController: _expiryController,
            cvvController: _cvvController,
          ),
          ConfirmationStep(deliveryOption: _selectedDelivery),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 16),
        child: Row(
          children: [
            if (_currentStep > 0)
              Expanded(
                child: OutlinedButton(
                  onPressed: _goBack,
                  child: const Text('Back'),
                ),
              ),
            if (_currentStep > 0) const SizedBox(width: 12),
            Expanded(
              child: FilledButton(
                onPressed: _goNext,
                child: Text(_currentStep == _steps.length - 1
                    ? 'Place order'
                    : 'Continue'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressStep extends StatelessWidget {
  const _AddressStep({
    required this.nameController,
    required this.addressController,
    required this.phoneController,
    required this.deliveryOptions,
    required this.selected,
    required this.onChanged,
  });

  final TextEditingController nameController;
  final TextEditingController addressController;
  final TextEditingController phoneController;
  final List<DeliveryOption> deliveryOptions;
  final DeliveryOption selected;
  final ValueChanged<DeliveryOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Shipping details', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(labelText: 'Full name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: addressController,
            decoration: const InputDecoration(labelText: 'Delivery address'),
            maxLines: 2,
          ),
          const SizedBox(height: 12),
          TextField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(labelText: 'Contact number'),
          ),
          const SizedBox(height: 24),
          SwitchListTile.adaptive(
            value: true,
            onChanged: (_) {},
            title: const Text('Save this address for next time'),
          ),
          const SizedBox(height: 24),
          Text('Delivery options', style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          Column(
            children: deliveryOptions
                .map(
                  (option) => _DeliveryCard(
                    option: option,
                    selected: option.id == selected.id,
                    onTap: () => onChanged(option),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}

class _PaymentStep extends StatelessWidget {
  const _PaymentStep({
    required this.cardNumberController,
    required this.expiryController,
    required this.cvvController,
  });

  final TextEditingController cardNumberController;
  final TextEditingController expiryController;
  final TextEditingController cvvController;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Payment method', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          TextField(
            controller: cardNumberController,
            decoration: const InputDecoration(labelText: 'Card number'),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: expiryController,
                  decoration: const InputDecoration(labelText: 'Expiry date'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: cvvController,
                  decoration: const InputDecoration(labelText: 'CVV'),
                  keyboardType: TextInputType.number,
                  obscureText: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          CheckboxListTile(
            value: true,
            onChanged: (_) {},
            title: const Text('Use billing address same as shipping'),
          ),
        ],
      ),
    );
  }
}

class ConfirmationStep extends StatefulWidget {
  const ConfirmationStep({required this.deliveryOption});

  final DeliveryOption deliveryOption;

  @override
  State<ConfirmationStep> createState() => _ConfirmationStepState();
}

class _ConfirmationStepState extends State<ConfirmationStep> {
  final TextEditingController _couponController =
      TextEditingController(text: 'SPRING20');
  String? _appliedCoupon = 'SPRING20';
  double _discountValue = 86.0;

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  void _applyCoupon() {
    if (_couponController.text.trim().isEmpty) return;
    setState(() {
      _appliedCoupon = _couponController.text.trim().toUpperCase();
      _discountValue = 86.0; // Placeholder, replace with real calculation.
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Coupon $_appliedCoupon applied'),
        backgroundColor: Colors.green.shade600,
      ),
    );
  }

  void _removeCoupon() {
    setState(() {
      _appliedCoupon = null;
      _discountValue = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final double subtotal = 299.48;
    final double shippingCost = widget.deliveryOption.cost;
    final double total = subtotal - _discountValue + shippingCost + 32.2;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 120),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Review & confirm', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),
          OrderProgressTracker(currentStage: OrderStage.shipped),
          const SizedBox(height: 16),
          Card(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.shopping_bag_outlined),
                      const SizedBox(width: 12),
                      const Text('Order total'),
                      const Spacer(),
                      Text(' 4${total.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '• Air Runner Sneakers (Size 9)\n• Nimbus Leather Backpack',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(Icons.summarize_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PriceBreakdown(
                          subtotal: subtotal,
                          discount: _appliedCoupon == null ? 0 : _discountValue,
                          shipping: shippingCost,
                          tax: 32.2,
                          total: total,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ExpansionTile(
                    tilePadding: EdgeInsets.zero,
                    childrenPadding: EdgeInsets.zero,
                    leading: Icon(Icons.local_offer_outlined,
                        color: theme.colorScheme.primary),
                    title: Text(
                      'Apply coupon',
                      style: theme.textTheme.titleMedium,
                    ),
                    subtitle: Text(
                      _appliedCoupon == null
                          ? 'No coupon applied'
                          : '$_appliedCoupon applied',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: _appliedCoupon == null
                            ? theme.textTheme.bodySmall?.color
                            : Colors.green.shade600,
                      ),
                    ),
                    children: [
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _couponController,
                              decoration: const InputDecoration(
                                labelText: 'Enter coupon code',
                              ),
                              textCapitalization: TextCapitalization.characters,
                            ),
                          ),
                          const SizedBox(width: 12),
                          FilledButton(
                            onPressed: _applyCoupon,
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                      if (_appliedCoupon != null) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _removeCoupon,
                            icon: const Icon(Icons.close),
                            label: const Text('Remove coupon'),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                    ],
                  ),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Icon(Icons.local_shipping_outlined),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${widget.deliveryOption.title} · arrives ${widget.deliveryOption.eta}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Icon(Icons.lock_outline),
                      SizedBox(width: 12),
                      Expanded(child: Text('Secure payment via encrypted checkout.')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({
    required this.option,
    required this.selected,
    required this.onTap,
  });

  final DeliveryOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final Color borderColor = selected
        ? colorScheme.primary
        : colorScheme.outlineVariant.withOpacity(0.8);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: borderColor, width: selected ? 1.6 : 1),
            color: selected ? colorScheme.primary.withOpacity(0.05) : null,
          ),
          child: Row(
            children: [
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? colorScheme.primary : colorScheme.outline,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.title,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${option.description} · arrives ${option.eta}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                option.cost == 0
                    ? 'Free'
                    : ' 4${option.cost.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DeliveryOption {
  const DeliveryOption({
    required this.id,
    required this.title,
    required this.eta,
    required this.description,
    required this.cost,
  });

  final String id;
  final String title;
  final String eta;
  final String description;
  final double cost;
}
