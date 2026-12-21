#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaExtraTabs.kt
package com.olivia.audioengine
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.CircleShape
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
    var gThr by remember { mutableFloatStateOf(-35f) }; var gRat by remember { mutableFloatStateOf(4f) }; var gAtk by remember { mutableFloatStateOf(30f) }
    var cThr by remember { mutableFloatStateOf(-12f) }; var cRat by remember { mutableFloatStateOf(3f) }; var cAtk by remember { mutableFloatStateOf(25f) }; var cRel by remember { mutableFloatStateOf(50f) }; var cGain by remember { mutableFloatStateOf(2f) }
    var bass by remember { mutableFloatStateOf(0f) }; var wid by remember { mutableFloatStateOf(0f) }; var loud by remember { mutableFloatStateOf(3f) }; var bal by remember { mutableFloatStateOf(0f) }; var amb by remember { mutableFloatStateOf(2f) }
    var subHarm by remember { mutableStateOf(false) }; var stExp by remember { mutableStateOf(false) }; var revOn by remember { mutableStateOf(true) }
    var pre by remember { mutableFloatStateOf(0f) }; var sub by remember { mutableFloatStateOf(0f) }; var master by remember { mutableFloatStateOf(0f) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1.65f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Row(Modifier.weight(1.1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                MetallicModuleBox("NOISE GATE / EXPANDER", Modifier.weight(0.85f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("THRESHOLD", gThr, -60f..0f, Color(0xFF00E676), 36.dp) { gThr = it }; RotaryKnob3D("RATIO", gRat, 1f..10f, Color(0xFF00E5FF), 36.dp) { gRat = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                            RotaryKnob3D("ATK/REL", gAtk, 0f..100f, Color(0xFF00E676), 36.dp) { gAtk = it }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) { Box(Modifier.size(9.dp).background(Color(0xFFFF9100), CircleShape).border(1.dp, Color.White, CircleShape)); Spacer(Modifier.height(2.dp)); Text("GATE CLOSED\n/ ACTIVE", color = Color(0xFFCBD5E1), fontSize = 5.8.sp, fontWeight = FontWeight.Bold, lineHeight = 6.8.sp) }
                        }
                    }
                }
                MetallicModuleBox("COMPRESSOR & LIMITER", Modifier.weight(1.25f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("THRESHOLD", cThr, -30f..10f, Color(0xFF00E676), 34.dp) { cThr = it }; RotaryKnob3D("RATIO", cRat, 1f..10f, Color(0xFF00E5FF), 34.dp) { cRat = it }; RotaryKnob3D("ATTACK", cAtk, 0f..100f, Color(0xFF00E676), 34.dp) { cAtk = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                            RotaryKnob3D("RELEASE", cRel, 0f..100f, Color(0xFF00E676), 34.dp) { cRel = it }; RotaryKnob3D("MAKEUP", cGain, 0f..12f, Color(0xFF00E5FF), 34.dp) { cGain = it }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Row(Modifier.width(56.dp).height(8.dp).background(Color(0xFF080A0D)).padding(1.dp), horizontalArrangement = Arrangement.spacedBy(1.5.dp)) { for (i in 1..8) Box(Modifier.weight(1f).fillMaxHeight().background(if (i <= (pL * 8).toInt() + 2) Color(0xFFFF3D00) else Color(0xFF2B140E))) }
                                Text("GAIN REDUCTION", color = Color(0xFF94A3B8), fontSize = 5.5.sp, fontWeight = FontWeight.Bold)
                                Row(verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(6.dp).background(Color(0xFFFF1744), CircleShape)); Spacer(Modifier.width(3.dp)); Text("LIMIT", color = Color.White, fontSize = 6.sp, fontWeight = FontWeight.Bold) }
                            }
                        }
                    }
                }
            }
            MetallicModuleBox("STEREO & ENHANCER", Modifier.weight(0.9f).fillMaxWidth()) {
                Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceBetween) {
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                        RotaryKnob3D("BASS BOOST", bass, 0f..1000f, Color(0xFF00E676), 35.dp) { bass = it; OliviaDspManager.setBass(it.toInt().toShort()) }
                        RotaryKnob3D("WIDENER", wid, 0f..1000f, Color(0xFF00E5FF), 35.dp) { wid = it; OliviaDspManager.setVirt(it.toInt().toShort()) }
                        RotaryKnob3D("LOUDNESS", loud, 0f..10f, Color(0xFF00E676), 35.dp) { loud = it }
                        RotaryKnob3D("L/R BAL", bal, -50f..50f, Color(0xFF00E5FF), 35.dp) { bal = it }
                        RotaryKnob3D("AMBIENCE", amb, 0f..10f, Color(0xFF00E676), 35.dp) { amb = it }
                        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(3.dp)) {
                            LedPushButton("BYPASS", OliviaDspManager.bypassed, Color(0xFFFF1744)) { OliviaDspManager.setBypass(!OliviaDspManager.bypassed) }
                            Box(Modifier.background(Color(0xFF061216), RoundedCornerShape(3.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(3.dp)).padding(horizontal = 5.dp, vertical = 1.5.dp)) { Text("ENGINE ACTIVE", color = Color(0xFF00E676), fontSize = 5.5.sp, fontWeight = FontWeight.Bold) }
                        }
                    }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.clickable { subHarm = !subHarm }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (subHarm) Color(0xFF00E676) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("BASS SUB-HARMONIC", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                        Row(Modifier.clickable { stExp = !stExp }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (stExp) Color(0xFF00E5FF) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("STEREO EXPAND", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                        Row(Modifier.clickable { revOn = !revOn }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (revOn) Color(0xFF00E676) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("REVERB ON", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                    }
                }
            }
        }
        MetallicModuleBox("CHANNEL", Modifier.weight(0.68f).fillMaxHeight()) {
            Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                VerticalFader3D("PRE-GAIN", pre, -60f..12f) { pre = it; OliviaDspManager.setPreGain(it) }
                VerticalFader3D("SUBWOOFER", sub, -60f..12f) { sub = it; OliviaDspManager.setWay(0, it) }
                VuBar(pL, "L"); VuBar(pR, "R")
            }
        }
        MetallicModuleBox("MASTER OUT", Modifier.weight(0.32f).fillMaxHeight()) {
            Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { VerticalFader3D("OUT", master, -60f..20f) { master = it } }
        }
    }
}

