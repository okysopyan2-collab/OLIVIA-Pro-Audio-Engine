#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaDspManager.kt
package com.olivia.audioengine
import android.media.audiofx.*
import androidx.compose.runtime.*
import kotlin.math.*

object OliviaDspManager {
    private var dp: DynamicsProcessing? = null
    private var virt: Virtualizer? = null
    private var vis: Visualizer? = null
    var bypassed by mutableStateOf(false)

    var preGainDb by mutableFloatStateOf(0f)
    var masterGainDb by mutableFloatStateOf(0f)
    var bassVal by mutableFloatStateOf(0f)
    var virtVal by mutableFloatStateOf(0f)
    var gateThresh by mutableFloatStateOf(-35f)
    var compRatio by mutableFloatStateOf(4f)
    val eq31 = mutableStateListOf(*Array(31) { 0f })
    val peqFreqs = mutableStateListOf(40f, 120f, 420f, 1200f, 3500f, 12000f)
    val peqGains = mutableStateListOf(0f, 0f, 0f, 0f, 0f, 0f)
    val peqQs = mutableStateListOf(1.5f, 1.8f, 1.8f, 2.0f, 2.2f, 1.6f)
    val dlms = mutableStateListOf(0f, 0f, 0f, 0f)
    val dlmsLim = mutableStateListOf(50f, 65f, 55f, 45f)
    val dlmsDel = mutableStateListOf(0f, 1.2f, 0.8f, 0.4f)
    val dlmsMute = mutableStateListOf(false, false, false, false)

    val spectrum = FloatArray(31) { 0f }
    var peakL = 0f
    var peakR = 0f

    val labels = arrayOf("20","25","31.5","40","50","63","80","100","125","160","200","250","315","400","500","630","800","1k","1.25k","1.6k","2k","2.5k","3.15k","4k","5k","6.3k","8k","10k","12.5k","16k","20k")
    private val freqs = floatArrayOf(22f,28f,35f,45f,56f,71f,90f,112f,140f,180f,224f,280f,355f,450f,560f,710f,900f,1120f,1400f,1800f,2240f,2800f,3550f,4500f,5600f,7100f,9000f,11200f,14000f,18000f,20000f)

    fun init() {
        release()
        try {
            val cfg = DynamicsProcessing.Config.Builder(
                DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION,
                2, true, 31, false, 0, true, 31, false
            ).build()
            dp = DynamicsProcessing(0, 0, cfg).apply {
                enabled = !bypassed
                applyAllBands()
            }
        } catch (_: Exception) {}
        try { virt = Virtualizer(0, 0).apply { enabled = !bypassed; if (strengthSupported) setStrength((virtVal * 0.7f).toInt().toShort()) } } catch (_: Exception) {}
        try {
            vis = Visualizer(0).apply {
                captureSize = Visualizer.getCaptureSizeRange()[1]
                setDataCaptureListener(object : Visualizer.OnDataCaptureListener {
                    override fun onWaveFormDataCapture(v: Visualizer?, w: ByteArray?, r: Int) {
                        w ?: return
                        var s = 0.0
                        for (b in w) { val x = (b.toInt() and 0xFF) - 128; s += x * x }
                        val lv = ((sqrt(s / w.size) / 128.0) * 2.2).toFloat().coerceIn(0f, 1f)
                        peakL = lv; peakR = (lv * 0.95f).coerceIn(0f, 1f)
                    }
                    override fun onFftDataCapture(v: Visualizer?, f: ByteArray?, r: Int) {
                        f ?: return
                        val n = f.size / 2
                        for (i in 0 until 31) {
                            val idx = ((i + 1) * (n / 34)).coerceIn(1, n - 1)
                            spectrum[i] = (hypot(f[2 * idx].toFloat(), f[2 * idx + 1].toFloat()) / 64f).coerceIn(0f, 1f)
                        }
                    }
                }, Visualizer.getMaxCaptureRate() / 2, true, true)
                enabled = true
            }
        } catch (_: Exception) {}
    }

