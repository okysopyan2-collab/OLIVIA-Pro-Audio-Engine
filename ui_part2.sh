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
    val chassisBrush = Brush.verticalGradient(
        listOf(Color(0xFF3E444C), Color(0xFF282D33), Color(0xFF1F2328))
    )
    Column(
        mod
            .shadow(6.dp, RoundedCornerShape(8.dp))
            .background(chassisBrush, RoundedCornerShape(8.dp))
            .border(1.5.dp, Brush.verticalGradient(listOf(Color(0xFF687380), Color(0xFF181B1F))), RoundedCornerShape(8.dp))
            .padding(8.dp)
    ) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            ScrewHead()
            Text(title, color = Color(0xFFD5DCE4), fontSize = 10.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 1.sp)
            ScrewHead()
        }
        Spacer(Modifier.height(6.dp))
        content()
    }
}

@Composable
fun ScrewHead() {
    Canvas(Modifier.size(8.dp)) {
        drawCircle(Brush.radialGradient(listOf(Color(0xFF78828E), Color(0xFF22262B))))
        drawLine(Color(0xFF14171A), Offset(2f, 2f), Offset(size.width - 2f, size.height - 2f), strokeWidth = 1.5f)
    }
}

@Composable
fun RotaryKnob3D(
    label: String,
    value: Float,
    range: ClosedFloatingPointRange<Float>,
    accentColor: Color = Color(0xFF00E676),
    onValueChange: (Float) -> Unit
) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.padding(horizontal = 2.dp)) {
        Box(
            modifier = Modifier
                .size(54.dp)
                .pointerInput(range) {
                    detectDragGestures { change, dragAmount ->
                        change.consume()
                        val delta = -dragAmount.y / 140f
                        val newNorm = (norm + delta).coerceIn(0f, 1f)
                        onValueChange(range.start + newNorm * (range.endInclusive - range.start))
                    }
                },
            contentAlignment = Alignment.Center
        ) {
            Canvas(Modifier.fillMaxSize()) {
                val strokeW = 4.dp.toPx()
                val radius = (size.minDimension - strokeW) / 2f
                drawArc(Color(0xFF121518), 135f, 270f, false, style = Stroke(width = strokeW, cap = StrokeCap.Round))
                drawArc(accentColor, 135f, 270f * norm, false, style = Stroke(width = strokeW, cap = StrokeCap.Round))
                val capR = radius - 5.dp.toPx()
                drawCircle(
                    brush = Brush.radialGradient(
                        listOf(Color(0xFF9EA8B4), Color(0xFF535B64), Color(0xFF23272D)),
                        center = Offset(center.x - capR * 0.25f, center.y - capR * 0.25f),
                        radius = capR * 1.4f
                    ),
                    radius = capR
                )
                drawCircle(Color(0xFF171A1E), radius = capR, style = Stroke(width = 1.5.dp.toPx()))
                val angleRad = Math.toRadians((135.0 + 270.0 * norm))
                val startPt = Offset(center.x + (capR * 0.35f * cos(angleRad)).toFloat(), center.y + (capR * 0.35f * sin(angleRad)).toFloat())
                val endPt = Offset(center.x + (capR * 0.88f * cos(angleRad)).toFloat(), center.y + (capR * 0.88f * sin(angleRad)).toFloat())
                drawLine(Color.White, startPt, endPt, strokeWidth = 2.5.dp.toPx(), cap = StrokeCap.Round)
            }
        }
        Text(label, color = Color(0xFFB0BEC5), fontSize = 8.sp, fontWeight = FontWeight.Bold)
        Text("${value.toInt()}", color = accentColor, fontSize = 9.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun VerticalFader3D(
    label: String,
    valueText: String,
    value: Float,
    range: ClosedFloatingPointRange<Float>,
    onValueChange: (Float) -> Unit
) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        Text(label, color = Color(0xFFD0D7DE), fontSize = 8.sp, fontWeight = FontWeight.ExtraBold)
        Spacer(Modifier.height(2.dp))
        Box(
            modifier = Modifier
                .weight(1f)
                .width(38.dp)
                .pointerInput(range) {
                    detectDragGestures { change, dragAmount ->
                        change.consume()
                        val h = size.height.toFloat().coerceAtLeast(1f)
                        val newNorm = (norm - (dragAmount.y / h)).coerceIn(0f, 1f)
                        onValueChange(range.start + newNorm * (range.endInclusive - range.start))
                    }
                },
            contentAlignment = Alignment.Center
        ) {
            Canvas(Modifier.fillMaxSize()) {
                val trackW = 6.dp.toPx()
                val topPad = 14.dp.toPx()
                val botPad = 14.dp.toPx()
                val travelH = (size.height - topPad - botPad).coerceAtLeast(10f)
                for (t in 0..10) {
                    val ty = topPad + (travelH * t / 10f)
                    val tickW = if (t == 5 || t == 0 || t == 10) 8.dp.toPx() else 4.dp.toPx()
                    drawLine(Color(0xFF78828E), Offset(2f, ty), Offset(2f + tickW, ty), 1.dp.toPx())
                    drawLine(Color(0xFF78828E), Offset(size.width - 2f - tickW, ty), Offset(size.width - 2f, ty), 1.dp.toPx())
                }
                drawRoundRect(Color(0xFF0D1013), Offset(center.x - trackW / 2f, topPad), Size(trackW, travelH), CornerRadius(3.dp.toPx()))
                val capY = topPad + travelH * (1f - norm)
                val capW = 26.dp.toPx()
                val capH = 18.dp.toPx()
                drawRoundRect(
                    brush = Brush.verticalGradient(listOf(Color(0xFFCFD8DC), Color(0xFF78909C), Color(0xFF37474F), Color(0xFF90A4AE))),
                    topLeft = Offset(center.x - capW / 2f, capY - capH / 2f),
                    size = Size(capW, capH),
                    cornerRadius = CornerRadius(3.dp.toPx())
                )
                drawLine(Color.White, Offset(center.x - capW / 2f + 2f, capY), Offset(center.x + capW / 2f - 2f, capY), 2.dp.toPx())
            }
        }
        Text(valueText, color = Color(0xFF00E5FF), fontSize = 9.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun VuBar(lv: Float, lbl: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        if (lbl.isNotEmpty()) Text(lbl, color = Color(0xFFB0BEC5), fontSize = 8.sp, fontWeight = FontWeight.Bold)
        Column(
            Modifier.width(11.dp).weight(1f).background(Color(0xFF0B0E11), RoundedCornerShape(2.dp)).border(1.dp, Color(0xFF37414B), RoundedCornerShape(2.dp)).padding(1.5.dp),
            verticalArrangement = Arrangement.spacedBy(2.dp, Alignment.Bottom)
        ) {
            val act = (lv * 16).toInt()
            for (i in 16 downTo 1) {
                val c = when { i > 13 -> Color(0xFFFF1744); i > 10 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }
                Box(Modifier.fillMaxWidth().weight(1f).background(if (i <= act) c else c.copy(0.14f)))
            }
        }
    }
}

@Composable
fun MicTab() {
    val ctx = LocalContext.current
    var on by remember { mutableStateOf(AudioEngineService.micActive) }
    var g by remember { mutableFloatStateOf(AudioEngineService.micGain * 50f) }
    var echo by remember { mutableFloatStateOf(30f) }
    var tone by remember { mutableFloatStateOf(0f) }

    MetallicModuleBox("KARAOKE LIVE MIC & VOCAL PROCESSOR", Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceAround) {
            RotaryKnob3D("MIC GAIN", g, 10f..150f, Color(0xFF00E676)) { g = it; AudioEngineService.micGain = it / 50f }
            RotaryKnob3D("VOCAL ECHO", echo, 0f..100f, Color(0xFF00E5FF)) { echo = it }
            RotaryKnob3D("VOCAL TONE", tone, -12f..12f, Color(0xFFFFAB00)) { tone = it }
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Button(
                    onClick = {
                        on = !on; AudioEngineService.micActive = on
                        ctx.startService(Intent(ctx, AudioEngineService::class.java))
                    },
                    colors = ButtonDefaults.buttonColors(containerColor = if (on) Color(0xFF00C853) else Color(0xFF37414B)),
                    shape = RoundedCornerShape(6.dp),
                    modifier = Modifier.height(48.dp)
                ) {
                    Text(if (on) "MIC LIVE: ON" else "AKTIFKAN MIC", color = if (on) Color.Black else Color.White, fontWeight = FontWeight.ExtraBold)
                }
                Spacer(Modifier.height(6.dp))
                Text("Gunakan Headset/AUX", color = Color(0xFFFFAB00), fontSize = 9.sp)
            }
        }
    }
}

@Composable
fun PresetTab() {
    val list = listOf(
        "01: STUDIO FLAT" to FloatArray(31) { 0f },
