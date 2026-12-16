shader_type canvas_item;
uniform vec2 origin;
uniform bool field;
uniform vec3 soil : source_color;
uniform vec3 moss : source_color;
float hash(vec2 p){
 vec3 q=fract(p.xyx*vec3(.1031,.103,.0973));
 q+=dot(q,q.yzx+33.33);
 return fract((q.x+q.y)*q.z);
}
float noise(vec2 p){
 vec2 a=floor(p),f=fract(p);
 f=f*f*(3.-2.*f);
 return mix(mix(hash(a),hash(a+vec2(1,0)),f.x),mix(hash(a+vec2(0,1)),hash(a+1.),f.x),f.y);
}
void fragment(){
 vec2 p=UV*vec2(1280,720);
 vec2 c=p-vec2(640.,380.);
 vec3 col;
 if(field){
  c.y-=c.x*c.x*.00016;
  vec2 w=c/vec2(49,34)/(1.+c.y*.00082)+origin;
  float f=noise(w*.29)*.55+noise(w*.72)*.22+noise(w*.1)*.48;
  vec2 tri=w*1.7;
  tri.x+=tri.y*.5;
  float facet=hash(floor(tri)+step(1.,fract(tri.x)+fract(tri.y))*.38);
  col=mix(soil,moss,smoothstep(.26,1.03,f)*.86)*(.88+facet*.18);
  col+=.038*noise(w*9.);
  col*=1.-.49*smoothstep(.35,.86,length((UV-.5)*vec2(.9,1.34)));
  col=mix(col,vec3(.11,.17,.38),.64*(1.-smoothstep(0.,.35,UV.y)));
 }else{
  vec2 u=UV*vec2(1.78,1.);
  float n=noise(u*4.+TIME*.017)*.6+noise(u*11.)*.26+noise(u*26.)*.14;
  float m=clamp((n-.33)*1.8,0.,1.)*exp(-abs(u.y+.42*u.x-1.)*3.);
  col=vec3(.027,.021,.093)+vec3(.31,.075,.59)*m+vec3(.04,.022,.108)*n;
  col+=vec3(.52,.025,.35)*smoothstep(.42,.86,m);
  col+=vec3(.05,.016,.19)*exp(-length(u-vec2(1.46,.42))*2.);
 }
 COLOR=vec4(col,1.);
}