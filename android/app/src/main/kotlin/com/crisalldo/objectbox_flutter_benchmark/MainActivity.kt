package com.crisalldo.objectbox_flutter_benchmark

import android.app.ActivityManager
import android.content.Context
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.RandomAccessFile

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.objectbox_flutter_benchmark/device_info"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getRamInfo" -> {
                    try {
                        val ramInfo = getRamInfo()
                        result.success(ramInfo)
                    } catch (e: Exception) {
                        result.error("RAM_ERROR", "Failed to get RAM info: ${e.message}", null)
                    }
                }
                "getCpuModel" -> {
                    try {
                        val cpuModel = getCpuModel()
                        result.success(cpuModel)
                    } catch (e: Exception) {
                        result.error("CPU_MODEL_ERROR", "Failed to get CPU model: ${e.message}", null)
                    }
                }
                "getCpuCores" -> {
                    try {
                        val cores = getCpuCores()
                        result.success(cores)
                    } catch (e: Exception) {
                        result.error("CPU_CORES_ERROR", "Failed to get CPU cores: ${e.message}", null)
                    }
                }
                "getCpuSpeed" -> {
                    try {
                        val speed = getCpuSpeed()
                        result.success(speed)
                    } catch (e: Exception) {
                        result.error("CPU_SPEED_ERROR", "Failed to get CPU speed: ${e.message}", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    /**
     * Get RAM information from /proc/meminfo
     */
    private fun getRamInfo(): String {
        try {
            val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            val memInfo = ActivityManager.MemoryInfo()
            activityManager.getMemoryInfo(memInfo)

            val totalRamBytes = memInfo.totalMem
            val totalRamGB = totalRamBytes / (1024.0 * 1024.0 * 1024.0)

            return String.format("%.1f GB", totalRamGB)
        } catch (e: Exception) {
            // Fallback: Try reading from /proc/meminfo
            return try {
                val memInfo = File("/proc/meminfo").readText()
                val totalLine = memInfo.lines().firstOrNull { it.startsWith("MemTotal:") }
                if (totalLine != null) {
                    val totalKb = totalLine.replace("MemTotal:", "").replace("kB", "").trim().toLong()
                    val totalGB = totalKb / (1024.0 * 1024.0)
                    String.format("%.1f GB", totalGB)
                } else {
                    "Unknown"
                }
            } catch (e2: Exception) {
                "Unknown"
            }
        }
    }

    /**
     * Get CPU model from /proc/cpuinfo
     */
    private fun getCpuModel(): String {
        return try {
            val cpuInfo = File("/proc/cpuinfo").readText()

            // Try different CPU info fields
            val hardwareLine = cpuInfo.lines().firstOrNull { it.startsWith("Hardware") }
            if (hardwareLine != null) {
                val hardware = hardwareLine.split(":").getOrNull(1)?.trim()
                if (!hardware.isNullOrEmpty() && hardware != "0") {
                    return hardware
                }
            }

            // Try processor name
            val processorLine = cpuInfo.lines().firstOrNull { it.contains("Processor") }
            if (processorLine != null) {
                val processor = processorLine.split(":").getOrNull(1)?.trim()
                if (!processor.isNullOrEmpty()) {
                    return processor
                }
            }

            // Fallback to Build.HARDWARE
            Build.HARDWARE ?: "Unknown CPU"
        } catch (e: Exception) {
            Build.HARDWARE ?: "Unknown CPU"
        }
    }

    /**
     * Get number of CPU cores
     */
    private fun getCpuCores(): Int {
        return Runtime.getRuntime().availableProcessors()
    }

    /**
     * Get CPU max frequency from /sys/devices/system/cpu
     */
    private fun getCpuSpeed(): String {
        return try {
            var maxFreq = 0L

            // Check all CPU cores for max frequency
            for (i in 0 until getCpuCores()) {
                try {
                    val freqFile = File("/sys/devices/system/cpu/cpu$i/cpufreq/cpuinfo_max_freq")
                    if (freqFile.exists()) {
                        val freq = freqFile.readText().trim().toLong()
                        if (freq > maxFreq) {
                            maxFreq = freq
                        }
                    }
                } catch (e: Exception) {
                    // Continue to next core
                }
            }

            if (maxFreq > 0) {
                val ghz = maxFreq / 1_000_000.0
                String.format("%.2f GHz", ghz)
            } else {
                "Unknown"
            }
        } catch (e: Exception) {
            "Unknown"
        }
    }
}
