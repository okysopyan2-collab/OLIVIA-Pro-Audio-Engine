#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaComponents.kt
package com.olivia.audioengine
import android.content.Intent
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlin.math.*

@Composable
fun MetallicModuleBox(title: String, mod: Modifier, content: @Composable () -> Unit) {
    Column(mod.shadow(6.dp, RoundedCornerShape(8.dp)).background(Brush.verticalGradient(listOf(Color(0xFF3E444C), Color(0xFF282D33), Color(0xFF1F2328))), RoundedCornerShape(8.dp)).border(1.5.dp, Brush.verticalGradient(listOf(Color(0xFF687380), Color(0xFF181B1F))), RoundedCornerShape(8.dp)).padding(8.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            ScrewHead(); Text(title, color = Color(0xFFD5DCE4), fontSize = 10.sp, fontWeight = FontWeight.ExtraBold); ScrewHead()
        }
        Spacer(Modifier.height(6.dp)); content()
    }
}

@Composable
fun ScrewHead() {
    Canvas(Modifier.size(8.dp)) {
        drawCircle(Brush.radialGradient(listOf(Color(0xFF78828E), Color(0xFF22262B))))
        drawLine(Color(0xFF14171A), Offset(2f, 2f), Offset(size.width - 2f, size.height - 2f), 1.5f)
    }
}

