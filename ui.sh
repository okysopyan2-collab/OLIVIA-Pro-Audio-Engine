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
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.graphics.*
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
    var splash by remember { mutableStateOf(true) }; var tab by remember { mutableIntStateOf(0) }; var bypass by remember { mutableStateOf(false) }; var pL by remember { mutableFloatStateOf(0f) }; var pR by remember { mutableFloatStateOf(0f) }; val spec = remember { mutableStateListOf(*Array(31) { 0f }) }
    LaunchedEffect(Unit) { delay(1500); splash = false }
    LaunchedEffect(Unit) { while (true) { pL = OliviaDspManager.peakL; pR = OliviaDspManager.peakR; for (i in 0..30) spec[i] = OliviaDspManager.spectrum[i]; delay(33) } }
    val bg = Brush.verticalGradient(listOf(Color(0xFF343A42), Color(0xFF1C2025), Color(0xFF282D34)))
    if (splash) {
        Column(Modifier.fillMaxSize().background(bg), horizontalAlignment = Alignment.CenterHorizontally) {
            LedStrip(0.9f); Spacer(Modifier.weight(1f))
            Text("OLIVIA", fontSize = 48.sp, fontWeight = FontWeight.ExtraBold, color = Color.White, letterSpacing = 8.sp)
            Text("PRO AUDIO ENGINE", fontSize = 15.sp, color = Color(0xFF00E5FF), letterSpacing = 4.sp)
            Spacer(Modifier.height(12.dp)); Text("INITIALIZING GLOBAL DSP (SESSION 0)...", fontSize = 11.sp, color = Color(0xFF00E676))
            Spacer(Modifier.weight(1f)); LedStrip(0.9f)
        }; return
    }
    Column(Modifier.fillMaxSize().background(bg)) {
        LedStrip((pL + pR) / 2f)
        Row(Modifier.fillMaxWidth().height(50.dp).background(Brush.verticalGradient(listOf(Color(0xFF454C56), Color(0xFF24282E)))).border(1.dp, Color(0xFF5C6570)).padding(horizontal = 12.dp), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceBetween) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Box(Modifier.background(Color(0xFF1B1F24), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF687380), RoundedCornerShape(4.dp)).padding(horizontal = 10.dp, vertical = 3.dp)) { Text("OLIVIA", color = Color(0xFFE0E6ED), fontWeight = FontWeight.ExtraBold, fontSize = 16.sp, letterSpacing = 2.sp) }
                Spacer(Modifier.width(8.dp)); Text("PRO AUDIO ENGINE", color = Color(0xFF00E5FF), fontSize = 10.sp, fontWeight = FontWeight.Bold)
            }
            Box(Modifier.background(Color(0xFF081418), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(horizontal = 14.dp, vertical = 4.dp)) { Text(if (bypass) "GLOBAL OUTPUT: BYPASSED" else "GLOBAL OUTPUT MIX (SESSION 0) • ACTIVE", color = if (bypass) Color(0xFFFFAB00) else Color(0xFF00E5FF), fontSize = 11.sp, fontWeight = FontWeight.Bold) }
            Button(onClick = { bypass = !bypass; OliviaDspManager.setBypass(bypass) }, colors = ButtonDefaults.buttonColors(containerColor = if (bypass) Color(0xFFD50000) else Color(0xFF323842)), shape = RoundedCornerShape(4.dp), modifier = Modifier.height(32.dp), contentPadding = PaddingValues(horizontal = 10.dp)) { Text("GLOBAL BYPASS", fontSize = 9.sp, color = Color.White, fontWeight = FontWeight.Bold) }
        }
        Row(Modifier.weight(1f).fillMaxWidth().padding(6.dp)) {
            val tabs = listOf("MIXER", "EQ 31-BAND", "DLMS 4-WAY", "KARAOKE MIC", "PRESET")
            Column(Modifier.width(105.dp).fillMaxHeight().background(Color(0xFF1E2227), RoundedCornerShape(8.dp)).border(1.dp, Color(0xFF49525D), RoundedCornerShape(8.dp)).padding(6.dp), verticalArrangement = Arrangement.spacedBy(6.dp)) {
                tabs.forEachIndexed { i, t ->
                    val act = tab == i
                    Box(Modifier.weight(1f).fillMaxWidth().shadow(4.dp, RoundedCornerShape(6.dp)).background(Brush.verticalGradient(if (act) listOf(Color(0xFF00E676), Color(0xFF00A152)) else listOf(Color(0xFF3B424B), Color(0xFF252A30))), RoundedCornerShape(6.dp)).border(1.dp, if (act) Color(0xFFB9F6CA) else Color(0xFF5A6470), RoundedCornerShape(6.dp)).clickable { tab = i }, contentAlignment = Alignment.Center) { Text(t, color = if (act) Color.Black else Color(0xFFE0E6ED), fontSize = 10.sp, fontWeight = FontWeight.ExtraBold) }
                }
            }
            Spacer(Modifier.width(8.dp))
            Box(Modifier.weight(1f).fillMaxHeight()) { when (tab) { 0 -> MixerTab(pL, pR); 1 -> EqTab(spec); 2 -> DlmsTab(); 3 -> MicTab(); 4 -> PresetTab() } }
        }
        LedStrip((pL + pR) / 2f)
    }
}

