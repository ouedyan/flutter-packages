// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Polyline', () {
    const kId = PolylineId('polyline');
    const kGradient = <Color>[Color(0xFF1B2A4A), Color(0xFFF5A524)];
    final kTexture = BytesMapBitmap(
      Uint8List.fromList(<int>[0, 1, 2, 3]),
      bitmapScaling: MapBitmapScaling.none,
    );

    test('defaults to no gradient and no texture', () {
      const polyline = Polyline(polylineId: kId);

      expect(polyline.gradient, isNull);
      expect(polyline.texture, isNull);
    });

    test('toJson omits gradient and texture when unset', () {
      final json = const Polyline(polylineId: kId).toJson() as Map<String, Object>;

      expect(json.containsKey('gradient'), isFalse);
      expect(json.containsKey('texture'), isFalse);
    });

    test('toJson serializes gradient and texture', () {
      final polyline = Polyline(polylineId: kId, gradient: kGradient, texture: kTexture);

      final json = polyline.toJson() as Map<String, Object>;

      expect(json['gradient'], <int>[0xFF1B2A4A, 0xFFF5A524]);
      expect(json['texture'], kTexture.toJson());
    });

    test('copyWith sets gradient and texture', () {
      const polyline = Polyline(polylineId: kId);

      final Polyline copy = polyline.copyWith(gradientParam: kGradient, textureParam: kTexture);

      expect(copy.gradient, kGradient);
      expect(copy.texture, kTexture);
    });

    test('copyWith keeps gradient and texture by default', () {
      final polyline = Polyline(polylineId: kId, gradient: kGradient, texture: kTexture);

      final Polyline copy = polyline.copyWith(widthParam: 4);

      expect(copy.gradient, kGradient);
      expect(copy.texture, kTexture);
      expect(copy.width, 4);
    });

    test('clone copies the gradient list', () {
      final gradient = List<Color>.of(kGradient);
      final polyline = Polyline(polylineId: kId, gradient: gradient, texture: kTexture);

      final Polyline clone = polyline.clone();

      expect(clone, polyline);
      expect(identical(clone.gradient, gradient), isFalse);
      expect(clone.texture, kTexture);
    });

    test('equality compares gradient values', () {
      const a = Polyline(polylineId: kId, gradient: kGradient);
      final b = Polyline(polylineId: kId, gradient: List<Color>.of(kGradient));
      const reversed = Polyline(
        polylineId: kId,
        gradient: <Color>[Color(0xFFF5A524), Color(0xFF1B2A4A)],
      );
      const none = Polyline(polylineId: kId);

      expect(a, b);
      expect(a, isNot(reversed));
      expect(a, isNot(none));
    });

    test('equality compares texture', () {
      final a = Polyline(polylineId: kId, texture: kTexture);
      final b = Polyline(polylineId: kId, texture: kTexture);
      final other = Polyline(
        polylineId: kId,
        texture: BytesMapBitmap(
          Uint8List.fromList(<int>[4, 5, 6, 7]),
          bitmapScaling: MapBitmapScaling.none,
        ),
      );
      const none = Polyline(polylineId: kId);

      expect(a, b);
      expect(a, isNot(other));
      expect(a, isNot(none));
    });
    const kSpans = <PolylineSpan>[
      PolylineSpan(from: Color(0xFF1B2A4A), to: Color(0xFFF5A524), segments: 3),
      PolylineSpan.solid(Color(0x8CF5A524), segments: 2),
    ];

    test('defaults to no spans', () {
      expect(const Polyline(polylineId: kId).spans, isNull);
    });

    test('toJson serializes spans in order', () {
      final json = const Polyline(polylineId: kId, spans: kSpans).toJson() as Map<String, Object>;

      expect(json['spans'], <Object>[
        <String, Object>{'from': 0xFF1B2A4A, 'to': 0xFFF5A524, 'segments': 3},
        <String, Object>{'from': 0x8CF5A524, 'to': 0x8CF5A524, 'segments': 2},
      ]);
      expect(
        (const Polyline(polylineId: kId).toJson() as Map<String, Object>).containsKey('spans'),
        isFalse,
      );
    });

    test('copyWith sets and keeps spans', () {
      final Polyline copy = const Polyline(polylineId: kId).copyWith(spansParam: kSpans);

      expect(copy.spans, kSpans);
      expect(copy.copyWith(widthParam: 4).spans, kSpans);
    });

    test('clone copies the spans list', () {
      final spans = List<PolylineSpan>.of(kSpans);
      final Polyline clone = Polyline(polylineId: kId, spans: spans).clone();

      expect(clone.spans, kSpans);
      expect(identical(clone.spans, spans), isFalse);
    });

    test('equality compares spans values', () {
      const a = Polyline(polylineId: kId, spans: kSpans);
      final b = Polyline(polylineId: kId, spans: List<PolylineSpan>.of(kSpans));
      final reordered = Polyline(polylineId: kId, spans: kSpans.reversed.toList());
      const longer = Polyline(
        polylineId: kId,
        spans: <PolylineSpan>[
          PolylineSpan(from: Color(0xFF1B2A4A), to: Color(0xFFF5A524), segments: 4),
          PolylineSpan.solid(Color(0x8CF5A524), segments: 2),
        ],
      );

      expect(a, b);
      expect(a, isNot(reordered));
      expect(a, isNot(longer));
      expect(a, isNot(const Polyline(polylineId: kId)));
    });

    test('a span of no segment asserts', () {
      expect(
        () => PolylineSpan(
          from: const Color(0xFF000000),
          to: const Color(0xFF000000),
          segments: int.parse('0'),
        ),
        throwsAssertionError,
      );
    });

    test('a solid span has one color at both ends', () {
      const span = PolylineSpan.solid(Color(0xFF123456), segments: 5);

      expect(span.from, const Color(0xFF123456));
      expect(span.to, const Color(0xFF123456));
      expect(span.segments, 5);
    });
  });
}
