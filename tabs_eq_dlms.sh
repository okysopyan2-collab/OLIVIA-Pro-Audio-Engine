#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaEqDlmsTabs.kt
package com.olivia.audioengine
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*

@Composable
fun RightMasterColumn(pL: Float, pR: Float) {
    var master by remember { mutableFloatStateOf(0f) }
    MetallicModuleBox("MASTER", Modifier.width(88.dp).fillMaxHeight()) {
        Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceBetween) {
            Row(verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(6.dp).background(Color(0xFFFF1744), CircleShape)); Spacer(Modifier.width(4.dp)); Text("CLIP", color = Color.White, fontSize = 7.sp, fontWeight = FontWeight.Bold) }
            Row(Modifier.weight(1.1f).padding(vertical = 2.dp), horizontalArrangement = Arrangement.spacedBy(4.dp)) { VuBar(pL, "L"); VuBar(pR, "R") }
            Box(Modifier.fillMaxWidth().background(Color(0xFF061216), RoundedCornerShape(3.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(3.dp)).padding(vertical = 2.dp), contentAlignment = Alignment.Center) {
                Text("96kHz / 32-bit\nGLOBAL ENGINE", color = Color(0xFF00E5FF), fontSize = 5.5.sp, fontWeight = FontWeight.Bold, lineHeight = 6.5.sp)
            }
            Box(Modifier.weight(1.2f)) { VerticalFader3D("MASTER OUT", master, -60f..10f) { master = it } }
        }
    }
}

@Composable
fun ProEqTab(spec: List<Float>, pL: Float = 0.5f, pR: Float = 0.5f) {
    var freq by remember { mutableFloatStateOf(420f) }; var gain by remember { mutableFloatStateOf(3.5f) }; var qVal by remember { mutableFloatStateOf(1.8f) }; var isPeq by remember { mutableStateOf(true) }
    val vals = remember { mutableStateListOf(*Array(31) { 0f }) }
    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Row(Modifier.weight(1.05f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                MetallicModuleBox("PARAMETRIC EQ (PEQ)", Modifier.weight(0.75f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) { RotaryKnob3D("FREQ (Hz)", freq, 20f..2000f, Color(0xFF00E5FF), 34.dp) { freq = it }; Text("${freq.toInt()}Hz", color = Color(0xFF00E5FF), fontSize = 6.5.sp) }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) { RotaryKnob3D("GAIN (dB)", gain, -15f..15f, Color(0xFFFFAB00), 34.dp) { gain = it; OliviaDspManager.setBand(10, it) }; Text("${String.format("%.1f", gain)}dB", color = Color(0xFF00E676), fontSize = 6.5.sp) }
                        }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) { RotaryKnob3D("Q-FACTOR", qVal, 0.5f..10f, Color(0xFF00E676), 34.dp) { qVal = it }; Text(String.format("%.1f", qVal), color = Color.White, fontSize = 6.5.sp) }
                            LedPushButton(if (isPeq) "PEQ/GEQ" else "GEQ ONLY", isPeq, Color(0xFF00E5FF)) { isPeq = !isPeq }
                        }
                    }
                }
                MetallicModuleBox("PARAMETRIC EQ - 6 BAND PEQ ACTIVE", Modifier.weight(1.35f).fillMaxHeight()) {
                    Canvas(Modifier.fillMaxSize().background(Color(0xFF071318), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(6.dp)) {
                        val w = size.width; val h = size.height; val mid = h * 0.52f
                        for (i in 1..6) drawLine(Color(0xFF122C36), Offset(w * i / 7f, 0f), Offset(w * i / 7f, h), 1f)
                        drawLine(Color(0xFF1D4654), Offset(0f, mid), Offset(w, mid), 1.5f)
                        val pts = listOf(Offset(w * 0.12f, mid + 8f), Offset(w * 0.28f, mid - 22f), Offset(w * 0.45f, mid - 28f - gain), Offset(w * 0.60f, mid - 12f), Offset(w * 0.75f, mid + 14f), Offset(w * 0.90f, mid - 24f))
                        val path = Path().apply { moveTo(0f, mid + 12f); pts.forEach { lineTo(it.x, it.y) }; lineTo(w, mid - 26f) }
                        drawPath(path, Brush.horizontalGradient(listOf(Color(0xFFFFAB00), Color(0xFF00E5FF))), style = Stroke(2.2.dp.toPx()))
                        pts.forEachIndexed { idx, pt -> drawCircle(Color(0xFF071318), 7.dp.toPx(), pt); drawCircle(if (idx < 3) Color(0xFFFFAB00) else Color(0xFF00E5FF), 7.dp.toPx(), pt, style = Stroke(1.5.dp.toPx())) }
                    }
                }
            }
            MetallicModuleBox("31-BAND GRAPHIC EQ (GEQ)", Modifier.weight(0.95f).fillMaxWidth()) {
                LazyRow(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(3.dp)) {
                    items(31) { i -> Column(Modifier.width(34.dp).fillMaxHeight().background(Color(0xFF12151A), RoundedCornerShape(3.dp)).border(0.8.dp, Color(0xFF3E4652), RoundedCornerShape(3.dp)).padding(1.dp), horizontalAlignment = Alignment.CenterHorizontally) { Row(Modifier.weight(1f).fillMaxSize(), horizontalArrangement = Arrangement.Center) { VuBar(spec[i], ""); VerticalFader3D(OliviaDspManager.labels[i], vals[i], -15f..15f) { vals[i] = it; OliviaDspManager.setBand(i, it) } } } }
                }
            }
        }
        RightMasterColumn(pL, pR)
    }
}

