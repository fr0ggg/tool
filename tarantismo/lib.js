// Helpers: seeded random, ink drawing, canvas->three layers
import * as THREE from 'three';
export const W=1080,H=1920,INK='#1d120e',TAU=Math.PI*2;
export const clamp=(x,a=0,b=1)=>Math.min(b,Math.max(a,x)),lerp=(a,b,t)=>a+(b-a)*t;
export const ss=(a,b,x)=>{x=clamp((x-a)/(b-a));return x*x*(3-2*x)};
export const out=x=>1-Math.pow(1-clamp(x),3);
export const back=x=>{x=clamp(x)-1;return 1+2.7*x*x*x+1.7*x*x};
export function rng(s){return()=>{s|=0;s=s+0x6D2B79F5|0;let t=Math.imul(s^s>>>15,1|s);t=t+Math.imul(t^t>>>7,61|t)^t;return((t^t>>>14)>>>0)/4294967296}}
export const noise=(t,s=0)=>(Math.sin(t*1.3+s*7.1)+Math.sin(t*2.17+s*3.3)*.6+Math.sin(t*3.71+s*1.7)*.35)/1.95;
export const BEAT=60/134,BAR=BEAT*4;
export function cv(w,h){const c=document.createElement('canvas');c.width=w;c.height=h;return c}
export function hex(c){const n=parseInt(c.slice(1),16);return[n>>16,n>>8&255,n&255]}
export function mix(a,b,t){const A=hex(a),B=hex(b);return'#'+A.map((v,i)=>Math.round(lerp(v,B[i],t)).toString(16).padStart(2,'0')).join('')}
export const dk=(c,t)=>mix(c,'#120a12',t),lt=(c,t)=>mix(c,'#fff0d0',t);
export const rgba=(c,a)=>{const h=hex(c);return`rgba(${h},${a})`};
export function P(d){return typeof d==='string'?new Path2D(d):d}
export function ink(x,d,fill,lw=4,stroke=INK){const p=P(d);if(fill){x.fillStyle=fill;x.fill(p)}if(lw){x.lineWidth=lw;x.strokeStyle=stroke;x.lineJoin=x.lineCap='round';x.stroke(p)}return p}
export function line(x,pts,lw=2,c=INK){x.beginPath();x.moveTo(pts[0],pts[1]);if(pts.length==4)x.lineTo(pts[2],pts[3]);else if(pts.length==6)x.quadraticCurveTo(...pts.slice(2));else x.bezierCurveTo(...pts.slice(2));x.lineWidth=lw;x.strokeStyle=c;x.lineCap='round';x.stroke()}
export function dot(x,a,b,r,c,lw=0,ry=r,rot=0){x.beginPath();x.ellipse(a,b,Math.max(0,r),Math.max(0,ry),rot,0,TAU);if(c){x.fillStyle=c;x.fill()}if(lw){x.lineWidth=lw;x.strokeStyle=INK;x.stroke()}}
export function rad(x,a,b,r,c,al=1,c2){const g=x.createRadialGradient(a,b,0,a,b,r);g.addColorStop(0,rgba(c,al));if(c2)g.addColorStop(.45,rgba(c2,al*.45));g.addColorStop(1,rgba(c2||c,0));x.fillStyle=g;x.fillRect(a-r,b-r,2*r,2*r)}
export function glow(x,a,b,r,c,al=1,c2){x.save();x.globalCompositeOperation='lighter';rad(x,a,b,r,c,al,c2);x.restore()}
export function grad(x,x0,y0,x1,y1,...st){const g=x.createLinearGradient(x0,y0,x1,y1);st.forEach((s,i)=>Array.isArray(s)?g.addColorStop(s[0],s[1]):g.addColorStop(i/(st.length-1),s));return g}
export function clip(x,d,f){x.save();x.clip(P(d));f();x.restore()}
export function poly(a,close=true){const p=new Path2D();a.forEach((q,i)=>i?p.lineTo(q[0],q[1]):p.moveTo(q[0],q[1]));if(close)p.closePath();return p}
export function smooth(a,close=true){const p=new Path2D(),n=a.length;const m=(i,j)=>[(a[i][0]+a[j][0])/2,(a[i][1]+a[j][1])/2];
 if(close){p.moveTo(...m(n-1,0));for(let i=0;i<n;i++)p.quadraticCurveTo(...a[i],...m(i,(i+1)%n));p.closePath()}
 else{p.moveTo(...a[0]);for(let i=1;i<n-1;i++)p.quadraticCurveTo(...a[i],...(i==n-2?a[n-1]:m(i,i+1)))}return p}
