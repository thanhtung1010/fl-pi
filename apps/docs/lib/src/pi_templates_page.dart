import 'package:fl_pi/fl_pi.dart';
import 'package:flutter/widgets.dart';

import 'pi_demo_box.dart';
import 'pi_docs_constants.dart';
import 'pi_templates_constants.dart';

/// Multi-package Templates showcase demonstrating complete real-world screens:
/// `Admin Dashboard`, `Mobile Checkout with PiGeo`, and `Onboarding Flow with PiTour`.
class PiDocsTemplatesPage extends StatefulWidget {
  const PiDocsTemplatesPage({super.key});

  @override
  State<PiDocsTemplatesPage> createState() => _PiDocsTemplatesPageState();
}

class _PiDocsTemplatesPageState extends State<PiDocsTemplatesPage> {
  String _activeTemplate = 'admin';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const PiDocsPageHeader(page: PiDocsPage.templates),
        PiTabs(
          variant: PiTabsVariant.pill,
          activeId: _activeTemplate,
          onChanged: (String id) => setState(() => _activeTemplate = id),
          items: const <PiTabItem>[
            PiTabItem(
              id: 'admin',
              label: 'Admin Dashboard',
              icon: PiIcons.table,
              content: _AdminDashboardTemplate(),
            ),
            PiTabItem(
              id: 'checkout',
              label: 'Mobile Checkout (PiGeo)',
              icon: PiIcons.mapPin,
              content: _MobileCheckoutTemplate(),
            ),
            PiTabItem(
              id: 'onboarding',
              label: 'Onboarding Flow (PiTour)',
              icon: PiIcons.sparkles,
              content: _OnboardingFlowTemplate(),
            ),
          ],
        ),
      ],
    );
  }
}

class _AdminDashboardTemplate extends StatefulWidget {
  const _AdminDashboardTemplate();

  @override
  State<_AdminDashboardTemplate> createState() =>
      _AdminDashboardTemplateState();
}

class _AdminDashboardTemplateState extends State<_AdminDashboardTemplate> {
  String _query = '';
  String? _statusFilter = 'all';

  List<PiTemplateOrder> get _filteredOrders {
    final String q = _query.trim().toLowerCase();
    return PiTemplatesConstants.adminOrders
        .where((PiTemplateOrder order) {
          final bool matchesStatus =
              _statusFilter == null ||
              _statusFilter == 'all' ||
              order.status == _statusFilter;
          final bool matchesQuery =
              q.isEmpty ||
              order.id.toLowerCase().contains(q) ||
              order.customer.toLowerCase().contains(q) ||
              order.region.toLowerCase().contains(q);
          return matchesStatus && matchesQuery;
        })
        .toList(growable: false);
  }

  PiTagVariant _statusVariant(String status) {
    return switch (status) {
      'Paid' => PiTagVariant.success,
      'Processing' => PiTagVariant.primary,
      _ => PiTagVariant.warning,
    };
  }

