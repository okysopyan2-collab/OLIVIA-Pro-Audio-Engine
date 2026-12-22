#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/MainActivity.kt
package com.olivia.audioengine
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.*
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.runtime.saveable.rememberSaveableStateHolder
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import androidx.core.content.ContextCompat
import kotlinx.coroutines.delay

class MainActivity : ComponentActivity() {
    private val launcher = registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        safeStartEngine()
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val p = mutableListOf(Manifest.permission.RECORD_AUDIO)
        if (Build.VERSION.SDK_INT >= 33) p.add(Manifest.permission.POST_NOTIFICATIONS)
        if (ContextCompat.checkSelfPermission(this, Manifest.permission.RECORD_AUDIO) == PackageManager.PERMISSION_GRANTED) {
            safeStartEngine()
        } else {
            launcher.launch(p.toTypedArray())
        }
        setContent { OliviaApp() }
    }
    private fun safeStartEngine() {
        try {
            val i = Intent(this, AudioEngineService::class.java)
            if (Build.VERSION.SDK_INT >= 26) startForegroundService(i) else startService(i)
        } catch (_: Exception) {
            try { OliviaDspManager.init() } catch (_: Exception) {}
        }
    }
}

@Composable
fun OliviaApp() {
    var splash by remember { mutableStateOf(true) }; var tab by remember { mutableIntStateOf(0) }; var ledVuOn by remember { mutableStateOf(true) }; var saved by remember { mutableStateOf(false) }; var pL by remember { mutableFloatStateOf(0f) }; var pR by remember { mutableFloatStateOf(0f) }; val spec = remember { mutableStateListOf(*Array(31) { 0f }) }
    val ctx = LocalContext.current
    val stateHolder = rememberSaveableStateHolder()
    LaunchedEffect(Unit) { delay(1200); splash = false }
    LaunchedEffect(Unit) { while (true) { pL = OliviaDspManager.peakL; pR = OliviaDspManager.peakR; for (i in 0..30) spec[i] = OliviaDspManager.spectrum[i]; delay(33) } }
    val bg = Brush.verticalGradient(listOf(Color(0xFF565F6B), Color(0xFF23272D), Color(0xFF3E454E)))
    if (splash) {
        Column(Modifier.fillMaxSize().background(bg), horizontalAlignment = Alignment.CenterHorizontally) {
            CenterOutLedVu(0.95f, 0.95f); Spacer(Modifier.weight(1f))
            Text("OLIVIA", fontSize = 50.sp, fontWeight = FontWeight.ExtraBold, color = Color.White, letterSpacing = 8.sp)
            Text("PRO AUDIO ENGINE • DSP-v3.0", fontSize = 14.sp, color = Color(0xFF00E5FF), letterSpacing = 3.sp)
            Spacer(Modifier.height(12.dp)); Text("INITIALIZING GLOBAL DSP ENGINE (SESSION 0)...", fontSize = 11.sp, color = Color(0xFF00E676))
            Spacer(Modifier.weight(1f)); CenterOutLedVu(0.95f, 0.95f)
        }; return
    }
    val dispL = if (ledVuOn) pL else 0f
    val dispR = if (ledVuOn) pR else 0f
    Row(Modifier.fillMaxSize().background(bg)) {
        RackEarPillar()
        Column(Modifier.weight(1f).fillMaxHeight()) {
            CenterOutLedVu(dispL, dispR)
            Row(Modifier.fillMaxWidth().height(54.dp).background(Brush.verticalGradient(listOf(Color(0xFFB8C2CE), Color(0xFF7D8794), Color(0xFF565F6B)))).border(1.dp, Color(0xFFE2E8F0)).padding(horizontal = 8.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                Box(Modifier.background(Brush.verticalGradient(listOf(Color(0xFFCBD5E1), Color(0xFF8C97A4))), RoundedCornerShape(4.dp)).border(1.2.dp, Color(0xFF333942), RoundedCornerShape(4.dp)).padding(horizontal = 6.dp, vertical = 3.dp)) {
                    Column(Modifier.width(118.dp), verticalArrangement = Arrangement.SpaceBetween) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) { ScrewHead(); ScrewHead() }
                        Row(Modifier.fillMaxWidth().padding(horizontal = 4.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.Center) {
                            Text("OLIVIA", color = Color(0xFF14171A), fontWeight = FontWeight.Black, fontSize = 14.sp, letterSpacing = 1.5.sp)
                            Spacer(Modifier.width(4.dp))
                            Text("PRO AUDIO\nENGINE", color = Color(0xFF1E293B), fontSize = 5.5.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 6.5.sp)
                        }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) { ScrewHead(); ScrewHead() }
                    }
                }
                Row(Modifier.weight(1f).padding(horizontal = 8.dp).background(Color(0xFF061318), RoundedCornerShape(4.dp)).border(1.5.dp, Color(0xFF282D34), RoundedCornerShape(4.dp)).padding(horizontal = 8.dp, vertical = 3.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                    Column {
                        Text(if (OliviaDspManager.bypassed) "GLOBAL OUTPUT: BYPASSED" else "GLOBAL OUTPUT MIX (SESSION 0) • 96kHz / 32-BIT • LDAC", color = if (OliviaDspManager.bypassed) Color(0xFFFFAB00) else Color(0xFF00E5FF), fontSize = 7.5.sp, fontWeight = FontWeight.Bold)
                        Text("LATENCY: 4.8 ms • ENGINE ACTIVE", color = Color(0xFF00E676), fontSize = 6.5.sp, fontWeight = FontWeight.Bold)
                    }
                    Row(Modifier.width(44.dp).height(18.dp), horizontalArrangement = Arrangement.spacedBy(1.5.dp), verticalAlignment = Alignment.Bottom) {
                        for (b in 0..11) Box(Modifier.weight(1f).fillMaxHeight((0.25f + spec[b * 2] * 0.75f).coerceIn(0.2f, 1f)).background(if (b > 8) Color(0xFF00E676) else Color(0xFF00E5FF)))
                    }
                }
                Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceEvenly) {
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) { MiniHorizontalVu(pL, "L"); MiniHorizontalVu(pR, "R") }
                    Row(horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                        LedPushButton(if (ledVuOn) "LED VU: ON" else "LED VU: OFF", ledVuOn, Color(0xFF00E676)) { ledVuOn = !ledVuOn }
                        RoundRackButton("BYPASS", OliviaDspManager.bypassed, Color(0xFFFF1744)) {
                            OliviaDspManager.setBypass(!OliviaDspManager.bypassed)
                            try { ctx.startService(Intent(ctx, AudioEngineService::class.java)) } catch (_: Exception) {}
                        }
                        RoundRackButton("SAVE", saved, Color(0xFF00E5FF)) { saved = !saved }
                    }
                }
            }
            Row(Modifier.weight(1f).fillMaxWidth().padding(5.dp)) {
                val tabs = listOf("MIXER", "EQ\n(GEQ/PEQ)", "DLMS\n4-WAY", "PRESET", "KARAOKE\nMIC")
                Column(Modifier.width(92.dp).fillMaxHeight().background(Color(0xFF1A1E23), RoundedCornerShape(6.dp)).border(1.dp, Color(0xFF7B8694), RoundedCornerShape(6.dp)).padding(5.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                    tabs.forEachIndexed { i, t ->
                        val act = tab == i
                        Box(Modifier.weight(1f).fillMaxWidth().shadow(if (act) 10.dp else 3.dp, RoundedCornerShape(5.dp)).background(Brush.verticalGradient(if (act) listOf(Color(0xFF69F0AE), Color(0xFF00E676), Color(0xFF008E46)) else listOf(Color(0xFF47505A), Color(0xFF262B32))), RoundedCornerShape(5.dp)).border(1.5.dp, if (act) Color.White else Color(0xFF7B8694), RoundedCornerShape(5.dp)).clickable { tab = i }, contentAlignment = Alignment.Center) {
                            Text(t, color = if (act) Color.Black else Color(0xFFF8FAFC), fontSize = 8.8.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 10.sp)
                        }
                    }
                }
                Spacer(Modifier.width(6.dp))
                Box(Modifier.weight(1f).fillMaxHeight()) {
                    stateHolder.SaveableStateProvider(key = tab) {
                        when (tab) {
                            0 -> ProMixerTab(pL, pR)
                            1 -> ProEqTab(spec, pL, pR)
                            2 -> ProDlmsTab(pL, pR)
                            3 -> PresetFullTab()
                            4 -> KaraokeFullTab(pL)
                        }
                    }
                }
            }
            CenterOutLedVu(dispL, dispR)
        }
        RackEarPillar()
    }
}

