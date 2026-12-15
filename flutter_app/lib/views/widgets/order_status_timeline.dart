import 'package:flutter/material.dart';
import '../../config/theme.dart';

class OrderStatusTimeline extends StatelessWidget {
  final String currentStatus;

  const OrderStatusTimeline({
    super.key,
    required this.currentStatus,
  });

  static const List<Map<String, dynamic>> stages = [
    {'status': 'PENDING', 'label': 'Placed', 'icon': Icons.shopping_bag_outlined},
    {'status': 'ACCEPTED', 'label': 'Accepted', 'icon': Icons.thumb_up_outlined},
    {'status': 'PREPARING', 'label': 'Preparing', 'icon': Icons.soup_kitchen_outlined},
    {'status': 'OUT_FOR_DELIVERY', 'label': 'Out for Delivery', 'icon': Icons.delivery_dining_outlined},
    {'status': 'DELIVERED', 'label': 'Delivered', 'icon': Icons.check_circle_outline},
  ];

  int get currentStepIndex {
    final status = currentStatus.toUpperCase().trim();
    if (status == 'CANCELLED') return -1;
    if (status == 'PENDING' || status == 'PLACED' || status == 'ORDER_PLACED') return 0;
    if (status == 'ACCEPTED' || status == 'CONFIRMED') return 1;
    if (status == 'PREPARING' || status == 'COOKING' || status == 'IN_KITCHEN') return 2;
    if (status == 'OUT_FOR_DELIVERY' || status == 'READY_FOR_PICKUP' || status == 'ON_THE_WAY' || status == 'DISPATCHED' || status == 'RIDER_ASSIGNED') return 3;
    if (status == 'DELIVERED' || status == 'COMPLETED') return 4;

    final index = stages.indexWhere((s) => s['status'] == status);
    return index != -1 ? index : 0;
  }

  static Color getStatusColor(String status) {
    final s = status.toUpperCase().trim();
    switch (s) {
      case 'PENDING':
      case 'PLACED':
        return AppTheme.statusPending;
      case 'ACCEPTED':
      case 'CONFIRMED':
        return AppTheme.statusAccepted;
      case 'PREPARING':
      case 'COOKING':
        return AppTheme.statusPreparing;
      case 'OUT_FOR_DELIVERY':
      case 'READY_FOR_PICKUP':
      case 'ON_THE_WAY':
        return AppTheme.statusOutForDelivery;
      case 'DELIVERED':
      case 'COMPLETED':
        return AppTheme.statusDelivered;
      case 'CANCELLED':
        return AppTheme.statusCancelled;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentStatus.toUpperCase().trim() == 'CANCELLED') {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppTheme.statusCancelled.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppTheme.statusCancelled.withValues(alpha: 0.3)),
        ),
        child: const Row(
          children: [
            Icon(Icons.cancel, color: AppTheme.statusCancelled),
            SizedBox(width: 8),
            Text(
              'Order Cancelled',
              style: TextStyle(
                color: AppTheme.statusCancelled,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

    final activeIndex = currentStepIndex;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(stages.length, (index) {
            final isCompleted = index <= activeIndex;
            final isCurrent = index == activeIndex;

            return Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (index > 0)
                        Expanded(
                          child: Container(
                            height: 3,
                            color: index <= activeIndex
                                ? AppTheme.primaryEmerald
                                : Colors.grey.shade300,
                          ),
                        ),
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isCurrent
                              ? AppTheme.primaryEmerald
                              : (isCompleted ? AppTheme.primaryEmerald.withValues(alpha: 0.2) : Colors.grey.shade200),
                          border: Border.all(
                            color: isCompleted ? AppTheme.primaryEmerald : Colors.grey.shade400,
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          stages[index]['icon'] as IconData,
                          size: 16,
                          color: isCurrent
                              ? Colors.white
                              : (isCompleted ? AppTheme.primaryEmerald : Colors.grey.shade500),
                        ),
                      ),
                      if (index < stages.length - 1)
                        Expanded(
                          child: Container(
                            height: 3,
                            color: index < activeIndex
                                ? AppTheme.primaryEmerald
                                : Colors.grey.shade300,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 28,
                    child: Center(
                      child: Text(
                        stages[index]['label'] as String,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          height: 1.1,
                          fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                          color: isCurrent
                              ? AppTheme.primaryEmerald
                              : (isCompleted ? Colors.grey.shade800 : Colors.grey.shade500),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
