#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaExtraTabs.kt
package com.olivia.audioengine
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*

@Composable
fun ProMixerTab(pL: Float, pR: Float) {
    var gate by remember { mutableFloatStateOf(-45f) }; var ratio by remember { mutableFloatStateOf(40f) }; var atk by remember { mutableFloatStateOf(15f) }; var rel by remember { mutableFloatStateOf(60f) }
    var bass by remember { mutableFloatStateOf(0f) }; var subP by remember { mutableFloatStateOf(30f) }; var wid by remember { mutableFloatStateOf(0f) }; var bal by remember { mutableFloatStateOf(0f) }
    var softKnee by remember { mutableStateOf(true) }; var autoGain by remember { mutableStateOf(true) }; var subOn by remember { mutableStateOf(true) }
    var pre by remember { mutableFloatStateOf(0f) }; var sub by remember { mutableFloatStateOf(0f) }; var master by remember { mutableFloatStateOf(0f) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1.65f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            MetallicModuleBox("NOISE GATE & DYNAMICS COMPRESSOR", Modifier.weight(1f).fillMaxWidth()) {
                Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                    RotaryKnob3D("GATE THR", gate, -60f..0f, Color(0xFF00E676), 38.dp) { gate = it }
                    RotaryKnob3D("RATIO", ratio, 0f..100f, Color(0xFF00E5FF), 38.dp) { ratio = it }
                    RotaryKnob3D("ATTACK", atk, 0f..100f, Color(0xFF00E676), 38.dp) { atk = it }
                    RotaryKnob3D("RELEASE", rel, 0f..100f, Color(0xFFFFAB00), 38.dp) { rel = it }
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(4.dp)) {
                        CompressorGraphLcd(gate, ratio, Modifier.width(86.dp).height(52.dp))
                        Row(horizontalArrangement = Arrangement.spacedBy(3.dp)) { LedPushButton("KNEE", softKnee) { softKnee = !softKnee }; LedPushButton("AUTO", autoGain, Color(0xFF00E5FF)) { autoGain = !autoGain } }
                    }
                }
            }
            MetallicModuleBox("STEREO WIDENER & SUBHARMONIC ENHANCER", Modifier.weight(1f).fillMaxWidth()) {
                Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                    RotaryKnob3D("BASS BOOST", bass, 0f..1000f, Color(0xFF00E676), 40.dp) { bass = it; OliviaDspManager.setBass(it.toInt().toShort()) }
                    RotaryKnob3D("SUB PUNCH", subP, 0f..100f, Color(0xFFFF1744), 40.dp) { subP = it }
                    RotaryKnob3D("WIDENER", wid, 0f..1000f, Color(0xFF00E5FF), 40.dp) { wid = it; OliviaDspManager.setVirt(it.toInt().toShort()) }
                    RotaryKnob3D("L/R BAL", bal, -50f..50f, Color(0xFF00E676), 40.dp) { bal = it }
                    Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(5.dp)) {
                        LedPushButton("SUB SYNTH", subOn, Color(0xFFFF1744)) { subOn = !subOn }
                        Text("PHASE: 0°", color = Color(0xFF00E5FF), fontSize = 7.sp, fontWeight = FontWeight.Bold)
                    }
                }
            }
        }
        MetallicModuleBox("MASTER OUTPUTS", Modifier.weight(0.85f).fillMaxHeight()) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                VerticalFader3D("PRE-GAIN", pre, -60f..12f) { pre = it; OliviaDspManager.setPreGain(it) }
                VerticalFader3D("SUB LVL", sub, -60f..12f) { sub = it; OliviaDspManager.setWay(0, it) }
                VuBar(pL, "L"); VuBar(pR, "R")
                VerticalFader3D("MASTER", master, -60f..12f) { master = it }
            }
        }
    }
}

