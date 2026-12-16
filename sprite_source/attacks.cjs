// PARASITE: deterministic transparent low-poly attack flipbooks.
// Run from the project root with Node and @resvg/resvg-js 2.6.2.
const {Resvg}=require('@resvg/resvg-js')
const fs=require('node:fs')
const {PI,sin,cos,hypot,min,max,pow}=Math, tau=PI*2
const vec=(a,r)=>[r*cos(a),r*sin(a)]
const add=(a,b,k=1)=>[a[0]+k*b[0],a[1]+k*b[1]]
const mix=(a,b,t)=>add(a,add(b,a,-1),t)
const clamp=x=>max(0,min(1,x))
const smooth=x=>clamp(x)**2*(3-2*clamp(x))
const steps=(n,f)=>Array.from({length:n},(_,j)=>f(j))
const fmt=p=>p.map(v=>v.toFixed(2)).join(',')
let svg
function poly(c,points,opacity=1){
 svg+='<polygon fill="#'+c+'" opacity="'+opacity+'" points="'+points.map(fmt).join(' ')+'"/>'
}
function sheet(name,w,h,cols,rows,draw){
 svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+w*cols+'" height="'+h*rows+'">'
 for(let i=0;i<cols*rows;i++){
  svg+='<g transform="translate('+w*(i%cols+.5)+' '+h*(Math.floor(i/cols)+.5)+')">'
  draw(i,i/(cols*rows-1))
  svg+='</g>'
 }
 const png=new Resvg(svg+'</svg>').render().asPng()
 fs.writeFileSync('art/'+name+'.png',png)
}
function gem(p,r,h,colors,angle=0,n=7){
 const rim=steps(n,j=>add(p,[r*cos(j*tau/n+angle),h*sin(j*tau/n+angle)]))
 const center=add(p,[-r*.23,-h*.27])
 poly(colors[1],rim)
 for(let j=0;j<n;j++)poly(colors[j%colors.length],[rim[j],rim[(j+1)%n],center])
}
const magenta=['ff7ae0','c63290','862372','ec4aac','ffb7e9','fff3cd','ff6eb1']
const lime=['97dc0a','4a9806','79bd00','dafa16','f6ff68','ffffe5','cfff13']
const bone=['e7b584','aa554a','a76243','ffce87','fff5c2','fffdeb','ffcc69']
function streak(p,dir,r,len,color,alpha){
 const side=vec(dir+PI/2,r)
 poly(color,[add(p,side),add(p,vec(dir,len)),add(p,side,-1)],alpha)
}
// Tapered swept limbs. Each segment uses a local tangent, a rolling ridge,
// a row of suckers on the ventral face and a small keratin hook at the tip.
function tentacles(frame,u){
 const arms=[]
 for(let j=0;j<5;j++){
  const t=clamp((u-.028*(j%3))*1.07)
  const grow=smooth((t+.04)/.31),fold=smooth((t-.64)/.4)
  const extend=grow*(1-fold)
  const sweep=smooth((t-.12)/.68)
  const a=tau*j/5-1.4+2.55*sweep-.32*sin(grow*PI)
  const spiral=1.18+.85*(1-extend)+.2*sin(t*6+j)
  const path=steps(25,i=>{
   const s=i/24, theta=a-spiral*s+.18*sin(6*s-8*t+j*.4)
   const r=(16+174*pow(s,.84))*extend
   const curl=pow(s,5)*(1.5-.9*sin(sweep*PI))
   return [r*cos(theta+curl*.36),r*sin(theta+curl*.36)*.63-extend*(24*sin(s*PI)+curl*15)]
  })
  if(extend<.018)continue
  const span=steps(path.length,i=>{
   const d=add(path[min(24,i+1)],path[max(0,i-1)],-1)
   const normal=[-d[1]/hypot(...d),d[0]/hypot(...d)]
   const w=(1-pow(i/24,1.65))*19*pow(extend,.65)*(1+.07*sin(i*1.7))
   return k=>add(path[i],normal,k*w)
  })
  arms.push({path,span,extend,a,j})
  if(t>.16 && t<.86){
   const trail=smooth((t-.16)/.25)*(1-smooth((t-.57)/.29))
   for(let k=0;k<2;k++){
    const edge=(i,f)=>{
     const v=i/16,angle=a-spiral+.22-v*1.64
     const r=extend*(191+k*10-36*v+f*(1-v))
     return [cos(angle)*r,sin(angle)*r*.63-13]
    }
    poly(k?'ffb2e8':'f827bd',[...steps(17,i=>edge(i,0)),...steps(17,i=>edge(16-i,k?3:23))],trail*(k?.96:.48))
   }
  }
 }
 for(const {path,span,extend,j} of arms.sort((a,b)=>a.path[10][1]-b.path[10][1])){
  const shape=k=>[...span.map(fn=>fn(k)),...span.map(fn=>fn(-k)).reverse()]
  poly('2b062e',shape(1.12))
  poly('951480',shape(1))
  const cols=['75126c','d532a9','fe63c7','8f1d8b','501060','311047']
  for(let i=1;i<25;i++){
   const p=span[i-1],q=span[i]
   const ridge=.16*sin(i*.61+u*6+j)-.21
   const levels=[-1,-.68,ridge,.43,1]
   for(let k=0;k<4;k++){
    const a=levels[k],b=levels[k+1]
    poly(cols[[1,2,3,4][k]],[p(a),q(a),q(b),p(b)])
    poly(cols[[0,1,4,5][k]],[p(a),q(a),i%2?q(b):p(b)],.62)
   }
   if(i%3===0)poly('ffd5e4',[p(-1),p(-.8),q(-1)],.84)
  }
  for(let i=4;i<=19;i+=3){
   const center=span[i](.53),r=(7-i*.19)*extend
   gem(center,r,r*.86,magenta)
   gem(center,r*.6,r*.5,['55104e','a51e64','481043'])
  }
  const tip=path[24],base=path[21]
  const end=add(tip,add(tip,base,-1),.38)
  poly('ffcb68',[span[21](-1.1),end,span[21](1.1)])
  poly('fffadd',[span[21](-1.1),end,base])
 }
}
sheet('lash',448,320,4,4,tentacles)

