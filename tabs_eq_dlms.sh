#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaEqDlmsTabs.kt
package com.olivia.audioengine
import android.graphics.Paint
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.gestures.detectVerticalDragGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.geometry.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlin.math.hypot
import kotlin.math.sin

@Composable
fun LcdValueBox(text: String, color: Color = Color(0xFF00E5FF)) {
    Box(Modifier.background(Color(0xFF061216), RoundedCornerShape(3.dp)).border(1.dp, Color(0xFF475569), RoundedCornerShape(3.dp)).padding(horizontal = 6.dp, vertical = 1.dp)) {
        Text(text, color = color, fontSize = 6.5.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun RightMasterColumn(pL: Float, pR: Float) {
    var master by remember { mutableFloatStateOf(0f) }
    val scaleNums = listOf("15", "12", "9", "6", "3", "0", "-6", "-12", "-18", "-24", "-36", "-46", "-56")
    MetallicModuleBox("MASTER", Modifier.width(86.dp).fillMaxHeight()) {
        Column(Modifier.fillMaxSize(), horizontalAlignment = Alignment.CenterHorizontally, verticalArrangement = Arrangement.SpaceBetween) {
            Row(verticalAlignment = Alignment.CenterVertically) { Box(Modifier.size(6.dp).background(Color(0xFFFF1744), CircleShape)); Spacer(Modifier.width(4.dp)); Text("CLIP", color = Color.White, fontSize = 7.sp, fontWeight = FontWeight.Bold) }
            Row(Modifier.weight(1.15f).padding(vertical = 2.dp), horizontalArrangement = Arrangement.spacedBy(3.dp), verticalAlignment = Alignment.CenterVertically) {
                VuBar(pL, "L")
                Column(Modifier.fillMaxHeight().padding(top = 10.dp), verticalArrangement = Arrangement.SpaceBetween, horizontalAlignment = Alignment.CenterHorizontally) {
                    scaleNums.forEach { Text(it, color = Color(0xFF94A3B8), fontSize = 5.sp, fontWeight = FontWeight.Bold) }
                }
                VuBar(pR, "R")
            }
            Box(Modifier.fillMaxWidth().background(Color(0xFF061216), RoundedCornerShape(3.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(3.dp)).padding(vertical = 2.dp), contentAlignment = Alignment.Center) {
                Text("96kHz / 32-bit\nGLOBAL ENGINE", color = Color(0xFF00E5FF), fontSize = 5.5.sp, fontWeight = FontWeight.Bold, lineHeight = 6.5.sp)
            }
            Box(Modifier.weight(1.15f)) { VerticalFader3D("MASTER OUT", master, -60f..10f) { master = it } }
        }
    }
}

@Composable
fun ProEqTab(spec: List<Float>, pL: Float = 0.5f, pR: Float = 0.5f) {
    var selBand by remember { mutableIntStateOf(2) }
    var isPeq by remember { mutableStateOf(true) }
    val peqFreqs = remember { mutableStateListOf(40f, 120f, 420f, 1200f, 3500f, 12000f) }
    val peqGains = remember { mutableStateListOf(-2f, 4f, 6f, 2f, -3f, 5f) }
    val peqQs = remember { mutableStateListOf(1.5f, 1.8f, 1.8f, 2.0f, 2.2f, 1.6f) }
    val peqBandIdx = intArrayOf(3, 8, 13, 18, 22, 28)
    val vals = remember { mutableStateListOf(*Array(31) { 0f }) }

    Row(Modifier.fillMaxSize(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
        Column(Modifier.weight(1f).fillMaxHeight(), verticalArrangement = Arrangement.spacedBy(5.dp)) {
            Row(Modifier.weight(1.05f).fillMaxWidth(), horizontalArrangement = Arrangement.spacedBy(5.dp)) {
                MetallicModuleBox("PARAMETRIC EQ (BAND #${selBand + 1})", Modifier.weight(0.75f).fillMaxHeight()) {
                    Column(Modifier.fillMaxSize(), verticalArrangement = Arrangement.SpaceEvenly) {
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                RotaryKnob3D("FREQ (Hz)", peqFreqs[selBand], 20f..16000f, Color(0xFF00E5FF), 32.dp) { peqFreqs[selBand] = it }
                                LcdValueBox("${peqFreqs[selBand].toInt()}Hz")
                            }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                RotaryKnob3D("GAIN (dB)", peqGains[selBand], -15f..15f, Color(0xFFFFAB00), 32.dp) {
                                    peqGains[selBand] = it; OliviaDspManager.setBand(peqBandIdx[selBand], it)
                                }
                                LcdValueBox("${if (peqGains[selBand] >= 0) "+" else ""}${String.format("%.1f", peqGains[selBand])}dB", Color(0xFF00E676))
                            }
                        }
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceEvenly, verticalAlignment = Alignment.CenterVertically) {
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                RotaryKnob3D("Q-FACTOR", peqQs[selBand], 0.5f..10f, Color(0xFF00E676), 32.dp) { peqQs[selBand] = it }
                                LcdValueBox(String.format("%.1f", peqQs[selBand]), Color.White)
                            }
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Text("MODE:", color = Color(0xFFCBD5E1), fontSize = 6.sp, fontWeight = FontWeight.Bold)
                                LedPushButton(if (isPeq) "PEQ / GEQ" else "GEQ", isPeq, Color(0xFF00E5FF)) { isPeq = !isPeq }
                            }
                        }
                    }
                }
                MetallicModuleBox("PARAMETRIC EQ - 6 BAND PEQ ACTIVE", Modifier.weight(1.4f).fillMaxHeight()) {
                    val xFracs = floatArrayOf(0.12f, 0.28f, 0.45f, 0.60f, 0.75f, 0.90f)
                    Canvas(Modifier.fillMaxSize().background(Color(0xFF071318), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(6.dp)
                        .pointerInput(Unit) {
                            detectTapGestures { off ->
                                val w = size.width - 22.dp.toPx(); val h = size.height - 10.dp.toPx(); val mid = h * 0.5f
                                var best = -1; var minD = 999f
                                for (idx in 0..5) {
                                    val px = w * xFracs[idx]; val py = mid - (peqGains[idx] / 15f) * (mid * 0.75f)
                                    val d = hypot(off.x - px, off.y - py)
                                    if (d < minD) { minD = d; best = idx }
                                }
                                if (best != -1 && minD < 60.dp.toPx()) selBand = best
                            }
                        }
                        .pointerInput(Unit) {
                            detectDragGestures(
                                onDragStart = { off ->
                                    val w = size.width - 22.dp.toPx(); val h = size.height - 10.dp.toPx(); val mid = h * 0.5f
                                    var best = -1; var minD = 999f
                                    for (idx in 0..5) {
                                        val px = w * xFracs[idx]; val py = mid - (peqGains[idx] / 15f) * (mid * 0.75f)
                                        val d = hypot(off.x - px, off.y - py)
                                        if (d < minD) { minD = d; best = idx }
                                    }
                                    if (best != -1) selBand = best
                                },
                                onDrag = { change, _ ->
                                    change.consume()
                                    val h = (size.height - 10.dp.toPx()).coerceAtLeast(10f); val mid = h * 0.5f
                                    val gNew = (((mid - change.position.y) / (mid * 0.75f)) * 15f).coerceIn(-15f, 15f)
                                    peqGains[selBand] = gNew
                                    OliviaDspManager.setBand(peqBandIdx[selBand], gNew)
                                }
                            )
                        }) {
                        val w = size.width - 22.dp.toPx(); val h = size.height - 10.dp.toPx(); val mid = h * 0.5f
                        for (i in 1..7) drawLine(Color(0xFF102832), Offset(w * i / 8f, 0f), Offset(w * i / 8f, h), 1f)
                        for (j in 0..4) drawLine(Color(0xFF102832), Offset(0f, h * j / 4f), Offset(w, h * j / 4f), 1f)
                        val rta = Path().apply { moveTo(0f, h); for (x in 0..40) { val px = w * (x / 40f); val py = mid + 14f + sin(x * 0.7f) * 12f; lineTo(px, py) }; lineTo(w, h); close() }
                        drawPath(rta, Color(0xFF385A66).copy(0.35f))
                        val pts = (0..5).map { idx -> Offset(w * xFracs[idx], mid - (peqGains[idx] / 15f) * (mid * 0.75f)) }
                        val path = Path().apply { moveTo(0f, mid); pts.forEach { lineTo(it.x, it.y) }; lineTo(w, mid) }
                        drawPath(path, Brush.horizontalGradient(listOf(Color(0xFFFFAB00), Color(0xFF00E5FF))), style = Stroke(2.2.dp.toPx()))
                        val paint = Paint().apply { color = android.graphics.Color.WHITE; textSize = 18f; isAntiAlias = true; textAlign = Paint.Align.CENTER }
                        pts.forEachIndexed { idx, pt ->
                            val isSel = idx == selBand
                            val c = if (isSel) Color.White else if (idx < 3) Color(0xFFFFAB00) else Color(0xFF00E5FF)
                            drawCircle(if (isSel) Color(0xFF00C853) else Color(0xFF071318), 7.5.dp.toPx(), pt)
                            drawCircle(c, 7.5.dp.toPx(), pt, style = Stroke(if (isSel) 2.2.dp.toPx() else 1.5.dp.toPx()))
                            drawContext.canvas.nativeCanvas.drawText("${idx + 1}", pt.x, pt.y + 6f, paint.apply { textSize = 18f })
                            val fStr = if (peqFreqs[idx] >= 1000f) "${String.format("%.1f", peqFreqs[idx] / 1000f)}kHz" else "${peqFreqs[idx].toInt()}Hz"
                            drawContext.canvas.nativeCanvas.drawText("#${idx + 1}: $fStr", pt.x, pt.y + (if (peqGains[idx] < 0) 24f else -16f), paint.apply { textSize = 14f })
                        }
                    }
                }
            }
            MetallicModuleBox("31-BAND GRAPHIC EQ (GEQ)", Modifier.weight(0.95f).fillMaxWidth()) {
                LazyRow(Modifier.fillMaxSize().background(Color(0xFF101318), RoundedCornerShape(4.dp)).padding(horizontal = 3.dp, vertical = 2.dp), horizontalArrangement = Arrangement.spacedBy(2.dp)) {
                    items(31) { i ->
                        val norm = ((vals[i] + 15f) / 30f).coerceIn(0f, 1f)
                        Column(Modifier.width(28.dp).fillMaxHeight(), horizontalAlignment = Alignment.CenterHorizontally) {
                            Text(OliviaDspManager.labels[i], color = Color(0xFFCBD5E1), fontSize = 5.5.sp, fontWeight = FontWeight.Bold)
                            Box(Modifier.weight(1f).fillMaxWidth()
                                .pointerInput(i) { detectTapGestures { off -> val pad = 6.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val n = (1f - ((off.y - pad) / th)).coerceIn(0f, 1f); val v = -15f + n * 30f; vals[i] = v; OliviaDspManager.setBand(i, v) } }
                                .pointerInput(i) { detectVerticalDragGestures { change, _ -> change.consume(); val pad = 6.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val n = (1f - ((change.position.y - pad) / th)).coerceIn(0f, 1f); val v = -15f + n * 30f; vals[i] = v; OliviaDspManager.setBand(i, v) } }, contentAlignment = Alignment.Center) {
                                Column(Modifier.width(5.dp).fillMaxHeight().padding(vertical = 6.dp).background(Color(0xFF06080A)).padding(0.5.dp), verticalArrangement = Arrangement.spacedBy(1.dp, Alignment.Bottom)) {
                                    val act = ((spec[i].coerceAtLeast(norm * 0.65f)) * 14).toInt()
                                    for (led in 14 downTo 1) { val lc = when { led > 11 -> Color(0xFFFF1744); led > 8 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }; Box(Modifier.fillMaxWidth().weight(1f).background(if (led <= act) lc else lc.copy(0.15f))) }
                                }
                                Canvas(Modifier.fillMaxSize()) { val pad = 6.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val cy = pad + th * (1f - norm); val cw = 20.dp.toPx(); val ch = 12.dp.toPx(); drawRoundRect(Brush.verticalGradient(listOf(Color(0xFFF8FAFC), Color(0xFF64748B), Color(0xFF1E293B), Color(0xFFCBD5E1))), Offset(center.x - cw / 2f, cy - ch / 2f), Size(cw, ch), CornerRadius(2.dp.toPx())); drawLine(Color.Black, Offset(center.x - cw / 2f + 2f, cy), Offset(center.x + cw / 2f - 2f, cy), 1.5.dp.toPx()) }
                            }
                            Text(OliviaDspManager.labels[i], color = Color(0xFF94A3B8), fontSize = 5.5.sp)
                        }
                    }
                }
            }
        }
        RightMasterColumn(pL, pR)
    }
}
EOF
