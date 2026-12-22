cat << 'EOF' > app/src/main/java/com/olivia/audioengine/AudioEngineService.kt
package com.olivia.audioengine
import android.Manifest
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.media.*
import android.media.audiofx.*
import android.os.*
import androidx.core.content.ContextCompat
import kotlin.math.tanh

class AudioEngineService : Service() {
    companion object {
        var micActive = false
        var micGain = 1.2f
        var reverbSize = 50f
        var echoDelay = 40f
        var wetMix = 45f
        var roomPreset = 0
        private var envReverb: EnvironmentalReverb? = null
        private var presetReverb: PresetReverb? = null
        private var thread: Thread? = null

        fun updateVocalReverb() {
            try {
                envReverb?.apply {
                    decayTime = (200 + (reverbSize * 35)).toInt().coerceIn(100, 4000)
                    reverbDelay = (10 + (echoDelay * 0.9)).toInt().coerceIn(0, 100)
                    reverbLevel = (-2000 + (wetMix * 20)).toInt().coerceIn(-9000, 0).toShort()
                    roomLevel = (-1500 + (wetMix * 15)).toInt().coerceIn(-9000, 0).toShort()
                    density = if (roomPreset == 0) 1000.toShort() else 650.toShort()
                }
                presetReverb?.preset = when (roomPreset) {
                    0 -> PresetReverb.PRESET_LARGEHALL
                    1 -> PresetReverb.PRESET_LARGEROOM
                    else -> PresetReverb.PRESET_PLATE
                }
            } catch (_: Exception) {}
        }
    }

    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("olivia_ch", "OLIVIA DSP", NotificationManager.IMPORTANCE_LOW)
            )
        }
        startForeground(101, buildNotif())
        OliviaDspManager.init()
    }

    private fun buildNotif(): Notification {
        val openPi = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE)
        val togglePi = PendingIntent.getService(this, 1, Intent(this, AudioEngineService::class.java).setAction("TOGGLE_BYPASS"), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        val stopPi = PendingIntent.getService(this, 2, Intent(this, AudioEngineService::class.java).setAction("STOP_ENGINE"), PendingIntent.FLAG_IMMUTABLE)
        val statusTxt = if (OliviaDspManager.bypassed) "Status: BYPASSED (Nonaktif)" else "Status: ENGINE AKTIF (Session 0)"
        val toggleLbl = if (OliviaDspManager.bypassed) "NYALAKAN DSP" else "MATIKAN DSP"

        return Notification.Builder(this, "olivia_ch")
            .setContentTitle("OLIVIA Pro Audio Engine")
            .setContentText(statusTxt)
            .setSmallIcon(android.R.drawable.ic_media_play)
            .setContentIntent(openPi)
            .setOngoing(true)
            .addAction(Notification.Action.Builder(null, toggleLbl, togglePi).build())
            .addAction(Notification.Action.Builder(null, "KELUAR", stopPi).build())
            .build()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            "TOGGLE_BYPASS" -> {
                OliviaDspManager.setBypass(!OliviaDspManager.bypassed)
                getSystemService(NotificationManager::class.java).notify(101, buildNotif())
                return START_STICKY
            }
            "STOP_ENGINE" -> {
                micActive = false
                OliviaDspManager.release()
                stopForeground(STOP_FOREGROUND_REMOVE)
                stopSelf()
                return START_NOT_STICKY
            }
        }
        if (micActive && (thread == null || thread?.isAlive == false)) startMic()
        getSystemService(NotificationManager::class.java).notify(101, buildNotif())
        return START_STICKY
    }

    private fun startMic() {
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) != PackageManager.PERMISSION_GRANTED) return
        thread = Thread {
            val sr = 48000
            val sz = AudioRecord.getMinBufferSize(sr, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT)
            val rec = AudioRecord(MediaRecorder.AudioSource.VOICE_RECOGNITION, sr, AudioFormat.CHANNEL_IN_MONO, AudioFormat.ENCODING_PCM_16BIT, sz)
            val ply = AudioTrack.Builder()
                .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                .setAudioFormat(AudioFormat.Builder().setEncoding(AudioFormat.ENCODING_PCM_16BIT).setSampleRate(sr).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build())
                .setBufferSizeInBytes(sz).setPerformanceMode(AudioTrack.PERFORMANCE_MODE_LOW_LATENCY).build()

            try {
                envReverb = EnvironmentalReverb(1, ply.audioSessionId).apply { enabled = true }
                presetReverb = PresetReverb(1, ply.audioSessionId).apply { enabled = true }
                ply.attachAuxEffect(envReverb!!.id)
                ply.setAuxEffectSendLevel(1.0f)
                updateVocalReverb()
            } catch (_: Exception) {}

            val buf = ShortArray(sz / 2)
            try {
                rec.startRecording(); ply.play()
                while (micActive) {
                    val r = rec.read(buf, 0, buf.size)
                    if (r > 0) {
                        for (i in 0 until r) {
                            val normSample = (buf[i] / 32768.0) * micGain
                            buf[i] = (tanh(normSample) * 31000.0).toInt().toShort()
                        }
                        ply.write(buf, 0, r)
                    }
                }
            } catch (_: Exception) {} finally {
                try { envReverb?.release(); presetReverb?.release() } catch (_: Exception) {}
                try { rec.stop(); rec.release(); ply.stop(); ply.release() } catch (_: Exception) {}
            }
        }.apply { start() }
    }

    override fun onDestroy() { micActive = false; OliviaDspManager.release(); super.onDestroy() }
    override fun onBind(intent: Intent?): IBinder? = null
}
EOF