// Airborne droplets follow parabolas and break away from the liquid crown.
function splash(frame,t){
 const hit=smooth((t+.05)/.22),fall=smooth((t-.26)/.63)
 const fade=1-smooth((t-.68)/.36)
 const radius=hit*(68+22*t)
 const rim=(i,r)=>[cos(i)*radius*r,30+sin(i)*radius*.47*r]
 const outline=steps(38,i=>rim(i*tau/38,.9+.09*sin(i*5.45)))
 poly('427900',outline,.61*fade)
 poly('b5f500',outline.map(p=>mix([0,30],p,.83)),.5*fade)
 for(let j=0;j<10;j++){
  const a=tau*j/10+t*.38
  const p=rim(a,.68),r=(4+2*cos(j*14))*fade*hit
  gem(p,r,r*.58,lime)
 }
 // Jet bodies narrow, stretch, then separate into drops.
 const jets=steps(9,j=>j*tau/9+.17).sort((a,b)=>sin(a)-sin(b))
 for(let j=0;j<jets.length;j++){
  const a=jets[j], strength=(1-fall)*hit
  const h=(55+17*sin(a*4))*strength
  const reach=cos(a)*(83+sin(a*5)*8)*hit
  const y=30+sin(a)*28*hit
  const root=[reach*.36,y]
  const tip=[reach,y-h]
  const elbow=[reach*.69+sin(a*5)*9,y-h*1.05]
  const curve=u=>mix(mix(root,elbow,u),mix(elbow,tip,u),u)
  const point=(u,k)=>add(curve(u),[k*(.6+16*(1-u)**3)*strength,k*5*u*strength])
  if(strength<.06)continue
  for(let i=0;i<6;i++){
   const u=i/6,v=(i+1)/6
   poly('5f9802',[point(u,-1),point(v,-1),point(v,1),point(u,1)])
   poly('bcf908',[point(u,-1),point(v,-1),point(v,.24),point(u,.15)])
   poly('feff94',[point(u,-.94),point(v,-.94),point(u,-.4)])
  }
  gem(tip,7*strength,7*strength,lime)
 }
 if(fade>.05)for(let j=0;j<8;j++){
  const p=rim(j*2.4,.53),r=hit*fade*(10+6*sin(j*8))
  gem(p,r,r*.82,lime,t)
 }
 for(let j=0;j<23;j++){
  const a=j*2.4
  const u=clamp(t*(.96+.17*sin(j))+.025)
  const p=[cos(a)*(16+85*u),30+sin(a)*40*u-(50+55*pow(cos(2.8*j),2))*4*u*(1-u)]
  const r=(3+j%6)*fade
  gem(p,r*.84,r*(1+.4*abs(1-u*2)),lime)
 }
 const flash=1-smooth(t/.34)
 if(flash>0)poly('faff96',steps(22,i=>vec(i*PI/11,(i%2?68:25)*hit)),flash)
}
const abs=Math.abs
sheet('corrosion',224,208,4,4,splash)

