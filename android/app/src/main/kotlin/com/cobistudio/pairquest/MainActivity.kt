package com.cobistudio.pairquest

import com.google.android.play.agesignals.AgeSignalsAccessRequest
import com.google.android.play.agesignals.AgeSignalsException
import com.google.android.play.agesignals.AgeSignalsManagerFactory
import com.google.android.play.agesignals.AgeSignalsRequest
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "memoko/age_signals")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "check" -> checkAgeSignals(result)
                    "requestAccess" -> requestAccess(result)
                    else -> result.notImplemented()
                }
            }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "memoko/install_age")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "read" -> fileResult(result) { ageAnswerFile().takeIf { it.exists() }?.readText() }
                    "write" -> fileResult(result) { ageAnswerFile().writeText(call.arguments as String) }
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * The age screen's answer (only the group name). The no-backup folder is
     * never copied by Auto Backup, so each install asks once; Google Play's
     * Families review expects a reinstalled app to show its age screen.
     */
    private fun ageAnswerFile() = File(noBackupFilesDir, "age_group")

    private fun fileResult(result: MethodChannel.Result, action: () -> Any?) {
        try {
            result.success(action().takeUnless { it is Unit })
        } catch (error: IOException) {
            result.error("io", error.message, null)
        }
    }

    /**
     * Asks Google Play for the user's age range. Only the range and the
     * significant-change approval go to Dart; the install ID stays here.
     * Errors come back as a code so Dart can fall back to its own age screen.
     */
    private fun checkAgeSignals(result: MethodChannel.Result) {
        AgeSignalsManagerFactory.create(applicationContext)
            .checkAgeSignals(AgeSignalsRequest.builder().build())
            .addOnSuccessListener { signals ->
                result.success(
                    mapOf(
                        "ageLower" to signals.ageLower(),
                        "ageUpper" to signals.ageUpper(),
                        "ageRangeSource" to signals.ageRangeSource(),
                        "significantChangeStatus" to signals.significantChangeStatus(),
                        "significantChangeApprovalDate" to signals.significantChangeApprovalDate()?.time,
                    )
                )
            }
            .addOnFailureListener { error ->
                result.success(mapOf("errorCode" to errorCode(error)))
            }
    }

    /** Opens Play's sheet that asks the user to share their age with the app. */
    private fun requestAccess(result: MethodChannel.Result) {
        AgeSignalsManagerFactory.create(applicationContext)
            .requestAgeSignalsAccess(AgeSignalsAccessRequest.builder().setActivity(this).build())
            .addOnSuccessListener { access ->
                result.success(mapOf("status" to access.ageSignalsStatus()))
            }
            .addOnFailureListener { error ->
                result.success(mapOf("errorCode" to errorCode(error)))
            }
    }

    private fun errorCode(error: Exception): Int =
        (error as? AgeSignalsException)?.errorCode ?: -1
}
