const frame = document.querySelector('main')
const canvas = document.createElement('canvas')
canvas.width = frame.offsetWidth
canvas.height = frame.offsetHeight
frame.prepend(canvas)
const ctx = canvas.getContext('2d')
let seed = 75
function rand() {
  seed = (seed * 16807) % 2147483647
  return seed / 2147483647
}
function rect(x,y,w,h,colour) {
  ctx.fillStyle = colour
  ctx.fillRect(x,y,w,h)
}
function blob(x,y,r,colour) {
  ctx.fillStyle = colour
  ctx.beginPath()
  for(let a=0;a<6.28;a+=.45){
    const d = r*(.75+rand()*.4)
    ctx.lineTo(x+Math.cos(a)*d,y+Math.sin(a)*d)
  }
  ctx.fill()
}
rect(0,0,900,900,'#544936')
for(let i=0;i<350;i++) blob(rand()*850,rand()*750,rand()*62,'#51603552')
for(let i=0;i<900;i++){
  const x=rand()*850,y=rand()*750
  blob(x,y,6,'#292e2255')
  for(let j=0;j<5;j++) rect(x+rand()*8-4,y-rand()*6,1,4,'#85894f99')
}
for(const [x,y] of [[15,100],[122,183],[243,6],[287,228],[358,112],[35,47],[57,342],[176,390]]){
  blob(x+8,y+9,38,'#18160f99')
  for(let j=0;j<14;j++){
    const a=j*2.4,r=30-j*2,u=x+Math.cos(a)*r,v=y+Math.sin(a)*r
    blob(u,v,18,'#222919')
    blob(u,v-2,16,j<8?'#394726':'#505e30')
    blob(u-4,v-7,8,'#6a743c99')
  }
}
for(let x=474;x<900;x+=32) for(let y=-12;y<800;y+=32) {
  rect(x,y,32,32,'#34373a')
  rect(x+1,y+1,30,30,rand()>.5?'#505459':'#484e53')
}
for(let y=-14;y<800;y+=36){
  rect(446,y,46,36,'#16191ecc')
  rect(450,y,34,36,'#27282d')
  rect(454,y,26,35,'#65686c')
  rect(455,y,3,35,'#94979a')
}
for(let i=0;i<canvas.width*canvas.height*.5;i++) rect(rand()*canvas.width,rand()*canvas.height,1,1,rand()>.5?'#ffffff12':'#0002')
rect(0,0,900,900,frame.className?'#080b10aa':'#080b104d')