// Eight rolling frames per projectile, facing right. Art is tip aligned.
function dart(j){
 const type=Math.floor(j/8),a=j*tau/8
 const acid=type===1, rocket=type===2, gold=type===3
 const hue=acid?'92ff0d':gold?'ff9a11':'ff2354'
 for(let k=-1;k<=1;k++){
  const y=k*(8+3*cos(a))
  streak([18,y],PI+.06*sin(a+k),8,84+9*cos(a*2+k),hue,.57)
  streak([13,y],PI+.05*sin(a+k),3,72+9*sin(a+k),acid?'feff72':'fff4b0',.94)
 }
 if(acid){
  gem([37,0],29+sin(a)*3,24+cos(a)*2,lime,a*.22,9)
  for(let k=0;k<8;k++)gem([-57+k*9,17*sin(3*k+a)],3+k*.6,3+k*.68,lime)
  gem([42,-9],8,5,['ffffc0','ffffea','ebff43'])
  return
 }
 const blade=gold?['ffc936','ff851b','ad350c','ffe976','fffedf','fff7a1']:bone
 const pivot=[8,5*sin(a)]
 const pts=[[74,0],[9,17],[0,10],[-14,0],[0,-10],[9,-17]]
 poly('a34446',pts)
 for(let i=0;i<6;i++)poly(blade[i],[pts[i],pts[(i+1)%6],pivot])
 poly('fff5d3',[[74,0],[9,-17],[10,-13]])
 if(gold)return
 poly("f3c18c",[[9,-17],[29,-12],pivot,[0,-9]])
 poly("cc7855",[pivot,[31,11],[9,17]])
 poly("fff5db",[[14,-10],[56,-4],[8,-2]])
 for(let k of [-1,1]){
  const tip=[-35, k*(20+7*sin(a))]
  poly('810331',[[-31,0],tip,[8,0]])
  poly('ff2345',[[0,0],[-20,k*18],tip])
  poly('ac033a',[[10,0],[-21,k*18],[-35,0]])
  poly('ff7552',[[12,0],[-5,k*13],[-21,k*18]])
 }
 if(rocket){
  gem([24,0],39,18,['ff3f59','b11350','810537','ff4360','ff97a3','ff2806'])
  gem([43,-3],10,7,bone)
  for(let k=0;k<3;k++)poly('ffbd61',[[k*10-3,-11],[k*10+4,2],[k*10+4,-10]])
 }
}
sheet('salvo',160,80,8,4,dart)
function fracture(j,t){
 for(let k=0;k<9;k++){
  const a=k*tau/9
  const r=(12+44*t)*(.83+.13*sin(k*7))
  const p=vec(a,r)
  streak(p,a+PI,5*(1-t),r*.65,'ff830a',1-t)
  gem(p,6*(1-t),8*(1-t),k%3?bone:magenta,a+t,5)
 }
 poly('ffefb5',steps(20,i=>vec(i*PI/10,(i%2?45:13)*(1-t))),1-t)
}
sheet('fracture',128,128,4,2,fracture)
