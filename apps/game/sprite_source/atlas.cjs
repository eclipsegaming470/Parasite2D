// PARASITE — deterministic orthographic sprite baker. Node.js + pngjs.
// Coordinates: +X nose, +Y up, +Z near side. Meshes in local body space.
const fs=require("fs"),{PNG}=require("pngjs")
const {PI,sin,cos,abs,sqrt,max,min,floor,ceil,pow}=Math,TAU=2*PI
const add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),mul=(a,k)=>a.map(v=>v*k)
const cross=([a,b,c],[x,y,z])=>[b*z-c*y,c*x-a*z,a*y-b*x],dot=(a,b)=>a[0]*b[0]+a[1]*b[1]+a[2]*b[2],unit=a=>mul(a,1/(Math.hypot(...a)||1))
const mix=(a,b,f)=>add(mul(a,1-f),mul(b,f))
let tris=[],yaw,pitch,seed
const rng=()=>((seed=Math.imul(seed,1664525)+1013904223|0)>>>0)/4294967296
function project([x,y,z]){
 let d=x*sin(yaw)+z*cos(yaw)
 return [x*cos(yaw)-z*sin(yaw),d*sin(pitch)-y*cos(pitch),d*cos(pitch)+y*sin(pitch)]
}
function tri(a,b,c,col){
 a=project(a);b=project(b);c=project(c)
 let n=unit(cross(sub(b,a),sub(c,a)))
 if(n[2]<0)n=mul(n,-1)
 let [x,y,z]=n, key=max(0,-.48*x-.84*y+.23*z), rim=pow(max(0,-.86*x-.43*y-.18*z),2.4)
 let cold=max(0,.81*x-.43*y+.18*z),spec=pow(max(0,-.38*x-.53*y+.758*z),16)
 let v=(.27+.71*key+.14*cold+.14*z)*(.9+.2*rng())
 let rgb=[col>>16&255,col>>8&255,col&255]
 let shade=rgb.map((s,i)=>col>0xffffff?s:s*v+rim*[214,124,47][i]+cold*[13,21,43][i]+spec*[58,49,44][i]+[4,2,12][i])
 tris.push([a,b,c,shade])
}
// Parallel transport retains cross-section orientation along curved tails and limbs.
function tube(path,radii,col,steps=7,ratio=1,axis=null){
 let ring,up=axis
 for(let i=0;i<path.length;i++){
  let tangent=unit(sub(path[min(path.length-1,i+1)],path[max(0,i-1)]))
  if(!up)up=abs(tangent[1])<.95?[0,1,0]:[1,0,0]
  let side=unit(cross(tangent,up));up=unit(cross(side,tangent))
  let next=[]
  for(let j=0;j<steps;j++){
   let a=TAU*(j+.19*(i%2))/steps,r=radii[i]*(.96+rng()*.08)
   next.push(add(path[i],add(mul(up,cos(a)*r),mul(side,sin(a)*r*ratio))))
  }
  if(i>0)for(let j=0;j<steps;j++){
   let k=(j+1)%steps,c=Array.isArray(col)?col[i-1]:col
   tri(ring[j],next[j],next[k],c);tri(ring[j],next[k],ring[k],c)
  }
  ring=next
 }
}
function mass(p,w,h,d,col,tilt=0,n=9){
 let path=[],r=[]
 for(let i=0;i<=6;i++){
  let a=PI*i/6
  path.push(add(p,[-w*cos(a)*cos(tilt),-w*cos(a)*sin(tilt),0]))
  r.push(sin(a)*h)
 }
 tube(path,r,col,n,d/h,[0,1,0])
}
function spike(p,q,r,col,curve=[0,0,0],flat=1){
 tube([add(p,mul(unit(sub(p,q)),r*.6)),p,add(mix(p,q,.5),curve),q],[0,r,r*.56,0],col,6,flat)
}
function limb(p,q,r,f,col){
 tube([add(p,mul(unit(sub(p,q)),r*.6)),p,mix(p,q,.31),q,add(q,mul(unit(sub(q,p)),f*.56))],[0,r*.84,r,f,0],col,8,.84)
}
const bone=0xf2cb97,ivory=0xffedd3,black=0x211629,dark=0x311628,plum=0x69144d,rose=0xba2975,gold=0x1ffac15,core=0x1fff9bf,ice=0x16efaff,lava=0x1ff5014
const palette=[
[0xb22c26,0x591e2b,0xe2572b,gold],[0x504972,0x2c2344,0x8074aa,gold],[0xd14a15,0x781e19,0xff9539,gold],[0x316175,0x233444,0x689293,gold],[0x50771e,0x35481c,0xdb4611,gold],
[0x988438,0x403325,0xffbd31,gold],[0xf27815,0x56253a,0x3a44ac,gold],[0xbd5224,0x5b2028,0xffb248,gold],[0x836355,0x352834,0xd18b35,gold],[0xe98e35,0x823627,0xffd366,lava],
[0x354255,0x141726,0x67b9d0,ice],[0x398ad0,0x192c66,0xa6eeff,ice],[0xa336c8,0x432375,0xe683ff,ice],[0xf16919,0x8c3523,0xffc453,ice],[0x41384a,0x231c29,0x765565,lava],
[0x4d2232,0x251124,0x963522,lava],[0x643139,0x2c1d2e,0xdb491c,lava],[0xe44d0d,0x542025,0xffb221,gold],[0xe1310a,0x6f1821,0xff9231,gold],[0x753541,0x321f32,0xb45239,lava],[ivory,plum,rose,gold]]
function model(id,frame){
 tris=[];seed=1423+id
 yaw=id===20?.79:[2,4,7,9,11,12,18].includes(id)?.69:.46
 pitch=id===20?.32:.29
 let [hide,under,plate,fire]=palette[id]
 const run=frame<12,idle=frame>=12&&frame<20,attack=frame>=20?[-.48,-1,1,.37][frame-20]:0
 const t=(run?frame/12:idle?(frame-12)/8:0)*TAU
 const bob=(run?cos(t*2)*2:sin(t)*1.45)-attack*2, stride=run?1:0,blink=frame===18?.2:1
 const sides=[-1,1]
 function eye(x,y,z,r,k=.3){
  mass([x,y,z],r*1.55,r*.68,r*.56,black,k)
  mass([x+1,y,z+Math.sign(z)*r*.39],r,r*.4*blink,r*.24,fire,k)
  mass([x+1.4,y+.2,z+Math.sign(z)*r*.56],r*.29,r*.28*blink,r*.2,core,k)
 }
 function toes(p,size,count=3,color=bone){
  mass(p,size*1.32,size*.66,size,under,-.22)
  for(let j=0;j<count;j++){
   let k=(j-(count-1)/2)*size*.57
   spike(add(p,[size*.52,0,k]),add(p,[size*(1.95-abs(k)*.05),-size*.6,1.4*k]),size*.34,color,[0,size*.26,0])
  }
 }
 if(id===20){
  // Mantle, four independent muscular tentacles, interlocking ivory scutes.
  let h=54+bob*1.45
  for(let s of sides)for(let j=0;j<2;j++){
   let f=t+(s===1?PI:0)+j*PI,dir=j?1:-1
   let path=[],r=[]
   for(let i=0;i<=15;i++){
    let u=i/15,w=sin(f-u*3),kick=max(0,cos(f-2.1))*stride
    let x=dir*(8+49*u)+u*(stride*13+4)*w+dir*attack*11*u
    let y=h-9-(h-16)*sin(u*1.85)+u*(7+12*kick)+sin(f+u*5)*3*u
    let z=s*(10+26*sin(u*2.5)+w*7*u)+u*7*dir
    if(u>.73){
     let a=(u-.73)*10
     y+=(1-cos(a))*7
     z-=s*(1-cos(a))*5
     x+=dir*(8*sin(a)-a*4)
    }
    path.push([x,y,z]);r.push((10-i*.39)*(i%2?.93:1)*(i>12?(15-i)/3:1))
   }
   tube(path,r,Array.from({length:15},(_,i)=>i<2?bone:i<5?plum:i%3===0?0x8d2259:0xa92968),9,.8)
   for(let i=3;i<10;i+=3)spike(add(path[i],[0,3,s*2]),add(path[i],[-7,10,s*3]),2.1,0xee9484)
  }
  mass([1,h,0],33,20,29,plum)
  mass([16,h-4,0],25,13,26,black,-.15)
  for(let s of sides){
   tube([[8,h+1,16*s],[24,h-8,19*s],[34,h-19,12*s],[40,h-20,4*s]],[7,6,3,0],bone)
   spike([21,h-8,s*9],[29+attack*5,h-27,s*5],5,ivory,[4,0,s*2])
   mass([25,h-3,s*15],15,6,9,black,-.34)
   tube([[16,h+2,s*24],[23,h,s*25],[29,h-3,s*23],[36,h-6,s*20],[40,h-7,s*13]],[0,2.3*blink,3.3*blink,1.9*blink,0],[0x1db5800,gold,gold,0x1db5800],8,.68,[0,1,0])
   if(s>0){
    mass([30,h-3,25],.86,3.43*blink,.66,black,-.2)
    mass([31,h-2,25],.72,.58,.5,core)
   }
   spike([3,h+13,s*28],[41,h-3,s*16],5,ivory,[1,-1,3*s],.82)
   for(let j=0;j<3;j++){
    let x=-22+j*13
    spike([x+5,h+9,22*s],[x-19,h-10,28*s],10, j==2?ivory:bone,[1,6,2*s],.57)
   }
  }
  tube([[-41,h,0],[-31,h+9,0],[-13,h+16,0],[8,h+17,0],[25,h+12,0],[40,h+4,0],[46,h-6,0]],[0,14,21,20,14,7,0],ivory,12,1.62,[0,1,0])
  for(let s of sides){
   spike([12,h+17,18*s],[42,h+1,s*4],10,0xfff4dc,[4,0,s*5],.7)
   tube([[-28,h+26,s*8],[-9,h+37,s*3],[15,h+34,s*5],[32,h+22,s*3],[46,h-6,0]],[0,2,2.5,2,0],0x522336)
   spike([-14,h+33,10*s],[-36,h+36,13*s],4,ivory)
  }
  spike([12,h+34,0],[45,h-9,0],4,0xfff9e1,[9,6,0])
 }
else if([2,7,11].includes(id)){
  let h=34+bob
  mass([0,h,0],28,16,25,under)
  mass([-4,h+6,0],29,15,30,hide,-.13)
  for(let s of sides){
   for(let i=0;i<4;i++){
    let a=-20+i*11,ang=t+PI*i+s*1.57
    let lift=max(0,sin(ang))*stride
    let p=[a,h,s*17],k=[a*1.7,h+8-i*3,s*(34+i*2)],q=[a*2+stride*cos(ang)*11,2+lift*16,s*(51+i*2)]
    limb(p,k,6,4,hide);spike(k,q,4,hide,[1,1,s*4])
    spike([a,h+14,s*16],[a-12,h+27,s*24],5,plate)
   }
   let p=[19,h,s*17],k=[35+attack*6,h-8,s*35],q=[53+attack*11,h+5+sin(t+s)*5,s*(34-attack*11)]
   limb(p,k,8,5,under);limb(k,q,8,7,hide)
   if(id===2){
    spike(q,add(q,[23,-16,-s*15]),8,plate,[8,11,0])
    spike(q,add(q,[17,-10,-s*10]),4,bone)
   }else{
    mass(q,14,12,10,plate)
    for(let j of sides)spike(q,add(q,[25,j*(3+attack*2),-s*9]),8,plate,[3,j*(7+sin(t)*2),0])
   }
   eye(22,h+6,12*s,4)
   spike([21,h,s*6],[35,h-10,s*3],4,bone)
  }
 }else if([12,18].includes(id)){
  let h=70+sin(t)*7,scale=1+.1*cos(t)
  for(let j=0;j<15;j++){
   let a=TAU*j/15,path=[],r=[]
   for(let i=0;i<=10;i++){
    let u=i/10
    path.push([cos(a)*21+sin(t-6*u+a)*8-u*stride*21,h-u*(48+j%3*9),sin(a)*21+cos(t-u*5+a)*7])
    r.push((1-u*.87)*(j%3?2:4.5))
   }
   tube(path,r,j%3?under:plate,5)
  }
  mass([0,h-3,0],27,15,27,under)
  mass([0,h+3,0],33*scale,23/scale,33*scale,hide)
  for(let j=0;j<12;j++){
   let a=TAU*j/12,rad=33*scale
   spike([cos(a)*19,h+15,sin(a)*19],[cos(a)*rad,h-10,sin(a)*rad],7,plate,[cos(a)*4,3,sin(a)*4])
   mass([cos(a)*26,h-7,sin(a)*26],3,4,3,fire)
  }
 }else if(id===5){
  let h=46+sin(t)*8
  mass([0,h,0],49,10,16,hide,-.15)
  for(let s of sides){
   let edge=[-31,h+sin(t+.4)*30+6,64*s]
   tube([[6,h,0],[2,h+4,20*s],[-14,h+sin(t)*14,42*s],edge],[15,12,5,0],hide,8,2.75,[0,1,0])
   spike([12,h,16*s],edge,4,plate)
   eye(28,h+2,11*s,4)
   tube([[-35,h,0],[-54,h+12,3*s],[-65,h+15+sin(t)*8,10*s],[-74,h+25,18*s]],[5,3,2,0],plate)
  }
 }else if(id===9||id===17){
  let worm=id===9,head=[26+attack*13,66+bob,0]
  let path=[],r=[]
  for(let i=0;i<=24;i++){
   let u=i/24,a=u*TAU*1.45
   path.push(worm?[-52+u*78,5+u*u*61+bob,cos(a*.5)*8]:[cos(a)*40-10+u*10,8+56*u*u*u+bob,sin(a)*30+sin(a-t)*6])
   r.push(worm?10+u*21:1+u*12)
  }
  tube(path,r,Array.from({length:24},(_,i)=>i%3?hide:under),11)
  if(worm){
   for(let j=0;j<14;j++){
    let a=TAU*j/14
    spike(add(head,[0,26*cos(a),26*sin(a)]),add(head,[28,18*cos(a),18*sin(a)]),7,plate)
    spike(add(head,[12,21*cos(a),21*sin(a)]),add(head,[30,8*cos(a),8*sin(a)]),3,bone)
   }
   mass(add(head,[9,0,0]),7,21,21,black)
   mass(add(head,[15,0,0]),3,10,10,lava)
  }else{
   limb(path[24],head,13,12,hide)
   mass(head,24,13,16,hide,-.26)
   for(let s of sides){
    spike(add(head,[-4,3,11*s]),add(head,[-25,16,19*s]),9,plate)
    eye(head[0]+10,head[1]+1,13*s,3.6,-.36)
    spike(add(head,[16,-4,s*7]),add(head,[18,-22,s*6]),3,bone)
   }
  }
 }else if(id===16){
  let h=46+bob
  tube([[-65,7,0],[-32,13,0],[10,15,0],[28,22,0],[43,h,0],[61,h,0]],[0,12,16,14,13,0],plate,10,1.7)
  mass([-11,h+6,0],43,43,33,under,.3)
  for(let s of sides){
   let p=[49+sin(t)*4,h+23,s*12]
   limb([43,h,s*7],p,3,1.6,hide);mass(p,4,3,3,fire)
   let path=[],r=[]
   for(let j=0;j<36;j++){
    let a=j*.34,d=3+j*1.05
    path.push([-12+cos(a)*d,h+6+sin(a)*d,s*(34-d*d*.014)])
    r.push(1+j*.23)
   }
   tube(path,r,hide)
   tube(path.map(v=>add(v,[0,0,s*4])),r.map(v=>v*.28),lava)
  }
 }
else{
  const frog=id===4, mammoth=id===14, brute=id===1, runner=id===0, sail=id===6, pangolin=id===19
  let heavy=mammoth||brute||id===10||id===3
  let bulk=mammoth?1.44:id===15?.81:id===13?.84:heavy?1.26:frog?1.14:sail?.7:1
  let h=[52,54,0,43,33,0,56,0,26,0,48,0,0,46,61,45,0,0,0,30][id]+bob
  let front=[15+attack*4,h+(brute?14:runner?12:5),0],rear=[-20,h-5,0]
  if(sail)rear=[-6,h+3,0]
  mass(rear,20*bulk,16*bulk,14*bulk,under)
  limb(rear,front,15*bulk,20*bulk,hide)
  mass(front,23*bulk,21*bulk,18*bulk,hide,-.28)
  for(let s of sides){
   for(let j=0;j<2;j++){
    if(sail&&!j)continue
    let phase=t+(s>0?PI:0)+j*PI+.22*j
    let dx=stride*sin(phase)*(heavy?10:15),dy=max(0,cos(phase))*stride*16
    let size=bulk*(mammoth?1.17:1)*(brute&&j?1.42:runner&&j?.67:frog&&!j?1.44:1)
    let foot=[(j?25:-30)+dx,5+dy,s*(j?17:15)*bulk]
    let hip=add(j?front:rear,[0,0,s*(j?14:12)*bulk])
    if(sail)foot[0]=s*8+dx*1.5
    if(j&&(runner||brute))foot=[32+dx*.92+attack*18,runner?24-dy*.6:7+dy,26*s]
    if(frog){foot[2]*=1.6;foot[0]+=10}
    let knee=mix(hip,foot,.52)
    knee[0]+=mammoth?(j?-4:5):j?-12:13;knee[2]+=s*(frog?15:5)
    if(runner&&j)knee[2]+=s*6
    let heel=mix(knee,foot,.64)
    heel[0]+=j?1:mammoth?-3:-11
    limb(hip,knee,11*size,6*size,hide)
    limb(knee,heel,(j?8:6)*size,4.8*size,j?hide:under)
    limb(heel,foot,5*size,4*size,under)
    toes(foot,(mammoth?6.8:j?5.3:5)*size,3,brute?under:bone)
    spike(add(hip,[2,4,3*s]),add(knee,[-6,3,s*3]),6*size,hide)
    if(j&&heavy)spike(add(hip,[0,7,4*s]),add(hip,[-17,19,11*s]),8,plate)
   }
  }
  if([8,13,15,19].includes(id)){
   let tail=[],r=[]
   for(let i=0;i<=12;i++){
    let f=i/12
    tail.push([-28-f*45,h+f*(id===15?5:24)+sin(f*4)*-9+5*sin(f*5+t),sin(f*4+t)*10])
    r.push(id===13?3+sin(f*PI)*11:pangolin?14*(1-f):6*(1-f*.87))
   }
   tube(tail,r,id===13?plate:hide)
   if(id===8)spike(tail[10],add(tail[12],[7,22,0]),7,plate)
  }
  if(sail)for(let s of sides){
   tube([[9,h+3,s*7],[-9,h+16,14*s],[-31,h+35,21*s],[-52,h+53+sin(t)*12,s*32]],[7,19,12,0],plate,6,.17,[0,1,0])
   spike([10,h+14,s*7],[-52,h+53+sin(t)*12,s*32],4,hide)
  }
  for(let j=0;j<(pangolin?8:6);j++){
   let x=-32+j*9,y=h+13*bulk+sin(j*.55)*6
   if(pangolin||mammoth||id===15||id===10){
    for(let k=-2;k<=2;k++){
     let p=[x,y+5-abs(k)*5,k*8*bulk]
     spike(p,add(p,[-20,9-abs(k)*4,k*4]),9, j%2?hide:under,[0,3,0],.84)
     if(!pangolin&&j%2===0)spike(p,add(p,[-8,8,k*5]),2,fire)
    }
   }else if(!sail&&id!==8&&id!==13){
    spike([x,y-4,0],[x-12,y+7+j*1.5,0],5.6,runner?bone:plate)
   }
  }
  let head=add(front,[21+attack*6,mammoth?4:id===13?10:brute?-4:frog?6:-5,0])
  const [x,y]=head
  if(frog){
   mass(head,22,18,31,hide)
   mass([x+6,y-13,0],19,11,28,0xeaa52b)
   mass([x+13,y-6,0],12,3,29,black)
   for(let s of sides){
    mass([x+3,y+11,s*19],10,10,10,hide)
    eye(x+8,y+13,s*25,4)
    for(let j=0;j<5;j++)spike([x-6,y+11,s*j*6],[x-35,y+43-5*j,s*j*10],8,plate,[0,8,0])
   }
  }else{
   if(id===13)limb(front,head,14,11,hide)
   mass(head,16*bulk,13*bulk,12*bulk,hide,-.4)
   let snout=add(head,[17,-7,0])
   limb(head,snout,11*bulk,6*bulk,hide)
   mass(snout,5,4,7,black,-.28)
   for(let s of sides){
    let z=s*bulk
    spike([x-4,y+4,z*9],[x-19,y+13,z*13],6,hide)
    spike([x+2,y+6,z*8],[x+16,y,z*9],4,plate)
    eye(x+8,y+.5,z*10,3.3,-.47)
    if(!mammoth)spike([x+13,y-7,z*5],[x+14,y-15,z*5],2.1,bone)
    if([13,15].includes(id))spike([x-4,y+7,z*6],[x-9,y+34,z*14],8,hide)
    if(mammoth){
     tube([[x+4,y-8,9*z],[x+13,y-17,17*z],[x+25,y-19,19*z],[x+36,y-11,17*z],[x+38,y+5,13*z]],[8,8,6,4,0],ivory)
     eye(x+11,y+4,z*10,5,-.68)
     spike([x-3,y+6,z*4],[x-14,y+28,z*6],6,under)
    }
    if(id===10){
     let path=[],r=[]
     for(let j=0;j<=10;j++){
      let a=j*.56
      path.push([x-9+cos(a)*13,y+7+sin(a)*14,z*(10+j*1.25)]);r.push(8-j*.75)
     }
     tube(path,r,bone)
    }
   }
   if(mammoth)tube([[x+11,y,0],[x+23,y-14,0],[x+22,y-29,0],[x+24,y-48,0],[x+39,y-42+sin(t)*6,0]],[12,10,8,7,5],under,9)
   if(id===3||id===10)spike([x,y+12,0],[x+35,y+1,0],11,bone,[5,1,0])
  }
 }
 return tris
}

