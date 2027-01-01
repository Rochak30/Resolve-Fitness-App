// Switching the map provider means changing only this file and
// lib/core/map_config.dart.

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' hide Size;
import 'package:resolve/core/app_text_styles.dart';
import 'package:resolve/core/map_config.dart';
import 'package:resolve/model/completed_run.dart';
import 'package:resolve/core/app_colors.dart';
import 'package:resolve/view/run/widgets/run_route_preview.dart';

class RunMapView extends StatefulWidget {
  final CompletedRun? run;
  final int? selectedKm;
  final RoutePoint? replayPoint;
  final Color Function(RunSplit split)? colorForSplit;
  final List<RoutePoint> Function(RunSplit split)? pointsForSplit;
  final ValueChanged<int>? onSelectKm;

  final bool isLive;
  final List<RoutePoint> livePoints;

  /// Last known position before the first live fix; centres the map on
  /// the runner instead of a default location while GPS warms up.
  final RoutePoint? previewPoint;
  final bool isPaused;
  final double height;

  const RunMapView({
    super.key,
    required CompletedRun this.run,
    required this.selectedKm,
    required this.replayPoint,
    required Color Function(RunSplit split) this.colorForSplit,
    required List<RoutePoint> Function(RunSplit split) this.pointsForSplit,
    required ValueChanged<int> this.onSelectKm,
    this.height = 280,
  }) : isLive = false,
       livePoints = const [],
       previewPoint = null,
       isPaused = false;

  const RunMapView.live({
    super.key,
    required List<RoutePoint> points,
    required this.isPaused,
    this.previewPoint,
    this.height = 220,
  }) : isLive = true,
       livePoints = points,
       run = null,
       selectedKm = null,
       replayPoint = null,
       colorForSplit = null,
       pointsForSplit = null,
       onSelectKm = null;

  @override
  State<RunMapView> createState() => _RunMapViewState();
}

