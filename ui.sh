#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaComponents.kt
package com.olivia.audioengine
import android.graphics.Bitmap
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.gestures.detectTapGestures
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.draw.shadow
import androidx.compose.ui.geometry.*
import androidx.compose.ui.graphics.*
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlin.math.*
import kotlin.random.Random

val BrushedSteelBitmap: ImageBitmap by lazy {
    val w = 256; val h = 128
    val bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
    val rng = Random(42)
    for (y in 0 until h) {
        val streak = rng.nextInt(-12, 13)
        for (x in 0 until w) {
            val base = 44 + streak + rng.nextInt(-4, 5)
            val c = base.coerceIn(22, 74)
            bmp.setPixel(x, y, android.graphics.Color.rgb(c, c + 3, c + 8))
        }
    }
    bmp.asImageBitmap()
}

@Composable
fun MetallicModuleBox(title: String, mod: Modifier, content: @Composable () -> Unit) {
    Box(mod.shadow(10.dp, RoundedCornerShape(6.dp)).background(Color(0xFF1A1E24), RoundedCornerShape(6.dp)).border(1.5.dp, Brush.verticalGradient(listOf(Color(0xFFA0ABB8), Color(0xFF101215))), RoundedCornerShape(6.dp))) {
        Canvas(Modifier.matchParentSize()) {
            drawImage(BrushedSteelBitmap, dstSize = IntSize(size.width.toInt(), size.height.toInt()), alpha = 0.5f)
            drawRect(Brush.verticalGradient(listOf(Color.White.copy(0.12f), Color.Transparent, Color.Black.copy(0.5f))))
        }
        Column(Modifier.fillMaxSize().padding(6.dp)) {
            Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
                ScrewHead(); Text(title, color = Color(0xFFF8FAFC), fontSize = 8.5.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 0.8.sp); ScrewHead()
            }
            Spacer(Modifier.height(3.dp)); content()
        }
    }
}

@Composable
fun ScrewHead() {
    Canvas(Modifier.size(7.dp)) {
        drawCircle(Brush.radialGradient(listOf(Color(0xFFB8C2CE), Color(0xFF1B1F24))))
        drawLine(Color(0xFF0A0C0E), Offset(1.5f, 1.5f), Offset(size.width - 1.5f, size.height - 1.5f), 1.5f)
    }
}

@Composable
fun RackEarPillar() {
    Column(Modifier.width(20.dp).fillMaxHeight().background(Brush.horizontalGradient(listOf(Color(0xFF333942), Color(0xFF8C97A4), Color(0xFF2B3036)))).border(0.8.dp, Color(0xFFB8C2CE)), verticalArrangement = Arrangement.SpaceBetween, horizontalAlignment = Alignment.CenterHorizontally) {
        repeat(4) { Box(Modifier.padding(vertical = 18.dp).size(10.dp).background(Color(0xFF0A0C0E), CircleShape).border(1.5.dp, Color(0xFFCBD5E1), CircleShape)) }
    }
}