// cartoon flame, anchored at base
export function flame(x,a,b,w,h,t,seed=0){glow(x,a,b-h*.35,h*1.25,'#ff8a2a',.45,'#ff5a10');
 const T=[[-.4,.5,.3],[.4,.56,.3],[-.2,.8,.36],[.22,.74,.34],[0,1,.46]];
 const f=(k,c,o)=>{const p=new Path2D();T.forEach(([u,v,q],i)=>{const X=a+u*w*k,H=h*k*v*(.84+.2*Math.sin(t*(8+i*1.7)+i*2+seed)),r=q*w*k,lean=Math.sin(t*(5+i)+i*1.9+seed)*w*.1*k-u*w*.18*k;p.moveTo(X-r,b);p.bezierCurveTo(X-r*1.25,b-H*.38,X-r*.1+lean*.2,b-H*.5,X+lean,b-H);p.bezierCurveTo(X+r*.25+lean*.6,b-H*.62,X+r*1.3,b-H*.34,X+r,b);p.quadraticCurveTo(X,b+h*.06*k,X-r,b);p.closePath()});if(o){x.lineWidth=o;x.lineJoin='round';x.strokeStyle='#7c1a10';x.stroke(p)}x.fillStyle=c;x.fill(p)};
 f(1,'#e23a16',w*.045);f(.8,'#ff7f1e');f(.58,'#ffc23c');f(.34,'#fff3c4')}
export function candle(x,a,b,w,h,t,seed=0){ // base at b
 ink(x,`M${a-w/2},${b} L${a-w/2},${b-h+6} Q${a-w*.3},${b-h-8} ${a},${b-h} Q${a+w*.4},${b-h-9} ${a+w/2},${b-h+8} L${a+w/2},${b} Z`,grad(x,a-w/2,0,a+w/2,0,'#b98a4c','#fbe6ae','#e0b46a'),w*.09);
 ink(x,`M${a-w/2},${b-h+8} q${w*.05},${h*.3} ${w*.14},${h*.32} q${w*.12},0 ${w*.1},${-h*.25} M${a+w*.2},${b-h+6} q0,${h*.2} ${w*.1},${h*.2} q${w*.1},0 ${w*.1},${-h*.1}`,0,w*.06);
 line(x,[a,b-h,a+2,b-h-w*.4],w*.1);const fl=1+.07*noise(t*9,seed),sw=noise(t*4,seed)*w*.12,y=b-h-w*.25,q=w*2.2*fl;
 glow(x,a,y-q*.4,w*9*fl,'#ffb347',.55,'#ff7a1e');
 ink(x,`M${a},${y} C${a-w*.75},${y-q*.1} ${a-w*.4},${y-q*.6} ${a+sw},${y-q} C${a+w*.5},${y-q*.55} ${a+w*.7},${y-q*.1} ${a},${y} Z`,'#ff9a2b',w*.05,'#b5400f');
 ink(x,`M${a},${y-2} C${a-w*.4},${y-q*.1} ${a-w*.2},${y-q*.45} ${a+sw*.6},${y-q*.72} C${a+w*.28},${y-q*.4} ${a+w*.4},${y-q*.1} ${a},${y-2} Z`,'#fff3b8',0)}