@Composable
fun CenterOutLedVu(pL: Float, pR: Float) {
    val segs = 28
    val actL = (pL * segs).toInt()
    val actR = (pR * segs).toInt()
    Row(Modifier.fillMaxWidth().height(11.dp).background(Color(0xFF070A0D)).border(0.8.dp, Color(0xFF334155)).padding(horizontal = 4.dp, vertical = 2.dp), verticalAlignment = Alignment.CenterVertically) {
        Row(Modifier.weight(1f).fillMaxHeight(), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            for (i in segs downTo 1) {
                val c = when { i > 23 -> Color(0xFFFF1744); i > 18 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }
                Box(Modifier.weight(1f).fillMaxHeight().background(if (i <= actL) c else c.copy(alpha = 0.14f), RoundedCornerShape(1.dp)))
            }
        }
        Box(Modifier.padding(horizontal = 4.dp).width(3.dp).fillMaxHeight().background(Color.White, RoundedCornerShape(1.dp)))
        Row(Modifier.weight(1f).fillMaxHeight(), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
            for (i in 1..segs) {
                val c = when { i > 23 -> Color(0xFFFF1744); i > 18 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }
                Box(Modifier.weight(1f).fillMaxHeight().background(if (i <= actR) c else c.copy(alpha = 0.14f), RoundedCornerShape(1.dp)))
            }
        }
    }
}

