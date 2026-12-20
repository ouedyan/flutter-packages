// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/foundation.dart' show VoidCallback, immutable, listEquals;
import 'package:flutter/material.dart' show Color, Colors;

import 'types.dart';

/// Uniquely identifies a [Polyline] among [GoogleMap] polylines.
///
/// This does not have to be globally unique, only unique among the list.
@immutable
class PolylineId extends MapsObjectId<Polyline> {
  /// Creates an immutable object representing a [PolylineId] among [GoogleMap] polylines.
  ///
  /// An [AssertionError] will be thrown if [value] is null.
  const PolylineId(super.value);
}

/// Draws a line through geographical locations on the map.
@immutable
class Polyline implements MapsObject<Polyline> {
  /// Creates an immutable object representing a line drawn through geographical locations on the map.
  const Polyline({
    required this.polylineId,
    this.consumeTapEvents = false,
    this.color = Colors.black,
    this.endCap = Cap.buttCap,
    this.geodesic = false,
    this.jointType = JointType.mitered,
    this.points = const <LatLng>[],
    this.patterns = const <PatternItem>[],
    this.startCap = Cap.buttCap,
    this.visible = true,
    this.width = 10,
    this.zIndex = 0,
    this.onTap,
    this.gradient,
    this.spans,
    this.texture,
  });

  /// Uniquely identifies a [Polyline].
  final PolylineId polylineId;

  @override
  PolylineId get mapsId => polylineId;

  /// True if the [Polyline] consumes tap events.
  ///
  /// If this is false, [onTap] callback will not be triggered.
  final bool consumeTapEvents;

  /// Line segment color in ARGB format, the same format used by Color. The default value is black (0xff000000).
  ///
  /// On platforms that support [gradient], this is not used while a
  /// [gradient] is set.
  final Color color;

  /// Indicates whether the segments of the polyline should be drawn as geodesics, as opposed to straight lines
  /// on the Mercator projection.
  ///
  /// A geodesic is the shortest path between two points on the Earth's surface.
  /// The geodesic curve is constructed assuming the Earth is a sphere
  final bool geodesic;

  /// Joint type of the polyline line segments.
  ///
  /// The joint type defines the shape to be used when joining adjacent line segments at all vertices of the
  /// polyline except the start and end vertices. See [JointType] for supported joint types. The default value is
  /// mitered.
  ///
  /// Not supported on all platforms.
  final JointType jointType;

  /// The stroke pattern for the polyline.
  ///
  /// Solid or a sequence of PatternItem objects to be repeated along the line.
  /// Available PatternItem types: Gap (defined by gap length in pixels), Dash (defined by line width and dash
  /// length in pixels) and Dot (circular, centered on the line, diameter defined by line width in pixels).
  final List<PatternItem> patterns;

  /// The vertices of the polyline to be drawn.
  ///
  /// Line segments are drawn between consecutive points. A polyline is not closed by
  /// default; to form a closed polyline, the start and end points must be the same.
  final List<LatLng> points;

  /// The cap at the start vertex of the polyline.
  ///
  /// The default start cap is ButtCap.
  ///
  /// Not supported on all platforms.
  final Cap startCap;

  /// The cap at the end vertex of the polyline.
  ///
  /// The default end cap is ButtCap.
  ///
  /// Not supported on all platforms.
  final Cap endCap;

  /// True if the polyline is visible.
  final bool visible;

  /// Width of the polyline, used to define the width of the line segment to be drawn.
  ///
  /// The width is constant and independent of the camera's zoom level.
  /// The default value is 10.
  final int width;

  /// The z-index of the polyline, used to determine relative drawing order of
  /// map overlays.
  ///
  /// Overlays are drawn in order of z-index, so that lower values means drawn
  /// earlier, and thus appearing to be closer to the surface of the Earth.
  final int zIndex;

  /// Callbacks to receive tap events for polyline placed on this map.
  final VoidCallback? onTap;

  /// The colors of a gradient drawn along the whole polyline, from its first
  /// point to its last.
  ///
  /// Must contain exactly two colors: the color at the first point, then the
  /// color at the last point. When set, the line is drawn with this gradient
  /// instead of [color].
  ///
  /// On iOS, [patterns] are not applied while a gradient is set.
  ///
  /// Only supported on Android and on iOS with the
  /// `google_maps_flutter_ios_sdk*` implementations; ignored elsewhere.
  final List<Color>? gradient;

  /// Stretches of the polyline drawn one after the other, each with its own
  /// gradient (or a single color, when [PolylineSpan.from] and
  /// [PolylineSpan.to] are the same).
  ///
  /// Each span covers [PolylineSpan.segments] of the line's segments (a
  /// segment joins two consecutive [points]), starting where the previous
  /// span ended. The last span runs to the line's end, whatever its own
  /// count; spans past the line's end are not drawn. When set and not empty,
  /// the line is drawn with these spans instead of [color] or [gradient].
  ///
  /// One polyline with several spans is joined at its vertices as a single
  /// line, unlike several polylines meeting end to end.
  ///
  /// On iOS, [patterns] are not applied while spans are set.
  ///
  /// Only supported on Android and on iOS with the
  /// `google_maps_flutter_ios_sdk*` implementations; ignored elsewhere.
  final List<PolylineSpan>? spans;