function paint(mesh,atlas,x0,y0,w,fit){
 let [cx,cy,k]=fit,S=2,W=w*S,zbuf=new Float32Array(W*W).fill(-10000),rgb=new Uint8ClampedArray(W*W*3)
 const vertex=([x,y,z])=>[(x-cx)*k*W+W*.5,(y-cy)*k*W+W*.5,z]
 for(let tri of mesh){
  let [x,y,z]=vertex(tri[0]),[x1,y1,z1]=vertex(tri[1]),[x2,y2,z2]=vertex(tri[2])
  let minx=max(0,ceil(min(x,x1,x2))),maxx=min(W-1,floor(max(x,x1,x2)))
  let miny=max(0,ceil(min(y,y1,y2))),maxy=min(W-1,floor(max(y,y1,y2)))
  let a=x1-x,b=y1-y,c=x2-x,d=y2-y,det=a*d-c*b
  if(abs(det)<.00001)continue
  for(let j=miny;j<=maxy;j++)for(let i=minx;i<=maxx;i++){
   let u=((i-x)*d-(j-y)*c)/det,v=((j-y)*a-(i-x)*b)/det
   if(u<0||v<0||u+v>1)continue
   let index=j*W+i,depth=z+(z1-z)*u+(z2-z)*v
   if(depth<=zbuf[index])continue
   zbuf[index]=depth
   for(let m=0;m<3;m++)rgb[index*3+m]=tri[3][m]
  }
 }
 const step=max(2,floor(W/80)),offsets=[-step,step,-step*W,step*W]
 for(let j=0;j<w;j++)for(let i=0;i<w;i++){
  let count=0,sum=[0,0,0]
  for(let a=0;a<S;a++)for(let b=0;b<S;b++){
   let idx=(j*S+a)*W+i*S+b
   if(zbuf[idx]<-9999)continue
   let ao=1
   for(let off of offsets)if(zbuf[idx+off]>zbuf[idx]+2.5)ao-=.115
   for(let m=0;m<3;m++)sum[m]+=rgb[idx*3+m]*ao
   count++
  }
  if(!count)continue
  let out=((y0+j)*atlas.width+x0+i)*4
  for(let m=0;m<3;m++)atlas.data[out+m]=sum[m]/count
  atlas.data[out+3]=255*count/(S*S)
 }
}
function bake(id,preview){
 let x=Infinity,X=-Infinity,y=Infinity,Y=-Infinity
 for(let frame=0;frame<24;frame++)for(let face of model(id,frame))for(let j=0;j<3;j++){
  x=min(x,face[j][0]);X=max(X,face[j][0]);y=min(y,face[j][1]);Y=max(Y,face[j][1])
 }
 let k=.946/max(X-x,Y-y),fit=[(X+x)*.5,Y-.43/k,k]
 fit[1]=min(fit[1],y+.476/k)
 if(preview){paint(model(id,3),preview,id%5*200,floor(id/5)*200,200,fit);return}
 let side=id%5===4||id===20?256:160
 let atlas=new PNG({width:6*side,height:4*side})
 for(let j=0;j<24;j++)paint(model(id,j),atlas,j%6*side,floor(j/6)*side,side,fit)
 fs.writeFileSync('art/anim/unit'+id+'.png',PNG.sync.write(atlas))
 if(id===20){
  let cover=new PNG({width:896,height:896})
  paint(model(20,14),cover,0,0,896,fit)
  fs.writeFileSync('art/anim/cover.png',PNG.sync.write(cover))
 }
}
let preview=process.argv.includes('--preview')?new PNG({width:1000,height:1000}):null
for(let id=process.argv.includes("--hero")?20:0;id<21;id++)bake(id,preview)
if(preview)fs.writeFileSync('.ohmygame/sculpt.png',PNG.sync.write(preview))
