import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/charts_panel.dart';
import '../widgets/kpi_card.dart';

class OverviewScreen extends StatelessWidget {
  const OverviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    final netProfit =
        state.todayRevenue * (state.platformCommissionPercent / 100);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final cols = constraints.maxWidth > 900 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.55,
                children: [
                  KpiCard(
                    title: 'إجمالي المبيعات',
                    value: formatYerAdmin(state.todayRevenue),
                    trend: 'فعلي',
                    icon: Icons.payments_rounded,
                  ),
                  KpiCard(
                    title: 'صافي أرباح المنصة (${state.platformCommissionPercent.round()}%)',
                    value: formatYerAdmin(netProfit),
                    trend: 'حقيقي',
                    icon: Icons.trending_up_rounded,
                    color: AdminColors.freshGreen,
                  ),
                  KpiCard(
                    title: 'الطلبات النشطة الآن',
                    value: '${state.activeOrdersCount}',
                    trend: 'مباشر',
                    icon: Icons.local_shipping_rounded,
                    color: AdminColors.amber,
                    bgColor: AdminColors.amberSoft,
                  ),
                  KpiCard(
                    title: 'إجمالي العملاء المسجلين',
                    value: '${state.customers.length}',
                    trend: 'Supabase',
                    icon: Icons.people_alt_rounded,
                    color: AdminColors.info,
                    bgColor: AdminColors.infoSoft,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          // Secondary real status strip
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.border),
            ),
            child: Wrap(
              spacing: 24,
              runSpacing: 8,
              children: [
                Text(
                  'المناديب المتصلون: ${state.onlineDriversCount} / ${state.drivers.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.deepForest),
                ),
                Text(
                  'المنتجات المنشورة: ${state.products.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.deepForest),
                ),
                Text(
                  'الأقسام: ${state.categories.length}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.deepForest),
                ),
                Text(
                  'طلبات الشحن المعلقة: ${state.topUpRequests.where((t) => t.status == 'معلق').length}',
                  style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 850) {
                return const Column(
                  children: [
                    SalesBarChartCard(),
                    SizedBox(height: 16),
                    OrderStatusDonutCard(),
                  ],
                );
              }
              return const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 7, child: SalesBarChartCard()),
                  SizedBox(width: 16),
                  Expanded(flex: 3, child: OrderStatusDonutCard()),
                ],
              );
            },
          ),
          const SizedBox(height: 22),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AdminColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'أحدث الطلبات الواردة',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AdminColors.deepForest),
                    ),
                    TextButton(
                      onPressed: () => state.setSection(2),
                      child: const Text('عرض جميع الطلبات'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (state.orders.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'لا توجد طلبات حتى الآن — ستظهر هنا مباشرةً فور إرسال أي طلب من تطبيق العميل.',
                        style: TextStyle(color: AdminColors.textSecondary, fontSize: 13),
                      ),
                    ),
                  )
                else
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowColor: WidgetStateProperty.all(AdminColors.softMint),
                      columns: const [
                        DataColumn(label: Text('رقم الطلب', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('المنطقة', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('المندوب', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                      ],
                      rows: state.orders.take(5).map((o) {
                        return DataRow(cells: [
                          DataCell(Text(o.orderNumber, style: const TextStyle(fontWeight: FontWeight.w800))),
                          DataCell(Text(o.customerName)),
                          DataCell(Text(o.city)),
                          DataCell(Text(formatYerAdmin(o.total), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                          DataCell(Text(o.driverName)),
                          DataCell(_StatusPill(status: o.status)),
                        ]);
                      }).toList(),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;
  const _StatusPill({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color = AdminColors.emerald;
    if (status == 'ملغي') color = AdminColors.danger;
    if (status == 'قيد الانتظار') color = AdminColors.amber;
    if (status == 'في الطريق') color = AdminColors.info;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        status,
        style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 12),
      ),
    );
  }
}