  /// An image repeated along the polyline, stretched to the line's [width].
  ///
  /// The texture is drawn over the line's [color] or [gradient], so a
  /// partially transparent image lets them show through.
  ///
  /// To create an image from assets, use [AssetMapBitmap],
  /// [AssetMapBitmap.create] or [BitmapDescriptor.asset]. To create an image
  /// from PNG data, use [BytesMapBitmap] or [BitmapDescriptor.bytes].
  ///
  /// On iOS, [patterns] are not applied while a texture is set.
  ///
  /// Only supported on Android and on iOS with the
  /// `google_maps_flutter_ios_sdk*` implementations; ignored elsewhere.
  final BitmapDescriptor? texture;

  /// Creates a new [Polyline] object whose values are the same as this instance,
  /// unless overwritten by the specified parameters.
  Polyline copyWith({
    Color? colorParam,
    bool? consumeTapEventsParam,
    Cap? endCapParam,
    bool? geodesicParam,
    JointType? jointTypeParam,
    List<PatternItem>? patternsParam,
    List<LatLng>? pointsParam,
    Cap? startCapParam,
    bool? visibleParam,
    int? widthParam,
    int? zIndexParam,
    VoidCallback? onTapParam,
    List<Color>? gradientParam,
    List<PolylineSpan>? spansParam,
    BitmapDescriptor? textureParam,
  }) {
    return Polyline(
      polylineId: polylineId,
      color: colorParam ?? color,
      consumeTapEvents: consumeTapEventsParam ?? consumeTapEvents,
      endCap: endCapParam ?? endCap,
      geodesic: geodesicParam ?? geodesic,
      jointType: jointTypeParam ?? jointType,
      patterns: patternsParam ?? patterns,
      points: pointsParam ?? points,
      startCap: startCapParam ?? startCap,
      visible: visibleParam ?? visible,
      width: widthParam ?? width,
      onTap: onTapParam ?? onTap,
      zIndex: zIndexParam ?? zIndex,
      gradient: gradientParam ?? gradient,
      spans: spansParam ?? spans,
      texture: textureParam ?? texture,
    );
  }

  /// Creates a new [Polyline] object whose values are the same as this
  /// instance.
  @override
  Polyline clone() {
    return copyWith(
      patternsParam: List<PatternItem>.of(patterns),
      pointsParam: List<LatLng>.of(points),
      gradientParam: gradient == null ? null : List<Color>.of(gradient!),
      spansParam: spans == null ? null : List<PolylineSpan>.of(spans!),
    );
  }

  /// Converts this object to something serializable in JSON.
  @override
  Object toJson() {
    final json = <String, Object>{};

    void addIfPresent(String fieldName, Object? value) {
      if (value != null) {
        json[fieldName] = value;
      }
    }

    addIfPresent('polylineId', polylineId.value);
    addIfPresent('consumeTapEvents', consumeTapEvents);
    addIfPresent('color', color.toARGB32());
    addIfPresent('endCap', endCap.toJson());
    addIfPresent('geodesic', geodesic);
    addIfPresent('jointType', jointType.value);
    addIfPresent('startCap', startCap.toJson());
    addIfPresent('visible', visible);
    addIfPresent('width', width);
    addIfPresent('zIndex', zIndex);

    json['points'] = _pointsToJson();

    json['pattern'] = _patternToJson();

    addIfPresent('gradient', gradient?.map((Color color) => color.toARGB32()).toList());
    addIfPresent('spans', spans?.map((PolylineSpan span) => span.toJson()).toList());
    addIfPresent('texture', texture?.toJson());

    return json;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is Polyline &&
        polylineId == other.polylineId &&
        consumeTapEvents == other.consumeTapEvents &&
        color == other.color &&
        geodesic == other.geodesic &&
        jointType == other.jointType &&
        listEquals(patterns, other.patterns) &&
        listEquals(points, other.points) &&
        startCap == other.startCap &&
        endCap == other.endCap &&
        visible == other.visible &&
        width == other.width &&
        zIndex == other.zIndex &&
        listEquals(gradient, other.gradient) &&
        listEquals(spans, other.spans) &&
        texture == other.texture;
  }

  @override
  int get hashCode => polylineId.hashCode;

  Object _pointsToJson() {
    final result = <Object>[];
    for (final LatLng point in points) {
      result.add(point.toJson());
    }
    return result;
  }

  Object _patternToJson() {
    final result = <Object>[];
    for (final PatternItem patternItem in patterns) {
      result.add(patternItem.toJson());
    }
    return result;
  }
}

/// A stretch of a [Polyline] drawn with its own gradient, in
/// [Polyline.spans].
@immutable
class PolylineSpan {
  /// Creates a span of [segments] segments, its color going from [from] to
  /// [to].
  ///
  /// An [AssertionError] is thrown in debug if [segments] is not positive.
  const PolylineSpan({required this.from, required this.to, required this.segments})
    : assert(segments > 0, 'A span covers at least one segment');

  /// Creates a span of [segments] segments in a single [color].
  const PolylineSpan.solid(Color color, {required int segments})
    : this(from: color, to: color, segments: segments);

  /// The color where the span starts.
  final Color from;

  /// The color where the span ends.
  final Color to;

  /// How many of the line's segments the span covers.
  final int segments;

  /// Converts this object to something serializable in JSON.
  Object toJson() => <String, Object>{
    'from': from.toARGB32(),
    'to': to.toARGB32(),
    'segments': segments,
  };

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is PolylineSpan &&
        from == other.from &&
        to == other.to &&
        segments == other.segments;
  }

  @override
  int get hashCode => Object.hash(from, to, segments);

  @override
  String toString() => 'PolylineSpan(from: $from, to: $to, segments: $segments)';
}
