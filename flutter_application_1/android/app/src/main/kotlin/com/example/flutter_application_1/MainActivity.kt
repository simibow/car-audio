package com.example.flutter_application_1

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.example.volume"
    private lateinit var volumeReceiver: VolumeReceiver
    private val ACTION_VOLUME_CHANGED = "android.media.VOLUME_CHANGED_ACTION" // Manually defining the constant

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getMediaVolume" -> {
                    val volume = getMediaVolumePercentage()
                    result.success(volume)
                }
                "setMediaVolume" -> {
                    val percentage = call.argument<Int>("percentage") ?: 100
                    setMediaVolume(percentage)
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        flutterEngine?.dartExecutor?.binaryMessenger?.let { binaryMessenger ->
            val channel = MethodChannel(binaryMessenger, CHANNEL)
            volumeReceiver = VolumeReceiver(channel)
            val filter = IntentFilter(ACTION_VOLUME_CHANGED)
            registerReceiver(volumeReceiver, filter)
        }
    }

    override fun onDestroy() {
        super.onDestroy()
        // Unregister the volume receiver when the activity is destroyed
        unregisterReceiver(volumeReceiver)
    }

    // Function to get media volume percentage
    private fun getMediaVolumePercentage(): Int {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val currentVolume = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        return ((currentVolume / maxVolume.toFloat()) * 100).toInt()
    }

    // Function to set media volume
    private fun setMediaVolume(percentage: Int) {
        val audioManager = getSystemService(Context.AUDIO_SERVICE) as AudioManager
        val maxVolume = audioManager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        val volume = (percentage / 100.0 * maxVolume).toInt()
        audioManager.setStreamVolume(AudioManager.STREAM_MUSIC, volume, AudioManager.FLAG_SHOW_UI)
    }
}

// BroadcastReceiver to handle volume changes
class VolumeReceiver(private val channel: MethodChannel) : BroadcastReceiver() {
    private val ACTION_VOLUME_CHANGED = "android.media.VOLUME_CHANGED_ACTION"
    override fun onReceive(context: Context?, intent: Intent?) {
        if (intent != null && intent.action == ACTION_VOLUME_CHANGED) {
            val audioManager = context?.getSystemService(Context.AUDIO_SERVICE) as AudioManager
            val volume = audioManager.getStreamVolume(AudioManager.STREAM_MUSIC)
            // Send the updated volume to Flutter
            channel.invokeMethod("volumeChanged", volume)
        }
    }
}
