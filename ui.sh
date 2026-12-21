#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/MainActivity.kt
package com.olivia.audioengine
import android.Manifest
import android.content.Intent
import android.os.*
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.*
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlinx.coroutines.delay

class MainActivity : ComponentActivity() {
    private val launcher = registerForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        val i = Intent(this, AudioEngineService::class.java)
        if (Build.VERSION.SDK_INT >= 26) startForegroundService(i) else startService(i)
    }
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val p = mutableListOf(Manifest.permission.RECORD_AUDIO)
        if (Build.VERSION.SDK_INT >= 33) p.add(Manifest.permission.POST_NOTIFICATIONS)
        launcher.launch(p.toTypedArray())
        setContent { OliviaApp() }
    }
}

@Composable
fun OliviaApp() {
    var splash by remember { mutableStateOf(true) }; var tab by remember { mutableIntStateOf(3) }; var bypass by remember { mutableStateOf(false) }; var abMode by remember { mutableStateOf(false) }; var pL by remember { mutableFloatStateOf(0f) }; var pR by remember { mutableFloatStateOf(0f) }; val spec = remember { mutableStateListOf(*Array(31) { 0f }) }
    LaunchedEffect(Unit) { delay(1400); splash = false }
    LaunchedEffect(Unit) { while (true) { pL = OliviaDspManager.peakL; pR = OliviaDspManager.peakR; for (i in 0..30) spec[i] = OliviaDspManager.spectrum[i]; delay(33) } }
    val bg = Brush.verticalGradient(listOf(Color(0xFF474E58), Color(0xFF23272D), Color(0xFF333942)))
    if (splash) {
        Column(Modifier.fillMaxSize().background(bg), horizontalAlignment = Alignment.CenterHorizontally) {
            LedStrip(0.95f); Spacer(Modifier.weight(1f))
            Text("OLIVIA", fontSize = 50.sp, fontWeight = FontWeight.ExtraBold, color = Color.White, letterSpacing = 8.sp)
            Text("PRO AUDIO ENGINE • DSP-v3.0", fontSize = 14.sp, color = Color(0xFF00E5FF), letterSpacing = 3.sp)
            Spacer(Modifier.height(12.dp)); Text("INITIALIZING GLOBAL DSP ENGINE (SESSION 0)...", fontSize = 11.sp, color = Color(0xFF00E676))
            Spacer(Modifier.weight(1f)); LedStrip(0.95f)
        }; return
    }
    Row(Modifier.fillMaxSize().background(bg)) {
        RackEarPillar()
        Column(Modifier.weight(1f).fillMaxHeight()) {
            LedStrip((pL + pR) / 2f)
            Row(Modifier.fillMaxWidth().height(48.dp).background(Brush.verticalGradient(listOf(Color(0xFF525A66), Color(0xFF282D34)))).border(1.dp, Color(0xFF7B8694)).padding(horizontal = 8.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Row(Modifier.background(Color(0xFF1D2126), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF8A95A3), RoundedCornerShape(4.dp)).padding(horizontal = 8.dp, vertical = 2.dp), verticalAlignment = Alignment.CenterVertically) {
                        ScrewHead(); Spacer(Modifier.width(5.dp)); Text("OLIVIA", color = Color.White, fontWeight = FontWeight.ExtraBold, fontSize = 15.sp, letterSpacing = 2.sp); Spacer(Modifier.width(5.dp)); ScrewHead()
                    }
                    Spacer(Modifier.width(6.dp)); Text("PRO AUDIO\nENGINE", color = Color(0xFFCBD5E1), fontSize = 7.5.sp, fontWeight = FontWeight.Bold, lineHeight = 9.sp)
                }
                Box(Modifier.background(Color(0xFF071317), RoundedCornerShape(4.dp)).border(1.5.dp, Color(0xFF00ACC1), RoundedCornerShape(4.dp)).padding(horizontal = 10.dp, vertical = 3.dp)) {
                    Text(if (bypass) "GLOBAL OUTPUT: BYPASSED" else "GLOBAL DSP • LOW LATENCY 6.2ms • 48kHz/24-BIT", color = if (bypass) Color(0xFFFFAB00) else Color(0xFF00E5FF), fontSize = 9.5.sp, fontWeight = FontWeight.Bold)
                }
                Row(horizontalArrangement = Arrangement.spacedBy(4.dp), verticalAlignment = Alignment.CenterVertically) {
                    LedPushButton("BYPASS", bypass, Color(0xFFFF1744)) { bypass = !bypass; OliviaDspManager.setBypass(bypass) }
                    LedPushButton("A/B", abMode, Color(0xFF00E676)) { abMode = !abMode }
                    LedPushButton("SAVE", false, Color(0xFF00E5FF)) {}
                }
            }
            Row(Modifier.weight(1f).fillMaxWidth().padding(5.dp)) {
                val tabs = listOf("MIXER", "EQ\n(GEQ/PEQ)", "DLMS\n4-WAY", "KARAOKE\nMIC", "PRESET")
                Column(Modifier.width(96.dp).fillMaxHeight().background(Color(0xFF1C2025), RoundedCornerShape(6.dp)).border(1.dp, Color(0xFF5A6470), RoundedCornerShape(6.dp)).padding(5.dp), verticalArrangement = Arrangement.spacedBy(5.dp)) {
                    tabs.forEachIndexed { i, t ->
                        val act = tab == i
                        Box(Modifier.weight(1f).fillMaxWidth().shadow(4.dp, RoundedCornerShape(5.dp)).background(Brush.verticalGradient(if (act) listOf(Color(0xFF00E676), Color(0xFF00964B)) else listOf(Color(0xFF434B56), Color(0xFF262B32))), RoundedCornerShape(5.dp)).border(1.2.dp, if (act) Color(0xFFB9F6CA) else Color(0xFF687380), RoundedCornerShape(5.dp)).clickable { tab = i }, contentAlignment = Alignment.Center) {
                            Text(t, color = if (act) Color.Black else Color(0xFFF1F5F9), fontSize = 9.sp, fontWeight = FontWeight.ExtraBold, lineHeight = 11.sp)
                        }
                    }
                }
                Spacer(Modifier.width(6.dp))
                Box(Modifier.weight(1f).fillMaxHeight()) { when (tab) { 0 -> MixerTab(pL, pR); 1 -> EqTab(spec); 2 -> DlmsTab(); 3 -> KaraokeFullTab(pL); 4 -> PresetFullTab() } }
            }
            LedStrip((pL + pR) / 2f)
        }
        RackEarPillar()
    }
}

