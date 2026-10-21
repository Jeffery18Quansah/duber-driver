import 'dart:async';
import 'dart:convert';

import 'package:duber_client/core/constants/app_colors.dart';
import 'package:duber_client/core/theme/app_text_styles.dart';
import 'package:duber_client/core/theme/duber_radii.dart';
import 'package:duber_client/core/theme/duber_shadows.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart';

const String _mapboxAccessToken = String.fromEnvironment(
  'MAPBOX_ACCESS_TOKEN',
  defaultValue: 'pk.eyJ1IjoiamVmZmVyeXF1YW5zYWgiLCJhIjoiY212Y204ZGJiMGJsNzQ4czZ1emxmbHlnaCJ9.r5hiS8Do_gzG4-PeYNrvRw',
);

class DuberMapView extends StatefulWidget {
  const DuberMapView({
    super.key,
    this.pickupName = 'Ridge Hospital OPD Gate',
    this.destinationName = 'Accra Mall',
    this.pickupLat = 5.560014,
    this.pickupLng = -0.205744,
    this.destinationLat = 5.622241,
    this.destinationLng = -0.173322,
    this.driverLat = 5.558231,
    this.driverLng = -0.204510,
    this.showRoute = true,
    this.isEnRoute = false,
    this.isInTrip = false,
    this.onRecenter,
  });

  final String pickupName;
  final String destinationName;
  final double pickupLat;
  final double pickupLng;
  final double destinationLat;
  final double destinationLng;
  final double driverLat;
  final double driverLng;
  final bool showRoute;
  final bool isEnRoute;
  final bool isInTrip;
  final VoidCallback? onRecenter;

  @override
  State<DuberMapView> createState() => _DuberMapViewState();
}

class _DuberMapViewState extends State<DuberMapView> {
  MapboxMap? _map;
  bool _styleReady = false;
  bool _layersAdded = false;
  bool _rendering = false;

  Future<void> _onMapCreated(MapboxMap map) async {
    _map = map;
    await map.scaleBar.updateSettings(
      ScaleBarSettings(enabled: false),
    );
    await map.compass.updateSettings(
      CompassSettings(enabled: false),
    );
    await map.logo.updateSettings(
      LogoSettings(enabled: true, marginBottom: 52),
    );
    await map.attribution.updateSettings(
      AttributionSettings(enabled: true, marginBottom: 52),
    );
    await map.location.updateSettings(
      LocationComponentSettings(enabled: false),
    );
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    final map = _map;
    if (map == null) return;

    _styleReady = true;
    await _renderAnnotations();
  }

  Future<void> _renderAnnotations() async {
    if (!_styleReady || !mounted || _rendering) {
      return;
    }

    final map = _map;
    if (map == null) return;
    _rendering = true;

    try {
      const routeSourceId = 'duber-route-source';
      const markerSourceId = 'duber-marker-source';
      if (!_layersAdded) {
        await map.addSource(
          GeoJsonSource(id: routeSourceId, data: _routeGeoJson),
        );
        await map.addSource(
          GeoJsonSource(id: markerSourceId, data: _markerGeoJson),
        );
        await map.addLayer(
          LineLayer(
            id: 'duber-route-layer',
            sourceId: routeSourceId,
            lineColor: _colorValue(AppColors.duberBlue),
            lineWidth: 5,
            lineOpacityExpression: const [
              'case',
              ['get', 'visible'],
              0.9,
              0,
            ],
            slot: 'middle',
          ),
        );
        await map.addLayer(
          CircleLayer(
            id: 'duber-marker-layer',
            sourceId: markerSourceId,
            circleColorExpression: ['get', 'color'],
            circleRadiusExpression: ['get', 'radius'],
            circleStrokeColor: _colorValue(AppColors.white),
            circleStrokeWidth: 3,
            slot: 'top',
          ),
        );
        _layersAdded = true;
      } else {
        final routeSource = await map.getSource(routeSourceId) as GeoJsonSource;
        final markerSource =
            await map.getSource(markerSourceId) as GeoJsonSource;
        await routeSource.updateGeoJSON(_routeGeoJson);
        await markerSource.updateGeoJSON(_markerGeoJson);
      }
    } finally {
      _rendering = false;
    }
  }