@Composable
fun ProEqTab(spec: List<Float>) {
    var peqMode by remember { mutableStateOf(false) }
    val vals = remember { mutableStateListOf(*Array(31) { 0f }) }
    var f1 by remember { mutableFloatStateOf(60f) }; var g1 by remember { mutableFloatStateOf(4f) }; var q1 by remember { mutableFloatStateOf(2.5f) }
    var f2 by remember { mutableFloatStateOf(1200f) }; var g2 by remember { mutableFloatStateOf(-2f) }; var q2 by remember { mutableFloatStateOf(4.0f) }

    MetallicModuleBox("HYBRID 31-BAND GRAPHIC EQ & 6-BAND PARAMETRIC EQ", Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(Modifier.fillMaxWidth().height(54.dp), horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                Canvas(Modifier.weight(1.4f).fillMaxHeight().background(Color(0xFF061014), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(4.dp)) {
                    val w = size.width; val h = size.height; val mid = h / 2f
                    drawLine(Color(0xFF163A45), Offset(0f, mid), Offset(w, mid), 1f)
                    val p = Path().apply {
                        moveTo(0f, mid - (vals[0] / 15f) * (mid * 0.8f))
                        for (i in 1..30) lineTo(w * (i / 30f), mid - (vals[i] / 15f) * (mid * 0.8f))
                    }
                    drawPath(p, Color(0xFF00E5FF), style = Stroke(2.dp.toPx()))
                }
                Row(Modifier.weight(1f), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                    RotaryKnob3D("PEQ FREQ", f1, 20f..2000f, Color(0xFF00E5FF), 34.dp) { f1 = it }
                    RotaryKnob3D("PEQ GAIN", g1, -15f..15f, Color(0xFF00E676), 34.dp) { g1 = it; OliviaDspManager.setBand(3, it) }
                    RotaryKnob3D("Q-FACTOR", q1, 0.5f..10f, Color(0xFFFFAB00), 34.dp) { q1 = it }
                    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) {
                        LedPushButton("PEQ ON", peqMode) { peqMode = !peqMode }
                        LedPushButton("FLAT", false, Color(0xFFFF1744)) { for (i in 0..30) { vals[i] = 0f; OliviaDspManager.setBand(i, 0f) } }
                    }
                }
            }
            LazyRow(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                items(31) { i ->
                    Column(Modifier.width(46.dp).fillMaxHeight().background(Color(0xFF12151A), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF3E4652), RoundedCornerShape(4.dp)).padding(2.dp), horizontalAlignment = Alignment.CenterHorizontally) {
                        Row(Modifier.weight(1f).fillMaxSize(), horizontalArrangement = Arrangement.Center) {
                            VuBar(spec[i], ""); VerticalFader3D(OliviaDspManager.labels[i], vals[i], -15f..15f) { vals[i] = it; OliviaDspManager.setBand(i, it) }
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun ProDlmsTab() {
    val names = listOf("WAY 1: SUB (20-80Hz)", "WAY 2: LOW (80-250Hz)", "WAY 3: MID (250-2.5k)", "WAY 4: HIGH (2.5k-20k)")
    val colors = listOf(Color(0xFFFF1744), Color(0xFFFF9100), Color(0xFF00E676), Color(0xFF00E5FF))
    val g = remember { mutableStateListOf(0f, 0f, 0f, 0f) }; val lim = remember { mutableStateListOf(-3f, -3f, -3f, -3f) }; val del = remember { mutableStateListOf(0f, 1.2f, 2.5f, 3.0f) }
    val mutes = remember { mutableStateListOf(false, false, false, false) }

    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Crossover4WayLcd(Modifier.fillMaxWidth().height(52.dp))
        Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            names.forEachIndexed { i, n ->
                MetallicModuleBox(n, Modifier.weight(1f).fillMaxHeight()) {
                    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                        Column(Modifier.fillMaxHeight(), verticalArrangement = Arrangement.SpaceEvenly, horizontalAlignment = Alignment.CenterHorizontally) {
                            RotaryKnob3D("LIMITER", lim[i], -24f..0f, colors[i], 36.dp) { lim[i] = it }
                            RotaryKnob3D("DELAY ms", del[i], 0f..20f, Color(0xFF00E5FF), 36.dp) { del[i] = it }
                            LedPushButton(if (mutes[i]) "MUTED" else "ACTIVE", !mutes[i], colors[i]) { mutes[i] = !mutes[i]; OliviaDspManager.setWay(i, if (mutes[i]) -60f else g[i]) }
                        }
                        VerticalFader3D("GAIN", g[i], -60f..12f) { g[i] = it; if (!mutes[i]) OliviaDspManager.setWay(i, it) }
                    }
                }
            }
        }
    }
}
EOF