@Composable
fun LedStrip(lv: Float) {
    val a = (0.4f + lv * 0.6f).coerceIn(0.4f, 1f)
    Box(Modifier.fillMaxWidth().height(5.dp).background(Brush.horizontalGradient(listOf(Color(0xFF00E5FF).copy(a), Color(0xFF00E676).copy(a), Color(0xFFFFAB00).copy(a), Color(0xFFFF1744).copy(a)))))
}

@Composable
fun MixerTab(pL: Float, pR: Float) {
    var bass by remember { mutableFloatStateOf(0f) }; var virt by remember { mutableFloatStateOf(0f) }; var comp by remember { mutableFloatStateOf(40f) }; var gate by remember { mutableFloatStateOf(-40f) }; var pre by remember { mutableFloatStateOf(0f) }; var sub by remember { mutableFloatStateOf(0f) }; var master by remember { mutableFloatStateOf(0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        Column(Modifier.weight(1.25f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            MetallicModuleBox("NOISE GATE & COMPRESSOR", Modifier.weight(1f).fillMaxWidth()) { Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("GATE THRESH", gate, -60f..0f, Color(0xFF00E676)) { gate = it }; RotaryKnob3D("COMP RATIO", comp, 0f..100f, Color(0xFF00E5FF)) { comp = it } } }
            MetallicModuleBox("STEREO & BASS ENHANCER", Modifier.weight(1f).fillMaxWidth()) { Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("BASS BOOST", bass, 0f..1000f, Color(0xFF00E676)) { bass = it; OliviaDspManager.setBass(it.toInt().toShort()) }; RotaryKnob3D("WIDENER", virt, 0f..1000f, Color(0xFF00E5FF)) { virt = it; OliviaDspManager.setVirt(it.toInt().toShort()) } } }
        }
        MetallicModuleBox("PRE-GAIN, SUB & MASTER OUT", Modifier.weight(1f).fillMaxHeight()) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                VerticalFader3D("PRE-GAIN", "${pre.toInt()}dB", pre, -12f..12f) { pre = it; OliviaDspManager.setPreGain(it) }
                VerticalFader3D("SUBWOOFER", "${sub.toInt()}dB", sub, -15f..15f) { sub = it; OliviaDspManager.setWay(0, it) }
                Row(Modifier.fillMaxHeight().padding(vertical = 8.dp), horizontalArrangement = Arrangement.spacedBy(4.dp)) { VuBar(pL, "L"); VuBar(pR, "R") }
                VerticalFader3D("MASTER", "${master.toInt()}dB", master, -30f..12f) { master = it }
            }
        }
    }
}

@Composable
fun EqTab(spec: List<Float>) {
    val vals = remember { mutableStateListOf(*Array(31) { 0f }) }
    MetallicModuleBox("31-BAND GRAPHIC EQUALIZER & RTA SPECTRUM", Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize()) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.End) { Button(onClick = { for (i in 0..30) { vals[i] = 0f; OliviaDspManager.setBand(i, 0f) } }, colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF37414B)), modifier = Modifier.height(24.dp), contentPadding = PaddingValues(horizontal = 8.dp)) { Text("FLAT RESET", fontSize = 9.sp, color = Color.White) } }
            Spacer(Modifier.height(4.dp))
            LazyRow(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                items(31) { i -> Column(Modifier.width(44.dp).fillMaxHeight().background(Color(0xFF16191E), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF363D47), RoundedCornerShape(4.dp)).padding(3.dp), horizontalAlignment = Alignment.CenterHorizontally) { Row(Modifier.weight(1f).fillMaxSize(), horizontalArrangement = Arrangement.Center) { VuBar(spec[i], ""); VerticalFader3D(OliviaDspManager.labels[i], "${vals[i].toInt()}", vals[i], -15f..15f) { vals[i] = it; OliviaDspManager.setBand(i, it) } } } }
            }
        }
    }
}

@Composable
fun DlmsTab() {
    val names = listOf("WAY 1: SUB", "WAY 2: LOW", "WAY 3: MID", "WAY 4: HIGH"); val g = remember { mutableStateListOf(0f, 0f, 0f, 0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        names.forEachIndexed { i, n -> MetallicModuleBox(n, Modifier.weight(1f).fillMaxHeight()) { Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally) { VerticalFader3D("OUTPUT", "${g[i].toInt()} dB", g[i], -15f..15f) { g[i] = it; OliviaDspManager.setWay(i, it) } } } }
    }
}
EOF
