cat << 'EOF' > app/src/main/java/com/olivia/audioengine/AudioEngineService.kt
package com.olivia.audioengine
import android.Manifest
import android.app.*
import android.content.Intent
import android.content.pm.PackageManager
import android.media.*
import android.media.audiofx.*
import android.os.*
import androidx.core.content.ContextCompat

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
        startForeground(101, Notification.Builder(this, "olivia_ch")
            .setContentTitle("OLIVIA Pro Audio Engine").setContentText("Global Audio DSP (Session 0) Aktif")
            .setSmallIcon(android.R.drawable.ic_media_play).build())
        OliviaDspManager.init()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (micActive && (thread == null || thread?.isAlive == false)) startMic()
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
                        for (i in 0 until r) buf[i] = (buf[i] * micGain).toInt().coerceIn(-32768, 32767).toShort()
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
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/AudioEngineService.kt
package com.olivia.audioengine
import android.Manifest
import android.app.*
import android.content.Intent
import android.content.pm.PackageManager
import android.media.*
import android.media.audiofx.*
import android.os.*
import androidx.core.content.ContextCompat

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
        startForeground(101, Notification.Builder(this, "olivia_ch")
            .setContentTitle("OLIVIA Pro Audio Engine").setContentText("Global Audio DSP (Session 0) Aktif")
            .setSmallIcon(android.R.drawable.ic_media_play).build())
        OliviaDspManager.init()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (micActive && (thread == null || thread?.isAlive == false)) startMic()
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
                        for (i in 0 until r) buf[i] = (buf[i] * micGain).toInt().coerceIn(-32768, 32767).toShort()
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
