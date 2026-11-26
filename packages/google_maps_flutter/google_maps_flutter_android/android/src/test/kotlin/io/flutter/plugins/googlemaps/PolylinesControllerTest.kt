// Copyright 2013 The Flutter Authors
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.
package io.flutter.plugins.googlemaps

import com.google.android.gms.internal.maps.zzar
import com.google.android.gms.maps.GoogleMap
import com.google.android.gms.maps.model.Polyline
import com.google.android.gms.maps.model.PolylineOptions
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import org.mockito.kotlin.any
import org.mockito.kotlin.argumentCaptor
import org.mockito.kotlin.mock
import org.mockito.kotlin.never
import org.mockito.kotlin.spy
import org.mockito.kotlin.times
import org.mockito.kotlin.verify
import org.mockito.kotlin.whenever

class PolylinesControllerTest {
  private val density = 2f
  private val mockGoogleMap: GoogleMap = mock()
  private val first: Polyline = spy(Polyline(mock<zzar>()))
  private val second: Polyline = spy(Polyline(mock<zzar>()))

  private fun controller(): PolylinesController {
    whenever(mockGoogleMap.addPolyline(any())).thenReturn(first, second)
    val controller = PolylinesController(mock(), mock(), density)
    controller.setGoogleMap(mockGoogleMap)
    return controller
  }

  // The Maps SDK copies a polyline's width into its spans' stroke styles only when
  // the polyline is added (PolylineOptions.writeToParcel); setWidth and setSpans
  // leave that width as it was, so a gradient line once 12 wide stayed 12 wide.
  @Test
  fun changePolylines_gradientWithAnotherWidth_isMadeAgainAtThatWidth() {
    val controller = controller()
    controller.addPolylines(listOf(polyline(width = 12, gradient = true)))

    controller.changePolylines(listOf(polyline(width = 6, gradient = true)))

    verify(first).remove()
    val options = argumentCaptor<PolylineOptions>()
    verify(mockGoogleMap, times(2)).addPolyline(options.capture())
    assertEquals(6 * density, options.secondValue.width)
    assertEquals(1, controller.polylineIdToController.size)
  }

  @Test
  fun changePolylines_plainLineGainingAGradient_isMadeAgain() {
    val controller = controller()
    controller.addPolylines(listOf(polyline(width = 6, gradient = false)))

    controller.changePolylines(listOf(polyline(width = 6, gradient = true)))

    verify(first).remove()
    val options = argumentCaptor<PolylineOptions>()
    verify(mockGoogleMap, times(2)).addPolyline(options.capture())
  }

  @Test
  fun changePolylines_gradientAtTheSameWidth_isChangedInPlace() {
    val controller = controller()
    controller.addPolylines(listOf(polyline(width = 6, gradient = true)))

    val moved = listOf(PlatformLatLng(0.0, 0.0), PlatformLatLng(2.0, 2.0))
    controller.changePolylines(listOf(polyline(width = 6, gradient = true, points = moved)))

    verify(first, never()).remove()
    verify(mockGoogleMap, times(1)).addPolyline(any())
    verify(first).points =
        moved.map { com.google.android.gms.maps.model.LatLng(it.latitude, it.longitude) }
  }

  @Test
  fun changePolylines_plainLineWithAnotherWidth_isChangedInPlace() {
    val controller = controller()
    controller.addPolylines(listOf(polyline(width = 24, gradient = false)))

    controller.changePolylines(listOf(polyline(width = 12, gradient = false)))

    verify(first, never()).remove()
    verify(mockGoogleMap, times(1)).addPolyline(any())
    verify(first).width = 12 * density
  }

  @Test
  fun changePolylines_madeAgain_keepsAnsweringTaps() {
    val controller = controller()
    whenever(first.id).thenReturn("g1")
    whenever(second.id).thenReturn("g2")
    controller.addPolylines(listOf(polyline(width = 12, gradient = true, consumesTapEvents = true)))

    controller.changePolylines(
        listOf(polyline(width = 6, gradient = true, consumesTapEvents = true)))

    assertTrue(controller.onPolylineTap("g2"))
    assertEquals(false, controller.onPolylineTap("g1"))
  }

  private fun polyline(
      width: Long,
      gradient: Boolean,
      points: List<PlatformLatLng> = listOf(PlatformLatLng(0.0, 0.0), PlatformLatLng(1.0, 1.0)),
      consumesTapEvents: Boolean = false,
  ): PlatformPolyline =
      PlatformPolyline(
          polylineId = "trail",
          consumesTapEvents = consumesTapEvents,
          color = PlatformColor(0xFF082657),
          geodesic = true,
          jointType = PlatformJointType.ROUND,
          patterns = listOf(),
          points = points,
          startCap = PlatformCap(PlatformCapType.ROUND_CAP),
          endCap = PlatformCap(PlatformCapType.ROUND_CAP),
          visible = true,
          width = width,
          zIndex = 2,
          gradient =
              if (gradient)
                  PlatformPolylineGradient(PlatformColor(0xFF082657), PlatformColor(0xFF385DC7))
              else null)
}