@Composable
fun ProDlmsTab(pL: Float = 0.5f, pR: Float = 0.5f) {
    val names = listOf("SUB (20 - 80 Hz)", "LOW (80 - 250 Hz)", "MID (250 Hz - 2.5 kHz)", "HIGH (2.5k - 20 kHz)")
    val colors = listOf(Color(0xFF00E5FF), Color(0xFF00E676), Color(0xFFFFAB00), Color(0xFFFF1744))
    val g = remember { mutableStateListOf(-2.5f, 1.0f, 0.0f, -1.5f) }; val lim = remember { mutableStateListOf(50f, 60f, 55f, 45f) }; val del = remember { mutableStateListOf(0.0f, 1.2f, 0.8f, 0.4f) }
    val mutes = remember { mutableStateListOf(false, false, false, false) }; val solos = remember { mutableStateListOf(false, false, false, false) }; val phases = remember { mutableStateListOf(false, false, false, false) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Box(Modifier.fillMaxWidth().height(64.dp).background(Color(0xFF071318), RoundedCornerShape(5.dp)).border(1.5.dp, Color(0xFF00838F), RoundedCornerShape(5.dp)).padding(4.dp)) {
                Canvas(Modifier.fillMaxSize()) {
                    val w = size.width; val h = size.height; val topY = h * 0.25f
                    val spans = listOf(0.05f to 0.32f, 0.22f to 0.55f, 0.45f to 0.78f, 0.68f to 0.96f)
                    spans.forEachIndexed { idx, (s, e) ->
                        val p = Path().apply { moveTo(w * s, h); cubicTo(w * (s + 0.06f), topY, w * (e - 0.06f), topY, w * e, h) }
                        drawPath(p, colors[idx], style = Stroke(2.dp.toPx()))
                    }
                }
                Text("4-WAY CROSSOVER ACTIVE / LINKWITZ-RILEY 24dB/OCT", color = Color(0xFFCBD5E1), fontSize = 6.5.sp, fontWeight = FontWeight.Bold, modifier = Modifier.align(Alignment.BottomCenter))
            }
            Row(Modifier.weight(1f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(4.dp)) {
                names.forEachIndexed { i, n ->
                    MetallicModuleBox(n, Modifier.weight(1f).fillMaxHeight()) {
                        Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceBetween) {
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                                RotaryKnob3D("FREQ", 50f, 20f..100f, colors[i], 28.dp) {}
                                RotaryKnob3D("LIMIT", lim[i], 0f..100f, Color(0xFFFFAB00), 28.dp) { lim[i] = it }
                                RotaryKnob3D("DELAY", del[i], 0f..10f, Color(0xFF00E5FF), 28.dp) { del[i] = it }
                            }
                            Text("+${String.format("%.1f", del[i])}ms", color = Color(0xFF00E5FF), fontSize = 6.5.sp, fontWeight = FontWeight.Bold)
                            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                                Box(Modifier.size(16.dp).background(if (mutes[i]) Color(0xFFFF1744) else Color(0xFF3A181D), CircleShape).border(1.dp, Color.White, CircleShape).clickable { mutes[i] = !mutes[i] }, contentAlignment = Alignment.Center) { Text("M", color = Color.White, fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                                Box(Modifier.size(16.dp).background(if (solos[i]) Color(0xFFFF9100) else Color(0xFF382612), CircleShape).border(1.dp, Color.White, CircleShape).clickable { solos[i] = !solos[i] }, contentAlignment = Alignment.Center) { Text("S", color = Color.White, fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                                Box(Modifier.size(16.dp).background(if (phases[i]) Color(0xFF00E5FF) else Color(0xFF102A33), CircleShape).border(1.dp, Color.White, CircleShape).clickable { phases[i] = !phases[i] }, contentAlignment = Alignment.Center) { Text("Ø", color = Color.White, fontSize = 6.5.sp, fontWeight = FontWeight.Bold) }
                            }
                            Row(Modifier.weight(1f).padding(vertical = 2.dp), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                                VuBar(pL, ""); VerticalFader3D("GAIN", g[i], -60f..12f) { g[i] = it; if (!mutes[i]) OliviaDspManager.setWay(i, it) }; VuBar(pR, "")
                            }
                            Text("GAIN: ${String.format("%.1f", g[i])} dB", color = Color(0xFFE2E8F0), fontSize = 6.5.sp, fontWeight = FontWeight.Bold)
                        }
                    }
                }
            }
        }
        RightMasterColumn(pL, pR)
    }
}
EOF