  @override
  Widget build(BuildContext context) {
    const PiCurrencyFormatter vnd = PiCurrencyFormatter(currency: 'VND');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        PiPageHeader(
          title: 'Commerce Operations',
          subTitle: 'Multi-package Admin Dashboard combining fl_pi_navigation, fl_pi_data_entry, fl_pi_data_display, and fl_pi_feedback.',
          tags: const PiTag(
            label: 'Live',
            variant: PiTagVariant.success,
            size: PiTagSize.sm,
          ),
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              PiButton(
                label: 'Export CSV',
                size: PiButtonSize.sm,
                variant: PiButtonVariant.outline,
                onPressed: () => PiToast.info(context, 'Exported 5 orders'),
              ),
              PiButton(
                label: 'New Order',
                size: PiButtonSize.sm,
                leadingIcon: const PiIcon(PiIcons.plus),
                onPressed: () =>
                    PiToast.success(context, 'Created draft order ORD-2406'),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.lg),
        const PiGrid(
          columns: 1,
          smColumns: 3,
          gap: 4,
          children: <Widget>[
            PiCard(
              size: PiCardSize.sm,
              title: 'Monthly Revenue',
              extra: PiBadge(label: '+18.4%', variant: PiBadgeVariant.success),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PiText('13.430.000 ₫', variant: PiTextVariant.h3),
                  SizedBox(height: PiSpacing.sm),
                  PiProgress(percent: 82, showInfo: false),
                ],
              ),
            ),
            PiCard(
              size: PiCardSize.sm,
              title: 'Fulfillment SLA',
              extra: PiBadge(label: '99.2%', variant: PiBadgeVariant.primary),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PiText('1.4 hrs avg', variant: PiTextVariant.h3),
                  SizedBox(height: PiSpacing.sm),
                  PiProgress(
                    percent: 94,
                    status: PiProgressStatus.success,
                    showInfo: false,
                  ),
                ],
              ),
            ),
            PiCard(
              size: PiCardSize.sm,
              title: 'Active Hubs',
              extra: PiBadge(
                label: '4 Regions',
                variant: PiBadgeVariant.outline,
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  PiText('HCMC · HN · DN · CT', variant: PiTextVariant.s1),
                  SizedBox(height: PiSpacing.xs),
                  PiText(
                    'All logistics APIs operational',
                    variant: PiTextVariant.caption,
                    tone: PiTextTone.muted,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: PiSpacing.lg),
        PiCard(
          title: 'Recent Orders',
          extra: PiSpace(
            wrap: true,
            gap: 2,
            children: <Widget>[
              SizedBox(
                width: 200,
                child: PiInput(
                  size: PiInputSize.sm,
                  prefixIcon: PiIcons.search,
                  placeholder: 'Filter customer or ID...',
                  allowClear: true,
                  onChanged: (String v) => setState(() => _query = v),
                ),
              ),
              SizedBox(
                width: 156,
                child: PiSelect<String>(
                  size: PiInputSize.sm,
                  value: _statusFilter,
                  options: PiTemplatesConstants.statusFilterOptions,
                  onChanged: (String? v) => setState(() => _statusFilter = v),
                ),
              ),
            ],
          ),
          body: PiTable<PiTemplateOrder>(
            striped: true,
            pageSize: 4,
            rows: _filteredOrders,
            onRowTap: (PiTemplateOrder row) =>
                PiToast.info(context, 'Opened ${row.id} (${row.customer})'),
            columns: <PiTableColumn<PiTemplateOrder>>[
              PiTableColumn<PiTemplateOrder>(
                key: 'id',
                title: 'Order',
                sortable: true,
                sortCompare: (a, b) => a.id.compareTo(b.id),
                cellBuilder: (_, PiTemplateOrder row) =>
                    PiText(row.id, variant: PiTextVariant.code),
              ),
              PiTableColumn<PiTemplateOrder>(
                key: 'customer',
                title: 'Customer',
                flex: 2,
                sortable: true,
                sortCompare: (a, b) => a.customer.compareTo(b.customer),
                cellBuilder: (_, PiTemplateOrder row) => Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    PiAvatar(text: row.initials, size: PiAvatarSize.sm),
                    const SizedBox(width: PiSpacing.sm),
                    Flexible(
                      child: PiText(
                        row.customer,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              PiTableColumn<PiTemplateOrder>(
                key: 'region',
                title: 'Province',
                cellBuilder: (_, PiTemplateOrder row) => PiText(row.region),
              ),
              PiTableColumn<PiTemplateOrder>(
                key: 'amount',
                title: 'Total',
                isNumeric: true,
                sortable: true,
                sortCompare: (a, b) => a.amountVnd.compareTo(b.amountVnd),
                cellBuilder: (_, PiTemplateOrder row) => PiText(
                  vnd.format(row.amountVnd),
                  variant: PiTextVariant.code,
                ),
              ),
              PiTableColumn<PiTemplateOrder>(
                key: 'status',
                title: 'Status',
                cellBuilder: (_, PiTemplateOrder row) => PiTag(
                  label: row.status,
                  size: PiTagSize.sm,
                  variant: _statusVariant(row.status),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: PiSpacing.lg),
        const PiCard(
          title: 'Deployment & Order Timeline',
          body: PiTimeline(
            items: <PiTimelineItem>[
              PiTimelineItem(
                title: 'Batch #2405 settled via VietQR',
                timestamp: '10:42',
                status: PiTimelineStatus.finish,
              ),
              PiTimelineItem(
                title: 'HCMC South Hub dispatched 18 parcels',
                timestamp: '09:15',
                status: PiTimelineStatus.process,
              ),
              PiTimelineItem(
                title: 'Daily inventory reconciliation complete',
                timestamp: '08:00',
                status: PiTimelineStatus.finish,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MobileCheckoutTemplate extends StatefulWidget {
  const _MobileCheckoutTemplate();

  @override
  State<_MobileCheckoutTemplate> createState() =>
      _MobileCheckoutTemplateState();
}

class _MobileCheckoutTemplateState extends State<_MobileCheckoutTemplate> {
  PiAddressValue _address = const PiAddressValue(
    provinceCode: '79',
    provinceName: 'Thành phố Hồ Chí Minh',
    wardCode: '26740',
    wardName: 'Phường Sài Gòn',
    street: '68 Nguyễn Huệ',
  );
  String _paymentMethod = 'vietqr';
  bool _agreeTerms = true;
  String _recipient = 'Tùng Trịnh';

  @override
  Widget build(BuildContext context) {
    final PiTheme theme = context.piTheme;
    final PiColorPalette c = theme.colors;
    const PiCurrencyFormatter vnd = PiCurrencyFormatter(currency: 'VND');
    const double total =
        PiTemplatesConstants.checkoutSubtotalVnd +
        PiTemplatesConstants.checkoutShippingVnd;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: BorderRadius.circular(theme.radii.xl),
            border: Border.all(
              color: theme.isPixel ? c.borderStrong : c.border,
              width: theme.borders.thin,
            ),
            boxShadow: theme.shadows.md,
          ),
          child: Padding(
            padding: const EdgeInsets.all(PiSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Expanded(
                      child: PiText(
                        'Mobile Checkout',
                        variant: PiTextVariant.h3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    SizedBox(width: PiSpacing.sm),
                    PiTag(
                      label: 'fl_pi_geo',
                      variant: PiTagVariant.primary,
                      size: PiTagSize.sm,
                    ),
                  ],
                ),
                const SizedBox(height: PiSpacing.xs),
                const PiText(
                  '2-tier Vietnam shipping address with live VietQR checkout.',
                  variant: PiTextVariant.b3,
                  tone: PiTextTone.secondary,
                ),
                const SizedBox(height: PiSpacing.lg),
                PiInput(
                  label: 'Recipient Name',
                  initialValue: _recipient,
                  prefixIcon: PiIcons.user,
                  onChanged: (String v) => setState(() => _recipient = v),
                ),
                const SizedBox(height: PiSpacing.md),
                PiAddressPicker(
                  value: _address,
                  onChanged: (PiAddressValue next) =>
                      setState(() => _address = next),
                ),
                const SizedBox(height: PiSpacing.lg),
                const PiDivider(label: 'Payment Method'),
                const SizedBox(height: PiSpacing.md),
                PiRadioGroup<String>(
                  style: PiRadioGroupStyle.button,
                  value: _paymentMethod,
                  onChanged: (String v) => setState(() => _paymentMethod = v),
                  options: const <PiRadioOption<String>>[
                    PiRadioOption<String>(value: 'vietqr', label: 'VietQR'),
                    PiRadioOption<String>(value: 'card', label: 'Card'),
                    PiRadioOption<String>(value: 'cod', label: 'COD'),
                  ],
                ),
                if (_paymentMethod == 'vietqr') ...<Widget>[
                  const SizedBox(height: PiSpacing.md),
                  const Center(
                    child: PiQr(
                      value: 'https://fl-pi.tfe.id.vn/pay/ORD-2406?amt=1885000',
                      size: 132,
                    ),
                  ),
                ],
                const SizedBox(height: PiSpacing.lg),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.bgSubtle,
                    borderRadius: BorderRadius.circular(theme.radii.md),
                    border: Border.all(
                      color: c.border,
                      width: theme.borders.thin,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(PiSpacing.md),
                    child: Column(
                      children: <Widget>[
                        _summaryRow(
                          'Subtotal',
                          vnd.format(PiTemplatesConstants.checkoutSubtotalVnd),
                        ),
                        const SizedBox(height: PiSpacing.xs),
                        _summaryRow(
                          'Express Delivery',
                          vnd.format(PiTemplatesConstants.checkoutShippingVnd),
                        ),
                        const SizedBox(height: PiSpacing.sm),
                        const PiDivider(),
                        const SizedBox(height: PiSpacing.sm),
                        _summaryRow(
                          'Total',
                          vnd.format(total),
                          emphasized: true,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: PiSpacing.md),
                PiCheckbox(
                  checked: _agreeTerms,
                  label: 'I confirm delivery details & order terms',
                  onChanged: (bool v) => setState(() => _agreeTerms = v),
                ),
                const SizedBox(height: PiSpacing.lg),
                PiButton(
                  label: 'Place Order · ${vnd.format(total)}',
                  expanded: true,
                  disabled: !_agreeTerms || _recipient.trim().isEmpty,
                  leadingIcon: const PiIcon(PiIcons.check),
                  onPressed: () => PiToast.success(
                    context,
                    'Order placed for $_recipient (${_address.provinceName ?? 'VN'})',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value, {bool emphasized = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          child: PiText(
            label,
            variant: emphasized ? PiTextVariant.s2 : PiTextVariant.b3,
            tone: emphasized ? PiTextTone.primary : PiTextTone.secondary,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: PiSpacing.sm),
        PiText(
          value,
          variant: emphasized ? PiTextVariant.s2 : PiTextVariant.code,
        ),
      ],
    );
  }
}

class _OnboardingFlowTemplate extends StatefulWidget {
  const _OnboardingFlowTemplate();

  @override
  State<_OnboardingFlowTemplate> createState() =>
      _OnboardingFlowTemplateState();
}

class _OnboardingFlowTemplateState extends State<_OnboardingFlowTemplate> {
  final GlobalKey _profileKey = GlobalKey();
  final GlobalKey _modulesKey = GlobalKey();
  final GlobalKey _launchKey = GlobalKey();

  bool _tourOpen = false;
  int _tourStep = 0;
  String? _role = 'engineering';
  List<String> _enabledModules = <String>['analytics'];
  bool _completed = false;

  @override
  Widget build(BuildContext context) {
    final double progress = _completed
        ? 100
        : (_enabledModules.isNotEmpty ? 66 : 33);

    return PiTour(
      open: _tourOpen,
      currentStep: _tourStep,
      onStepChanged: (int step) => setState(() => _tourStep = step),
      onClose: () => setState(() => _tourOpen = false),
      onFinish: () {
        setState(() {
          _tourOpen = false;
          _completed = true;
        });
        PiToast.success(context, 'Onboarding tour complete!');
      },
      steps: <PiTourStep>[
        PiTourStep(
          targetKey: _profileKey,
          title: '1. Configure Workspace Profile',
          description: 'Name your team workspace and pick a primary focus area so default dashboards match your workflow.',
        ),
        PiTourStep(
          targetKey: _modulesKey,
          title: '2. Assign Enabled Modules',
          description: 'Shuttle feature modules into your active workspace using PiTransfer with live search and select-all.',
        ),
        PiTourStep(
          targetKey: _launchKey,
          title: '3. Launch Workspace',
          description: 'Finalize onboarding to provision tokens, invite teammates, and open your dashboard.',
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PiCard(
            title: 'Workspace Onboarding',
            extra: PiSpace(
              gap: 2,
              children: <Widget>[
                PiTag(
                  label: _completed ? 'Completed' : 'In Progress',
                  variant: _completed
                      ? PiTagVariant.success
                      : PiTagVariant.primary,
                  size: PiTagSize.sm,
                ),
                PiButton(
                  label: 'Start Guided Tour',
                  size: PiButtonSize.sm,
                  leadingIcon: const PiIcon(PiIcons.sparkles),
                  onPressed: () => setState(() {
                    _tourStep = 0;
                    _tourOpen = true;
                  }),
                ),
              ],
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                PiProgress(percent: progress, showInfo: true),
                const SizedBox(height: PiSpacing.lg),
                KeyedSubtree(
                  key: _profileKey,
                  child: PiGrid(
                    columns: 1,
                    smColumns: 2,
                    gap: 4,
                    children: <Widget>[
                      const PiInput(
                        label: 'Workspace Name',
                        initialValue: 'fl-pi Studio',
                        prefixIcon: PiIcons.layers,
                      ),
                      PiSelect<String>(
                        label: 'Primary Team',
                        value: _role,
                        options: PiTemplatesConstants.teamRoles,
                        onChanged: (String? v) => setState(() => _role = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: PiSpacing.lg),
                KeyedSubtree(
                  key: _modulesKey,
                  child: PiTransfer(
                    sourceTitle: 'Available Modules',
                    targetTitle: 'Enabled in Workspace',
                    listHeight: 160,
                    dataSource: PiTemplatesConstants.onboardingModules,
                    targetKeys: _enabledModules,
                    onChanged: (List<String> next) =>
                        setState(() => _enabledModules = next),
                  ),
                ),
                const SizedBox(height: PiSpacing.lg),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    KeyedSubtree(
                      key: _launchKey,
                      child: PiButton(
                        label: 'Finish & Launch Workspace',
                        leadingIcon: const PiIcon(PiIcons.check),
                        onPressed: () {
                          setState(() => _completed = true);
                          PiToast.success(
                            context,
                            'Workspace provisioned with ${_enabledModules.length} modules',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
