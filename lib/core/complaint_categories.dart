import 'package:flutter/material.dart';

class ComplaintCategory {
  const ComplaintCategory({required this.value, required this.label});

  final String value;
  final String label;
}

const complaintCategories = <ComplaintCategory>[
  ComplaintCategory(value: 'road', label: 'Yol / kaldırım'),
  ComplaintCategory(value: 'water', label: 'Su / kanalizasyon'),
  ComplaintCategory(value: 'lighting', label: 'Aydınlatma'),
  ComplaintCategory(value: 'waste', label: 'Çöp / temizlik'),
  ComplaintCategory(value: 'park', label: 'Park / yeşil alan'),
  ComplaintCategory(value: 'other', label: 'Diğer'),
];

List<DropdownMenuItem<String>> complaintCategoryMenuItems({bool includeAll = false}) {
  return [
    if (includeAll) const DropdownMenuItem(value: '', child: Text('Tüm kategoriler')),
    ...complaintCategories.map((c) => DropdownMenuItem(value: c.value, child: Text(c.label))),
  ];
}
