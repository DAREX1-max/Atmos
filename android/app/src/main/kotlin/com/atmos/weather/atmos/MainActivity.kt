package com.atmos.weather.atmos

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationListener
import android.location.LocationManager
import android.os.Build
import android.os.Bundle
import android.os.CancellationSignal
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.atomic.AtomicBoolean

class MainActivity : FlutterActivity() {
    companion object {
        private const val LOCATION_CHANNEL = "com.atmos.weather/location"
        private const val LOCATION_TIMEOUT_MS = 10_000L
        private const val FRESH_LOCATION_MAX_AGE_MS = 120_000L
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LOCATION_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getCurrentPosition" -> handleGetCurrentPosition(result)
                    "isLocationServiceEnabled" -> result.success(isLocationEnabled())
                    "openLocationSettings" -> {
                        val intent = Intent(Settings.ACTION_LOCATION_SOURCE_SETTINGS).apply {
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        startActivity(intent)
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun hasLocationPermission(): Boolean {
        val fine = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_FINE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        val coarse = ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACCESS_COARSE_LOCATION,
        ) == PackageManager.PERMISSION_GRANTED
        return fine || coarse
    }

    private fun isLocationEnabled(): Boolean {
        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
            ?: return false
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            locationManager.isLocationEnabled
        } else {
            @Suppress("DEPRECATION")
            locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER) ||
                locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)
        }
    }

    @SuppressLint("MissingPermission")
    private fun handleGetCurrentPosition(result: MethodChannel.Result) {
        if (!hasLocationPermission()) {
            result.error(
                "PERMISSION_DENIED",
                "Location permission has not been granted.",
                null,
            )
            return
        }

        val locationManager = getSystemService(Context.LOCATION_SERVICE) as? LocationManager
        if (locationManager == null) {
            result.error("UNAVAILABLE", "Location service is unavailable on this device.", null)
            return
        }

        if (!isLocationEnabled()) {
            result.error(
                "LOCATION_SERVICES_DISABLED",
                "Device location services are turned off.",
                null,
            )
            return
        }

        val freshestLastKnown = bestLastKnownLocation(locationManager)
        val now = System.currentTimeMillis()
        if (freshestLastKnown != null && (now - freshestLastKnown.time) <= FRESH_LOCATION_MAX_AGE_MS) {
            result.success(locationToMap(freshestLastKnown))
            return
        }

        val provider = selectBestProvider(locationManager)
        if (provider == null) {
            if (freshestLastKnown != null) {
                result.success(locationToMap(freshestLastKnown))
            } else {
                result.error("NO_PROVIDER", "No active location provider is available.", null)
            }
            return
        }

        val completed = AtomicBoolean(false)
        val handler = Handler(Looper.getMainLooper())

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val cancellationSignal = CancellationSignal()
            val timeoutRunnable = Runnable {
                if (completed.compareAndSet(false, true)) {
                    cancellationSignal.cancel()
                    if (freshestLastKnown != null) {
                        result.success(locationToMap(freshestLastKnown))
                    } else {
                        result.error("TIMEOUT", "Timed out while acquiring current location.", null)
                    }
                }
            }
            handler.postDelayed(timeoutRunnable, LOCATION_TIMEOUT_MS)

            locationManager.getCurrentLocation(
                provider,
                cancellationSignal,
                mainExecutor,
            ) { location ->
                if (completed.compareAndSet(false, true)) {
                    handler.removeCallbacks(timeoutRunnable)
                    val resolved = location ?: freshestLastKnown
                    if (resolved != null) {
                        result.success(locationToMap(resolved))
                    } else {
                        result.error("UNAVAILABLE", "Unable to determine device location.", null)
                    }
                }
            }
        } else {
            val listener = object : LocationListener {
                override fun onLocationChanged(location: Location) {
                    if (completed.compareAndSet(false, true)) {
                        handler.removeCallbacksAndMessages(null)
                        locationManager.removeUpdates(this)
                        result.success(locationToMap(location))
                    }
                }

                @Deprecated("Deprecated in Java")
                override fun onStatusChanged(provider: String?, status: Int, extras: Bundle?) {}
                override fun onProviderEnabled(provider: String) {}
                override fun onProviderDisabled(provider: String) {}
            }

            handler.postDelayed({
                if (completed.compareAndSet(false, true)) {
                    locationManager.removeUpdates(listener)
                    if (freshestLastKnown != null) {
                        result.success(locationToMap(freshestLastKnown))
                    } else {
                        result.error("TIMEOUT", "Timed out while acquiring current location.", null)
                    }
                }
            }, LOCATION_TIMEOUT_MS)

            @Suppress("DEPRECATION")
            locationManager.requestSingleUpdate(provider, listener, Looper.getMainLooper())
        }
    }

    @SuppressLint("MissingPermission")
    private fun bestLastKnownLocation(locationManager: LocationManager): Location? {
        val providers = buildList {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                add(LocationManager.FUSED_PROVIDER)
            }
            add(LocationManager.GPS_PROVIDER)
            add(LocationManager.NETWORK_PROVIDER)
            add(LocationManager.PASSIVE_PROVIDER)
        }
        var best: Location? = null
        for (provider in providers) {
            val candidate = runCatching {
                if (locationManager.isProviderEnabled(provider)) {
                    locationManager.getLastKnownLocation(provider)
                } else {
                    null
                }
            }.getOrNull() ?: continue

            if (best == null || candidate.time > best.time) {
                best = candidate
            }
        }
        return best
    }

    private fun selectBestProvider(locationManager: LocationManager): String? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            locationManager.isProviderEnabled(LocationManager.FUSED_PROVIDER)
        ) {
            return LocationManager.FUSED_PROVIDER
        }
        if (locationManager.isProviderEnabled(LocationManager.NETWORK_PROVIDER)) {
            return LocationManager.NETWORK_PROVIDER
        }
        if (locationManager.isProviderEnabled(LocationManager.GPS_PROVIDER)) {
            return LocationManager.GPS_PROVIDER
        }
        return null
    }

    private fun locationToMap(location: Location): Map<String, Double> = mapOf(
        "latitude" to location.latitude,
        "longitude" to location.longitude,
    )
}
