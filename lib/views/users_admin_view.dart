import 'package:flutter/material.dart';

import '../models/admin_user.dart';
import '../widgets/app_scope.dart';

class UsersAdminView extends StatefulWidget {
  const UsersAdminView({super.key});

  @override
  State<UsersAdminView> createState() => _UsersAdminViewState();
}

class _UsersAdminViewState extends State<UsersAdminView> {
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
      controller.loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Kullanıcı Yönetimi')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (controller.loading) const LinearProgressIndicator(),
          if (controller.error != null)
            Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(controller.error!))),
          for (final user in controller.adminUsers) _UserTile(user: user),
          if (!controller.loading && controller.adminUsers.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Kullanıcı bulunamadı.'))),
        ],
      ),
    );
  }
}

class _UserTile extends StatelessWidget {
  const _UserTile({required this.user});

  final AdminUser user;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(child: Text(user.username.characters.first.toUpperCase())),
        title: Text(user.username, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${user.email}\n${user.role} · ${user.isActive ? "Aktif" : "Pasif"} · ${user.dateJoined}',
          maxLines: 3,
          overflow: TextOverflow.ellipsis,
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'toggle_staff') {
              await controller.toggleUserStaff(user);
            } else if (value == 'delete') {
              final ok = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Kullanıcı sil'),
                  content: Text('${user.username} silinsin mi?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil')),
                  ],
                ),
              );
              if (ok == true) await controller.deleteUser(user.id);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(
              value: 'toggle_staff',
              child: Text(user.isStaff ? 'Yetkiyi kaldır' : 'Yetkili yap'),
            ),
            const PopupMenuItem(value: 'delete', child: Text('Sil')),
          ],
        ),
      ),
    );
  }
}
