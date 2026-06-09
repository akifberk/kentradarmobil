import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/complaint_categories.dart';
import '../widgets/app_scope.dart';
import '../widgets/complaint_tile.dart';

class ReportView extends StatefulWidget {
  const ReportView({super.key});

  @override
  State<ReportView> createState() => _ReportViewState();
}

class _ReportViewState extends State<ReportView> {
  String _category = '';
  String _status = '';
  DateTime? _startDate;
  DateTime? _endDate;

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
      _applyFilters();
    });
  }

  String? _formatDate(DateTime? date) {
    if (date == null) return null;
    return DateFormat('yyyy-MM-dd').format(date);
  }

  Future<void> _applyFilters() async {
    await AppScope.of(context).loadReport(
      category: _category,
      status: _status,
      startDate: _formatDate(_startDate),
      endDate: _formatDate(_endDate),
    );
  }

  Future<void> _pickDate({required bool start}) async {
    final initial = start ? _startDate : _endDate;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Detaylı Rapor')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Filtreler', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('category-$_category'),
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: complaintCategoryMenuItems(includeAll: true),
                    onChanged: (value) => setState(() => _category = value ?? ''),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    key: ValueKey('status-$_status'),
                    initialValue: _status,
                    decoration: const InputDecoration(labelText: 'Durum'),
                    items: const [
                      DropdownMenuItem(value: '', child: Text('Tüm durumlar')),
                      DropdownMenuItem(value: 'open', child: Text('Açık')),
                      DropdownMenuItem(value: 'in_progress', child: Text('İşlemde')),
                      DropdownMenuItem(value: 'resolved', child: Text('Çözüldü')),
                    ],
                    onChanged: (value) => setState(() => _status = value ?? ''),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(start: true),
                          icon: const Icon(Icons.date_range),
                          label: Text(_startDate == null ? 'Başlangıç' : DateFormat('dd.MM.yyyy').format(_startDate!)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _pickDate(start: false),
                          icon: const Icon(Icons.event),
                          label: Text(_endDate == null ? 'Bitiş' : DateFormat('dd.MM.yyyy').format(_endDate!)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: _applyFilters,
                    icon: const Icon(Icons.filter_alt),
                    label: const Text('Filtrele'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (controller.loading) const LinearProgressIndicator(),
          if (controller.error != null)
            Card(color: Colors.red.shade50, child: Padding(padding: const EdgeInsets.all(12), child: Text(controller.error!))),
          if (!controller.loading)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('Toplam kayıt: ${controller.reportTotal}', style: Theme.of(context).textTheme.titleMedium),
            ),
          for (final complaint in controller.reportComplaints)
            ComplaintTile(complaint: complaint, showStaffActions: false),
          if (!controller.loading && controller.reportComplaints.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Filtreye uygun kayıt yok.'))),
        ],
      ),
    );
  }
}