  List<Position> get _routeCoordinates {
    final start = widget.isInTrip
        ? Position(widget.pickupLng, widget.pickupLat)
        : Position(widget.driverLng, widget.driverLat);
    final end = widget.isInTrip
        ? Position(widget.destinationLng, widget.destinationLat)
        : Position(widget.pickupLng, widget.pickupLat);
    return [start, end];
  }

  String get _routeGeoJson => jsonEncode({
        'type': 'Feature',
        'geometry': {
          'type': 'LineString',
          'coordinates':
              _routeCoordinates.map((point) => [point.lng, point.lat]).toList(),
        },
        'properties': {'visible': widget.showRoute},
      });

  String get _markerGeoJson => jsonEncode({
        'type': 'FeatureCollection',
        'features': [
          // Driver GPS accuracy aura
          _markerFeature(
            widget.driverLng,
            widget.driverLat,
            _colorValue(AppColors.limeGreen.withValues(alpha: 0.35)),
            24,
          ),
          // Driver vehicle center
          _markerFeature(
            widget.driverLng,
            widget.driverLat,
            _colorValue(AppColors.ink),
            10,
          ),
          // Pickup landmark marker (Marigold Yellow)
          _markerFeature(
            widget.pickupLng,
            widget.pickupLat,
            _colorValue(AppColors.marigoldYellow),
            12,
          ),
          // Destination marker (Mint Green)
          _markerFeature(
            widget.destinationLng,
            widget.destinationLat,
            _colorValue(AppColors.mintGreen),
            12,
          ),
        ],
      });

  Future<void> _recenter() async {
    final map = _map;
    if (map == null) return;
    await map.flyTo(
      CameraOptions(
        center: Point(
          coordinates: Position(widget.driverLng, widget.driverLat),
        ),
        zoom: 14,
      ),
      MapAnimationOptions(duration: 550),
    );
    widget.onRecenter?.call();
  }

  Future<void> _zoomBy(double amount) async {
    final map = _map;
    if (map == null) return;
    final camera = await map.getCameraState();
    await map.easeTo(
      CameraOptions(zoom: (camera.zoom + amount).clamp(2, 20)),
      MapAnimationOptions(duration: 220),
    );
  }

  Future<void> _fitRoute() async {
    final map = _map;
    if (map == null) return;
    final camera = await map.cameraForCoordinates(
      _routeCoordinates.map((point) => Point(coordinates: point)).toList(),
      MbxEdgeInsets(top: 150, left: 48, bottom: 190, right: 84),
      null,
      null,
    );
    await map.easeTo(camera, MapAnimationOptions(duration: 500));
  }

  @override
  void didUpdateWidget(covariant DuberMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_styleReady) {
      unawaited(_renderAnnotations());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_mapboxAccessToken.isEmpty) {
      return const _MapConfigurationMessage();
    }

