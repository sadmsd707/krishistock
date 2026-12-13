// Copyright (c) 2026 Shivshambhu Enterprises. All Rights Reserved.

package com.krishistock.krishistock

import com.google.firebase.pnv.FirebasePhoneNumberVerification
import com.google.firebase.pnv.FirebasePhoneNumberVerificationException
import com.google.firebase.pnv.VerificationSupportResult
import com.google.firebase.pnv.VerifiedPhoneNumberTokenResult
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val PNV_CHANNEL = "com.krishistock/pnv"
        @Volatile
        private var testSessionConfigured = false
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PNV_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" -> {
                        val testToken = call.argument<String>("testToken")
                        enableTestModeIfRequested(testToken)

                        val fpnv = FirebasePhoneNumberVerification.getInstance()
                        fpnv.getVerificationSupportInfo()
                            .addOnSuccessListener { supportResults: List<VerificationSupportResult> ->
                                val supported = supportResults.any { it.isSupported() }
                                result.success(supported)
                            }
                            .addOnFailureListener {
                                result.success(false)
                            }
                    }

                    "verifyPhoneNumber" -> {
                        val testToken = call.argument<String>("testToken")
                        enableTestModeIfRequested(testToken)

                        val fpnv = FirebasePhoneNumberVerification.getInstance()
                        fpnv.getVerifiedPhoneNumber(this@MainActivity)
                            .addOnSuccessListener { tokenResult: VerifiedPhoneNumberTokenResult ->
                                result.success(
                                    mapOf(
                                        "phoneNumber" to tokenResult.getPhoneNumber(),
                                        "token" to tokenResult.getToken(),
                                    ),
                                )
                            }
                            .addOnFailureListener { e: Exception ->
                                val code = if (e is FirebasePhoneNumberVerificationException) {
                                    "PNV_${e.errorCode}"
                                } else {
                                    "PNV_ERROR"
                                }
                                result.error(code, e.message ?: "Phone number verification failed", null)
                            }
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun enableTestModeIfRequested(testToken: String?) {
        if (testSessionConfigured || testToken.isNullOrBlank()) return
        try {
            FirebasePhoneNumberVerification.getInstance().enableTestSession(testToken)
            testSessionConfigured = true
        } catch (_: Exception) {
            testSessionConfigured = true
        }
    }
}
