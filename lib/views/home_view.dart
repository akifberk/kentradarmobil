import 'package:flutter/material.dart';

import '../widgets/app_scope.dart';
import '../widgets/complaint_tile.dart';
import 'admin_view.dart';
import 'complaint_form_view.dart';
import 'complaints_map_view.dart';
import 'report_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final username = controller.user?.username ?? '';

    return Scaffold(
      appBar: AppBar(
        title: const Text('KentRadar'),
        actions: [
          if (controller.isStaff)
            IconButton(
              tooltip: 'Panel',
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const AdminView())),
              icon: const Icon(Icons.admin_panel_settings),
            ),
          if (controller.isStaff)
            IconButton(
              tooltip: 'Rapor',
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const ReportView())),
              icon: const Icon(Icons.bar_chart),
            ),
          IconButton(
            tooltip: 'Çıkış',
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _ComplaintListTab(username: username),
          ComplaintsMapView(complaints: controller.complaints),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.list_alt),
            label: 'Şikayetler',
          ),
          NavigationDestination(icon: Icon(Icons.map), label: 'Harita'),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ComplaintFormView())),
        icon: const Icon(Icons.add_location_alt),
        label: const Text('Bildir'),
      ),
    );
  }
}

class _ComplaintListTab extends StatelessWidget {
  const _ComplaintListTab({required this.username});

  final String username;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);

    return RefreshIndicator(
      onRefresh: controller.loadComplaints,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            username.isEmpty ? 'Aktif şikayetler' : 'Merhaba, $username',
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(
            'Aşağıdaki kayıtları yenilemek için aşağı çekin.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 12),
          if (controller.error != null)
            Card(
              color: Colors.red.shade50,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(controller.error!),
              ),
            ),
          if (controller.loading) const LinearProgressIndicator(),
          for (final complaint in controller.complaints)
            ComplaintTile(complaint: complaint),
          if (!controller.loading && controller.complaints.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 60),
              child: Center(child: Text('Henüz şikayet yok.')),
            ),
        ],
      ),
    );
  }
}
