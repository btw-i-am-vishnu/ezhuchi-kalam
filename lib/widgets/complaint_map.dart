import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/complaint.dart';

class ComplaintMap extends StatelessWidget {
  const ComplaintMap(
      {super.key,
      required this.complaints,
      this.onTap,
      this.picker = false,
      this.selected,
      this.onSelected});
  final List<Complaint> complaints;
  final void Function(Complaint)? onTap;
  final bool picker;
  final LatLng? selected;
  final ValueChanged<LatLng>? onSelected;
  @override
  Widget build(BuildContext context) => FlutterMap(
          options: MapOptions(
              initialCenter: selected ??
                  (complaints.isEmpty
                      ? const LatLng(12.9716, 77.5946)
                      : complaints.first.point),
              initialZoom: 13,
              onTap: picker ? (_, p) => onSelected?.call(p) : null),
          children: [
            TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'org.niral.smart_public_complaints'),
            MarkerLayer(markers: [
              ...complaints.map((c) => Marker(
                  point: c.point,
                  width: 38,
                  height: 38,
                  child: GestureDetector(
                      onTap: onTap == null ? null : () => onTap!(c),
                      child: Icon(Icons.location_pin,
                          color: c.priority == 'High'
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.secondary,
                          size: 36)))),
              if (selected != null)
                Marker(
                    point: selected!,
                    width: 42,
                    height: 42,
                    child: Icon(Icons.place,
                        color: Theme.of(context).colorScheme.error, size: 40))
            ]),
            ExpandableAttributionLayer(
              expandedBuilder: _openStreetMapAttribution,
            ),
          ]);

  Widget _openStreetMapAttribution(BuildContext context) =>
      const Text('© OpenStreetMap contributors');
}