@Composable
fun LedStrip(lv: Float) {
    val a = (0.45f + lv * 0.55f).coerceIn(0.45f, 1f)
    Box(Modifier.fillMaxWidth().height(5.dp).background(Brush.horizontalGradient(listOf(Color(0xFF00E5FF).copy(a), Color(0xFF00E676).copy(a), Color(0xFFFFAB00).copy(a), Color(0xFFFF1744).copy(a)))))
}

@Composable
fun KaraokeFullTab(pL: Float) {
    val ctx = LocalContext.current; var on by remember { mutableStateOf(AudioEngineService.micActive) }; var g by remember { mutableFloatStateOf(AudioEngineService.micGain * 50f) }; var nr by remember { mutableFloatStateOf(45f) }; var duck by remember { mutableFloatStateOf(30f) }; var antiFb by remember { mutableStateOf(true) }; var echo by remember { mutableFloatStateOf(40f) }; var rep by remember { mutableFloatStateOf(35f) }; var rev by remember { mutableFloatStateOf(50f) }; var wet by remember { mutableFloatStateOf(45f) }; var room by remember { mutableIntStateOf(0) }; var low by remember { mutableFloatStateOf(2f) }; var mid by remember { mutableFloatStateOf(3f) }; var high by remember { mutableFloatStateOf(4f) }; var pitch by remember { mutableFloatStateOf(0f) }; var comp by remember { mutableFloatStateOf(40f) }; var micVol by remember { mutableFloatStateOf(0f) }; var bgmVol by remember { mutableFloatStateOf(0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
        Column(Modifier.weight(1.7f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(6.dp)) {
            Row(Modifier.weight(1.15f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                MetallicModuleBox("MIC PREAMP & ANTI-FEEDBACK", Modifier.weight(1f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("MIC GAIN", g, 10f..150f, Color(0xFF00E676), 40.dp) { g = it; AudioEngineService.micGain = it / 50f }; RotaryKnob3D("NOISE SUPP", nr, 0f..100f, Color(0xFF00E5FF), 40.dp) { nr = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("AUTO-DUCK", duck, 0f..100f, Color(0xFF00E676), 38.dp) { duck = it }; LedPushButton("ANTI-FB", antiFb) { antiFb = !antiFb } }
                    }
                }
                MetallicModuleBox("VOCAL ECHO & REVERB", Modifier.weight(1.1f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("DELAY", echo, 0f..100f, Color(0xFF00E676), 38.dp) { echo = it }; RotaryKnob3D("REPEAT", rep, 0f..100f, Color(0xFF00E5FF), 38.dp) { rep = it }; RotaryKnob3D("REVERB", rev, 0f..100f, Color(0xFF00E676), 38.dp) { rev = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("WET/DRY", wet, 0f..100f, Color(0xFF00E5FF), 36.dp) { wet = it }; LedPushButton("HALL", room == 0) { room = 0 }; LedPushButton("STAGE", room == 1) { room = 1 } }
                    }
                }
            }
            MetallicModuleBox("VOCAL 3-BAND EQ & PITCH", Modifier.weight(0.85f).fillMaxWidth()) {
