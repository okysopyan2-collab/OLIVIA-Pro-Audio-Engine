#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaComponents.kt
package com.olivia.audioengine
import android.content.Intent
import androidx.compose.foundation.*
import androidx.compose.foundation.gestures.detectDragGestures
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*
import kotlin.math.*

@Composable
fun MetallicModuleBox(title: String, mod: Modifier, content: @Composable () -> Unit) {
    Column(mod.shadow(8.dp, RoundedCornerShape(6.dp)).background(Brush.verticalGradient(listOf(Color(0xFF424851), Color(0xFF282D33), Color(0xFF1D2126))), RoundedCornerShape(6.dp)).border(1.5.dp, Brush.verticalGradient(listOf(Color(0xFF7B8694), Color(0xFF14171A))), RoundedCornerShape(6.dp)).padding(6.dp)) {
        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween, verticalAlignment = Alignment.CenterVertically) {
            ScrewHead(); Text(title, color = Color(0xFFE2E8F0), fontSize = 9.sp, fontWeight = FontWeight.ExtraBold, letterSpacing = 0.8.sp); ScrewHead()
        }
        Spacer(Modifier.height(4.dp)); content()
    }
}

@Composable
fun ScrewHead() {
    Canvas(Modifier.size(7.dp)) {
        drawCircle(Brush.radialGradient(listOf(Color(0xFF909BA8), Color(0xFF202429))))
        drawLine(Color(0xFF101215), Offset(1.5f, 1.5f), Offset(size.width - 1.5f, size.height - 1.5f), 1.5f)
    }
}

@Composable
fun RackEarPillar() {
    Column(Modifier.width(16.dp).fillMaxHeight().background(Brush.horizontalGradient(listOf(Color(0xFF262A30), Color(0xFF565F6B), Color(0xFF2B3036)))).border(0.5.dp, Color(0xFF78828E)), verticalArrangement = Arrangement.SpaceBetween, horizontalAlignment = Alignment.CenterHorizontally) {
        repeat(4) {
            Box(Modifier.padding(vertical = 18.dp).size(9.dp).background(Color(0xFF0D1013), CircleShape).border(1.dp, Color(0xFF8A95A3), CircleShape))
        }
    }
}

@Composable
fun RotaryKnob3D(label: String, value: Float, range: ClosedFloatingPointRange<Float>, accentColor: Color = Color(0xFF00E676), sizeDp: Dp = 44.dp, onValueChange: (Float) -> Unit) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(sizeDp).pointerInput(range) {
            detectDragGestures { c, d -> c.consume(); val n = (norm - d.y / 130f).coerceIn(0f, 1f); onValueChange(range.start + n * (range.endInclusive - range.start)) }
        }, contentAlignment = Alignment.Center) {
            Canvas(Modifier.fillMaxSize()) {
                val r = size.minDimension / 2f
                for (t in 0..14) {
                    val a = Math.toRadians(135.0 + 270.0 * (t / 14.0))
                    val active = (t / 14f) <= norm
                    drawLine(if (active) accentColor else Color(0xFF646E7A), Offset(center.x + ((r - 3.dp.toPx()) * cos(a)).toFloat(), center.y + ((r - 3.dp.toPx()) * sin(a)).toFloat()), Offset(center.x + (r * cos(a)).toFloat(), center.y + (r * sin(a)).toFloat()), 1.5.dp.toPx())
                }
                val capR = r - 5.dp.toPx()
                drawCircle(Color.Black.copy(0.65f), capR + 2.dp.toPx(), Offset(center.x, center.y + 2.dp.toPx()))
                drawCircle(Brush.sweepGradient(listOf(Color(0xFF525A65), Color(0xFFB8C2CE), Color(0xFF424952), Color(0xFFA2ACB8), Color(0xFF525A65))), capR)
                drawCircle(Brush.radialGradient(listOf(Color(0xFF7D8794), Color(0xFF2D3239))), capR * 0.78f)
                drawCircle(Color(0xFF16191D), capR, style = Stroke(1.2.dp.toPx()))
                val rad = Math.toRadians(135.0 + 270.0 * norm)
                drawLine(Color.White, Offset(center.x + (capR * 0.25f * cos(rad)).toFloat(), center.y + (capR * 0.25f * sin(rad)).toFloat()), Offset(center.x + (capR * 0.9f * cos(rad)).toFloat(), center.y + (capR * 0.9f * sin(rad)).toFloat()), 2.2.dp.toPx(), StrokeCap.Round)
            }
        }
        Text(label, color = Color(0xFFCBD5E1), fontSize = 7.sp, fontWeight = FontWeight.Bold, maxLines = 1)
    }
}