@Composable
fun RotaryKnob3D(label: String, value: Float, range: ClosedFloatingPointRange<Float>, accentColor: Color = Color(0xFF00E676), onValueChange: (Float) -> Unit) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(54.dp).pointerInput(range) {
            detectDragGestures { c, d -> c.consume(); val n = (norm - d.y / 140f).coerceIn(0f, 1f); onValueChange(range.start + n * (range.endInclusive - range.start)) }
        }, contentAlignment = Alignment.Center) {
            Canvas(Modifier.fillMaxSize()) {
                val sw = 4.dp.toPx(); val r = (size.minDimension - sw) / 2f; val capR = r - 5.dp.toPx()
                drawArc(Color(0xFF121518), 135f, 270f, false, style = Stroke(sw, cap = StrokeCap.Round))
                drawArc(accentColor, 135f, 270f * norm, false, style = Stroke(sw, cap = StrokeCap.Round))
                drawCircle(Brush.radialGradient(listOf(Color(0xFF9EA8B4), Color(0xFF535B64), Color(0xFF23272D)), Offset(center.x - capR * 0.25f, center.y - capR * 0.25f), capR * 1.4f), capR)
                val rad = Math.toRadians(135.0 + 270.0 * norm)
                drawLine(Color.White, Offset(center.x + (capR * 0.35f * cos(rad)).toFloat(), center.y + (capR * 0.35f * sin(rad)).toFloat()), Offset(center.x + (capR * 0.88f * cos(rad)).toFloat(), center.y + (capR * 0.88f * sin(rad)).toFloat()), 2.5.dp.toPx(), StrokeCap.Round)
            }
        }
        Text(label, color = Color(0xFFB0BEC5), fontSize = 8.sp, fontWeight = FontWeight.Bold)
        Text("${value.toInt()}", color = accentColor, fontSize = 9.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun VerticalFader3D(label: String, valueText: String, value: Float, range: ClosedFloatingPointRange<Float>, onValueChange: (Float) -> Unit) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        Text(label, color = Color(0xFFD0D7DE), fontSize = 8.sp, fontWeight = FontWeight.ExtraBold)
        Box(Modifier.weight(1f).width(38.dp).pointerInput(range) {
            detectDragGestures { c, d -> c.consume(); val h = size.height.toFloat().coerceAtLeast(1f); val n = (norm - d.y / h).coerceIn(0f, 1f); onValueChange(range.start + n * (range.endInclusive - range.start)) }
        }, contentAlignment = Alignment.Center) {
            Canvas(Modifier.fillMaxSize()) {
                val pad = 14.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val capY = pad + th * (1f - norm); val cw = 26.dp.toPx(); val ch = 18.dp.toPx()
                for (t in 0..10) { val ty = pad + th * t / 10f; val tw = if (t % 5 == 0) 8.dp.toPx() else 4.dp.toPx(); drawLine(Color(0xFF78828E), Offset(2f, ty), Offset(2f + tw, ty), 1.dp.toPx()); drawLine(Color(0xFF78828E), Offset(size.width - 2f - tw, ty), Offset(size.width - 2f, ty), 1.dp.toPx()) }
                drawRoundRect(Color(0xFF0D1013), Offset(center.x - 3.dp.toPx(), pad), Size(6.dp.toPx(), th), CornerRadius(3.dp.toPx()))
                drawRoundRect(Brush.verticalGradient(listOf(Color(0xFFCFD8DC), Color(0xFF78909C), Color(0xFF37474F), Color(0xFF90A4AE))), Offset(center.x - cw / 2f, capY - ch / 2f), Size(cw, ch), CornerRadius(3.dp.toPx()))
                drawLine(Color.White, Offset(center.x - cw / 2f + 2f, capY), Offset(center.x + cw / 2f - 2f, capY), 2.dp.toPx())
            }
        }
        Text(valueText, color = Color(0xFF00E5FF), fontSize = 9.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun VuBar(lv: Float, lbl: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        if (lbl.isNotEmpty()) Text(lbl, color = Color(0xFFB0BEC5), fontSize = 8.sp, fontWeight = FontWeight.Bold)
        Column(Modifier.width(11.dp).weight(1f).background(Color(0xFF0B0E11), RoundedCornerShape(2.dp)).border(1.dp, Color(0xFF37414B), RoundedCornerShape(2.dp)).padding(1.5.dp), verticalArrangement = Arrangement.spacedBy(2.dp, Alignment.Bottom)) {
            val act = (lv * 16).toInt()
            for (i in 16 downTo 1) { val c = when { i > 13 -> Color(0xFFFF1744); i > 10 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }; Box(Modifier.fillMaxWidth().weight(1f).background(if (i <= act) c else c.copy(0.14f))) }
        }
    }
}

@Composable
fun MicTab() {
    val ctx = LocalContext.current; var on by remember { mutableStateOf(AudioEngineService.micActive) }; var g by remember { mutableFloatStateOf(AudioEngineService.micGain * 50f) }; var echo by remember { mutableFloatStateOf(30f) }; var tone by remember { mutableFloatStateOf(0f) }
    MetallicModuleBox("KARAOKE LIVE MIC & VOCAL PROCESSOR", Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceAround) {
            RotaryKnob3D("MIC GAIN", g, 10f..150f, Color(0xFF00E676)) { g = it; AudioEngineService.micGain = it / 50f }
            RotaryKnob3D("VOCAL ECHO", echo, 0f..100f, Color(0xFF00E5FF)) { echo = it }
            RotaryKnob3D("VOCAL TONE", tone, -12f..12f, Color(0xFFFFAB00)) { tone = it }
            Button(onClick = { on = !on; AudioEngineService.micActive = on; ctx.startService(Intent(ctx, AudioEngineService::class.java)) }, colors = ButtonDefaults.buttonColors(containerColor = if (on) Color(0xFF00C853) else Color(0xFF37414B)), modifier = Modifier.height(48.dp)) {
                Text(if (on) "MIC LIVE: ON" else "AKTIFKAN MIC", color = if (on) Color.Black else Color.White, fontWeight = FontWeight.ExtraBold)
            }
        }
    }
}

@Composable
fun PresetTab() {
    val list = listOf("01: STUDIO FLAT" to FloatArray(31) { 0f }, "02: DEEP SUB BASS" to FloatArray(31) { if (it < 6) 8f else 0f }, "03: LIVE KARAOKE HALL" to FloatArray(31) { if (it in 12..22) 4f else 1f }, "04: CAR AUDIO 4-WAY" to FloatArray(31) { if (it < 5) 7f else if (it > 24) 5f else -1f })
    MetallicModuleBox("FACTORY & USER PRESETS (SESSION 0)", Modifier.fillMaxSize()) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            list.forEach { (name, c) -> Button(onClick = { for (i in 0..30) OliviaDspManager.setBand(i, c[i]) }, colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF2B323B)), modifier = Modifier.fillMaxWidth().height(38.dp)) { Text(name, color = Color(0xFF00E5FF), fontWeight = FontWeight.Bold) } }
        }
    }
}
EOF