    private fun applyAllBands() {
        try {
            // Gabungkan kenop BASS BOOST (0..1000 -> 0..6dB) dengan fader SUBWOOFER secara halus
            val knobSub = (bassVal / 1000f) * 6.0f
            val subBoost = (if (dlmsMute[0]) -40f else dlms[0].coerceIn(-60f, 15f)) + knobSub
            val lowBoost = if (dlmsMute[1]) -40f else dlms[1].coerceIn(-60f, 15f)

            // Cari dorongan positif tertinggi di seluruh spektrum untuk mencegah clipping 0dBFS
            var highestBoost = 0f
            if (subBoost > 0f) highestBoost = max(highestBoost, subBoost * 0.65f)
            if (lowBoost > 0f) highestBoost = max(highestBoost, lowBoost * 0.60f)
            for (i in 0..30) if (eq31[i] > 0f) highestBoost = max(highestBoost, eq31[i] * 0.75f)
            if (preGainDb > 0f) highestBoost += preGainDb * 0.25f

            // Zero-Clipping Master Ceiling: Pastikan sinyal puncak tidak pernah melewati +1.5dB
            val masterAtten = if (masterGainDb <= 0f) masterGainDb else (masterGainDb * 0.15f).coerceAtMost(1.8f)
            val dynamicFloor = -(highestBoost * 0.85f).coerceIn(0f, 14f) + masterAtten

            // Kurva Sub & Low Empuk & Bulat (Potong sub-rumble <30Hz, fokus 45-100Hz)
            val subCurve = floatArrayOf(-0.4f, 0.15f, 0.75f, 1.0f, 0.92f, 0.68f, 0.30f) // 20Hz..80Hz
            val lowCurve = floatArrayOf(0.80f, 1.0f, 0.78f, 0.40f, 0.10f) // 100Hz..250Hz

            for (i in 0..30) {
                val wayIdx = when { i <= 6 -> 0; i <= 11 -> 1; i <= 21 -> 2; else -> 3 }
                val wayRaw = when (wayIdx) {
                    0 -> subBoost
                    1 -> lowBoost
                    else -> if (dlmsMute[wayIdx]) -40f else dlms[wayIdx].coerceIn(-60f, 15f)
                }

                val wayShaped = when {
                    wayIdx == 0 && wayRaw > 0f -> wayRaw * subCurve[i] * 0.65f
                    wayIdx == 1 && wayRaw > 0f -> wayRaw * lowCurve[i - 7] * 0.60f
                    else -> wayRaw * 0.55f
                }

                // Bersihkan frekuensi kotak/mendengung (250Hz-400Hz) saat bass naik
                val cleanMidDip = if (i in 11..13 && highestBoost > 2f) -(highestBoost * 0.22f).coerceIn(0f, 3.5f) else 0f
                // Tambahkan kejernihan vokal & simbal (4kHz-16kHz) secara halus
                val silkTreble = if (i in 23..29 && highestBoost > 2f) (highestBoost * 0.14f).coerceIn(0f, 2.2f) else 0f

                val preDb = (eq31[i] * 0.75f).coerceIn(-15f, 10f)
                val postDb = (dynamicFloor + wayShaped + cleanMidDip + silkTreble).coerceIn(-60f, 2.0f)

                dp?.setPreEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, freqs[i], preDb))
                dp?.setPostEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, freqs[i], postDb))
            }
        } catch (_: Exception) {}
    }

    fun setPreGain(db: Float) { preGainDb = db; applyAllBands() }
    fun setMasterGain(db: Float) { masterGainDb = db; applyAllBands() }
    fun setBand(i: Int, db: Float) { eq31[i] = db; applyAllBands() }
    fun setWay(w: Int, db: Float) { if (!dlmsMute[w]) dlms[w] = db; applyAllBands() }
    fun setBass(v: Short) { bassVal = v.toFloat(); applyAllBands() }
    fun setVirt(v: Short) { virtVal = v.toFloat(); try { if (virt?.strengthSupported == true) virt?.setStrength((v * 0.7f).toInt().toShort()) } catch (_: Exception) {} }
    fun setBypass(b: Boolean) { bypassed = b; try { dp?.enabled = !b; virt?.enabled = !b } catch (_: Exception) {} }
    fun release() {
        try { vis?.release() } catch (_: Exception) {}; try { dp?.release() } catch (_: Exception) {}
        try { virt?.release() } catch (_: Exception) {}
    }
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
