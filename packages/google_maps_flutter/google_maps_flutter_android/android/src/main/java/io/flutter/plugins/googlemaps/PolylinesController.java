// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

package io.flutter.plugins.googlemaps;

import android.content.res.AssetManager;
import androidx.annotation.NonNull;
import androidx.annotation.VisibleForTesting;
import com.google.android.gms.maps.GoogleMap;
import com.google.android.gms.maps.model.Polyline;
import com.google.android.gms.maps.model.PolylineOptions;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

class PolylinesController {

  @VisibleForTesting final Map<String, PolylineController> polylineIdToController;
  private final Map<String, String> googleMapsPolylineIdToDartPolylineId;
  private final @NonNull MapsCallbackApi flutterApi;
  private GoogleMap googleMap;
  private final float density;
  private final AssetManager assetManager;
  private final Convert.BitmapDescriptorFactoryWrapper bitmapDescriptorFactoryWrapper;

  PolylinesController(
      @NonNull MapsCallbackApi flutterApi, AssetManager assetManager, float density) {
    this(flutterApi, assetManager, density, new Convert.BitmapDescriptorFactoryWrapper());
  }

  @VisibleForTesting
  PolylinesController(
      @NonNull MapsCallbackApi flutterApi,
      AssetManager assetManager,
      float density,
      @NonNull Convert.BitmapDescriptorFactoryWrapper bitmapDescriptorFactoryWrapper) {
    this.assetManager = assetManager;
    this.bitmapDescriptorFactoryWrapper = bitmapDescriptorFactoryWrapper;
    this.polylineIdToController = new HashMap<>();
    this.googleMapsPolylineIdToDartPolylineId = new HashMap<>();
    this.flutterApi = flutterApi;
    this.density = density;
  }

  void setGoogleMap(GoogleMap googleMap) {
    this.googleMap = googleMap;
  }

  void addPolylines(@NonNull List<PlatformPolyline> polylinesToAdd) {
    for (PlatformPolyline polylineToAdd : polylinesToAdd) {
      addPolyline(polylineToAdd);
    }
  }

  void changePolylines(@NonNull List<PlatformPolyline> polylinesToChange) {
    for (PlatformPolyline polylineToChange : polylinesToChange) {
      changePolyline(polylineToChange);
    }
  }

  void removePolylines(@NonNull List<String> polylineIdsToRemove) {
    for (String polylineId : polylineIdsToRemove) {
      final PolylineController polylineController = polylineIdToController.remove(polylineId);
      if (polylineController != null) {
        polylineController.remove();
        googleMapsPolylineIdToDartPolylineId.remove(polylineController.getGoogleMapsPolylineId());
      }
    }
  }

  boolean onPolylineTap(String googlePolylineId) {
    String polylineId = googleMapsPolylineIdToDartPolylineId.get(googlePolylineId);
    if (polylineId == null) {
      return false;
    }
    flutterApi.onPolylineTap(polylineId, ResultUtilsKt.emptyContinuation());
    PolylineController polylineController = polylineIdToController.get(polylineId);
    if (polylineController != null) {
      return polylineController.consumeTapEvents();
    }
    return false;
  }

  private void addPolyline(@NonNull PlatformPolyline polyline) {
    PolylineBuilder polylineBuilder = new PolylineBuilder(density);
    String polylineId =
        Convert.interpretPolylineOptions(
            polyline, polylineBuilder, assetManager, density, bitmapDescriptorFactoryWrapper);
    PolylineOptions options = polylineBuilder.build();
    final Polyline added = googleMap.addPolyline(options);
    PolylineController controller =
        new PolylineController(
            added,
            polylineBuilder.consumeTapEvents(),
            density,
            polyline.getWidth(),
            isStyled(polyline));
    polylineIdToController.put(polylineId, controller);
    googleMapsPolylineIdToDartPolylineId.put(added.getId(), polylineId);
  }

  private void changePolyline(@NonNull PlatformPolyline polyline) {
    String polylineId = polyline.getPolylineId();
    PolylineController polylineController = polylineIdToController.get(polylineId);
    if (polylineController == null) {
      return;
    }
    // The Maps SDK copies a polyline's width into the stroke style of each of its spans only when
    // the polyline is added (PolylineOptions), and neither Polyline.setWidth nor Polyline.setSpans
    // changes that width later: a gradient or textured line would keep the width it was made with,
    // and one given its spans after it was made would not draw them at its width. Such a polyline
    // is made again; every other change is applied in place.
    if (isStyled(polyline)
        && (!polylineController.madeStyled()
            || polylineController.madeWidth() != polyline.getWidth())) {
      removePolylines(Collections.singletonList(polylineId));
      addPolyline(polyline);
      return;
    }
    Convert.interpretPolylineOptions(
        polyline, polylineController, assetManager, density, bitmapDescriptorFactoryWrapper);
  }

  private static boolean isStyled(@NonNull PlatformPolyline polyline) {
    return polyline.getGradient() != null || polyline.getTexture() != null;
  }
}