@Composable
fun RoundRackButton(lbl: String, active: Boolean, ledColor: Color, onClick: () -> Unit) {
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.clickable { onClick() }) {
        Box(Modifier.size(4.5.dp).background(if (active) ledColor else Color(0xFF1E293B), CircleShape))
        Spacer(Modifier.height(1.dp))
        Box(Modifier.size(16.dp).shadow(3.dp, CircleShape).background(Brush.radialGradient(listOf(Color(0xFFE2E8F0), Color(0xFF64748B), Color(0xFF1E293B))), CircleShape).border(1.dp, Color(0xFF0F172A), CircleShape))
        Text(lbl, color = Color(0xFF0F172A), fontSize = 5.sp, fontWeight = FontWeight.ExtraBold)
    }
}

@Composable
fun KaraokeFullTab(pL: Float) {
    val ctx = LocalContext.current; var on by remember { mutableStateOf(AudioEngineService.micActive) }; var g by remember { mutableFloatStateOf(AudioEngineService.micGain * 50f) }; var nr by remember { mutableFloatStateOf(45f) }; var duck by remember { mutableFloatStateOf(30f) }; var antiFb by remember { mutableStateOf(true) }; var echo by remember { mutableFloatStateOf(AudioEngineService.echoDelay) }; var rep by remember { mutableFloatStateOf(35f) }; var rev by remember { mutableFloatStateOf(AudioEngineService.reverbSize) }; var wet by remember { mutableFloatStateOf(AudioEngineService.wetMix) }; var room by remember { mutableIntStateOf(AudioEngineService.roomPreset) }; var low by remember { mutableFloatStateOf(2f) }; var mid by remember { mutableFloatStateOf(3f) }; var high by remember { mutableFloatStateOf(4f) }; var pitch by remember { mutableFloatStateOf(0f) }; var comp by remember { mutableFloatStateOf(40f) }; var harm by remember { mutableStateOf(true) }; var deess by remember { mutableStateOf(true) }; var lowcut by remember { mutableStateOf(true) }; var micVol by remember { mutableFloatStateOf(0f) }; var bgmVol by remember { mutableFloatStateOf(0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1.75f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Row(Modifier.weight(1.12f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                MetallicModuleBox("MIC PREAMP & ANTI-FEEDBACK", Modifier.weight(1f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("MIC GAIN", g, 10f..150f, Color(0xFF00E676), 38.dp) { g = it; AudioEngineService.micGain = it / 50f }; RotaryKnob3D("NOISE SUPP", nr, 0f..100f, Color(0xFF00E5FF), 38.dp) { nr = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("AUTO-DUCK", duck, 0f..100f, Color(0xFF00E676), 36.dp) { duck = it }; Column(horizontalAlignment = Alignment.CenterHorizontally) { LedPushButton("ANTI-FEEDBACK ON", antiFb) { antiFb = !antiFb }; Text("INPUT SENS: -12dB", color = Color(0xFF94A3B8), fontSize = 6.sp) } }
                    }
                }
                MetallicModuleBox("VOCAL ECHO & REVERB", Modifier.weight(1.15f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("ECHO DELAY", echo, 0f..100f, Color(0xFF00E676), 36.dp) { echo = it; AudioEngineService.echoDelay = it; AudioEngineService.updateVocalReverb() }; RotaryKnob3D("FEEDBACK", rep, 0f..100f, Color(0xFF00E5FF), 36.dp) { rep = it }; RotaryKnob3D("REVERB SIZE", rev, 0f..100f, Color(0xFF00E676), 36.dp) { rev = it; AudioEngineService.reverbSize = it; AudioEngineService.updateVocalReverb() } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("WET/DRY", wet, 0f..100f, Color(0xFF00E5FF), 34.dp) { wet = it; AudioEngineService.wetMix = it; AudioEngineService.updateVocalReverb() }; LedPushButton("HALL", room == 0) { room = 0; AudioEngineService.roomPreset = 0; AudioEngineService.updateVocalReverb() }; LedPushButton("STAGE", room == 1) { room = 1; AudioEngineService.roomPreset = 1; AudioEngineService.updateVocalReverb() }; LedPushButton("PLATE", room == 2) { room = 2; AudioEngineService.roomPreset = 2; AudioEngineService.updateVocalReverb() } }
                    }
                }
            }
            MetallicModuleBox("VOCAL 3-BAND EQ & PITCH", Modifier.weight(0.88f).fillMaxWidth()) {
                Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                    RotaryKnob3D("LOW (BASS)", low, -12f..12f, Color(0xFF00E676), 38.dp) { low = it }; RotaryKnob3D("MID", mid, -12f..12f, Color(0xFF00E676), 38.dp) { mid = it }; RotaryKnob3D("HIGH (AIR)", high, -12f..12f, Color(0xFF00E5FF), 38.dp) { high = it }; RotaryKnob3D("PITCH SHIFT", pitch, -12f..12f, Color(0xFFFFAB00), 38.dp) { pitch = it }; RotaryKnob3D("VOCAL COMP", comp, 0f..100f, Color(0xFF00E676), 38.dp) { comp = it }
                    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) { LedPushButton("HARMONY", harm) { harm = !harm }; LedPushButton("DE-ESSER", deess) { deess = !deess }; LedPushButton("LOW CUT 80Hz", lowcut, Color(0xFF00E5FF)) { lowcut = !lowcut } }
                }
            }
        }
        MetallicModuleBox("OUTPUTS", Modifier.weight(0.75f).fillMaxHeight()) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                VerticalFader3D("MIC VOL", micVol, -60f..15f) { micVol = it }; VerticalFader3D("MUSIC BGM", bgmVol, -60f..15f) { bgmVol = it }; VuBar(pL, "PEAK")
                Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceEvenly, modifier = Modifier.fillMaxHeight()) {
                    Box(Modifier.size(58.dp).shadow(10.dp, CircleShape).background(Brush.radialGradient(if (on) listOf(Color(0xFFB9F6CA), Color(0xFF00E676), Color(0xFF006428)) else listOf(Color(0xFF4B5563), Color(0xFF1F2937))), CircleShape).border(2.dp, if (on) Color.White else Color(0xFF9CA3AF), CircleShape).clickable { on = !on; AudioEngineService.micActive = on; try { ctx.startService(Intent(ctx, AudioEngineService::class.java)) } catch (_: Exception) {} }, contentAlignment = Alignment.Center) { Text(if (on) "MIC LIVE\nON" else "MIC\nOFF", color = if (on) Color.Black else Color.White, fontSize = 8.5.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 10.sp) }
                    Canvas(Modifier.size(22.dp)) { drawArc(Color(0xFFCBD5E1), 180f, 180f, false, style = Stroke(2.dp.toPx())); drawRoundRect(Color(0xFFE2E8F0), Offset(2f, size.height / 2f), androidx.compose.ui.geometry.Size(4.dp.toPx(), 7.dp.toPx())); drawRoundRect(Color(0xFFE2E8F0), Offset(size.width - 6.dp.toPx(), size.height / 2f), androidx.compose.ui.geometry.Size(4.dp.toPx(), 7.dp.toPx())) }
                    Text("MONITOR\nOUT", color = Color(0xFF00E5FF), fontSize = 6.5.sp, fontWeight = FontWeight.Bold, lineHeight = 7.5.sp)
                }
            }
        }
    }
}