    return Stack(
      children: [
        MapWidget(
          key: const ValueKey('duber-mapbox-map'),
          styleUri: MapboxStyles.STANDARD,
          viewport: CameraViewportState(
            center: Point(
              coordinates: Position(widget.driverLng, widget.driverLat),
            ),
            zoom: 12.5,
          ),
          onMapCreated: _onMapCreated,
          onStyleLoadedListener: _onStyleLoaded,
        ),

        // ─── Floating Route Info Chip (When route active) ─────────────────
        if (widget.showRoute)
          Positioned(
            top: MediaQuery.of(context).padding.top + 58,
            left: 16,
            right: 16,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: DuberRadii.borderPill,
                    border: Border.all(
                      color: AppColors.warmGrey300,
                      width: 1,
                    ),
                    boxShadow: DuberShadows.elevation2,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: widget.isInTrip
                              ? AppColors.googleGreen
                              : AppColors.googleYellow,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          widget.isInTrip
                              ? 'Destination: ${widget.destinationName}'
                              : 'Pickup: ${widget.pickupName}',
                          style: AppTextStyles.caption.copyWith(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: const BoxDecoration(
                          color: AppColors.blueTint,
                          borderRadius: DuberRadii.borderPill,
                        ),
                        child: Text(
                          '7 min • 2.4 km',
                          style: AppTextStyles.micro.copyWith(
                            color: AppColors.duberBlue,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

        // ─── Floating Map Legend Chip ─────────────────────────────────────
        Positioned(
          left: 16,
          bottom: widget.showRoute ? 180 : 120,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: DuberRadii.borderPill,
              border: Border.all(
                color: AppColors.warmGrey300,
                width: 1,
              ),
              boxShadow: DuberShadows.elevation1,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _LegendDot(color: AppColors.ink, label: 'Driver GPS'),
                const SizedBox(width: 8),
                const _LegendDot(
                    color: AppColors.marigoldYellow, label: 'Pickup'),
                const SizedBox(width: 8),
                const _LegendDot(
                    color: AppColors.mintGreen, label: 'Drop-off'),
              ],
            ),
          ),
        ),

        // ─── Floating Map Action Controls (Google Maps Circular FABs) ─────
        Positioned(
          right: 18,
          top: MediaQuery.of(context).padding.top +
              (widget.showRoute ? 116 : 70),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.85, end: 1),
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Column(
              children: [
                _MapControl(
                  icon: Icons.add_rounded,
                  label: 'Zoom in',
                  onTap: () => _zoomBy(1),
                ),
                _MapControl(
                  icon: Icons.remove_rounded,
                  label: 'Zoom out',
                  onTap: () => _zoomBy(-1),
                ),
                _MapControl(
                  icon: Icons.fit_screen_rounded,
                  label: 'Fit trip route',
                  onTap: _fitRoute,
                ),
                _MapControl(
                  icon: Icons.my_location_rounded,
                  label: 'Recenter map on current driver location',
                  color: AppColors.duberBlue,
                  onTap: _recenter,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MapControl extends StatefulWidget {
  const _MapControl({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.warmGrey700,
  });

  final IconData icon;
  final String label;
  final Future<void> Function() onTap;
  final Color color;

  @override
  State<_MapControl> createState() => _MapControlState();
}

class _MapControlState extends State<_MapControl> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.label,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: AnimatedScale(
          scale: _pressed ? 0.9 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOut,
          child: Material(
            color: AppColors.white,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.warmGrey300, width: 1),
            ),
            elevation: 2,
            shadowColor: const Color(0x26000000),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () {
                setState(() => _pressed = true);
                Future<void>.delayed(const Duration(milliseconds: 130), () {
                  if (mounted) setState(() => _pressed = false);
                });
                widget.onTap();
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Icon(widget.icon, size: 22, color: widget.color),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapConfigurationMessage extends StatelessWidget {
  const _MapConfigurationMessage();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.ivory,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'Mapbox is not configured. Run the app with '
            '--dart-define=MAPBOX_ACCESS_TOKEN=your_token.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
      ),
    );
  }
}

int _colorValue(Color color) {
  return color.toARGB32();
}

Map<String, dynamic> _markerFeature(
  double lng,
  double lat,
  int color,
  double radius,
) {
  return {
    'type': 'Feature',
    'geometry': {
      'type': 'Point',
      'coordinates': [lng, lat],
    },
    'properties': {
      'color': '#${color.toRadixString(16).padLeft(8, '0').substring(2)}',
      'radius': radius,
    },
  };
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.micro.copyWith(
            fontSize: 10,
            color: AppColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