@Composable
fun RotaryKnob3D(label: String, value: Float, range: ClosedFloatingPointRange<Float>, accentColor: Color = Color(0xFF00E676), sizeDp: Dp = 40.dp, onValueChange: (Float) -> Unit) {
    val currentVal by rememberUpdatedState(value)
    val currentOnChange by rememberUpdatedState(onValueChange)
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(sizeDp).pointerInput(range) {
            detectDragGestures { change, drag ->
                change.consume()
                val curNorm = ((currentVal - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
                val delta = (-drag.y + drag.x * 0.5f) / 180f
                val nextNorm = (curNorm + delta).coerceIn(0f, 1f)
                currentOnChange(range.start + nextNorm * (range.endInclusive - range.start))
            }
        }, contentAlignment = Alignment.Center) {
            Canvas(Modifier.fillMaxSize()) {
                val r = size.minDimension / 2f
                drawCircle(Brush.radialGradient(listOf(accentColor.copy(0.32f), Color.Transparent)), r * 1.18f)
                for (t in 0..14) {
                    val a = Math.toRadians(135.0 + 270.0 * (t / 14.0)); val act = (t / 14f) <= norm
                    drawLine(if (act) accentColor else Color(0xFF687380), Offset(center.x + ((r - 3.dp.toPx()) * cos(a)).toFloat(), center.y + ((r - 3.dp.toPx()) * sin(a)).toFloat()), Offset(center.x + (r * cos(a)).toFloat(), center.y + (r * sin(a)).toFloat()), 1.5.dp.toPx())
                }
                val capR = r - 5.dp.toPx()
                drawCircle(Color.Black.copy(0.85f), capR + 2.5.dp.toPx(), Offset(center.x, center.y + 3.dp.toPx()))
                drawCircle(Brush.sweepGradient(listOf(Color(0xFF47505A), Color(0xFFE2E8F0), Color(0xFF394048), Color(0xFFCBD5E1), Color(0xFF47505A))), capR)
                drawCircle(Brush.radialGradient(listOf(Color(0xFF94A3B8), Color(0xFF282D34))), capR * 0.76f)
                drawCircle(Color(0xFF121518), capR, style = Stroke(1.3.dp.toPx()))
                val rad = Math.toRadians(135.0 + 270.0 * norm)
                drawLine(Color.White, Offset(center.x + (capR * 0.2f * cos(rad)).toFloat(), center.y + (capR * 0.2f * sin(rad)).toFloat()), Offset(center.x + (capR * 0.92f * cos(rad)).toFloat(), center.y + (capR * 0.92f * sin(rad)).toFloat()), 2.3.dp.toPx(), StrokeCap.Round)
            }
        }
        Text(label, color = Color(0xFFF1F5F9), fontSize = 6.5.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}

@Composable
fun VerticalFader3D(label: String, value: Float, range: ClosedFloatingPointRange<Float>, onValueChange: (Float) -> Unit) {
    val currentOnChange by rememberUpdatedState(onValueChange)
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    val dbMarks = listOf("+12", "+6", "0", "-12", "-24", "-36", "-48", "-60")
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        Text(label, color = Color(0xFFF8FAFC), fontSize = 7.sp, fontWeight = FontWeight.ExtraBold)
        Row(Modifier.weight(1f).width(44.dp)
            .pointerInput(range) {
                detectTapGestures { offset ->
                    val pad = 10.dp.toPx()
                    val th = (size.height - pad * 2).coerceAtLeast(10f)
                    val n = (1f - ((offset.y - pad) / th)).coerceIn(0f, 1f)
                    currentOnChange(range.start + n * (range.endInclusive - range.start))
                }
            }
            .pointerInput(range) {
                detectDragGestures { change, _ ->
                    change.consume()
                    val pad = 10.dp.toPx()
                    val th = (size.height - pad * 2).coerceAtLeast(10f)
                    val n = (1f - ((change.position.y - pad) / th)).coerceIn(0f, 1f)
                    currentOnChange(range.start + n * (range.endInclusive - range.start))
                }
            }, verticalAlignment = Alignment.CenterVertically) {
            Canvas(Modifier.weight(1f).fillMaxHeight()) {
                val pad = 10.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val capY = pad + th * (1f - norm); val cw = 22.dp.toPx(); val ch = 15.dp.toPx()
                for (t in 0..14) { val ty = pad + th * t / 14f; val tw = if (t % 2 == 0) 6.dp.toPx() else 3.dp.toPx(); drawLine(Color(0xFF94A3B8), Offset(center.x - 11.dp.toPx(), ty), Offset(center.x - 11.dp.toPx() + tw, ty), 1.dp.toPx()) }
                drawRoundRect(Color(0xFF07090B), Offset(center.x - 2.5.dp.toPx(), pad), Size(5.dp.toPx(), th), CornerRadius(2.dp.toPx()))
                drawRoundRect(Brush.verticalGradient(listOf(Color(0xFFFFFFFF), Color(0xFF64748B), Color(0xFF1E293B), Color(0xFFCBD5E1))), Offset(center.x - cw / 2f, capY - ch / 2f), Size(cw, ch), CornerRadius(2.dp.toPx()))
                drawLine(Color.Black, Offset(center.x - cw / 2f + 2f, capY), Offset(center.x + cw / 2f - 2f, capY), 2.dp.toPx())
            }
            Column(Modifier.fillMaxHeight().padding(vertical = 6.dp), verticalArrangement = Arrangement.SpaceBetween) { dbMarks.forEach { Text(it, color = Color(0xFF94A3B8), fontSize = 5.5.sp, fontWeight = FontWeight.Bold) } }
        }
    }
}

@Composable
fun VuBar(lv: Float, lbl: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        if (lbl.isNotEmpty()) Text(lbl, color = Color(0xFFF8FAFC), fontSize = 7.sp, fontWeight = FontWeight.Bold)
        Column(Modifier.width(11.dp).weight(1f).background(Color(0xFF06080A), RoundedCornerShape(2.dp)).border(1.dp, Color(0xFF475569), RoundedCornerShape(2.dp)).padding(1.5.dp), verticalArrangement = Arrangement.spacedBy(1.5.dp, Alignment.Bottom)) {
            val act = (lv * 16).toInt()
            for (i in 16 downTo 1) { val c = when { i > 13 -> Color(0xFFFF1744); i > 10 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }; Box(Modifier.fillMaxWidth().weight(1f).background(if (i <= act) c else c.copy(0.15f))) }
        }
    }
}

