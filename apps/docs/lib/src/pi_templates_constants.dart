import 'package:fl_pi/fl_pi.dart';

/// Sample order row for the Admin Dashboard template.
class PiTemplateOrder {
  const PiTemplateOrder({
    required this.id,
    required this.customer,
    required this.initials,
    required this.region,
    required this.amountVnd,
    required this.status,
  });

  final String id;
  final String customer;
  final String initials;
  final String region;
  final double amountVnd;
  final String status;
}

/// Static data fixtures for the multi-package Templates showcase.
abstract final class PiTemplatesConstants {
  static const List<PiTemplateOrder> adminOrders = <PiTemplateOrder>[
    PiTemplateOrder(
      id: 'ORD-2401',
      customer: 'Nguyễn Minh Anh',
      initials: 'MA',
      region: 'TP. Hồ Chí Minh',
      amountVnd: 2450000,
      status: 'Paid',
    ),
    PiTemplateOrder(
      id: 'ORD-2402',
      customer: 'Trần Quốc Bảo',
      initials: 'QB',
      region: 'Hà Nội',
      amountVnd: 1290000,
      status: 'Processing',
    ),
    PiTemplateOrder(
      id: 'ORD-2403',
      customer: 'Lê Thảo Vy',
      initials: 'TV',
      region: 'Đà Nẵng',
      amountVnd: 3890000,
      status: 'Paid',
    ),
    PiTemplateOrder(
      id: 'ORD-2404',
      customer: 'Phạm Hoàng Nam',
      initials: 'HN',
      region: 'Cần Thơ',
      amountVnd: 680000,
      status: 'Pending',
    ),
    PiTemplateOrder(
      id: 'ORD-2405',
      customer: 'Đỗ Khánh Linh',
      initials: 'KL',
      region: 'TP. Hồ Chí Minh',
      amountVnd: 5120000,
      status: 'Paid',
    ),
  ];

  static const List<PiSelectOption<String>> statusFilterOptions =
      <PiSelectOption<String>>[
        PiSelectOption<String>(value: 'all', label: 'All Statuses'),
        PiSelectOption<String>(value: 'Paid', label: 'Paid'),
        PiSelectOption<String>(value: 'Processing', label: 'Processing'),
        PiSelectOption<String>(value: 'Pending', label: 'Pending'),
      ];

  static const List<PiTransferItem> onboardingModules = <PiTransferItem>[
    PiTransferItem(
      key: 'billing',
      title: 'Billing & Invoices',
      description: 'Manage plans & VND receipts',
    ),
    PiTransferItem(
      key: 'analytics',
      title: 'Product Analytics',
      description: 'Track KPIs & funnels',
    ),
    PiTransferItem(
      key: 'webhooks',
      title: 'Webhooks & CI',
      description: 'Automate release notifications',
    ),
    PiTransferItem(
      key: 'audit',
      title: 'Audit Logs',
      description: 'Export compliance trail',
    ),
  ];

  static const List<PiSelectOption<String>>
  teamRoles = <PiSelectOption<String>>[
    PiSelectOption<String>(value: 'engineering', label: 'Product Engineering'),
    PiSelectOption<String>(value: 'design', label: 'Design Systems'),
    PiSelectOption<String>(value: 'operations', label: 'Operations & Growth'),
  ];

  static const double checkoutSubtotalVnd = 1850000;
  static const double checkoutShippingVnd = 35000;
}