class _RunMapViewState extends State<RunMapView>
    with SingleTickerProviderStateMixin {
  static bool _tokenConfigured = false;
  static const Duration _livePolylineMinInterval = Duration(seconds: 2);

  late final AnimationController _revealController;
  MapboxMap? _mapboxMap;
  PolylineAnnotationManager? _polylineManager;
  CircleAnnotationManager? _circleManager;
  PointAnnotationManager? _pointManager;

  Cancelable? _polylineTapCancelable;
  Cancelable? _pointTapCancelable;
  Cancelable? _circleTapCancelable;
  StreamSubscription<MapContentGestureContext>? _panSubscription;

  // Analysis-mode state
  final Map<String, int> _polylineKmById = {};
  final Map<String, int> _markerKmById = {};
  final List<({PolylineAnnotation annotation, int km})> _polylineEntries = [];
  CircleAnnotation? _replayAnnotation;

  // Live-mode state
  final List<Position> _liveCoords = [];
  int _syncedPointCount = 0;
  PolylineAnnotation? _livePolylineAnnotation;
  CircleAnnotation? _liveRunnerAnnotation;
  DateTime? _lastPolylineUpdateAt;
  Timer? _polylineThrottleTimer;
  bool _isFollowingRunner = true;
  bool _hasCenteredLiveCamera = false;

  bool _styleLoaded = false;
  bool _useFallback = false;
  Timer? _styleTimeoutTimer;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    if (MapConfig.hasMapToken && !_tokenConfigured) {
      MapboxOptions.setAccessToken(MapConfig.mapboxAccessToken.trim());
      _tokenConfigured = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (widget.isLive || MediaQuery.of(context).disableAnimations) {
        _revealController.value = 1.0;
      } else {
        _revealController.forward(from: 0);
      }
    });

    final missingRouteForAnalysis =
        !widget.isLive && (widget.run?.route.length ?? 0) < 2;
    if (!MapConfig.hasMapToken || missingRouteForAnalysis) {
      _useFallback = true;
    } else {
      _styleTimeoutTimer = Timer(const Duration(seconds: 7), () {
        if (!mounted || _styleLoaded) return;
        setState(() => _useFallback = true);
      });
    }
  }

  @override
  void didUpdateWidget(covariant RunMapView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLive) {
      _handleLiveUpdate(oldWidget);
      return;
    }
    if (oldWidget.selectedKm != widget.selectedKm) {
      _updatePolylineHighlights();
      _flyToSelection();
    }
    if (oldWidget.replayPoint != widget.replayPoint) {
      _updateReplayMarker();
    }
  }

  @override
  void dispose() {
    _styleTimeoutTimer?.cancel();
    _polylineThrottleTimer?.cancel();
    _panSubscription?.cancel();
    _polylineTapCancelable?.cancel();
    _pointTapCancelable?.cancel();
    _circleTapCancelable?.cancel();
    _revealController.dispose();
    super.dispose();
  }

  ViewportState _initialViewport() {
    if (widget.isLive) {
      if (widget.livePoints.isNotEmpty) {
        final latest = widget.livePoints.last;
        return CameraViewportState(
          center: Point(coordinates: Position(latest.lng, latest.lat)),
          zoom: 16.5,
        );
      }
      if (widget.previewPoint != null) {
        final preview = widget.previewPoint!;
        return CameraViewportState(
          center: Point(coordinates: Position(preview.lng, preview.lat)),
          zoom: 16,
        );
      }
      return CameraViewportState(
        center: Point(coordinates: Position(85.3240, 27.7172)),
        zoom: 14,
      );
    }

    final route = widget.run?.route ?? const <RoutePoint>[];
    if (route.isEmpty) {
      return CameraViewportState(
        center: Point(coordinates: Position(85.3240, 27.7172)),
        zoom: 14,
      );
    }
    if (route.length == 1) {
      return CameraViewportState(
        center: Point(coordinates: Position(route.first.lng, route.first.lat)),
        zoom: 15,
      );
    }
    return OverviewViewportState(
      geometry: LineString(
        coordinates: route
            .map((p) => Position(p.lng, p.lat))
            .toList(growable: false),
      ),
      geometryPadding: const EdgeInsets.all(44),
      maxZoom: 16.5,
      animationDuration: Duration.zero,
    );
  }

  List<({RunSplit split, List<RoutePoint> points, Color color})>
  _buildSegments() {
    final run = widget.run;
    if (run == null || run.route.length < 2) return const [];

    if (run.splits.isEmpty) {
      return [
        (
          split: RunSplit(
            km: 1,
            distanceMeters: run.distanceMeters,
            durationSeconds: run.durationSeconds,
            paceSecPerKm: run.avgPaceSecPerKm,
            isPartial: true,
            startMeters: 0.0,
            endMeters: run.distanceMeters,
            endLat: run.route.last.lat,
            endLng: run.route.last.lng,
          ),
          points: run.route,
          color: AppColors.teal,
        ),
      ];
    }

    final List<({RunSplit split, List<RoutePoint> points, Color color})>
    segments = [];
    for (int i = 0; i < run.splits.length; i++) {
      final split = run.splits[i];
      final rawSegment =
          widget.pointsForSplit?.call(split) ?? const <RoutePoint>[];
      final List<RoutePoint> pts = [];

      if (i > 0) {
        final prevSplit = run.splits[i - 1];
        pts.add(
          RoutePoint(
            lat: prevSplit.endLat,
            lng: prevSplit.endLng,
            elapsedSeconds: 0,
            time: run.startedAt,
            cumulativeMeters: prevSplit.endMeters,
          ),
        );
      } else if (rawSegment.isEmpty) {
        pts.add(run.route.first);
      }

      pts.addAll(rawSegment);
      pts.add(
        RoutePoint(
          lat: split.endLat,
          lng: split.endLng,
          elapsedSeconds: 0,
          time: run.startedAt,
          cumulativeMeters: split.endMeters,
        ),
      );

      if (pts.length >= 2) {
        segments.add((
          split: split,
          points: pts,
          color: widget.colorForSplit?.call(split) ?? AppColors.teal,
        ));
      }
    }
    return segments;
  }

  Future<void> _onMapCreated(MapboxMap mapboxMap) async {
    _mapboxMap = mapboxMap;
  }

  Future<void> _onStyleLoaded(StyleLoadedEventData _) async {
    _styleTimeoutTimer?.cancel();
    final mapboxMap = _mapboxMap;
    if (!mounted || mapboxMap == null) return;

    setState(() => _styleLoaded = true);

    try {
      _polylineManager = await mapboxMap.annotations
          .createPolylineAnnotationManager();
      _circleManager = await mapboxMap.annotations
          .createCircleAnnotationManager();

      await _polylineManager?.setLineCap(LineCap.ROUND);
      await _polylineManager?.setLineJoin(LineJoin.ROUND);

      if (widget.isLive) {
        await _panSubscription?.cancel();
        _panSubscription = mapboxMap.gestures.pan.gestureEvents.listen((_) {
          if (!mounted) return;
          if (_isFollowingRunner) {
            setState(() => _isFollowingRunner = false);
          }
        });
        await _syncLiveAnnotations(forceFlush: true);
        await _followRunnerIfNeeded();
        if (widget.livePoints.isEmpty && widget.previewPoint != null) {
          await _centerOnPreview();
        }
        return;
      }

      _pointManager = await mapboxMap.annotations
          .createPointAnnotationManager();
      await _pointManager?.setIconAllowOverlap(true);
      await _pointManager?.setIconIgnorePlacement(true);

      _polylineTapCancelable = _polylineManager?.tapEvents(
        onTap: (annotation) {
          final km = _polylineKmById[annotation.id];
          if (km != null) widget.onSelectKm?.call(km);
        },
      );
      _pointTapCancelable = _pointManager?.tapEvents(
        onTap: (annotation) {
          final km = _markerKmById[annotation.id];
          if (km != null) widget.onSelectKm?.call(km);
        },
      );
      _circleTapCancelable = _circleManager?.tapEvents(
        onTap: (annotation) {
          final km = _markerKmById[annotation.id];
          if (km != null) widget.onSelectKm?.call(km);
        },
      );

      await _populateMapAnnotations();
      await _flyToSelection();
    } catch (_) {
      if (mounted && !_useFallback) {
        setState(() => _useFallback = true);
      }
    }
  }

  // ── Live Mode Updates ──────────────────────────────────────────────────────

  Future<void> _centerOnPreview() async {
    final mapboxMap = _mapboxMap;
    final preview = widget.previewPoint;
    if (mapboxMap == null || preview == null || !_styleLoaded || _useFallback) {
      return;
    }
    final camera = CameraOptions(
      center: Point(coordinates: Position(preview.lng, preview.lat)),
      zoom: 16,
    );
    try {
      if (MediaQuery.of(context).disableAnimations) {
        await mapboxMap.setCamera(camera);
      } else {
        await mapboxMap.easeTo(camera, MapAnimationOptions(duration: 450));
      }
    } catch (_) {}
  }

  void _handleLiveUpdate(RunMapView oldWidget) {
    if (_useFallback || !_styleLoaded) return;

    if (widget.livePoints.isEmpty &&
        widget.previewPoint != null &&
        (oldWidget.previewPoint == null ||
            oldWidget.previewPoint!.lat != widget.previewPoint!.lat ||
            oldWidget.previewPoint!.lng != widget.previewPoint!.lng)) {
      unawaited(_centerOnPreview());
      return;
    }

    if (widget.isPaused) {
      _polylineThrottleTimer?.cancel();
      _polylineThrottleTimer = null;
      return;
    }

    final pointsChanged =
        widget.livePoints.length != oldWidget.livePoints.length ||
        (widget.livePoints.isNotEmpty &&
            oldWidget.livePoints.isNotEmpty &&
            widget.livePoints.last.time != oldWidget.livePoints.last.time);
    final resumed = oldWidget.isPaused && !widget.isPaused;

    if (!pointsChanged && !resumed) return;

    if (widget.livePoints.length < _syncedPointCount) {
      unawaited(_resetLiveAnnotations());
      return;
    }

    unawaited(_syncLiveAnnotations());
    if (_isFollowingRunner && widget.livePoints.isNotEmpty) {
      unawaited(_followRunnerIfNeeded());
    }
  }

  Future<void> _resetLiveAnnotations() async {
    _polylineThrottleTimer?.cancel();
    _polylineThrottleTimer = null;
    _syncedPointCount = 0;
    _liveCoords.clear();
    _lastPolylineUpdateAt = null;
    _hasCenteredLiveCamera = false;

    if (_livePolylineAnnotation != null) {
      try {
        await _polylineManager?.delete(_livePolylineAnnotation!);
      } catch (_) {}
      _livePolylineAnnotation = null;
    }
    if (_liveRunnerAnnotation != null) {
      try {
        await _circleManager?.delete(_liveRunnerAnnotation!);
      } catch (_) {}
      _liveRunnerAnnotation = null;
    }

    if (widget.livePoints.isNotEmpty) {
      await _syncLiveAnnotations(forceFlush: true);
      await _followRunnerIfNeeded();
    }
  }

  Future<void> _syncLiveAnnotations({bool forceFlush = false}) async {
    if (!_styleLoaded || _useFallback) return;

    final points = widget.livePoints;
    if (points.isEmpty) return;

    await _updateLiveRunnerCircle(points.last);

    if (widget.isPaused && !forceFlush) return;

    if (points.length > _syncedPointCount) {
      for (int i = _syncedPointCount; i < points.length; i++) {
        _liveCoords.add(Position(points[i].lng, points[i].lat));
      }
      _syncedPointCount = points.length;
    }

    if (_liveCoords.length < 2) return;

    final now = DateTime.now();
    final elapsed = _lastPolylineUpdateAt == null
        ? _livePolylineMinInterval
        : now.difference(_lastPolylineUpdateAt!);

    if (forceFlush ||
        _livePolylineAnnotation == null ||
        elapsed >= _livePolylineMinInterval) {
      _polylineThrottleTimer?.cancel();
      _polylineThrottleTimer = null;
      await _flushLivePolyline();
    } else if (_polylineThrottleTimer == null) {
      final remaining = _livePolylineMinInterval - elapsed;
      _polylineThrottleTimer = Timer(remaining, () {
        _polylineThrottleTimer = null;
        if (!mounted || widget.isPaused || _useFallback) return;
        unawaited(_flushLivePolyline());
      });
    }
  }

  Future<void> _updateLiveRunnerCircle(RoutePoint latest) async {
    final circleMgr = _circleManager;
    if (circleMgr == null) return;

    final geom = Point(coordinates: Position(latest.lng, latest.lat));
    if (_liveRunnerAnnotation == null) {
      _liveRunnerAnnotation = await circleMgr.create(
        CircleAnnotationOptions(
          geometry: geom,
          circleColor: AppColors.dark.toARGB32(),
          circleRadius: 8.0,
          circleStrokeColor: AppColors.teal.toARGB32(),
          circleStrokeWidth: 3.0,
        ),
      );
    } else {
      _liveRunnerAnnotation!.geometry = geom;
      try {
        await circleMgr.update(_liveRunnerAnnotation!);
      } catch (_) {}
    }
  }

  Future<void> _flushLivePolyline() async {
    final polylineMgr = _polylineManager;
    if (polylineMgr == null || _liveCoords.length < 2) return;

    _lastPolylineUpdateAt = DateTime.now();
    final geom = LineString(coordinates: List<Position>.from(_liveCoords));

    if (_livePolylineAnnotation == null) {
      _livePolylineAnnotation = await polylineMgr.create(
        PolylineAnnotationOptions(
          geometry: geom,
          lineColor: AppColors.teal.toARGB32(),
          lineWidth: 5.5,
          lineOpacity: 1.0,
        ),
      );
    } else {
      _livePolylineAnnotation!.geometry = geom;
      try {
        await polylineMgr.update(_livePolylineAnnotation!);
      } catch (_) {}
    }
  }

  Future<void> _followRunnerIfNeeded({bool forceZoom = false}) async {
    final mapboxMap = _mapboxMap;
    if (mapboxMap == null ||
        !_styleLoaded ||
        _useFallback ||
        !_isFollowingRunner ||
        widget.livePoints.isEmpty) {
      return;
    }

    final latest = widget.livePoints.last;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final useInitialZoom = forceZoom || !_hasCenteredLiveCamera;
    _hasCenteredLiveCamera = true;

    final camera = CameraOptions(
      center: Point(coordinates: Position(latest.lng, latest.lat)),
      zoom: useInitialZoom ? 16.5 : null,
    );

    try {
      if (reduceMotion) {
        await mapboxMap.setCamera(camera);
      } else {
        await mapboxMap.easeTo(camera, MapAnimationOptions(duration: 450));
      }
    } catch (_) {}
  }

  void _recenterOnRunner() {
    setState(() => _isFollowingRunner = true);
    unawaited(_followRunnerIfNeeded(forceZoom: true));
  }

  // ── Analysis Mode Annotations ──────────────────────────────────────────────

  Future<void> _populateMapAnnotations() async {
    final run = widget.run;
    final polylineMgr = _polylineManager;
    final circleMgr = _circleManager;
    final pointMgr = _pointManager;
    if (run == null ||
        polylineMgr == null ||
        circleMgr == null ||
        pointMgr == null) {
      return;
    }

    final segments = _buildSegments();
    _polylineKmById.clear();
    _polylineEntries.clear();

    for (final seg in segments) {
      final isSelected = widget.selectedKm == seg.split.km;
      final opacity = (widget.selectedKm == null || isSelected) ? 1.0 : 0.45;
      final created = await polylineMgr.create(
        PolylineAnnotationOptions(
          geometry: LineString(
            coordinates: seg.points
                .map((p) => Position(p.lng, p.lat))
                .toList(growable: false),
          ),
          lineColor: seg.color.toARGB32(),
          lineWidth: isSelected ? 7.0 : 5.0,
          lineOpacity: opacity,
        ),
      );
      _polylineKmById[created.id] = seg.split.km;
      _polylineEntries.add((annotation: created, km: seg.split.km));
    }

    _markerKmById.clear();
    if (run.route.isNotEmpty) {
      await circleMgr.create(
        CircleAnnotationOptions(
          geometry: Point(
            coordinates: Position(run.route.first.lng, run.route.first.lat),
          ),
          circleColor: AppColors.teal.toARGB32(),
          circleRadius: 7.0,
          circleStrokeColor: Colors.white.toARGB32(),
          circleStrokeWidth: 2.0,
        ),
      );
    }
    if (run.route.length >= 2) {
      await circleMgr.create(
        CircleAnnotationOptions(
          geometry: Point(
            coordinates: Position(run.route.last.lng, run.route.last.lat),
          ),
          circleColor: AppColors.dark.toARGB32(),
          circleRadius: 7.0,
          circleStrokeColor: Colors.white.toARGB32(),
          circleStrokeWidth: 2.0,
        ),
      );
    }

    final fullSplits = run.splits.where((s) => !s.isPartial).toList();
    for (final split in fullSplits) {
      final color = widget.colorForSplit?.call(split) ?? AppColors.teal;
      final badgeBytes = await _renderKmBadgeBytes(split.km, color);
      final marker = await pointMgr.create(
        PointAnnotationOptions(
          geometry: Point(coordinates: Position(split.endLng, split.endLat)),
          image: badgeBytes,
          iconAnchor: IconAnchor.CENTER,
          iconSize: 0.5,
        ),
      );
      _markerKmById[marker.id] = split.km;
    }

    await _updateReplayMarker();
  }

  Future<void> _updatePolylineHighlights() async {
    final polylineMgr = _polylineManager;
    if (polylineMgr == null || _useFallback) return;

    for (final entry in _polylineEntries) {
      final isSelected = widget.selectedKm == entry.km;
      entry.annotation.lineWidth = isSelected ? 7.0 : 5.0;
      entry.annotation.lineOpacity = (widget.selectedKm == null || isSelected)
          ? 1.0
          : 0.45;
      try {
        await polylineMgr.update(entry.annotation);
      } catch (_) {}
    }
  }

  Future<void> _updateReplayMarker() async {
    final circleMgr = _circleManager;
    if (circleMgr == null || _useFallback) return;

    final point = widget.replayPoint;
    if (point == null) {
      if (_replayAnnotation != null) {
        try {
          await circleMgr.delete(_replayAnnotation!);
        } catch (_) {}
        _replayAnnotation = null;
      }
      return;
    }

    final geom = Point(coordinates: Position(point.lng, point.lat));
    if (_replayAnnotation == null) {
      _replayAnnotation = await circleMgr.create(
        CircleAnnotationOptions(
          geometry: geom,
          circleColor: AppColors.dark.toARGB32(),
          circleRadius: 7.5,
          circleStrokeColor: AppColors.teal.toARGB32(),
          circleStrokeWidth: 3.0,
        ),
      );
    } else {
      _replayAnnotation!.geometry = geom;
      try {
        await circleMgr.update(_replayAnnotation!);
      } catch (_) {}
    }
  }

  Future<void> _flyToSelection() async {
    final run = widget.run;
    final mapboxMap = _mapboxMap;
    if (run == null || mapboxMap == null || !_styleLoaded || _useFallback) {
      return;
    }

    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final selected = widget.selectedKm;

    List<RoutePoint> targetPoints = run.route;
    if (selected != null) {
      final matching = run.splits.where((s) => s.km == selected);
      if (matching.isNotEmpty) {
        final segment =
            widget.pointsForSplit?.call(matching.first) ?? const <RoutePoint>[];
        if (segment.isNotEmpty) {
          targetPoints = segment;
        }
      }
    }

    if (targetPoints.isEmpty) return;

    try {
      final CameraOptions camera;
      if (targetPoints.length == 1) {
        camera = CameraOptions(
          center: Point(
            coordinates: Position(
              targetPoints.first.lng,
              targetPoints.first.lat,
            ),
          ),
          zoom: 16.0,
        );
      } else {
        final coordinates = targetPoints
            .map((p) => Point(coordinates: Position(p.lng, p.lat)))
            .toList(growable: false);
        camera = await mapboxMap.cameraForCoordinatesPadding(
          coordinates,
          CameraOptions(),
          MbxEdgeInsets(top: 48, left: 48, bottom: 48, right: 48),
          17.0,
          null,
        );
      }

      if (reduceMotion) {
        await mapboxMap.setCamera(camera);
      } else {
        await mapboxMap.flyTo(camera, MapAnimationOptions(duration: 650));
      }
    } catch (_) {
      // Ignore camera failures if widget is disposing.
    }
  }

  Future<Uint8List> _renderKmBadgeBytes(int km, Color borderColor) async {
    const double size = 56.0;
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const center = Offset(size / 2, size / 2);

    canvas.drawCircle(center, 24, Paint()..color = Colors.white);
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    final painter = TextPainter(
      text: TextSpan(
        text: '$km',
        style: const TextStyle(
          color: AppColors.dark,
          fontSize: 22,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset((size - painter.width) / 2, (size - painter.height) / 2),
    );

    final image = await recorder.endRecording().toImage(
      size.toInt(),
      size.toInt(),
    );
    final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.isLive) {
      return _buildLiveContainer();
    }

    final segments = _buildSegments();

    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: _useFallback
          ? _buildFallbackCanvas(segments)
          : _buildAnalysisLiveMap(),
    );
  }

  Widget _buildLiveContainer() {
    if (_useFallback) {
      final caption = !MapConfig.hasMapToken
          ? 'Map unavailable'
          : 'Offline route view';
      final displayPoints = widget.livePoints.isNotEmpty
          ? widget.livePoints
          : (widget.previewPoint != null
                ? [widget.previewPoint!]
                : const <RoutePoint>[]);
      return SizedBox(
        width: double.infinity,
        height: widget.height,
        child: Stack(
          children: [
            RunRoutePreview(points: displayPoints, height: widget.height),
            _FallbackCaption(
              text: displayPoints.isEmpty ? 'Searching GPS' : caption,
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      height: widget.height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          MapWidget(
            styleUri: MapConfig.styleUri,
            viewport: _initialViewport(),
            gestureRecognizers: {
              Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer(),
              ),
            },
            onMapCreated: _onMapCreated,
            onStyleLoadedListener: _onStyleLoaded,
            onMapLoadErrorListener: (error) {
              if (error.type == MapLoadErrorType.STYLE ||
                  error.type == MapLoadErrorType.SOURCE ||
                  error.type == MapLoadErrorType.TILE) {
                _styleTimeoutTimer?.cancel();
                if (mounted && !_useFallback) {
                  setState(() => _useFallback = true);
                }
              }
            },
          ),
          if (widget.livePoints.isEmpty && widget.previewPoint == null)
            const _FallbackCaption(text: 'Searching GPS'),
          if (!_isFollowingRunner &&
              _styleLoaded &&
              widget.livePoints.isNotEmpty)
            Positioned(
              right: 12,
              bottom: 12,
              child: ElevatedButton.icon(
                onPressed: _recenterOnRunner,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  elevation: 3,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                icon: const Icon(
                  Icons.my_location_rounded,
                  size: 16,
                  color: AppColors.mint,
                ),
                label: Text(
                  'Recenter',
                  style: AppTextStyles.labelMd.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAnalysisLiveMap() {
    return FadeTransition(
      opacity: _revealController,
      child: MapWidget(
        styleUri: MapConfig.styleUri,
        viewport: _initialViewport(),
        onMapCreated: _onMapCreated,
        onStyleLoadedListener: _onStyleLoaded,
        onMapLoadErrorListener: (error) {
          if (error.type == MapLoadErrorType.STYLE ||
              error.type == MapLoadErrorType.SOURCE ||
              error.type == MapLoadErrorType.TILE) {
            _styleTimeoutTimer?.cancel();
            if (mounted && !_useFallback) {
              setState(() => _useFallback = true);
            }
          }
        },
      ),
    );
  }

  Widget _buildFallbackCanvas(
    List<({RunSplit split, List<RoutePoint> points, Color color})> segments,
  ) {
    final run = widget.run!;
    final caption = !MapConfig.hasMapToken
        ? 'Map unavailable'
        : 'Offline route view';

    if (run.route.length < 2) {
      return Stack(
        children: [
          Center(
            child: Text(
              'Not enough GPS points to display a map.',
              style: AppTextStyles.bodyMd.copyWith(color: AppColors.slate),
            ),
          ),
          _FallbackCaption(text: caption),
        ],
      );
    }

    return AnimatedBuilder(
      animation: _revealController,
      builder: (context, _) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final projector = _CanvasProjector.fromPoints(
              run.route,
              size,
              padding: 28,
            );
            final fullSplits = run.splits.where((s) => !s.isPartial).toList();

            return Stack(
              children: [
                Positioned.fill(
                  child: ColoredBox(
                    color: AppColors.background.withValues(alpha: 0.55),
                    child: CustomPaint(
                      painter: _FallbackRoutePainter(
                        segments: segments,
                        selectedKm: widget.selectedKm,
                        reveal: _revealController.value,
                        projector: projector,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left:
                      projector
                          .projectLatLng(
                            run.route.first.lat,
                            run.route.first.lng,
                          )
                          .dx -
                      11,
                  top:
                      projector
                          .projectLatLng(
                            run.route.first.lat,
                            run.route.first.lng,
                          )
                          .dy -
                      11,
                  child: const _EndpointPin(label: 'S', isStart: true),
                ),
                Positioned(
                  left:
                      projector
                          .projectLatLng(run.route.last.lat, run.route.last.lng)
                          .dx -
                      11,
                  top:
                      projector
                          .projectLatLng(run.route.last.lat, run.route.last.lng)
                          .dy -
                      11,
                  child: const _EndpointPin(label: 'F', isStart: false),
                ),
                for (final split in fullSplits)
                  Positioned(
                    left:
                        projector.projectLatLng(split.endLat, split.endLng).dx -
                        13,
                    top:
                        projector.projectLatLng(split.endLat, split.endLng).dy -
                        13,
                    child: GestureDetector(
                      onTap: () => widget.onSelectKm?.call(split.km),
                      child: _KmPin(
                        km: split.km,
                        selected: widget.selectedKm == split.km,
                        color:
                            widget.colorForSplit?.call(split) ?? AppColors.teal,
                      ),
                    ),
                  ),
                if (widget.replayPoint != null)
                  Positioned(
                    left:
                        projector
                            .projectLatLng(
                              widget.replayPoint!.lat,
                              widget.replayPoint!.lng,
                            )
                            .dx -
                        9,
                    top:
                        projector
                            .projectLatLng(
                              widget.replayPoint!.lat,
                              widget.replayPoint!.lng,
                            )
                            .dy -
                        9,
                    child: const _ReplayDot(),
                  ),
                _FallbackCaption(text: caption),
              ],
            );
          },
        );
      },
    );
  }
}

class _FallbackCaption extends StatelessWidget {
  final String text;

  const _FallbackCaption({required this.text});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: 10,
      top: 10,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(
          text,
          style: AppTextStyles.labelSm.copyWith(
            color: AppColors.slate,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _EndpointPin extends StatelessWidget {
  final String label;
  final bool isStart;

  const _EndpointPin({required this.label, required this.isStart});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isStart ? AppColors.teal : AppColors.dark,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.25),
            blurRadius: 4,
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSm.copyWith(
          color: isStart ? AppColors.dark : Colors.white,
          fontSize: 10,
        ),
      ),
    );
  }
}

class _KmPin extends StatelessWidget {
  final int km;
  final bool selected;
  final Color color;

  const _KmPin({required this.km, required this.selected, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.18 : 1.0,
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 180),
      child: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.dark : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.teal : color,
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.dark.withValues(alpha: 0.2),
              blurRadius: 4,
            ),
          ],
        ),
        child: Text(
          '$km',
          style: AppTextStyles.labelSm.copyWith(
            color: selected ? Colors.white : AppColors.dark,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class _ReplayDot extends StatelessWidget {
  const _ReplayDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        color: AppColors.dark,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.teal, width: 3),
        boxShadow: [
          BoxShadow(
            color: AppColors.dark.withValues(alpha: 0.35),
            blurRadius: 6,
          ),
        ],
      ),
    );
  }
}

class _CanvasProjector {
  final double minLat;
  final double maxLat;
  final double minLng;
  final double cosLat;
  final double scale;
  final double offsetX;
  final double offsetY;
  final double span;
  final Size size;

  const _CanvasProjector({
    required this.minLat,
    required this.maxLat,
    required this.minLng,
    required this.cosLat,
    required this.scale,
    required this.offsetX,
    required this.offsetY,
    required this.span,
    required this.size,
  });

  factory _CanvasProjector.fromPoints(
    List<RoutePoint> points,
    Size size, {
    double padding = 24,
  }) {
    double minLat = points.first.lat;
    double maxLat = points.first.lat;
    double minLng = points.first.lng;
    double maxLng = points.first.lng;

    for (final p in points.skip(1)) {
      if (p.lat < minLat) minLat = p.lat;
      if (p.lat > maxLat) maxLat = p.lat;
      if (p.lng < minLng) minLng = p.lng;
      if (p.lng > maxLng) maxLng = p.lng;
    }

    final usableW = math.max(1.0, size.width - padding * 2);
    final usableH = math.max(1.0, size.height - padding * 2);
    final midLatRad = ((minLat + maxLat) / 2.0) * math.pi / 180.0;
    final cosLat = math.cos(midLatRad).abs().clamp(0.1, 1.0);
    final rawW = (maxLng - minLng) * cosLat;
    final rawH = maxLat - minLat;
    final span = math.max(rawW, rawH);

    final double scale = span <= 1e-9
        ? 0.0
        : math.min(
            rawW > 1e-9 ? usableW / rawW : double.infinity,
            rawH > 1e-9 ? usableH / rawH : double.infinity,
          );

    final drawnW = rawW * scale;
    final drawnH = rawH * scale;

    return _CanvasProjector(
      minLat: minLat,
      maxLat: maxLat,
      minLng: minLng,
      cosLat: cosLat,
      scale: scale,
      offsetX: padding + (usableW - drawnW) / 2.0,
      offsetY: padding + (usableH - drawnH) / 2.0,
      span: span,
      size: size,
    );
  }

  Offset projectLatLng(double lat, double lng) {
    if (span <= 1e-9) {
      return Offset(size.width / 2.0, size.height / 2.0);
    }
    final x = offsetX + ((lng - minLng) * cosLat) * scale;
    final y = offsetY + (maxLat - lat) * scale;
    return Offset(x, y);
  }
}

class _FallbackRoutePainter extends CustomPainter {
  final List<({RunSplit split, List<RoutePoint> points, Color color})> segments;
  final int? selectedKm;
  final double reveal;
  final _CanvasProjector projector;

  const _FallbackRoutePainter({
    required this.segments,
    required this.selectedKm,
    required this.reveal,
    required this.projector,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (segments.isEmpty) return;

    final int totalSegments = segments.length;
    final double exactSegLimit = reveal.clamp(0.0, 1.0) * totalSegments;

    for (int i = 0; i < totalSegments; i++) {
      if (i >= exactSegLimit && reveal < 1.0) break;
      final seg = segments[i];
      final segProgress = reveal >= 1.0
          ? 1.0
          : (exactSegLimit - i).clamp(0.0, 1.0);

      final path = Path();
      final first = projector.projectLatLng(
        seg.points.first.lat,
        seg.points.first.lng,
      );
      path.moveTo(first.dx, first.dy);

      final pointLimit = math.max(
        2,
        (seg.points.length * segProgress).ceil().clamp(2, seg.points.length),
      );
      for (int pIdx = 1; pIdx < pointLimit; pIdx++) {
        final pt = projector.projectLatLng(
          seg.points[pIdx].lat,
          seg.points[pIdx].lng,
        );
        path.lineTo(pt.dx, pt.dy);
      }

      final isSelected = selectedKm == seg.split.km;
      final paint = Paint()
        ..color = selectedKm == null || isSelected
            ? seg.color
            : seg.color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = isSelected ? 6.5 : 4.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FallbackRoutePainter oldDelegate) {
    return oldDelegate.segments != segments ||
        oldDelegate.selectedKm != selectedKm ||
        oldDelegate.reveal != reveal;
  }
}
