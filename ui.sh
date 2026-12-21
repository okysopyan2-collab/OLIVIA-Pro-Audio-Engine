
#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/MainActivity.kt
package com.olivia.audioengine

import android.Manifest
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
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
    var splash by remember { mutableStateOf(true) }
    var tab by remember { mutableIntStateOf(0) }
    var bypass by remember { mutableStateOf(false) }
    var pL by remember { mutableFloatStateOf(0f) }
    var pR by remember { mutableFloatStateOf(0f) }
    val spec = remember { mutableStateListOf(*Array(31) { 0f }) }

    LaunchedEffect(Unit) { delay(1500); splash = false }
    LaunchedEffect(Unit) {
        while (true) {
            pL = OliviaDspManager.peakL
            pR = OliviaDspManager.peakR
            for (i in 0..30) spec[i] = OliviaDspManager.spectrum[i]
            delay(33)
        }
    }

    val bg = Brush.verticalGradient(listOf(Color(0xFF2B3036), Color(0xFF1A1D21), Color(0xFF23272C)))
    if (splash) {
        Column(Modifier.fillMaxSize().background(bg), horizontalAlignment = Alignment.CenterHorizontally) {
            LedStrip(0.9f)
            Spacer(Modifier.weight(1f))
            Text("OLIVIA", fontSize = 46.sp, fontWeight = FontWeight.ExtraBold, color = Color.White, letterSpacing = 6.sp)
            Text("PRO AUDIO ENGINE", fontSize = 15.sp, color = Color(0xFF00E5FF), letterSpacing = 4.sp)
            Spacer(Modifier.height(12.dp))
            Text("INITIALIZING GLOBAL DSP (SESSION 0)...", fontSize = 11.sp, color = Color(0xFF00E676))
            Spacer(Modifier.weight(1f))
            LedStrip(0.9f)
        }
        return
    }

    Column(Modifier.fillMaxSize().background(bg)) {
        LedStrip((pL + pR) / 2f)
        Row(
            Modifier.fillMaxWidth().height(46.dp).background(Color(0xFF181B1F)).padding(horizontal = 12.dp),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.SpaceBetween
        ) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Text("OLIVIA", color = Color.White, fontWeight = FontWeight.Bold, fontSize = 16.sp)
                Spacer(Modifier.width(6.dp))
                Text("PRO AUDIO ENGINE", color = Color(0xFF00E5FF), fontSize = 11.sp)
            }
            Text(
                if (bypass) "BYPASSED" else "SESSION 0 • ACTIVE",
                color = if (bypass) Color(0xFFFFAB00) else Color(0xFF00E676),
                fontSize = 11.sp,
                fontWeight = FontWeight.Bold
            )
            Button(
                onClick = { bypass = !bypass; OliviaDspManager.setBypass(bypass) },
                colors = ButtonDefaults.buttonColors(containerColor = if (bypass) Color.Red else Color(0xFF2E353D)),
                modifier = Modifier.height(30.dp),
                contentPadding = PaddingValues(horizontal = 10.dp)
            ) {
                Text("BYPASS", fontSize = 10.sp, color = Color.White)
            }
        }

        Row(Modifier.weight(1f).fillMaxWidth().padding(6.dp)) {
            val tabs = listOf("MIXER", "EQ 31-BAND", "DLMS 4-WAY", "KARAOKE MIC", "PRESET")
            Column(
                Modifier.width(105.dp).fillMaxHeight().background(Color(0xFF1C2024), RoundedCornerShape(8.dp)).padding(6.dp),
                verticalArrangement = Arrangement.spacedBy(6.dp)
            ) {
                tabs.forEachIndexed { i, t ->
                    val act = tab == i
                    Box(
                        Modifier.weight(1f).fillMaxWidth()
                            .background(if (act) Color(0xFF00C853) else Color(0xFF2C323B), RoundedCornerShape(6.dp))
                            .clickable { tab = i },
                        contentAlignment = Alignment.Center
                    ) {
                        Text(t, color = if (act) Color.Black else Color.White, fontSize = 10.sp, fontWeight = FontWeight.Bold)
                    }
                }
            }
            Spacer(Modifier.width(8.dp))
            Box(Modifier.weight(1f).fillMaxHeight().background(Color(0xFF1F2429), RoundedCornerShape(8.dp)).padding(8.dp)) {
                when (tab) {
                    0 -> MixerTab(pL, pR)
                    1 -> EqTab(spec)
                    2 -> DlmsTab()
                    3 -> MicTab()
                    4 -> PresetTab()
                }
            }
        }
        LedStrip((pL + pR) / 2f)
    }
}