@Composable
fun MiniHorizontalVu(lv: Float, ch: String) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Text(ch, color = Color(0xFFCBD5E1), fontSize = 6.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.width(2.dp))
        Row(Modifier.width(36.dp).height(5.dp).background(Color(0xFF07090B), RoundedCornerShape(1.dp)).padding(1.dp), horizontalArrangement = Arrangement.spacedBy(1.dp)) {
            val act = (lv * 10).toInt()
            for (i in 1..10) { val c = when { i > 8 -> Color(0xFFFF1744); i > 6 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }; Box(Modifier.weight(1f).fillMaxHeight().background(if (i <= act) c else c.copy(0.2f))) }
        }
    }
}

@Composable
fun LedPushButton(text: String, active: Boolean, activeColor: Color = Color(0xFF00E676), onClick: () -> Unit) {
    Row(Modifier.shadow(if (active) 6.dp else 3.dp, RoundedCornerShape(4.dp)).background(Brush.verticalGradient(if (active) listOf(Color(0xFF2E6F4E), Color(0xFF153B28)) else listOf(Color(0xFF47505A), Color(0xFF23272D))), RoundedCornerShape(4.dp)).border(1.dp, if (active) activeColor else Color(0xFF687380), RoundedCornerShape(4.dp)).clickable { onClick() }.padding(horizontal = 6.dp, vertical = 3.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(5.dp).background(if (active) activeColor else Color(0xFF14171A), CircleShape))
        Spacer(Modifier.width(4.dp))
        Text(text, color = Color.White, fontSize = 7.sp, fontWeight = FontWeight.ExtraBold)
    }
}

@Composable
fun CompressorGraphLcd(thresh: Float, ratio: Float, mod: Modifier) {
    Canvas(mod.background(Color(0xFF061014), RoundedCornerShape(4.dp)).border(1.dp, Color(0xFF00838F), RoundedCornerShape(4.dp)).padding(4.dp)) {
        val w = size.width; val h = size.height
        for (i in 1..3) { drawLine(Color(0xFF0F2933), Offset(w * i / 4f, 0f), Offset(w * i / 4f, h), 1f); drawLine(Color(0xFF0F2933), Offset(0f, h * i / 4f), Offset(w, h * i / 4f), 1f) }
        val kx = ((thresh + 60f) / 60f).coerceIn(0.1f, 0.9f) * w; val ky = h - kx * (h / w)
        val path = Path().apply { moveTo(0f, h); lineTo(kx, ky); val slope = 1f - (ratio / 120f).coerceIn(0.1f, 0.85f); lineTo(w, ky - (w - kx) * (h / w) * slope) }
        drawPath(path, Color(0xFF00E676), style = Stroke(2.dp.toPx(), cap = StrokeCap.Round))
        drawCircle(Color(0xFF00E5FF), 3.dp.toPx(), Offset(kx, ky))
    }
}
EOF
