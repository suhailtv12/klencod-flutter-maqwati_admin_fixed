import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/admin_state.dart';
import '../theme/admin_theme.dart';
import '../widgets/kpi_card.dart';

class WalletFinanceScreen extends StatelessWidget {
  const WalletFinanceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminState>();
    final totalWallets =
        state.customers.fold<double>(0, (s, c) => s + c.walletBalance);
    final totalSales = state.todayRevenue;
    final completedSales = state.orders
        .where((o) => o.status == 'مكتمل')
        .fold<double>(0, (s, o) => s + o.total);
    final commission = totalSales * (state.platformCommissionPercent / 100);
    final driverShare = (totalSales - commission).clamp(0.0, double.infinity);
    final pendingCount =
        state.topUpRequests.where((t) => t.status == 'معلق').length;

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
                childAspectRatio: 1.75,
                children: [
                  KpiCard(
                    title: 'إجمالي الإيرادات (الكل)',
                    value: formatYerAdmin(totalSales),
                    trend: 'فعلي',
                    icon: Icons.payments_rounded,
                  ),
                  KpiCard(
                    title: 'صافي أرباح المنصة (${state.platformCommissionPercent.round()}%)',
                    value: formatYerAdmin(commission),
                    trend: 'صافي',
                    icon: Icons.trending_up_rounded,
                    color: AdminColors.freshGreen,
                  ),
                  KpiCard(
                    title: 'مستحقات المناديب / التجار',
                    value: formatYerAdmin(driverShare),
                    trend: 'حقيقي',
                    icon: Icons.delivery_dining_rounded,
                    color: AdminColors.info,
                    bgColor: AdminColors.infoSoft,
                  ),
                  KpiCard(
                    title: 'إجمالي أرصدة المحافظ',
                    value: formatYerAdmin(totalWallets),
                    trend: '$pendingCount معلق',
                    icon: Icons.account_balance_wallet_rounded,
                    color: AdminColors.amber,
                    bgColor: AdminColors.amberSoft,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AdminColors.softMint,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.border),
            ),
            child: Row(
              children: [
                const Icon(Icons.verified_rounded, color: AdminColors.emerald),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'التحقق المالي: الطلبات المكتملة والمسلّمة فقط = ${formatYerAdmin(completedSales)} • جميع الأرقام محسوبة مباشرةً من جدول الطلبات في Supabase.',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AdminColors.deepForest,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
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
                const Text(
                  'طلبات التحقق من الأموال وشحن المحفظة',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AdminColors.deepForest,
                  ),
                ),
                const SizedBox(height: 12),
                if (state.topUpRequests.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'لا توجد طلبات شحن أو تحويلات مالية معلقة حالياً.',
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
                        DataColumn(label: Text('العميل', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('طريقة التحويل', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('المبلغ', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('التاريخ', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('الحالة', style: TextStyle(fontWeight: FontWeight.w800))),
                        DataColumn(label: Text('التحقق والإجراء', style: TextStyle(fontWeight: FontWeight.w800))),
                      ],
                      rows: state.topUpRequests.map((t) {
                        return DataRow(cells: [
                          DataCell(Text(t.customerName, style: const TextStyle(fontWeight: FontWeight.w800))),
                          DataCell(Text(t.method)),
                          DataCell(Text(formatYerAdmin(t.amount), style: const TextStyle(fontWeight: FontWeight.w800, color: AdminColors.emerald))),
                          DataCell(Text(t.date)),
                          DataCell(Text(t.status, style: const TextStyle(fontWeight: FontWeight.w700))),
                          DataCell(
                            t.status == 'معلق'
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ElevatedButton(
                                        onPressed: () => state.updateTopUpStatus(t.id, 'معتمد'),
                                        child: const Text('تأكيد واعتماد'),
                                      ),
                                      const SizedBox(width: 6),
                                      TextButton(
                                        onPressed: () => state.updateTopUpStatus(t.id, 'مرفوض'),
                                        child: const Text('رفض', style: TextStyle(color: AdminColors.danger)),
                                      ),
                                    ],
                                  )
                                : const Text('تمت المراجعة', style: TextStyle(color: AdminColors.textSecondary, fontSize: 12)),
                          ),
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