@Composable
fun PresetFullTab() {
    val ctx = LocalContext.current
    var statusMsg by remember { mutableStateOf("READY • SELECT FACTORY OR USER MEMORY SLOT") }
    val list = listOf(
        "01: STUDIO FLAT" to FloatArray(31) { 0f },
        "02: DEEP SUB BASS" to FloatArray(31) { if (it < 6) 8f else 0f },
        "03: LIVE KARAOKE" to FloatArray(31) { if (it in 12..22) 4f else 1f },
        "04: CAR 4-WAY" to FloatArray(31) { if (it < 5) 7f else if (it > 24) 5f else -1f }
    )
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Box(Modifier.fillMaxWidth().background(Color(0xFF061318), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(horizontal = 10.dp, vertical = 4.dp)) {
            Text(statusMsg, color = Color(0xFF00E5FF), fontSize = 8.sp, fontWeight = FontWeight.Bold)
        }
        Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            MetallicModuleBox("FACTORY PRESETS", Modifier.weight(1f).fillMaxHeight()) {
                Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                    list.forEach { (n, c) ->
                        Button(
                            onClick = {
                                for (i in 0..30) OliviaDspManager.eq31[i] = c[i]
                                OliviaDspManager.setBand(0, c[0])
                                statusMsg = "LOADED FACTORY: $n"
                            },
                            colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF283038)),
                            shape = RoundedCornerShape(4.dp),
                            modifier = Modifier.fillMaxWidth().height(34.dp)
                        ) { Text(n, color = Color(0xFF00E5FF), fontSize = 8.5.sp, fontWeight = FontWeight.Bold) }
                    }
                }
            }
            MetallicModuleBox("USER CUSTOM PRESETS (PERMANENT MEMORY)", Modifier.weight(1.15f).fillMaxHeight()) {
                Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                    for (slot in 1..4) {
                        Row(Modifier.fillMaxWidth().background(Color(0xFF14181E), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF475569), RoundedCornerShape(4.dp)).padding(horizontal = 8.dp, vertical = 4.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                            Text("USER SLOT 0$slot", color = Color.White, fontSize = 8.5.sp, fontWeight = FontWeight.ExtraBold)
                            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                LedPushButton("SAVE", false, Color(0xFF00E676)) {
                                    OliviaDspManager.saveUserPreset(ctx, slot)
                                    statusMsg = "SAVED ALL SETTINGS TO USER SLOT 0$slot"
                                }
                                LedPushButton("LOAD", true, Color(0xFF00E5FF)) {
                                    val ok = OliviaDspManager.loadUserPreset(ctx, slot)
                                    statusMsg = if (ok) "LOADED USER SLOT 0$slot" else "USER SLOT 0$slot IS EMPTY"
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
EOF
