package com.godot.game

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.view.View

import androidx.activity.ComponentActivity
import androidx.activity.result.ActivityResultLauncher

import androidx.health.connect.client.HealthConnectClient
import androidx.health.connect.client.PermissionController
import androidx.health.connect.client.permission.HealthPermission
import androidx.health.connect.client.records.StepsRecord
import androidx.health.connect.client.request.ReadRecordsRequest
import androidx.health.connect.client.time.TimeRangeFilter

import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch

import org.godotengine.godot.Godot
import org.godotengine.godot.plugin.GodotPlugin
import org.godotengine.godot.plugin.UsedByGodot

import java.time.Instant
import java.time.LocalDate
import java.time.ZoneId


class HealthConnectPlugin(godot: Godot) : GodotPlugin(godot) {

    @Volatile
    private var todayStepsReady: Boolean = false

    @Volatile
    private var lastError: String = ""

    // Health Connect permissions

    private val permissions = setOf(
        HealthPermission.getReadPermission(StepsRecord::class)
    )


    // Health Connect client

    private val healthConnectClient: HealthConnectClient by lazy {
        HealthConnectClient.getOrCreate(activity!!)
    }


    // Stored values

    @Volatile
    private var todaySteps: Long = 0

    @Volatile
    private var stepPermissionGranted: Boolean = false


    // Permission launcher

    private var permissionLauncher:
        ActivityResultLauncher<Set<String>>? = null


    // Godot plugin name

    override fun getPluginName(): String {
        return "HealthConnect"
    }


    // Initialize Android permission launcher

    override fun onMainCreate(activity: Activity?): View? {

        if (activity is ComponentActivity) {

            permissionLauncher =
                activity.registerForActivityResult(
                    PermissionController
                        .createRequestPermissionResultContract()
                ) { grantedPermissions ->

                    stepPermissionGranted =
                        grantedPermissions.containsAll(permissions)
                }
        }

        return super.onMainCreate(activity)
    }


    // Check Health Connect permission

    @UsedByGodot
    fun updatePermissionStatus() {

        CoroutineScope(Dispatchers.IO).launch {

            try {

                val act = activity
                    ?: throw IllegalStateException("activity is null")

                if (HealthConnectClient.getSdkStatus(act) !=
                    HealthConnectClient.SDK_AVAILABLE) {
                    stepPermissionGranted = false
                    return@launch
                }

                // getGrantedPermissions() is not available in alpha11, so read the last
                // minute of steps instead. A missing permission throws SecurityException.
                val now = Instant.now()

                healthConnectClient.readRecords(
                    ReadRecordsRequest(
                        recordType = StepsRecord::class,
                        timeRangeFilter = TimeRangeFilter.between(
                            now.minusSeconds(60),
                            now
                        ),
                        pageSize = 1
                    )
                )

                stepPermissionGranted = true

            } catch (e: SecurityException) {

                stepPermissionGranted = false

            } catch (e: Exception) {

                lastError = "${e.javaClass.simpleName}: ${e.message}"
                e.printStackTrace()
            }
        }
    }


    // Health Connect availability
    // 1 = not installed/supported, 2 = needs install/update, 3 = available

    @UsedByGodot
    fun getSdkStatusCode(): Int {
        val act = activity ?: return -1
        return HealthConnectClient.getSdkStatus(act)
    }


    // Opens the Play Store page to install/update Health Connect (Android 13 and below).
    @UsedByGodot
    fun openHealthConnectInstall() {
        activity?.runOnUiThread {
            try {
                val uri = Uri.parse(
                    "market://details?id=com.google.android.apps.healthdata" +
                    "&url=healthconnect%3A%2F%2Fonboarding"
                )
                activity?.startActivity(
                    Intent(Intent.ACTION_VIEW).apply {
                        setPackage("com.android.vending")
                        data = uri
                        putExtra("overlay", true)
                        putExtra("callerId", activity?.packageName)
                    }
                )
            } catch (e: Exception) {
                lastError = "${e.javaClass.simpleName}: ${e.message}"
            }
        }
    }


    @UsedByGodot
    fun hasStepPermission(): Boolean {
        return stepPermissionGranted
    }


    @UsedByGodot
    fun isPermissionLauncherReady(): Boolean {
        return permissionLauncher != null
    }


    // Request Health Connect permission

    @UsedByGodot
    fun requestStepPermission() {

        activity?.runOnUiThread {

            val act = activity
            if (act == null) {
                lastError = "requestStepPermission: activity is null"
                return@runOnUiThread
            }

            val status = HealthConnectClient.getSdkStatus(act)
            if (status != HealthConnectClient.SDK_AVAILABLE) {
                lastError = "Health Connect not available, status=$status"
                return@runOnUiThread
            }

            val launcher = permissionLauncher
            if (launcher == null) {
                lastError = "Permission launcher is not ready"
                return@runOnUiThread
            }

            try {
                launcher.launch(permissions)
            } catch (e: Exception) {
                lastError = "${e.javaClass.simpleName}: ${e.message}"
                e.printStackTrace()
            }
        }
    }


    // Read today's total step count

    @UsedByGodot
    fun updateTodaySteps() {

        todayStepsReady = false
        lastError = ""

        CoroutineScope(Dispatchers.IO).launch {

            try {

                val act = activity
                    ?: throw IllegalStateException("activity is null")

                val status = HealthConnectClient.getSdkStatus(act)
                if (status != HealthConnectClient.SDK_AVAILABLE) {
                    throw IllegalStateException(
                        "Health Connect not available, status=$status"
                    )
                }

                val zone = ZoneId.systemDefault()

                val dayStart = LocalDate.now()
                    .atStartOfDay(zone)
                    .toInstant()

                val now = Instant.now()

                var total = 0L
                var pageToken: String? = null

                do {
                    val response = healthConnectClient.readRecords(
                        ReadRecordsRequest(
                            recordType = StepsRecord::class,
                            timeRangeFilter = TimeRangeFilter.between(
                                dayStart,
                                now
                            ),
                            pageToken = pageToken
                        )
                    )

                    for (record in response.records) {
                        // A record that started before midnight only counts its share from today.
                        val start = record.startTime
                        val end = record.endTime

                        if (start >= dayStart) {
                            total += record.count
                        } else {
                            val totalMs = (end.toEpochMilli() - start.toEpochMilli())
                                .coerceAtLeast(1L)
                            val todayMs = (end.toEpochMilli() - dayStart.toEpochMilli())
                                .coerceAtLeast(0L)
                            total += record.count * todayMs / totalMs
                        }
                    }

                    pageToken = response.pageToken
                } while (pageToken != null)

                todaySteps = total
                todayStepsReady = true

            } catch (e: Exception) {

                lastError = "${e.javaClass.simpleName}: ${e.message}"
                e.printStackTrace()
            }
        }
    }


    @UsedByGodot
    fun isTodayStepsReady(): Boolean {
        return todayStepsReady
    }


    @UsedByGodot
    fun getLastError(): String {
        return lastError
    }


    @UsedByGodot
    fun getTodaySteps(): Long {
        return todaySteps
    }
}