// paint texture over current pixels: fibres + hatching
export function grainy(x,w,h,seed,n=900,a=.06){const r=rng(seed);x.save();x.globalCompositeOperation='source-atop';for(let i=0;i<n;i++){const X=r()*w,Y=r()*h,l=20+r()*90;line(x,[X,Y,X+l*.5,Y+(r()-.5)*10,X+l,Y+(r()-.5)*8],1+r()*2,r()<.55?`rgba(20,8,10,${a})`:`rgba(255,235,200,${a*.8})`)}x.restore()}
let tmp=cv(8,8);
export function rim(c,dx,dy,col,al=.8){if(tmp.width!=c.width||tmp.height!=c.height)tmp=cv(c.width,c.height);const t=tmp.getContext('2d');t.globalCompositeOperation='copy';t.drawImage(c,0,0);t.globalCompositeOperation='destination-out';t.drawImage(c,dx,dy);t.globalCompositeOperation='source-in';t.fillStyle=col;t.fillRect(0,0,c.width,c.height);const x=c.getContext('2d');x.save();x.setTransform(1,0,0,1,0,0);x.globalCompositeOperation='lighter';x.globalAlpha=al;x.drawImage(tmp,0,0);x.restore()}
export function tint(x,style,mode='source-atop',al=1){x.save();x.setTransform(1,0,0,1,0,0);x.globalCompositeOperation=mode;x.globalAlpha=al;x.fillStyle=style;x.fillRect(0,0,x.canvas.width,x.canvas.height);x.restore()}
// ---- three
export const FOV=40,CZ=10,TT=Math.tan(FOV/2*Math.PI/180);
export function tex(c){const t=new THREE.CanvasTexture(c);t.generateMipmaps=true;t.minFilter=THREE.LinearMipmapLinearFilter;t.anisotropy=4;return t}
export function mat(c,o={}){return new THREE.MeshBasicMaterial({map:c instanceof THREE.Texture?c:tex(c),transparent:true,depthWrite:false,fog:false,side:THREE.DoubleSide,...o})}
// A layer: screen-space drawing (origin = screen centre, px) put at depth z
export class Layer{constructor(scene,z,draw,o={}){const os=o.os||1.25,res=o.res||1;this.c=cv(Math.round(W*os*res),Math.round(H*os*res));this.x=this.c.getContext('2d');this.os=os;this.res=res;this.draw=draw;this.o=o;
  const h=2*(CZ-z)*TT*os,w=h*this.c.width/this.c.height;const t=new THREE.CanvasTexture(this.c);t.generateMipmaps=false;t.minFilter=THREE.LinearFilter;
  this.m=new THREE.Mesh(new THREE.PlaneGeometry(w,h),mat(t,{blending:o.add?THREE.AdditiveBlending:THREE.NormalBlending,depthTest:!!o.depth}));this.m.position.z=z;this.m.renderOrder=o.order??Math.round(z*100)+5000;scene.add(this.m);if(!o.dyn)this.paint(0)}
 paint(t,...a){const x=this.x;x.setTransform(1,0,0,1,0,0);x.clearRect(0,0,this.c.width,this.c.height);x.setTransform(this.res,0,0,this.res,this.c.width/2,this.c.height/2);this.draw(x,t,...a);if(this.o.blur){const b=cv(this.c.width,this.c.height),y=b.getContext('2d');y.filter=`blur(${this.o.blur*this.res}px)`;y.drawImage(this.c,0,0);x.setTransform(1,0,0,1,0,0);x.clearRect(0,0,b.width,b.height);x.drawImage(b,0,0)}this.m.material.map.needsUpdate=true}}
// Billboard character in world units, ground at y
export class Bill{constructor(scene,w,h,pw,ph,draw,o={}){this.c=cv(pw,ph);this.x=this.c.getContext('2d');this.draw=draw;const t=new THREE.CanvasTexture(this.c);t.generateMipmaps=false;t.minFilter=THREE.LinearFilter;this.m=new THREE.Mesh(new THREE.PlaneGeometry(w,h).translate(0,h/2,0),mat(t,{depthTest:o.depth??true,alphaTest:.02,color:o.color||'#ffffff'}));if(o.order!=null)this.m.renderOrder=o.order;scene.add(this.m)}
 paint(...a){const x=this.x;x.setTransform(1,0,0,1,0,0);x.clearRect(0,0,this.c.width,this.c.height);this.draw(x,...a);this.m.material.map.needsUpdate=true}}
export {THREE};
