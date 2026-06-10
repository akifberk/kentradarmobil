import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/complaint.dart';
import '../widgets/complaint_tile.dart';

class ComplaintsMapView extends StatelessWidget {
  const ComplaintsMapView({super.key, required this.complaints});

  final List<Complaint> complaints;

  @override
  Widget build(BuildContext context) {
    final mappedComplaints = complaints.where(_hasUsableCoordinate).toList();
    final center = _centerOf(mappedComplaints);

    return Stack(
      children: [
        FlutterMap(
          options: MapOptions(
            initialCenter: center,
            initialZoom: mappedComplaints.length > 1 ? 11 : 14,
            minZoom: 3,
            maxZoom: 18,
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'tr.com.mehmetakifberk.kentradar',
            ),
            MarkerLayer(
              markers: [
                for (final complaint in mappedComplaints)
                  Marker(
                    point: LatLng(complaint.latitude, complaint.longitude),
                    width: 48,
                    height: 48,
                    child: _ComplaintMarker(
                      complaint: complaint,
                      onTap: () => _showComplaint(context, complaint),
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (mappedComplaints.isEmpty)
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Material(
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                elevation: 3,
                child: const Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Haritada gösterilecek koordinatlı şikayet yok.'),
                ),
              ),
            ),
          ),
      ],
    );
  }

  bool _hasUsableCoordinate(Complaint complaint) {
    return complaint.latitude >= -90 &&
        complaint.latitude <= 90 &&
        complaint.longitude >= -180 &&
        complaint.longitude <= 180 &&
        (complaint.latitude != 0 || complaint.longitude != 0);
  }

  LatLng _centerOf(List<Complaint> complaints) {
    if (complaints.isEmpty) {
      return const LatLng(39.0, 35.0);
    }
    final latitude =
        complaints.map((item) => item.latitude).reduce((a, b) => a + b) /
        complaints.length;
    final longitude =
        complaints.map((item) => item.longitude).reduce((a, b) => a + b) /
        complaints.length;
    return LatLng(latitude, longitude);
  }

  void _showComplaint(BuildContext context, Complaint complaint) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: ComplaintTile(complaint: complaint),
        ),
      ),
    );
  }
}

class _ComplaintMarker extends StatelessWidget {
  const _ComplaintMarker({required this.complaint, required this.onTap});

  final Complaint complaint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isResolved = complaint.status == 'resolved';
    final color = isResolved ? colorScheme.tertiary : colorScheme.primary;

    return Tooltip(
      message: complaint.title,
      child: GestureDetector(
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 8,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Icon(Icons.location_on, color: colorScheme.onPrimary),
        ),
      ),
    );
  }
}
