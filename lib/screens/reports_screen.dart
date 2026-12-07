import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/orders_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<OrdersProvider>();
    if (p.error != null) return ErrorState(message: p.error!, onRetry: p.retry);
    if (p.loading) return const LoadingView(message: 'Calculating sales...');

    final now = DateTime.now();
    final today0 = startOfDay(now);
    final week0 = today0.subtract(const Duration(days: 6));
    final month0 = DateTime(now.year, now.month, 1);

    final today = p.statsSince(today0);
    final week = p.statsSince(week0);
    final month = p.statsSince(month0);

    final days = [for (var i = 6; i >= 0; i--) today0.subtract(Duration(days: i))];
    final daily = [for (final d in days) p.salesOnDay(d)];
    final maxDaily = daily.fold<int>(0, (m, v) => v > m ? v : m);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF3A2D08), Color(0xFF1A1405)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            border: Border.all(color: AppColors.gold.withAlpha(120)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total completed orders (this month)',
                        style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text('${month.delivered}',
                        style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: AppColors.gold)),
                  ],
                ),
              ),
              const Icon(Icons.verified_outlined, size: 44, color: AppColors.gold),
            ],
          ),
        ),
        const SizedBox(height: 14),
        _periodCard('Today', formatDate(now), today, Icons.today),
        _periodCard('Last 7 days', '${formatDate(week0)} - ${formatDate(now)}', week, Icons.date_range),
        _periodCard('This month', formatDate(month0).substring(3), month, Icons.calendar_month),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sales - last 7 days', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              SizedBox(
                height: 170,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < days.length; i++)
                      Expanded(child: _bar(days[i], daily[i], maxDaily, i == days.length - 1)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const Text('Sales are calculated from Delivered orders only. Rejected and unfinished orders are not counted.',
            textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.4)),
      ],
    );
  }

  Widget _periodCard(String title, String subtitle, PeriodStats s, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.gold.withAlpha(35), borderRadius: BorderRadius.circular(14)),
            child: Icon(icon, color: AppColors.gold),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 4),
                Text('${s.delivered} delivered • ${s.orders} total orders',
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(formatPrice(s.sales),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.gold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bar(DateTime day, int value, int max, bool isToday) {
    const maxHeight = 110.0;
    final h = max == 0 ? 4.0 : (value / max * maxHeight).clamp(4.0, maxHeight);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(value == 0 ? '' : compactNumber(value),
              style: const TextStyle(fontSize: 10.5, color: AppColors.muted, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: h),
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeOutCubic,
            builder: (context, v, _) => Container(
              height: v,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: value == 0 ? AppColors.border : (isToday ? AppColors.gold : AppColors.gold.withAlpha(150)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(formatDay(day),
              style: TextStyle(
                  fontSize: 11,
                  fontWeight: isToday ? FontWeight.w900 : FontWeight.w500,
                  color: isToday ? AppColors.gold : AppColors.muted)),
        ],
      ),
    );
  }
}
