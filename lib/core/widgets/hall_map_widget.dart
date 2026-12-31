import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const _jordanCenter = LatLng(31.5, 36.0);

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
  GoogleMapController? _controller;

  Future<void> _pan(double x, double y) async {
    await _controller?.animateCamera(CameraUpdate.scrollBy(x, y));
  }

  Future<void> _zoom(bool inwards) async {
    await _controller?.animateCamera(
      inwards ? CameraUpdate.zoomIn() : CameraUpdate.zoomOut(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.position ?? _jordanCenter;
    final markers = widget.position == null
        ? <Marker>{}
        : {
            Marker(
              markerId: const MarkerId('hall_location'),
              position: widget.position!,
              draggable: widget.interactive,
              onDragEnd: widget.onPositionChanged,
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
                zoom: widget.interactive ? 8 : 14,
              ),
              markers: markers,
              onMapCreated: (controller) => _controller = controller,
              onTap: widget.interactive ? widget.onPositionChanged : null,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: false,
              mapToolbarEnabled: !widget.interactive,
              compassEnabled: true,
              scrollGesturesEnabled: true,
              zoomGesturesEnabled: true,
            ),
          ),
          if (widget.interactive) _navigationControls(),
        ],
      ),
    );
  }

  Widget _navigationControls() => PositionedDirectional(
    end: 8,
    bottom: 8,
    child: Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _directionButton(
              tooltip: 'شمال',
              icon: Icons.keyboard_arrow_up,
              onPressed: () => _pan(0, -100),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _directionButton(
                  tooltip: 'غرب',
                  icon: Icons.keyboard_arrow_left,
                  onPressed: () => _pan(-100, 0),
                ),
                _directionButton(
                  tooltip: 'شرق',
                  icon: Icons.keyboard_arrow_right,
                  onPressed: () => _pan(100, 0),
                ),
              ],
            ),
            _directionButton(
              tooltip: 'جنوب',
              icon: Icons.keyboard_arrow_down,
              onPressed: () => _pan(0, 100),
            ),
            const SizedBox(
              width: 70,
              child: Divider(height: 1, indent: 6, endIndent: 6),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _directionButton(
                  tooltip: 'تقريب',
                  icon: Icons.add,
                  onPressed: () => _zoom(true),
                ),
                _directionButton(
                  tooltip: 'إبعاد',
                  icon: Icons.remove,
                  onPressed: () => _zoom(false),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _directionButton({
    required String tooltip,
    required IconData icon,
    required VoidCallback onPressed,
  }) => SizedBox(
    width: 38,
    height: 38,
    child: IconButton(
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      iconSize: 22,
      onPressed: onPressed,
      icon: Icon(icon),
    ),
  );
}
