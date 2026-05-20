import 'package:flutter/material.dart';

import '../../features/admin_order/models/order.dart';
import '../theme/app_colors.dart';

class OrderStatusIndicator extends StatelessWidget {
  const OrderStatusIndicator({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == OrderStatus.cancelled) {
      return Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: const BoxDecoration(
              color: AppColors.deleteRed,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, color: Colors.white, size: 14),
          ),
          const SizedBox(width: 8),
          const Text(
            'Cancelled',
            style: TextStyle(
              color: AppColors.deleteRed,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    const steps = ['Pending', 'Confirmed', 'Shipping', 'Delivered'];
    final activeIndex = status.stepIndex.clamp(0, 3);
    const colors = [
      AppColors.primaryTeal,
      AppColors.secondaryOrange,
      AppColors.tertiaryBlue,
      AppColors.primaryTeal,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: List.generate(steps.length * 2 - 1, (i) {
            if (i.isOdd) {
              final lineIndex = i ~/ 2;
              final isActive = lineIndex < activeIndex;
              return Expanded(
                child: Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: isActive
                      ? colors[lineIndex.clamp(0, colors.length - 1)]
                      : AppColors.cardBorder,
                ),
              );
            }
            final stepIndex = i ~/ 2;
            final isActive = stepIndex <= activeIndex;
            final color = colors[stepIndex.clamp(0, colors.length - 1)];
            return Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isActive ? color : AppColors.cardBorder,
                border: Border.all(
                  color: isActive ? color : AppColors.neutralGray,
                  width: 2,
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        Text(
          status.label,
          style: TextStyle(
            color: colors[activeIndex.clamp(0, colors.length - 1)],
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
