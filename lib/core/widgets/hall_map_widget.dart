import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const _ajlounCenter = LatLng(32.33326, 35.75279);

class HallMapWidget extends StatefulWidget {
  const HallMapWidget({
    this.position,
    this.onPositionChanged,
    this.interactive = false,
    super.key,
  });

  final LatLng? position;
  final ValueChanged<LatLng>? onPositionChanged;
  final bool interactive;

  @override
  State<HallMapWidget> createState() => _HallMapWidgetState();
}

class _HallMapWidgetState extends State<HallMapWidget> {
  LatLng? _cameraTarget;

  @override
  Widget build(BuildContext context) {
    final target = widget.position ?? _ajlounCenter;
    final markers = widget.interactive || widget.position == null
        ? <Marker>{}
        : {
            Marker(
              markerId: const MarkerId('hall_location'),
              position: widget.position!,
            ),
          };

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        children: [
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: target,
                zoom: widget.interactive ? 16 : 14,
              ),
              markers: markers,
              onCameraMove: (cameraPosition) {
                _cameraTarget = cameraPosition.target;
              },
              onCameraIdle: () {
                if (widget.interactive) {
                  widget.onPositionChanged?.call(_cameraTarget ?? target);
                }
              },
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              mapToolbarEnabled: !widget.interactive,
              compassEnabled: true,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,
              gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
                Factory<OneSequenceGestureRecognizer>(
                  () => EagerGestureRecognizer(),
                ),
              },
            ),
          ),
          if (widget.interactive)
            IgnorePointer(
              child: Center(
                child: Transform.translate(
                  offset: const Offset(0, -20),
                  child: const Icon(
                    Icons.location_on,
                    color: Colors.red,
                    size: 44,
                    shadows: [Shadow(color: Colors.black38, blurRadius: 4)],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
