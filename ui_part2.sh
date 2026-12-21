#!/bin/bash
cat << 'EOF' > app/src/main/java/com/olivia/audioengine/OliviaComponents.kt
package com.olivia.audioengine

import android.content.Intent
import androidx.compose.foundation.*
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.*
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.*

@Composable
fun MicTab() {
    val ctx = LocalContext.current
    var on by remember { mutableStateOf(AudioEngineService.micActive) }
    var g by remember { mutableFloatStateOf(AudioEngineService.micGain) }
    ModuleBox("KARAOKE LIVE MIC LOOPBACK", Modifier.fillMaxSize()) {
        Row(Modifier.fillMaxSize(), verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.SpaceAround) {
            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                Text("MIC GAIN: ${(g * 100).toInt()}%", color = Color.White)
                Slider(g, { g = it; AudioEngineService.micGain = it }, valueRange = 0.2f..3f, modifier = Modifier.width(200.dp))
                Text("Gunakan Headset/AUX", color = Color(0xFFFFAB00), fontSize = 10.sp)
            }
            Button(
                onClick = {
                    on = !on; AudioEngineService.micActive = on
                    ctx.startService(Intent(ctx, AudioEngineService::class.java))
                },
                colors = ButtonDefaults.buttonColors(containerColor = if (on) Color(0xFF00C853) else Color(0xFF37414B))
            ) {
                Text(if (on) "MIC LIVE: ON" else "AKTIFKAN MIC", color = if (on) Color.Black else Color.White)
            }
        }
    }
}

@Composable
fun PresetTab() {
    val list = listOf(
        "01: STUDIO FLAT" to FloatArray(31) { 0f },
        "02: DEEP SUB BASS" to FloatArray(31) { if (it < 6) 8f else 0f },
        "03: KARAOKE HALL" to FloatArray(31) { if (it in 12..22) 4f else 1f },
        "04: CAR 4-WAY" to FloatArray(31) { if (it < 5) 7f else if (it > 24) 5f else -1f }
    )
    ModuleBox("FACTORY PRESETS", Modifier.fillMaxSize()) {
        Column(verticalArrangement = Arrangement.spacedBy(8.dp)) {
            list.forEach { (name, c) ->
                Button(
                    onClick = { for (i in 0..30) OliviaDspManager.setBand(i, c[i]) },
                    colors = ButtonDefaults.buttonColors(containerColor = Color(0xFF2B323B)),
                    modifier = Modifier.fillMaxWidth()
                ) {
                    Text(name, color = Color(0xFF00E5FF))
                }
            }
        }
    }
}

@Composable
fun ModuleBox(title: String, mod: Modifier, content: @Composable () -> Unit) {
    Column(mod.background(Color(0xFF252A30), RoundedCornerShape(6.dp)).border(1.dp, Color(0xFF434C56), RoundedCornerShape(6.dp)).padding(8.dp)) {
        Text(title, color = Color(0xFFB0BEC5), fontSize = 10.sp, fontWeight = FontWeight.Bold)
        Spacer(Modifier.height(6.dp)); content()
    }
}

@Composable
fun FaderCol(lbl: String, txt: String, v: Float, r: ClosedFloatingPointRange<Float>, onC: (Float) -> Unit) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Text(txt, color = Color(0xFF00E5FF), fontSize = 10.sp)
        Slider(v, onC, valueRange = r, modifier = Modifier.width(90.dp))
        Text(lbl, color = Color.LightGray, fontSize = 9.sp)
    }
}

@Composable
fun VuBar(lv: Float, lbl: String) {
    Column(horizontalAlignment = Alignment.CenterHorizontally) {
        Column(
            Modifier.width(10.dp).height(105.dp).background(Color(0xFF101316)).padding(1.dp),
            verticalArrangement = Arrangement.spacedBy(2.dp, Alignment.Bottom)
        ) {
            val act = (lv * 14).toInt()
            for (i in 14 downTo 1) {
                val c = when { i > 11 -> Color(0xFFFF1744); i > 8 -> Color(0xFFFFAB00); else -> Color(0xFF00E676) }
                Box(Modifier.fillMaxWidth().weight(1f).background(if (i <= act) c else c.copy(0.15f)))
            }
        }
        if (lbl.isNotEmpty()) Text(lbl, color = Color.Gray, fontSize = 9.sp)
    }
}
EOF