@Composable
fun LedStrip(lv: Float) {
    val a = (0.35f + lv * 0.65f).coerceIn(0.35f, 1f)
    Box(
        Modifier.fillMaxWidth().height(5.dp).background(
            Brush.horizontalGradient(
                listOf(Color(0xFF00E5FF).copy(a), Color(0xFF00E676).copy(a), Color(0xFFFFAB00).copy(a), Color(0xFFFF1744).copy(a))
            )
        )
    )
}

@Composable
fun MixerTab(pL: Float, pR: Float) {
    var bass by remember { mutableFloatStateOf(0f) }
    var virt by remember { mutableFloatStateOf(0f) }
    var pre by remember { mutableFloatStateOf(0f) }
    var sub by remember { mutableFloatStateOf(0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        ModuleBox("STEREO & ENHANCER", Modifier.weight(1.2f).fillMaxHeight()) {
            Column {
                Text("Bass Boost: ${(bass / 10).toInt()}%", color = Color.LightGray, fontSize = 11.sp)
                Slider(bass, { bass = it; OliviaDspManager.setBass(it.toInt().toShort()) }, valueRange = 0f..1000f)
                Text("Stereo Widener: ${(virt / 10).toInt()}%", color = Color.LightGray, fontSize = 11.sp)
                Slider(virt, { virt = it; OliviaDspManager.setVirt(it.toInt().toShort()) }, valueRange = 0f..1000f)
            }
        }
        ModuleBox("PRE-GAIN, SUB & VU METER", Modifier.weight(1f).fillMaxHeight()) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                FaderCol("PRE-GAIN", "${pre.toInt()}dB", pre, -12f..12f) { pre = it; OliviaDspManager.setPreGain(it) }
                FaderCol("SUB", "${sub.toInt()}dB", sub, -15f..15f) { sub = it; OliviaDspManager.setWay(0, it) }
                Row(horizontalArrangement = Arrangement.spacedBy(4.dp)) { VuBar(pL, "L"); VuBar(pR, "R") }
            }
        }
    }
}

@Composable
fun EqTab(spec: List<Float>) {
    val vals = remember { mutableStateListOf(*Array(31) { 0f }) }
    Column(Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween) {
            Text("31-BAND GRAPHIC EQ & RTA LED", color = Color(0xFF00E5FF), fontSize = 11.sp, fontWeight = FontWeight.Bold)
            Button(onClick = { for (i in 0..30) { vals[i] = 0f; OliviaDspManager.setBand(i, 0f) } }, modifier = Modifier.height(26.dp)) {
                Text("FLAT", fontSize = 10.sp)
            }
        }
        LazyRow(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(6.dp)) {
            items(31) { i ->
                Column(
                    Modifier.width(42.dp).fillMaxHeight().background(Color(0xFF16191D), RoundedCornerShape(4.dp)).padding(4.dp),
                    horizontalAlignment = Alignment.CenterHorizontally
                ) {
                    Text("${vals[i].toInt()}", color = Color(0xFF00E676), fontSize = 9.sp)
                    Box(Modifier.weight(1f), contentAlignment = Alignment.Center) {
                        VuBar(spec[i], "")
                        Slider(vals[i], { vals[i] = it; OliviaDspManager.setBand(i, it) }, valueRange = -15f..15f, modifier = Modifier.width(110.dp))
                    }
                    Text(OliviaDspManager.labels[i], color = Color.LightGray, fontSize = 8.sp)
                }
            }
        }
    }
}

@Composable
fun DlmsTab() {
    val names = listOf("SUB (20-80Hz)", "LOW (80-250Hz)", "MID (250-2.5k)", "HIGH (2.5k-20k)")
    val g = remember { mutableStateListOf(0f, 0f, 0f, 0f) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
        names.forEachIndexed { i, n ->
            ModuleBox(n, Modifier.weight(1f).fillMaxHeight()) {
                Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceBetween) {
                    Text("${g[i].toInt()} dB", color = Color(0xFF00E5FF), fontWeight = FontWeight.Bold)
                    Slider(g[i], { g[i] = it; OliviaDspManager.setWay(i, it) }, valueRange = -15f..15f)