@Composable
fun ProEqTab(spec: List<Float>) {
    var peqMode by remember { mutableStateOf(false) }; val vals = remember { mutableStateListOf(*Array(31) { 0f }) }; var f1 by remember { mutableFloatStateOf(60f) }; var g1 by remember { mutableFloatStateOf(4f) }; var q1 by remember { mutableFloatStateOf(2.5f) }
    MetallicModuleBox("HYBRID 31-BAND GRAPHIC EQ & 6-BAND PARAMETRIC EQ", Modifier.fillMaxSize()) {
        Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(4.dp)) {
            Row(Modifier.fillMaxWidth().height(54.dp), horizontalArrangement = Arrangement.spacedBy(6.dp), verticalAlignment = Alignment.CenterVertically) {
                Canvas(Modifier.weight(1.4f).fillMaxHeight().background(Color(0xFF061014), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(4.dp)) {
                    val w = size.width; val h = size.height; val mid = h / 2f; drawLine(Color(0xFF163A45), Offset(0f, mid), Offset(w, mid), 1f)
                    val p = Path().apply { moveTo(0f, mid - (vals[0] / 15f) * (mid * 0.8f)); for (i in 1..30) lineTo(w * (i / 30f), mid - (vals[i] / 15f) * (mid * 0.8f)) }
                    drawPath(p, Color(0xFF00E5FF), style = Stroke(2.dp.toPx()))
                }
                Row(Modifier.weight(1f), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                    RotaryKnob3D("PEQ FREQ", f1, 20f..2000f, Color(0xFF00E5FF), 34.dp) { f1 = it }; RotaryKnob3D("PEQ GAIN", g1, -15f..15f, Color(0xFF00E676), 34.dp) { g1 = it; OliviaDspManager.setBand(3, it) }; RotaryKnob3D("Q-FACTOR", q1, 0.5f..10f, Color(0xFFFFAB00), 34.dp) { q1 = it }
                    Column(verticalArrangement = Arrangement.spacedBy(3.dp)) { LedPushButton("PEQ ON", peqMode) { peqMode = !peqMode }; LedPushButton("FLAT", false, Color(0xFFFF1744)) { for (i in 0..30) { vals[i] = 0f; OliviaDspManager.setBand(i, 0f) } } }
                }
            }
            LazyRow(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                items(31) { i -> Column(Modifier.width(46.dp).fillMaxHeight().background(Color(0xFF12151A), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF3E4652), RoundedCornerShape(4.dp)).padding(2.dp), horizontalAlignment = Alignment.CenterHorizontally) { Row(Modifier.weight(1f).fillMaxSize(), horizontalArrangement = Arrangement.Center) { VuBar(spec[i], ""); VerticalFader3D(OliviaDspManager.labels[i], vals[i], -15f..15f) { vals[i] = it; OliviaDspManager.setBand(i, it) } } } }
            }
        }
    }
}

@Composable
fun ProDlmsTab() {
    val names = listOf("WAY 1: SUB (20-80Hz)", "WAY 2: LOW (80-250Hz)", "WAY 3: MID (250-2.5k)", "WAY 4: HIGH (2.5k-20k)"); val colors = listOf(Color(0xFFFF1744), Color(0xFFFF9100), Color(0xFF00E676), Color(0xFF00E5FF)); val g = remember { mutableStateListOf(0f, 0f, 0f, 0f) }; val lim = remember { mutableStateListOf(-3f, -3f, -3f, -3f) }; val del = remember { mutableStateListOf(0f, 1.2f, 2.5f, 3.0f) }; val mutes = remember { mutableStateListOf(false, false, false, false) }
    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
        Crossover4WayLcd(Modifier.fillMaxWidth().height(52.dp))
        Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
            names.forEachIndexed { i, n -> MetallicModuleBox(n, Modifier.weight(1f).fillMaxHeight()) { Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { Column(Modifier.fillMaxHeight(), verticalArrangement = Arrangement.SpaceEvenly, horizontalAlignment = Alignment.CenterHorizontally) { RotaryKnob3D("LIMITER", lim[i], -24f..0f, colors[i], 36.dp) { lim[i] = it }; RotaryKnob3D("DELAY ms", del[i], 0f..20f, Color(0xFF00E5FF), 36.dp) { del[i] = it }; LedPushButton(if (mutes[i]) "MUTED" else "ACTIVE", !mutes[i], colors[i]) { mutes[i] = !mutes[i]; OliviaDspManager.setWay(i, if (mutes[i]) -60f else g[i]) } }; VerticalFader3D("GAIN", g[i], -60f..12f) { g[i] = it; if (!mutes[i]) OliviaDspManager.setWay(i, it) } } } }
        }
    }
}
EOF
