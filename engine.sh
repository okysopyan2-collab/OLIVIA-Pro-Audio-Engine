#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaDspManager.kt
package com.olivia.audioengine
import android.content.Context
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
                2, true, 31, false, 0, true, 31, true
            ).build()
            dp = DynamicsProcessing(0, 0, cfg).apply {
                enabled = !bypassed
                for (ch in 0..1) {
                    setLimiterByChannelIndex(ch, DynamicsProcessing.Limiter(true, true, 0, 2.0f, 65.0f, 12.0f, -1.2f, 1.5f))
                }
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
            val knobSub = (bassVal / 1000f) * 6.5f
            val subBoost = (if (dlmsMute[0]) -45f else dlms[0].coerceIn(-60f, 15f)) + knobSub
            val lowBoost = if (dlmsMute[1]) -45f else dlms[1].coerceIn(-60f, 15f)
            val masterBoost = if (masterGainDb <= 0f) masterGainDb else (masterGainDb * 0.55f).coerceAtMost(8.5f)
            val preBoost = (preGainDb * 0.35f).coerceIn(-20f, 5.0f)

            val subCurve = floatArrayOf(-0.3f, 0.25f, 0.80f, 1.0f, 0.95f, 0.72f, 0.35f)
            val lowCurve = floatArrayOf(0.85f, 1.0f, 0.80f, 0.45f, 0.15f)
            val totalLowDrive = max(0f, subBoost * 0.6f + lowBoost * 0.5f)
            val softCompensate = if (totalLowDrive > 4f) -((totalLowDrive - 4f) * 0.28f).coerceIn(0f, 4.0f) else 0f

            for (i in 0..30) {
                val wayIdx = when { i <= 6 -> 0; i <= 11 -> 1; i <= 21 -> 2; else -> 3 }
                val wayRaw = when (wayIdx) {
                    0 -> subBoost
                    1 -> lowBoost
                    else -> if (dlmsMute[wayIdx]) -45f else dlms[wayIdx].coerceIn(-60f, 15f)
                }
                val wayShaped = when {
                    wayIdx == 0 && wayRaw > 0f -> wayRaw * subCurve[i] * 0.75f
                    wayIdx == 1 && wayRaw > 0f -> wayRaw * lowCurve[i - 7] * 0.70f
                    else -> wayRaw * 0.65f
                }
                val cleanMidDip = if (i in 11..13 && totalLowDrive > 3f) -(totalLowDrive * 0.18f).coerceIn(0f, 2.8f) else 0f
                val silkTreble = if (i in 23..29 && totalLowDrive > 2f) (totalLowDrive * 0.15f).coerceIn(0f, 2.5f) else 0f

                val preDb = (eq31[i] * 0.85f).coerceIn(-15f, 12f)
                val postDb = (masterBoost + preBoost + wayShaped + softCompensate + cleanMidDip + silkTreble).coerceIn(-60f, 11.5f)

                dp?.setPreEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, freqs[i], preDb))
                dp?.setPostEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, freqs[i], postDb))
            }
        } catch (_: Exception) {}
    }

    fun saveUserPreset(ctx: Context, slot: Int) {
        val sp = ctx.getSharedPreferences("olivia_presets", Context.MODE_PRIVATE).edit()
        sp.putBoolean("has_$slot", true)
        sp.putFloat("pre_$slot", preGainDb)
        sp.putFloat("bass_$slot", bassVal)
        sp.putFloat("virt_$slot", virtVal)
        for (i in 0..30) sp.putFloat("eq_${slot}_$i", eq31[i])
        for (w in 0..3) sp.putFloat("dlms_${slot}_$w", dlms[w])
        sp.apply()
    }

    fun loadUserPreset(ctx: Context, slot: Int): Boolean {
        val sp = ctx.getSharedPreferences("olivia_presets", Context.MODE_PRIVATE)
        if (!sp.getBoolean("has_$slot", false)) return false
        preGainDb = sp.getFloat("pre_$slot", 0f)
        setBass(sp.getFloat("bass_$slot", 0f).toInt().toShort())
        setVirt(sp.getFloat("virt_$slot", 0f).toInt().toShort())
        for (i in 0..30) eq31[i] = sp.getFloat("eq_${slot}_$i", 0f)
        for (w in 0..3) dlms[w] = sp.getFloat("dlms_${slot}_$w", 0f)
        applyAllBands()
        return true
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
