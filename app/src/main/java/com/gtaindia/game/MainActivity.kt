package com.gtaindia.game

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import kotlinx.coroutines.delay
import kotlin.random.Random

class MainActivity : ComponentActivity() {
 override fun onCreate(savedInstanceState: Bundle?) {
  super.onCreate(savedInstanceState)
  window.decorView.systemUiVisibility = 5894 or 1024 or 512
  setContent { GameScreen() }
 }
}
private data class TrafficCar(val lane: Int, val y: Float, val color: Color)

@Composable
private fun GameScreen() {
 var started by remember { mutableStateOf(false) }
 var lane by remember { mutableIntStateOf(1) }
 var distance by remember { mutableIntStateOf(0) }
 var speed by remember { mutableIntStateOf(1) }
 var crashed by remember { mutableStateOf(false) }
 var traffic by remember { mutableStateOf(listOf(TrafficCar(0,.15f,Color(0xFFFFC857)), TrafficCar(2,.55f,Color(0xFF6EC6FF)))) }
 LaunchedEffect(started, crashed, speed) {
  while (started && !crashed) {
   delay((85L-speed*8L).coerceAtLeast(28L))
   distance += speed
   traffic = traffic.map { it.copy(y=it.y+.018f*speed) }.filter { it.y<1.15f } +
    if (Random.nextFloat()>.78f) listOf(TrafficCar(Random.nextInt(3),-.12f,listOf(Color(0xFFFFC857),Color(0xFF6EC6FF),Color(0xFFFF6B6B)).random())) else emptyList()
   if (traffic.any { it.lane==lane && it.y>.72f && it.y<.91f }) crashed=true
  }
 }
 BoxWithConstraints(Modifier.fillMaxSize().background(Color(0xFF101820))) {
  val w=constraints.maxWidth.toFloat()
  val h=constraints.maxHeight.toFloat()
  Canvas(Modifier.fillMaxSize()) {
   drawRect(Color(0xFF254A32))
   drawRect(Color(0xFF35383D), topLeft=Offset(w*.22f,0f), size=Size(w*.56f,h))
   for(i in 1..2) { val x=w*(.22f+.56f*i/3f); drawLine(Color.White.copy(alpha=.8f),Offset(x,0f),Offset(x,h),strokeWidth=4f) }
   drawLine(Color(0xFFFFD166),Offset(w*.22f,0f),Offset(w*.22f,h),strokeWidth=7f)
   drawLine(Color(0xFFFFD166),Offset(w*.78f,0f),Offset(w*.78f,h),strokeWidth=7f)
   traffic.forEach {
    val cx=w*(.22f+.56f*(it.lane+.5f)/3f); val cy=h*it.y
    drawRoundRect(it.color,Offset(cx-w*.035f,cy-h*.07f),Size(w*.07f,h*.12f),cornerRadius=androidx.compose.ui.geometry.CornerRadius(13f))
    drawRoundRect(Color(0xFF17212B),Offset(cx-w*.027f,cy-h*.045f),Size(w*.054f,h*.035f),cornerRadius=androidx.compose.ui.geometry.CornerRadius(6f))
   }
   val px=w*(.22f+.56f*(lane+.5f)/3f); val py=h*.82f
   drawRoundRect(Color(0xFFE53935),Offset(px-w*.04f,py-h*.075f),Size(w*.08f,h*.14f),cornerRadius=androidx.compose.ui.geometry.CornerRadius(16f))
   drawRoundRect(Color(0xFFB9E6FF),Offset(px-w*.03f,py-h*.045f),Size(w*.06f,h*.035f),cornerRadius=androidx.compose.ui.geometry.CornerRadius(7f))
   drawCircle(Color(0xFFFFF1A8),7f,Offset(px-w*.025f,py+h*.052f))
   drawCircle(Color(0xFFFFF1A8),7f,Offset(px+w*.025f,py+h*.052f))
  }
  Row(Modifier.fillMaxWidth().padding(16.dp),horizontalArrangement=Arrangement.SpaceBetween) {
   Text("GTA INDIA  •  CITY DRIVE",color=Color.White,fontWeight=FontWeight.Black,fontSize=18.sp)
   Text("DISTANCE  ${distance} m     SPEED  ${speed*35} km/h",color=Color.White,fontWeight=FontWeight.Bold)
  }
  if(!started || crashed) {
   Column(Modifier.align(Alignment.Center).background(Color(0xE6192633),RoundedCornerShape(20.dp)).padding(28.dp),horizontalAlignment=Alignment.CenterHorizontally) {
    Text(if(crashed) "CRASH!" else "WELCOME TO INDIA",color=Color.White,fontSize=28.sp,fontWeight=FontWeight.Black)
    Text(if(crashed) "Distance: ${distance} m" else "Dodge traffic. Explore the road.",color=Color.LightGray)
    Spacer(Modifier.height(14.dp))
    Button(onClick={lane=1;distance=0;speed=1;crashed=false;traffic=listOf(TrafficCar(0,.15f,Color(0xFFFFC857)),TrafficCar(2,.55f,Color(0xFF6EC6FF)));started=true}) { Text(if(crashed) "TRY AGAIN" else "START DRIVE") }
   }
  } else {
   Row(Modifier.align(Alignment.BottomCenter).fillMaxWidth().padding(horizontal=24.dp,vertical=12.dp),horizontalArrangement=Arrangement.SpaceBetween,verticalAlignment=Alignment.CenterVertically) {
    Row(horizontalArrangement=Arrangement.spacedBy(12.dp)) {
     Button(onClick={lane=(lane-1).coerceAtLeast(0)}) { Text("◀ LEFT") }
     Button(onClick={lane=(lane+1).coerceAtMost(2)}) { Text("RIGHT ▶") }
    }
    Row(horizontalArrangement=Arrangement.spacedBy(10.dp)) {
     Button(onClick={speed=(speed-1).coerceAtLeast(1)}) { Text("BRAKE") }
     Button(onClick={speed=(speed+1).coerceAtMost(5)}) { Text("ACCEL") }
    }
   }
  }
 }
}