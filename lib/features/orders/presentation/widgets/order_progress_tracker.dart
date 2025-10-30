import 'package:flutter/material.dart';

class OrderProgressTracker extends StatelessWidget {
  const OrderProgressTracker({
    super.key,
    required this.currentStage,
  });

  final OrderStage currentStage;

  List<_Stage> get _stages => const [
        _Stage(
          stage: OrderStage.confirmed,
          label: 'Confirmed',
          icon: Icons.check_circle_outline,
        ),
        _Stage(
          stage: OrderStage.shipped,
          label: 'Shipped',
          icon: Icons.local_shipping_outlined,
        ),
        _Stage(
          stage: OrderStage.outForDelivery,
          label: 'Out for delivery',
          icon: Icons.delivery_dining_outlined,
        ),
        _Stage(
          stage: OrderStage.delivered,
          label: 'Delivered',
          icon: Icons.home_outlined,
        ),
      ];

  int get _currentIndex => _stages.indexWhere((s) => s.stage == currentStage);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final int currentIndex = _currentIndex < 0 ? 0 : _currentIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Order status', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        Row(
          children: [
            for (int i = 0; i < _stages.length; i++) ...[
              _ProgressStep(
                stage: _stages[i],
                isActive: i <= currentIndex,
                isCompleted: i < currentIndex,
              ),
              if (i != _stages.length - 1)
                Expanded(
                  child: Container(
                    height: 2,
                    color: i < currentIndex
                        ? theme.colorScheme.primary
                        : theme.colorScheme.surfaceVariant,
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}

class _ProgressStep extends StatelessWidget {
  const _ProgressStep({
    required this.stage,
    required this.isActive,
    required this.isCompleted,
  });

  final _Stage stage;
  final bool isActive;
  final bool isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final Color activeColor = theme.colorScheme.primary;
    final Color inactiveColor = theme.textTheme.bodySmall?.color?.withOpacity(0.5) ?? Colors.grey;

    return Column(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? activeColor : theme.colorScheme.surfaceVariant,
          ),
          child: Icon(
            stage.icon,
            color: isActive ? Colors.white : inactiveColor,
          ),
        ),
        const SizedBox(height: 6),
        SizedBox(
          width: 80,
          child: Text(
            stage.label,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              color: isActive ? activeColor : inactiveColor,
            ),
          ),
        ),
      ],
    );
  }
}

class _Stage {
  const _Stage({required this.stage, required this.label, required this.icon});

  final OrderStage stage;
  final String label;
  final IconData icon;
}

enum OrderStage { confirmed, shipped, outForDelivery, delivered }
