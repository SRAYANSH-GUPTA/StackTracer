package com.stacktracer.stack_tracer

import android.content.Intent
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.FileInputStream
import java.util.concurrent.Executors
import java.util.zip.ZipInputStream

class MainActivity : FlutterActivity() {
    private val channelName = "com.stacktracer/app_scanner"
    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            channelName,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "scanInstalledApps" -> {
                    executor.execute {
                        try {
                            val apps = scanInstalledApps()
                            mainHandler.post { result.success(apps) }
                        } catch (error: Exception) {
                            mainHandler.post {
                                result.error(
                                    "scan_failed",
                                    error.message,
                                    null,
                                )
                            }
                        }
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }

    private fun scanInstalledApps(): List<Map<String, Any>> {
        val launcherIntent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_LAUNCHER)
        }

        val launchablePackages = packageManager.queryIntentActivities(
            launcherIntent,
            PackageManager.MATCH_ALL,
        ).map { it.activityInfo.packageName }.toSet()

        val packages = packageManager.getInstalledApplications(PackageManager.MATCH_ALL)

        return packages
            .asSequence()
            .filter { launchablePackages.contains(it.packageName) }
            .filter { it.packageName != packageName }
            .map { inspectApplication(it) }
            .sortedBy { it["name"] as String }
            .toList()
    }

    private fun inspectApplication(applicationInfo: ApplicationInfo): Map<String, Any> {
        val label = packageManager.getApplicationLabel(applicationInfo).toString()
        val installPath = applicationInfo.sourceDir ?: ""
        val signals = detectSignals(installPath)
        val icon = drawableToPng(packageManager.getApplicationIcon(applicationInfo))

        return mapOf(
            "name" to label,
            "packageName" to applicationInfo.packageName,
            "installPath" to installPath,
            "detectedSignals" to signals,
            "icon" to icon,
        )
    }

    private fun detectSignals(apkPath: String): List<String> {
        if (apkPath.isBlank()) {
            return emptyList()
        }

        val matches = linkedSetOf<String>()

        runCatching {
            ZipInputStream(FileInputStream(apkPath)).use { zipStream ->
                var entry = zipStream.nextEntry
                while (entry != null) {
                    val name = entry.name
                    when {
                        name.endsWith("libflutter.so") -> matches.add("libflutter.so")
                        name.startsWith("flutter_assets/") -> matches.add("flutter_assets/")
                        name.endsWith("libreactnativejni.so") -> matches.add("libreactnativejni.so")
                        name == "assets/index.android.bundle" -> matches.add("index.android.bundle")
                    }

                    if (matches.size == 4) {
                        break
                    }

                    zipStream.closeEntry()
                    entry = zipStream.nextEntry
                }
            }
        }

        return matches.toList()
    }

    private fun drawableToPng(drawable: Drawable): ByteArray {
        val bitmap = when (drawable) {
            is BitmapDrawable -> drawable.bitmap
            else -> {
                val width = drawable.intrinsicWidth.takeIf { it > 0 } ?: 96
                val height = drawable.intrinsicHeight.takeIf { it > 0 } ?: 96
                Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888).also { bitmap ->
                    val canvas = Canvas(bitmap)
                    drawable.setBounds(0, 0, canvas.width, canvas.height)
                    drawable.draw(canvas)
                }
            }
        }

        return ByteArrayOutputStream().use { stream ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
            stream.toByteArray()
        }
    }
}
