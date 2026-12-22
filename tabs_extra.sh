#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaExtraTabs.kt
package com.olivia.audioengine
import android.graphics.Paint
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*

@Composable
fun ProMixerTab(pL: Float, pR: Float) {
    var gThr by remember { mutableFloatStateOf(OliviaDspManager.gateThresh) }; var gRat by remember { mutableFloatStateOf(4f) }; var gAtk by remember { mutableFloatStateOf(30f) }
    var cThr by remember { mutableFloatStateOf(-12f) }; var cRat by remember { mutableFloatStateOf(OliviaDspManager.compRatio) }; var cAtk by remember { mutableFloatStateOf(25f) }; var cRel by remember { mutableFloatStateOf(50f) }; var cGain by remember { mutableFloatStateOf(2f) }
    var bass by remember { mutableFloatStateOf(OliviaDspManager.bassVal) }; var wid by remember { mutableFloatStateOf(OliviaDspManager.virtVal) }; var loud by remember { mutableFloatStateOf(3f) }; var bal by remember { mutableFloatStateOf(0f) }; var amb by remember { mutableFloatStateOf(2f) }
    var subHarm by remember { mutableStateOf(false) }; var stExp by remember { mutableStateOf(false) }; var revOn by remember { mutableStateOf(true) }
    var pre by remember { mutableFloatStateOf(OliviaDspManager.preGainDb) }; var sub by remember { mutableFloatStateOf(OliviaDspManager.dlms[0]) }; var master by remember { mutableFloatStateOf(OliviaDspManager.masterGainDb) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1.65f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Row(Modifier.weight(1.1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                MetallicModuleBox("NOISE GATE / EXPANDER", Modifier.weight(0.85f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("THRESHOLD", gThr, -60f..0f, Color(0xFF00E676), 36.dp) { gThr = it; OliviaDspManager.gateThresh = it }; RotaryKnob3D("RATIO", gRat, 1f..10f, Color(0xFF00E5FF), 36.dp) { gRat = it } }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { RotaryKnob3D("ATK/REL", gAtk, 0f..100f, Color(0xFF00E676), 36.dp) { gAtk = it }; Column(horizontalAlignment = Alignment.CenterHorizontally) { Box(Modifier.size(9.dp).background(Color(0xFFFF9100), CircleShape).border(1.dp, Color.White, CircleShape)); Spacer(Modifier.height(2.dp)); Text("GATE CLOSED\n/ ACTIVE", color = Color(0xFFCBD5E1), fontSize = 5.8.sp, fontWeight = FontWeight.Bold, lineHeight = 6.8.sp) } }
                    }
                }
                MetallicModuleBox("COMPRESSOR & LIMITER", Modifier.weight(1.25f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) { RotaryKnob3D("THRESHOLD", cThr, -30f..10f, Color(0xFF00E676), 34.dp) { cThr = it }; RotaryKnob3D("RATIO", cRat, 1f..10f, Color(0xFF00E5FF), 34.dp) { cRat = it; OliviaDspManager.compRatio = it }; RotaryKnob3D("ATTACK", cAtk, 0f..100f, Color(0xFF00E676), 34.dp) { cAtk = it } }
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
                        RotaryKnob3D("BASS BOOST", bass, 0f..1000f, Color(0xFF00E676), 35.dp) { bass = it; OliviaDspManager.setBass(it.toInt().toShort()) }; RotaryKnob3D("WIDENER", wid, 0f..1000f, Color(0xFF00E5FF), 35.dp) { wid = it; OliviaDspManager.setVirt(it.toInt().toShort()) }; RotaryKnob3D("LOUDNESS", loud, 0f..10f, Color(0xFF00E676), 35.dp) { loud = it }; RotaryKnob3D("L/R BAL", bal, -50f..50f, Color(0xFF00E5FF), 35.dp) { bal = it }; RotaryKnob3D("AMBIENCE", amb, 0f..10f, Color(0xFF00E676), 35.dp) { amb = it }
                        Column(horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.spacedBy(3.dp)) { LedPushButton("BYPASS", OliviaDspManager.bypassed, Color(0xFFFF1744)) { OliviaDspManager.setBypass(!OliviaDspManager.bypassed) }; Box(Modifier.background(Color(0xFF061216), RoundedCornerShape(3.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(3.dp)).padding(horizontal = 5.dp, vertical = 1.5.dp)) { Text("ENGINE ACTIVE", color = Color(0xFF00E676), fontSize = 5.5.sp, fontWeight = FontWeight.Bold) } }
                    }
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.clickable { subHarm = !subHarm }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (subHarm) Color(0xFF00E676) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("BASS SUB-HARMONIC", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                        Row(Modifier.clickable { stExp = !stExp }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (stExp) Color(0xFF00E5FF) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("STEREO EXPAND", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                        Row(Modifier.clickable { revOn = !revOn }, verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(7.dp).background(if (revOn) Color(0xFF00E676) else Color(0xFF14171A), CircleShape).border(1.dp, Color.Gray, CircleShape)); Spacer(Modifier.width(4.dp)); Text("REVERB ON", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                    }
                }
            }
        }
        MetallicModuleBox("CHANNEL", Modifier.weight(0.68f).fillMaxHeight()) { Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { VerticalFader3D("PRE-GAIN", pre, -60f..12f) { pre = it; OliviaDspManager.setPreGain(it) }; VerticalFader3D("SUBWOOFER", sub, -60f..12f) { sub = it; OliviaDspManager.setWay(0, it) }; VuBar(pL, "L"); VuBar(pR, "R") } }
        MetallicModuleBox("MASTER OUT", Modifier.weight(0.32f).fillMaxHeight()) { Box(Modifier.fillMaxSize(), contentAlignment = Alignment.Center) { VerticalFader3D("OUT", master, -60f..20f) { master = it; OliviaDspManager.setMasterGain(it) } } }
    }
}

@Composable
fun ProDlmsTab(pL: Float = 0.5f, pR: Float = 0.5f) {
    val names = listOf("SUB (20 - 80 Hz)", "LOW (80 - 250 Hz)", "MID (250 Hz - 2.5 kHz)", "HIGH (2.5k - 20 kHz)")
    val bandTags = listOf("20-80 Hz", "80-250 Hz", "250-2.5 kHz", "HIGH-20 kHz")
    val colors = listOf(Color(0xFF00E5FF), Color(0xFF00E676), Color(0xFFFFAB00), Color(0xFFFF1744))
    val g = remember { mutableStateListOf(*OliviaDspManager.dlms.toTypedArray()) }; val lim = remember { mutableStateListOf(*OliviaDspManager.dlmsLim.toTypedArray()) }; val del = remember { mutableStateListOf(*OliviaDspManager.dlmsDel.toTypedArray()) }
    val mutes = remember { mutableStateListOf(*OliviaDspManager.dlmsMute.toTypedArray()) }; val solos = remember { mutableStateListOf(false, false, false, false) }; val phases = remember { mutableStateListOf(false, false, false, false) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Box(Modifier.fillMaxWidth().height(72.dp).background(Color(0xFF071318), RoundedCornerShape(5.dp)).border(1.5.dp, Color(0xFF00838F), RoundedCornerShape(5.dp)).padding(4.dp)) {
                Canvas(Modifier.fillMaxSize()) {
                    val w = size.width; val h = size.height - 10.dp.toPx(); val topY = h * 0.28f
                    for (i in 1..6) drawLine(Color(0xFF102832), Offset(w * i / 7f, 0f), Offset(w * i / 7f, h), 1f)
                    for (j in 0..3) drawLine(Color(0xFF102832), Offset(0f, h * j / 3f), Offset(w, h * j / 3f), 1f)
                    val spans = listOf(0.04f to 0.34f, 0.20f to 0.56f, 0.44f to 0.78f, 0.66f to 0.96f)
                    val paint = Paint().apply { textSize = 18f; isAntiAlias = true; textAlign = Paint.Align.CENTER; isFakeBoldText = true }
                    spans.forEachIndexed { idx, (s, e) ->
                        drawPath(Path().apply { moveTo(w * s, h); cubicTo(w * (s + 0.07f), topY, w * (e - 0.07f), topY, w * e, h); close() }, colors[idx].copy(alpha = 0.22f))
                        drawPath(Path().apply { moveTo(w * s, h); cubicTo(w * (s + 0.07f), topY, w * (e - 0.07f), topY, w * e, h) }, colors[idx], style = Stroke(2.2.dp.toPx()))
                        paint.color = android.graphics.Color.WHITE; drawContext.canvas.nativeCanvas.drawText(bandTags[idx], w * ((s + e) / 2f), topY - 4f, paint)
                    }
                }
                Text("4-WAY CROSSOVER ACTIVE / LINKWITZ-RILEY 24dB/OCT", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.align(Alignment.BottomCenter))
            }
            Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                names.forEachIndexed { i, n ->
                    MetallicModuleBox(n, Modifier.weight(1f).fillMaxHeight()) {
                        Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceBetween) {
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                                RotaryKnob3D("HPF/LPF", 50f, 20f..100f, colors[i], 28.dp) {}; RotaryKnob3D("LIMITER", lim[i], 0f..100f, Color(0xFFFFAB00), 28.dp) { lim[i] = it; OliviaDspManager.dlmsLim[i] = it }; RotaryKnob3D("DELAY", del[i], 0f..10f, Color(0xFF00E5FF), 28.dp) { del[i] = it; OliviaDspManager.dlmsDel[i] = it }
                            }
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                                Row(verticalAlignment = Alignment.CenterVertically) { Text("GR ", color = Color(0xFF94A3B8), fontSize = 5.5.sp, fontWeight = FontWeight.Bold); Row(Modifier.width(34.dp).height(5.dp).background(Color(0xFF080A0D)).padding(0.5.dp), horizontalArrangement = Arrangement.spacedBy(1.dp)) { for (b in 1..6) Box(Modifier.weight(1f).fillMaxHeight().background(if (b <= 3) Color(0xFF00E676) else Color(0xFF1A241E))) } }
                                LcdValueBox("+${String.format("%.1f", del[i])}ms")
                            }
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                                Column(horizontalAlignment = Alignment.CenterHorizontally) { Box(Modifier.size(16.dp).shadow(4.dp, CircleShape).background(if (mutes[i]) Color(0xFFFF1744) else Color(0xFF4A1820), CircleShape).border(1.dp, Color.White, CircleShape).clickable { mutes[i] = !mutes[i]; OliviaDspManager.dlmsMute[i] = mutes[i]; OliviaDspManager.setWay(i, if (mutes[i]) -60f else g[i]) }); Text("MUTE", color = Color(0xFFCBD5E1), fontSize = 5.sp, fontWeight = FontWeight.Bold) }
                                Column(horizontalAlignment = Alignment.CenterHorizontally) { Box(Modifier.size(16.dp).shadow(4.dp, CircleShape).background(if (solos[i]) Color(0xFFFF9100) else Color(0xFF4A2E12), CircleShape).border(1.dp, Color.White, CircleShape).clickable { solos[i] = !solos[i] }); Text("SOLO", color = Color(0xFFCBD5E1), fontSize = 5.sp, fontWeight = FontWeight.Bold) }
                                Column(horizontalAlignment = Alignment.CenterHorizontally) { Box(Modifier.size(16.dp).shadow(4.dp, CircleShape).background(if (phases[i]) Color(0xFF00E5FF) else Color(0xFF103442), CircleShape).border(1.dp, Color.White, CircleShape).clickable { phases[i] = !phases[i] }); Text("PHASE 180°", color = Color(0xFFCBD5E1), fontSize = 5.sp, fontWeight = FontWeight.Bold) }
                            }
                            Row(Modifier.weight(1f).padding(vertical = 1.dp), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) { VuBar(pL, ""); VerticalFader3D("GAIN", g[i], -60f..12f) { g[i] = it; OliviaDspManager.setWay(i, it) }; VuBar(pR, "") }
                            Text("GAIN: ${if (g[i] >= 0) "+" else ""}${String.format("%.1f", g[i])} dB", color = Color(0xFFF1F5F9), fontSize = 6.5.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
        RightMasterColumn(pL, pR)
    }
}
EOF
