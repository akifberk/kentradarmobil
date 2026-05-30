import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/complaint.dart';
import '../services/api_service.dart';
import 'app_scope.dart';

class ComplaintTile extends StatelessWidget {
  const ComplaintTile({super.key, required this.complaint, this.showStaffActions = true});

  final Complaint complaint;
  final bool showStaffActions;

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    final photoUrl = complaint.resolvedPhotoUrl(ApiService.baseUrl);
    final createdLabel = _formatDate(complaint.createdAt);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photoUrl.isNotEmpty)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
              child: Image.network(
                photoUrl,
                height: 160,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ListTile(
            leading: CircleAvatar(child: Text(complaint.categoryLabel.characters.first)),
            title: Text(complaint.title, maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              '${complaint.statusLabel} · $createdLabel\n${complaint.description}',
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            trailing: showStaffActions && controller.isStaff
                ? PopupMenuButton<String>(
                    onSelected: (value) async {
                      if (value == 'delete') {
                        await controller.deleteComplaint(complaint.id);
                      } else {
                        await controller.updateStatus(complaint, value);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'open', child: Text('Açık')),
                      PopupMenuItem(value: 'in_progress', child: Text('İşlemde')),
                      PopupMenuItem(value: 'resolved', child: Text('Çözüldü')),
                      PopupMenuDivider(),
                      PopupMenuItem(value: 'delete', child: Text('Sil')),
                    ],
                  )
                : null,
          ),
        ],
      ),
    );
  }

  String _formatDate(String raw) {
    if (raw.isEmpty) return '';
    final parsed = DateTime.tryParse(raw);
    if (parsed == null) return raw;
    return DateFormat('dd.MM.yyyy HH:mm', 'tr_TR').format(parsed.toLocal());
  }
}