@Composable
fun VerticalFader3D(label: String, valueText: String, value: Float, range: ClosedFloatingPointRange<Float>, onValueChange: (Float) -> Unit) {
    val norm = ((value - range.start) / (range.endInclusive - range.start)).coerceIn(0f, 1f)
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        Text(label, color = Color(0xFFE2E8F0), fontSize = 7.5.sp, fontWeight = FontWeight.ExtraBold)
        Box(Modifier.weight(1f).width(34.dp).pointerInput(range) {
            detectDragGestures { c, d -> c.consume(); val h = size.height.toFloat().coerceAtLeast(1f); val n = (norm - d.y / h).coerceIn(0f, 1f); onValueChange(range.start + n * (range.endInclusive - range.start)) }
        }, contentAlignment = Alignment.Center) {
            Canvas(Modifier.fillMaxSize()) {
                val pad = 12.dp.toPx(); val th = (size.height - pad * 2).coerceAtLeast(10f); val capY = pad + th * (1f - norm); val cw = 24.dp.toPx(); val ch = 16.dp.toPx()
                for (t in 0..10) { val ty = pad + th * t / 10f; val tw = if (t % 5 == 0) 7.dp.toPx() else 3.5.dp.toPx(); drawLine(Color(0xFF88929E), Offset(1f, ty), Offset(1f + tw, ty), 1.dp.toPx()); drawLine(Color(0xFF88929E), Offset(size.width - 1f - tw, ty), Offset(size.width - 1f, ty), 1.dp.toPx()) }
                drawRoundRect(Color(0xFF0A0C0F), Offset(center.x - 2.5.dp.toPx(), pad), Size(5.dp.toPx(), th), CornerRadius(2.dp.toPx()))
                drawRoundRect(Brush.verticalGradient(listOf(Color(0xFFE2E8F0), Color(0xFF64748B), Color(0xFF1E293B), Color(0xFF94A3B8))), Offset(center.x - cw / 2f, capY - ch / 2f), Size(cw, ch), CornerRadius(2.5.dp.toPx()))
                drawLine(Color.White, Offset(center.x - cw / 2f + 2f, capY), Offset(center.x + cw / 2f - 2f, capY), 2.dp.toPx())
            }
        }
        Text(valueText, color = Color(0xFF00E5FF), fontSize = 8.sp, fontWeight = FontWeight.Bold)
    }
}

@Composable
fun VuBar(lv: Float, lbl: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxHeight()) {
        if (lbl.isNotEmpty()) Text(lbl, color = Color(0xFFCBD5E1), fontSize = 7.5.sp, fontWeight = FontWeight.Bold)
        Column(Modifier.width(10.dp).weight(1f).background(Color(0xFF080A0D), RoundedCornerShape(2.dp)).border(1.dp, Color(0xFF475569), RoundedCornerShape(2.dp)).padding(1.5.dp), verticalArrangement = Arrangement.spacedBy(1.5.dp, Alignment.Bottom)) {
            val act = (lv * 16).toInt()
            for (i in 16 downTo 1) { val c = when { i > 13 -> Color(0xFFFF1744); i > 10 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }; Box(Modifier.fillMaxWidth().weight(1f).background(if (i <= act) c else c.copy(0.14f))) }
        }
    }
}

@Composable
fun LedPushButton(text: String, active: Boolean, activeColor: Color = Color(0xFF00E676), onClick: () -> Unit) {
    Row(Modifier.shadow(3.dp, RoundedCornerShape(4.dp)).background(Brush.verticalGradient(if (active) listOf(Color(0xFF2E5A44), Color(0xFF183627)) else listOf(Color(0xFF3E454E), Color(0xFF23272D))), RoundedCornerShape(4.dp)).border(1.dp, if (active) activeColor else Color(0xFF5A6470), RoundedCornerShape(4.dp)).clickable { onClick() }.padding(horizontal = 8.dp, vertical = 4.dp), verticalAlignment = Alignment.CenterVertically) {
        Box(Modifier.size(6.dp).background(if (active) activeColor else Color(0xFF14171A), CircleShape))
        Spacer(Modifier.width(5.dp))
        Text(text, color = Color.White, fontSize = 8.sp, fontWeight = FontWeight.ExtraBold)
    }
}
EOF
