#!/bin/bash
mkdir -p app/src/main/java/com/olivia/audioengine app/src/main/res/values

cat << 'EOF' > settings.gradle.kts
pluginManagement { repositories { google(); mavenCentral(); gradlePluginPortal() } }
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "OLIVIA Pro Audio Engine"
include(":app")
EOF

cat << 'EOF' > build.gradle.kts
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "2.0.0" apply false
    id("org.jetbrains.kotlin.plugin.compose") version "2.0.0" apply false
}
EOF

cat << 'EOF' > gradle.properties
org.gradle.jvmargs=-Xmx2048m -Dfile.encoding=UTF-8
android.useAndroidX=true
kotlin.code.style=official
EOF

cat << 'EOF' > app/build.gradle.kts
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("org.jetbrains.kotlin.plugin.compose")
}
android {
    namespace = "com.olivia.audioengine"
    compileSdk = 35
    defaultConfig {
        applicationId = "com.olivia.audioengine"
        minSdk = 28
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }
    buildFeatures { compose = true }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
}
dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.activity:activity-compose:1.9.2")
    implementation(platform("androidx.compose:compose-bom:2024.09.00"))
    implementation("androidx.compose.ui:ui")
    implementation("androidx.compose.material3:material3")
}
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<resources><string name="app_name">OLIVIA</string></resources>
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://android.com">
    <uses-permission android:name="android.permission.MODIFY_AUDIO_SETTINGS" />
    <uses-permission android:name="android.permission.RECORD_AUDIO" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MEDIA_PLAYBACK" />
    <uses-permission android:name="android.permission.FOREGROUND_SERVICE_MICROPHONE" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
    <application
        android:label="@string/app_name"
        android:theme="@android:style/Theme.Material.NoActionBar.Fullscreen">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:screenOrientation="sensorLandscape">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <service
            android:name=".AudioEngineService"
            android:exported="false"
            android:foregroundServiceType="mediaPlayback|microphone" />
    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaDspManager.kt
package com.olivia.audioengine
import android.media.audiofx.*
import kotlin.math.*

object OliviaDspManager {
    private var dp: DynamicsProcessing? = null
    private var bass: BassBoost? = null
    private var virt: Virtualizer? = null
    private var vis: Visualizer? = null
    var bypassed = false
    val eq31 = FloatArray(31) { 0f }
    val dlms = FloatArray(4) { 0f }
    val spectrum = FloatArray(31) { 0f }
    var peakL = 0f
    var peakR = 0f

    val labels = arrayOf("20","25","31.5","40","50","63","80","100","125","160","200","250","315","400","500","630","800","1k","1.25k","1.6k","2k","2.5k","3.15k","4k","5k","6.3k","8k","10k","12.5k","16k","20k")
    private val freqs = floatArrayOf(22f,28f,35f,45f,56f,71f,90f,112f,140f,180f,224f,280f,355f,450f,560f,710f,900f,1120f,1400f,1800f,2240f,2800f,3550f,4500f,5600f,7100f,9000f,11200f,14000f,18000f,20000f)

    fun init() {
        release()
        try {
            val cfg = DynamicsProcessing.Config.Builder(
                DynamicsProcessing.VARIANT_FAVOR_FREQUENCY_RESOLUTION, 2, true, 31, true, 4, true, 31, true
            ).build()
            dp = DynamicsProcessing(0, 0, cfg).apply {
                enabled = !bypassed
                for (i in 0..3) setWay(i, dlms[i])
                for (i in 0..30) setBand(i, eq31[i])
            }
        } catch (_: Exception) {}
        try { bass = BassBoost(0, 0).apply { enabled = !bypassed } } catch (_: Exception) {}
        try { virt = Virtualizer(0, 0).apply { enabled = !bypassed } } catch (_: Exception) {}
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

    fun setPreGain(db: Float) { try { dp?.setInputGainAllChannelsTo(db) } catch (_: Exception) {} }
    fun setBand(i: Int, db: Float) {
        eq31[i] = db
        try { dp?.setPreEqBandAllChannelsTo(i, DynamicsProcessing.EqBand(true, freqs[i], db)) } catch (_: Exception) {}
    }
    fun setWay(w: Int, db: Float) {
        dlms[w] = db
        val cuts = floatArrayOf(80f, 250f, 2500f, 20000f)
        try {
            for (ch in 0..1) dp?.setMbcBandByChannelIndex(ch, w, DynamicsProcessing.MbcBand(true, cuts[w], -18f, 3f, 10f, 80f, -12f, 1f, -60f, 0f, db))
        } catch (_: Exception) {}
    }
    fun setBass(v: Short) { try { if (bass?.strengthSupported == true) bass?.setStrength(v) } catch (_: Exception) {} }
    fun setVirt(v: Short) { try { if (virt?.strengthSupported == true) virt?.setStrength(v) } catch (_: Exception) {} }
    fun setBypass(b: Boolean) {
        bypassed = b
        try { dp?.enabled = !b; bass?.enabled = !b; virt?.enabled = !b } catch (_: Exception) {}
    }
    fun release() {
        try { vis?.release() } catch (_: Exception) {}
        try { dp?.release() } catch (_: Exception) {}
        try { bass?.release() } catch (_: Exception) {}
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
import android.os.*
import androidx.core.content.ContextCompat

class AudioEngineService : Service() {
    companion object {
        var micActive = false
        var micGain = 1.2f
        private var thread: Thread? = null
    }
    override fun onCreate() {
        super.onCreate()
        if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("olivia_ch", "OLIVIA DSP", NotificationManager.IMPORTANCE_LOW)
            )
        }
        startForeground(101, Notification.Builder(this, "olivia_ch")
            .setContentTitle("OLIVIA Pro Audio Engine")
            .setContentText("Global Audio DSP (Session 0) Aktif")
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
            val buf = ShortArray(sz / 2)
            try {
                rec.startRecording(); ply.play()
                while (micActive) {
                    val r = rec.read(buf, 0, buf.size)
                    if (r > 0) {
                        for (i in 0 until r) buf[i] = (buf[i] * micGain).toInt().coerceIn(-32768, 32767).toShort()
