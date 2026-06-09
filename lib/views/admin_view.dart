import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/complaint_tile.dart';
import 'users_admin_view.dart';

class AdminView extends StatefulWidget {
  const AdminView({super.key});

  @override
  State<AdminView> createState() => _AdminViewState();
}

class _AdminViewState extends State<AdminView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final controller = AppScope.of(context);
      if (!controller.isStaff) {
        Navigator.of(context).pop();
        return;
      }
      controller.loadPanel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final stats = controller.stats;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yönetim Paneli'),
        actions: [
          IconButton(
            tooltip: 'Kullanıcı yönetimi',
            onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const UsersAdminView())),
            icon: const Icon(Icons.group),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (controller.loading) const LinearProgressIndicator(),
          if (controller.error != null)
            Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(controller.error!))),
          if (stats != null) ...[
            GridView.count(
              crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              children: [
                _MetricCard(label: 'Toplam şikayet', value: stats.totalComplaints, icon: Icons.list_alt),
                _MetricCard(label: 'Açık', value: stats.openComplaints, icon: Icons.warning_amber),
                _MetricCard(label: 'Çözülen', value: stats.resolvedComplaints, icon: Icons.check_circle),
                _MetricCard(label: 'Kullanıcı', value: stats.userCount, icon: Icons.people),
              ],
            ),
            const SizedBox(height: 16),
            if (stats.categoryChart.labels.isNotEmpty) ...[
              Text('Kategori dağılımı', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [
                      for (var i = 0; i < stats.categoryChart.labels.length; i++)
                        _CategoryBar(
                          label: stats.categoryChart.labels[i],
                          value: stats.categoryChart.data[i],
                          max: stats.categoryChart.data.reduce((a, b) => a > b ? a : b),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text('Son şikayetler', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            for (final complaint in stats.latestComplaints) ComplaintTile(complaint: complaint),
          ],
          const SizedBox(height: 16),
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Kritik eşik: açık şikayet sayısı 5 ve üzerine çıkarsa cihaz bildirimi gönderilir.'),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.label, required this.value, required this.icon});

  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 12),
            Text(value.toString(), style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900)),
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}

class _CategoryBar extends StatelessWidget {
  const _CategoryBar({required this.label, required this.value, required this.max});

  final String label;
  final int value;
  final int max;

  @override
  Widget build(BuildContext context) {
    final ratio = max == 0 ? 0.0 : value / max;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label ($value)'),
          const SizedBox(height: 4),
          LinearProgressIndicator(value: ratio, minHeight: 8, borderRadius: BorderRadius.circular(4)),
        ],
      ),
    );
  }
}
