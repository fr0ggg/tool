// Puppets drawn with code: head, bust, full body, hand, spider
import {INK,TAU,clamp,lerp,rng,noise,mix,dk,lt,rgba,P,ink,line,dot,rad,grad,clip,smooth,poly} from './lib.js';
export const LOOK={
 lucia:{f:1,skin:'#d9a077',hair:'#2a1813',eye:'#6d7f45',scarf:'#b3332a',top:'#f0e3c8',vest:'#8e2622',skirt:'#b9812f',apron:'#e9dcc0',long:1,seed:3},
 rosa:{f:1,skin:'#e0ad88',hair:'#7a3a1c',eye:'#4f7a86',scarf:'#e8dcc4',top:'#eee0c4',vest:'#22594f',skirt:'#3d2f4a',apron:'#d9c9a6',seed:5},
 nina:{f:1,skin:'#c78f68',hair:'#1c1214',eye:'#5b3a22',scarf:'#d39a35',top:'#eadbbd',vest:'#31466f',skirt:'#7c2b2a',seed:9},
 tonio:{skin:'#c98e63',hair:'#33201a',eye:'#57422a',top:'#e9dbbf',vest:'#5a3b24',pants:'#3d2c22',stache:1,stubble:1,hat:'#2a2230',seed:12},
 peppe:{skin:'#b97d55',hair:'#17110f',eye:'#3f2a1c',top:'#dccdb0',vest:'#39513a',pants:'#4a3626',beard:1,cap:'#8f2a24',seed:17},
 nonno:{skin:'#dcb092',hair:'#cfc8bd',eye:'#5f7480',top:'#d9cdb4',vest:'#3a3a4c',pants:'#2e2a30',stache:1,old:1,seed:21},
 medico:{skin:'#e0b08a',hair:'#3a2a22',eye:'#4d6b7a',top:'#f1e8d6',vest:'#23202c',pants:'#23202c',stache:1,goatee:1,wig:1,ruff:1,seed:31}};
function strands(x,r,n,f,cols,w0=2,w1=5){for(let i=0;i<n;i++){const p=f(r,i/n);line(x,p,lerp(w0,w1,r()),cols[r()*cols.length|0])}}
export function eye(x,cx,cy,w,h,o,L,look=[0,0],side=1){const s=w/40;
 const open=clamp(o);if(open<.14){ink(x,`M${cx-w},${cy+4*s} Q${cx},${cy+15*s} ${cx+w},${cy+2*s}`,0,6*s);if(L.f)for(let i=-2;i<3;i++)line(x,[cx+i*13*s,cy+10*s,cx+i*17*s,cy+19*s],2.6*s);line(x,[cx-w*.9,cy-12*s,cx,cy-20*s,cx+w*.9,cy-12*s],2*s,'rgba(60,20,15,.5)');return}
 const hh=h*open,p=new Path2D(`M${cx-w},${cy+4*s} C${cx-w*.55},${cy-hh*1.25} ${cx+w*.45},${cy-hh*1.3} ${cx+w},${cy-1*s} C${cx+w*.5},${cy+hh*.95} ${cx-w*.5},${cy+hh} ${cx-w},${cy+4*s} Z`);
 x.fillStyle='#f4ead9';x.fill(p);x.save();x.clip(p);const ix=cx+look[0]*w*.38,iy=cy-1*s+look[1]*h*.5,R=20*s;
 dot(x,ix,iy,R,dk(L.eye,.35));const g=x.createRadialGradient(ix,iy+6*s,2,ix,iy,R);g.addColorStop(0,lt(L.eye,.55));g.addColorStop(.8,L.eye);g.addColorStop(1,dk(L.eye,.6));dot(x,ix,iy,R*.92,g);
 for(let i=0;i<22;i++){const a=i/22*TAU;line(x,[ix+Math.cos(a)*9*s,iy+Math.sin(a)*9*s,ix+Math.cos(a)*17*s,iy+Math.sin(a)*17*s],1.1*s,i%2?'rgba(20,20,10,.5)':'rgba(255,245,200,.4)')}
 dot(x,ix,iy,8.5*s,'#0d0808');dot(x,ix-6*s,iy-8*s,5*s,'#fff');dot(x,ix+7*s,iy+7*s,2.3*s,'rgba(255,255,255,.7)');
 x.fillStyle=grad(x,0,cy-hh,0,cy,'rgba(50,20,30,.6)','rgba(50,20,30,0)');x.fillRect(cx-w,cy-hh*1.3,2*w,hh*1.3);x.restore();
 x.lineWidth=2.2*s;x.strokeStyle='rgba(70,25,18,.8)';x.stroke(p);
 ink(x,`M${cx-w-3*s},${cy+5*s} C${cx-w*.55},${cy-hh*1.3} ${cx+w*.45},${cy-hh*1.35} ${cx+w+4*s},${cy-2*s}`,0,(L.f?7:5)*s);
 if(L.f)for(let i=0;i<5;i++){const u=.1+i*.2,ex=cx+side*lerp(w*.1,w*1.0,u),ey=cy-hh*(1-u*u*.95)*.95;line(x,[ex,ey,ex+side*6*s,ey-4*s,ex+side*(9+u*7)*s,ey-11*s],2.8*s)}
 line(x,[cx-w*.95,cy-hh*.7,cx,cy-hh*1.55,cx+w*.95,cy-hh*.75],2.2*s,'rgba(70,25,18,.65)');
 line(x,[cx-w*.7,cy+hh*.9,cx,cy+hh*1.35+4*s,cx+w*.7,cy+hh*.9],2*s,'rgba(110,40,40,.5)')}
// head: origin at face centre, ~450 tall
export function head(x,L,o={}){const r=rng(L.seed),yaw=o.yaw||0,pt=(o.pitch||0)*22,a=Math.abs(yaw),sg=yaw<0?-1:1,sk=L.skin,sw=o.sway||0;
 const hc=[L.hair,lt(L.hair,.14),lt(L.hair,.26),dk(L.hair,.4),dk(L.hair,.6)];
 const jx=yaw*30;
 // hair behind
 if(!o.noBack){if(L.f&&(L.long||o.loose)&&!o.bun){const ln=o.hairLen||430;ink(x,`M-120,-150 C-190,-20 ${-175+sw*40},${ln*.5} ${-130+sw*130},${ln} Q${sw*120},${ln+40} ${120+sw*130},${ln-20} C${175+sw*40},${ln*.5} 190,-20 120,-150 Z`,hc[3],6);
   strands(x,r,90,(r,u)=>{const X=(u-.5)*290;return[X*.8,-120,X*1.25,80,X*1.2+sw*40,ln*.5,X+sw*135+(r()-.5)*40,ln*(.85+r()*.25)]},hc,2,6)}
  else if(L.f)ink(x,'M-130,-120 C-165,20 -140,130 -95,165 L95,165 C140,130 165,20 130,-120 Z',hc[3],6);
  if(L.wig){for(const s of[-1,1])for(let i=0;i<9;i++){dot(x,s*(138+Math.sin(i*1.4)*14),-90+i*42,38,i%2?hc[0]:hc[3],5,30);line(x,[s*120,-90+i*42,s*140,-112+i*42,s*164,-86+i*42],3,hc[2])}}}
 // ear
 for(const s of[-1,1])if(s!=sg||a<.18){const ex=s*(124-a*6)-yaw*8;ink(x,`M${ex},-35 C${ex+s*34},-62 ${ex+s*46},-20 ${ex+s*34},18 C${ex+s*28},46 ${ex+s*10},48 ${ex},34 Z`,mix(sk,'#b5533c',.2),5);line(x,[ex+s*8,-22,ex+s*34,-32,ex+s*20,20],3,'rgba(90,30,20,.7)');if(L.f){x.beginPath();x.arc(ex+s*20,62,17,0,TAU);x.lineWidth=6;x.strokeStyle=INK;x.stroke();x.lineWidth=3.5;x.strokeStyle='#e9b54a';x.stroke()}}
 const jw=L.f?0:10,fp=P(`M-128,-70 C-133,15 ${-118-jw+jx*.3},95 ${-76-jw+jx},152 C${-48+jx},190 ${-26+jx},${212+jw} ${jx*1.1},${214+jw} C${26+jx},${212+jw} ${50+jx},190 ${78+jw+jx},152 C${118+jw+jx*.3},95 133,15 128,-70 C125,-190 62,-236 0,-236 C-62,-236 -125,-190 -128,-70 Z`);
 x.fillStyle=sk;x.fill(fp);x.save();x.clip(fp);
 const sd=-sg;x.fillStyle=grad(x,sd*135,0,sd*10,0,rgba(mix(sk,'#4a1830',.72),.62),rgba(mix(sk,'#4a1830',.6),0));x.fillRect(-170,-260,340,520);
 // hard toon shadow on far side of the cheek
 x.fillStyle=rgba(mix(sk,'#5a2030',.6),.33);x.fill(P(`M${sd*140},-120 L${sd*78+yaw*20},-90 C${sd*92+yaw*20},0 ${sd*100+yaw*22},50 ${sd*52+jx},120 L${sd*26+jx},230 L${sd*160},230 Z`));
 rad(x,yaw*46-62,62,62,'#d2483a',.32);rad(x,yaw*46+62,62,62,'#d2483a',.32);
 x.fillStyle=grad(x,0,-170,0,-70,rgba(mix(sk,'#3a1424',.7),.6),rgba(mix(sk,'#3a1424',.7),0));x.fillRect(-140,-240,280,175);
 const fx=yaw*48;
 // sockets
 for(const s of[-1,1]){rad(x,fx+s*56,-12+pt,58,mix(sk,'#55203a',.75),o.sick?.62:.3);}
 const fr=rng(L.seed+50);for(let i=0;i<34;i++){const s=fr()<.5?-1:1;dot(x,fx+s*(28+fr()*56),38+fr()*36+pt,1.6+fr()*1.6,'rgba(120,55,30,.5)')}
 if(L.stubble||L.old)for(let i=0;i<170;i++){const u=fr()*2-1,X=jx+u*104,Y=95+fr()*115;if(Y>70+Math.abs(u)*50)continue;line(x,[X,Y,X+u*5,Y+8],1.8,'rgba(40,22,18,.55)')}
 if(L.stubble)for(let i=0;i<190;i++){const u=fr()*2-1,X=jx+u*112,Y=105+fr()*110+Math.abs(u)*-50;line(x,[X,Y,X+u*4,Y+8],1.7,'rgba(40,22,18,.5)')}
 if(L.old)for(const s of[-1,1]){line(x,[fx+s*36,58+pt,fx+s*64,90,fx+s*56,130],3,'rgba(90,35,25,.6)');for(let i=0;i<3;i++)line(x,[fx-50,-118+i*16+pt,fx,-126+i*16+pt,fx+50,-118+i*16+pt],2.4,'rgba(90,35,25,.45)')}
 x.restore();x.lineWidth=6;x.strokeStyle=INK;x.stroke(fp);
 // nose
 const nx=fx+yaw*26,ny=62+pt;
 x.fillStyle=rgba(mix(sk,'#5a2030',.6),.3);x.fill(P(`M${fx+sd*12},${-30+pt} L${nx},${ny+4} L${nx+sd*27},${ny+6} Z`));
 ink(x,`M${fx+sg*14},${-34+pt} C${fx+sg*12},${10+pt} ${nx+sg*14},${ny-24} ${nx+sg*17},${ny-4} C${nx+sg*18},${ny+12} ${nx+4*sg},${ny+13} ${nx},${ny+11}`,0,4);
 ink(x,`M${nx-sg*24},${ny-10} C${nx-sg*34},${ny+2} ${nx-sg*26},${ny+14} ${nx-sg*14},${ny+9}`,0,3.5);dot(x,nx-sg*10,ny+9,5,'#5a1f18',0,3);dot(x,nx+sg*8,ny+10,4,'#5a1f18',0,3);
 dot(x,nx+sg*4,ny-10,7,'rgba(255,240,210,.45)',0,10);
 // eyes, brows
 const lk=o.look||[0,0],op=o.open??1,br=o.brow||0;
 for(const s of[-1,1]){const k=s==sg?1-a*.22:1,ex=fx+s*58*k,w=38*k;eye(x,ex,-12+pt,w,24,op*(o.wink==s?0:1),L,lk,s);
  const by=-66+pt-(o.up||0)*16;for(let i=0;i<(L.f?18:26);i++){const u=i/(L.f?17:25),X=ex+s*lerp(-30,40,u)*k,Y=by+lerp(br*20,-br*9,u)-Math.sin(u*2.6)*12+10+(r()-.5)*5;line(x,[X,Y+6,X+s*9,Y-3+u*5],L.f?3.6:5,hc[r()*3|0])}}
 // mouth
 const mx=jx*.95+fx*.15,my=128+pt*.7,m=o.mouth||0,sm=o.smile||0,mw=(L.f?35:38)*(1-m*.18)*(1+sm*.25),lip=L.f?'#b2433c':mix(sk,'#8a3428',.45),c=-sm*13+(o.sad||0)*10;
 if(m>.06){const oh=m*38;const mp=P(`M${mx-mw},${my+c} Q${mx},${my-10-sm*-6} ${mx+mw},${my+c} Q${mx+mw*.5},${my+oh*1.5} ${mx},${my+oh*1.5} Q${mx-mw*.5},${my+oh*1.5} ${mx-mw},${my+c} Z`);
  x.fillStyle='#4a0f14';x.fill(mp);x.save();x.clip(mp);x.fillStyle='#f4e8d4';x.fillRect(mx-mw,my-12,mw*2,10+oh*.24);dot(x,mx,my+oh*1.5,mw*.6,'#c4524c',0,oh*.5);x.restore();x.lineWidth=L.f?8:5;x.strokeStyle=lip;x.stroke(mp);x.lineWidth=2.5;x.strokeStyle=INK;x.stroke(mp)}
 else{ink(x,`M${mx-mw},${my+c} Q${mx-10},${my-11} ${mx},${my-6} Q${mx+10},${my-11} ${mx+mw},${my+c} Q${mx},${my+22+sm*8} ${mx-mw},${my+c} Z`,lip,2.2,'rgba(80,20,20,.7)');ink(x,`M${mx-mw-3},${my+c} Q${mx},${my+4+sm*12} ${mx+mw+3},${my+c}`,0,3.6);dot(x,mx+6,my+10,10,'rgba(255,220,200,.35)',0,3)}
 line(x,[mx-12,my+34+m*40,mx,my+39+m*40,mx+12,my+34+m*40],2.4,'rgba(90,35,25,.5)');
 if(L.stache)for(const s of[-1,1])for(let i=0;i<26;i++){const u=i/25;line(x,[mx+s*3+s*u*26,my-22-r()*5,mx+s*(14+u*30),my-16+u*6,mx+s*(20+u*44),my-8+u*14+(L.old?10:0)-(L.goatee?u*14:0)],3.2,hc[r()*4|0])}
 if(L.goatee)for(let i=0;i<40;i++){const u=(r()-.5)*2;line(x,[mx+u*22,my+30+m*30,mx+u*16,my+66,mx+u*4,my+92+r()*22],3.2,hc[r()*4|0])}
 if(L.beard)for(let i=0;i<210;i++){const u=r()*2-1,Y=70+r()*120-Math.abs(u)*-4;if(Math.abs(u)<.42&&Y<my+24&&Y>my-14)continue;if(Math.abs(u)<.55&&Y<my-20)continue;const X=jx+u*(118-(Y-70)*.34);line(x,[X,Y,X+u*4,Y+18,X+u*-3,Y+34],4,hc[r()*5|0])}
 // tears/sweat
 if(o.sweat){const q=rng(77);for(let i=0;i<13;i++){const X=fx+(q()-.5)*210,Y0=-120+q()*200,v=(o.t||0)*(18+q()*26)%60;const Y=Y0+v;if(Math.abs(X-fx)<100&&Y>-44&&Y<16)continue;ink(x,`M${X},${Y-12} Q${X+9},${Y+4} ${X},${Y+8} Q${X-9},${Y+4} ${X},${Y-12} Z`,'rgba(215,240,255,.8)',2,'rgba(50,70,100,.7)');dot(x,X-2,Y+1,2,'#fff')}}
 // hair front
 if(L.scarf&&!o.loose){const s=L.scarf;ink(x,`M-138,-30 C-172,-190 -96,-282 0,-282 C96,-282 172,-190 138,-30 C128,-92 104,-128 ${yaw*30},-164 C-104,-128 -128,-92 -138,-30 Z`,grad(x,-150,-280,150,0,lt(s,.15),s,dk(s,.45)),6);
  strands(x,r,26,(r,u)=>{const q=(u-.5)*2;return[q*120,-110-(1-q*q)*50,q*138,-190,q*70,-262]},['rgba(20,5,5,.35)','rgba(255,220,180,.16)'],2,4);
  strands(x,r,34,(r,u)=>{const q=u<.5?-1:1;return[q*(8+r()*20)+yaw*30,-166,q*(70+r()*20),-140,q*(112+r()*14),-50-r()*20]},hc,2,4.5);
  ink(x,`M-136,-40 q-46,60 -34,150 q30,-30 30,-60 q14,40 26,40 q4,-80 -14,-130 Z`,dk(s,.25),5)}
 else if(L.f||L.wig){ink(x,`M-136,10 C-160,-190 -90,-272 0,-272 C90,-272 160,-190 136,10 C130,-80 100,-130 ${yaw*34},-176 C-100,-130 -130,-80 -136,10 Z`,hc[0],6);
  strands(x,r,120,(r,u)=>{const q=u<.5?-1:1,v=r();return[yaw*34+q*v*18,-176-v*88,q*(70+v*40),-165-v*70,q*(128+v*14),-110,q*(122+v*24)+sw*18,40+r()*120]},hc,2,5);
  strands(x,r,18,(r,u)=>{const q=u<.5?-1:1;return[yaw*34+q*r()*10,-178,q*(60+r()*16),-150,q*(104+r()*18)+sw*14,-70+r()*130]},hc,2,3.5)}
 else if(L.hat||L.cap){const s=L.hat||L.cap;strands(x,r,70,(r,u)=>{const q=u<.5?-1:1;return[q*110,-150,q*(134+r()*10),-110,q*(118+r()*16),-40+r()*40]},hc,3,6);
  if(L.hat){ink(x,'M-215,-128 C-150,-178 150,-178 215,-128 C150,-96 -150,-96 -215,-128 Z',grad(x,-200,0,200,0,lt(s,.15),dk(s,.3)),6);ink(x,'M-118,-142 C-128,-290 -60,-312 0,-296 C60,-312 128,-290 118,-142 Q0,-118 -118,-142 Z',grad(x,-120,0,120,0,lt(s,.2),s,dk(s,.4)),6);ink(x,'M-119,-160 Q0,-132 119,-160 L118,-142 Q0,-114 -118,-142 Z','#a33326',4)}
  else ink(x,'M-136,-120 C-150,-270 -60,-300 40,-284 C130,-270 150,-190 136,-120 Q0,-160 -136,-120 Z',grad(x,-130,0,130,0,lt(s,.15),s,dk(s,.4)),6)}
 else if(L.old){strands(x,r,70,(r,u)=>{const q=u<.5?-1:1;return[q*100,-170,q*(136+r()*16),-120,q*(122+r()*24),-10+r()*30]},[L.hair,lt(L.hair,.5),dk(L.hair,.35)],2,5)}
 else{ink(x,`M-136,-10 C-165,-190 -100,-278 0,-276 C100,-278 165,-190 136,-10 C126,-70 118,-110 90,-140 C30,-180 -40,-170 -92,-128 C-120,-100 -130,-60 -136,-10 Z`,hc[0],6);
  strands(x,r,210,(r,u)=>{const q=(u-.5)*2;return[q*50+(r()-.5)*40,-262,q*120,-250+r()*40,q*142,-170,q*(116+r()*24)+(r()-.5)*26,-130+Math.abs(q)*90+r()*40]},hc,2,5.5)}
 if(o.bite)0}
export function hand(x,X,Y,ang,s,sk,o={}){ // wrist at origin, fingers toward +x ; o.curl 0..1 per finger array, flip
 x.save();x.translate(X,Y);x.rotate(ang);x.scale(s,s*(o.flip?-1:1));const c=o.curl??.25,sp=o.spread??.5;
 const fing=(bx,by,a,l,w,cu)=>{const a2=a+cu*1.5,a3=a2+cu*1.2;const p=[[bx,by]];p.push([bx+Math.cos(a)*l*.45,by+Math.sin(a)*l*.45]);p.push([p[1][0]+Math.cos(a2)*l*.32,p[1][1]+Math.sin(a2)*l*.32]);p.push([p[2][0]+Math.cos(a3)*l*.25,p[2][1]+Math.sin(a3)*l*.25]);
  const d=poly(p,false);x.lineJoin=x.lineCap='round';x.lineWidth=w+6;x.strokeStyle=INK;x.stroke(d);x.lineWidth=w;x.strokeStyle=sk;x.stroke(d);
  for(let i=1;i<3;i++)for(let k=-1;k<2;k++)line(x,[p[i][0]+k*3-2,p[i][1]-w*.25,p[i][0]+k*3+1,p[i][1]+w*.2],1.3,'rgba(90,35,25,.45)');
  x.save();x.translate(...p[3]);x.rotate(a3);dot(x,1,-w*.12,w*.34,lt(sk,.5),0,w*.26);x.lineWidth=1.3;x.strokeStyle='rgba(90,35,25,.7)';x.stroke();x.restore()};
 fing(34,38,1.0-.2*sp,66,19,(o.thumb??c)*-.3);
 [[88,26,.28*sp+.02,60,16],[95,9,.1*sp,74,18],[95,-10,-.1*sp,78,18],[88,-28,-.3*sp,70,18]].forEach(([a,b,g,l,w],i)=>fing(a,b,g,l,w,Array.isArray(c)?c[i]:c));
 const pm=ink(x,'M-22,-24 C10,-32 60,-46 90,-40 C106,-30 108,20 96,34 C70,46 20,40 -22,26 Z',sk,0);line(x,[-22,-24,10,-32,60,-46,88,-40],4);line(x,[-22,26,20,40,50,44,80,40],4);
 clip(x,pm,()=>{x.fillStyle=rgba(mix(sk,'#5a2030',.6),.3);x.fillRect(-30,8,140,50);[[-26,80],[-10,86],[9,86],[24,80]].forEach(([b,a])=>line(x,[a-34,b*.7,a,b],2,'rgba(90,35,25,.4)'))});x.restore()}
// tapered limb a-b-c
export function limb(x,a,b,c,w,col,lw=4,folds=0,seed=1){const seg=(p,q,w0,w1,e)=>{const an=Math.atan2(q[1]-p[1],q[0]-p[0]),d=new Path2D();d.arc(p[0],p[1],w0/2+e,an+Math.PI/2,an-Math.PI/2);d.arc(q[0],q[1],w1/2+e,an-Math.PI/2,an+Math.PI/2);d.closePath();return d};
 x.fillStyle=INK;x.fill(seg(a,b,w[0],w[1],lw));x.fill(seg(b,c,w[1],w[2],lw));x.fillStyle=col;x.fill(seg(a,b,w[0],w[1],0));x.fill(seg(b,c,w[1],w[2],0));
 if(folds){const r=rng(seed);for(let i=0;i<folds;i++){const u=r(),p=u<.5?[lerp(a[0],b[0],u*2),lerp(a[1],b[1],u*2)]:[lerp(b[0],c[0],u*2-1),lerp(b[1],c[1],u*2-1)],q=w[1]*.38;line(x,[p[0]-q*r(),p[1]-q*.4,p[0],p[1]+q*.3,p[0]+q*r(),p[1]-q*.1],lw*.55,'rgba(50,25,30,.42)')}}}
export function ik(a,t,l1,l2,bend){let dx=t[0]-a[0],dy=t[1]-a[1],d=Math.hypot(dx,dy);const m=(l1+l2)*.998;if(d>m){dx*=m/d;dy*=m/d;d=m}const A=Math.acos(clamp((l1*l1+d*d-l2*l2)/(2*l1*d),-1,1)),b=Math.atan2(dy,dx)+bend*A;return[[a[0]+Math.cos(b)*l1,a[1]+Math.sin(b)*l1],[a[0]+dx,a[1]+dy]]}
// full body: ground at y=0, ~1000 tall. p:{hx,hy,lean,hl,hr,fl,fr,head:{},sk}
export function body(x,L,p={}){const hx=p.hx||0,hy=-470+(p.hy||0),ln=p.lean||0,cx=hx+ln*120,cy=hy-235;const sl=[cx-72,cy+8+ln*12],sr=[cx+72,cy+8-ln*12];
 const fl=p.fl||[-48,0],fr=p.fr||[48,0],hl=p.hl||[-150,-430],hr=p.hr||[150,-430];
 const arm=(s,h,bd)=>{const[e,w]=ik(s,h,158,150,bd);const a=Math.atan2(w[1]-e[1],w[0]-e[0]);hand(x,w[0],w[1],a,.5,L.skin,{curl:p.curl??.2,flip:bd<0,spread:1});limb(x,s,e,[lerp(e[0],w[0],.9),lerp(e[1],w[1],.9)],[62,58,40],L.top,4,7,L.seed);const c=[lerp(e[0],w[0],.93),lerp(e[1],w[1],.93)];dot(x,c[0],c[1],13,lt(L.top,.3),4,25,a)};
 const hd=()=>{const X=cx+ln*40+(p.hdx||0),Y=cy-134+(p.hdy||0);limb(x,[cx,cy+10],[cx+ln*20,cy-40],[X,Y+50],[52,48,44],mix(L.skin,'#5a2030',.28),4);x.save();x.translate(X,Y);x.rotate((p.tilt||0)+ln*.25);x.scale(.43,.43);if(p.backview){backHead(x,L)}else head(x,L,{...(p.head||{}),noBack:L.f&&L.long});x.restore()};
 if(L.f&&L.long&&!p.backview){x.save();x.translate(cx+ln*40+(p.hdx||0),cy-134+(p.hdy||0));x.rotate((p.tilt||0)+ln*.25);x.scale(.43,.43);const s=p.head?.sway||0,r=rng(4);ink(x,`M-120,-150 C-200,0 ${-190+s*120},260 ${-150+s*260},${470-Math.abs(s)*120} Q${s*260},${520-Math.abs(s)*120} ${150+s*260},${440-Math.abs(s)*140} C${190+s*120},240 200,0 120,-150 Z`,dk(L.hair,.3),9);strands(x,r,60,(r,u)=>{const X=(u-.5)*290;return[X*.8,-120,X*1.2,80,X*1.2+s*120,250,X+s*270+(r()-.5)*40,(440+r()*60)-Math.abs(s)*130]},[L.hair,lt(L.hair,.2),dk(L.hair,.5)],4,9);x.restore()}
 if(p.armsBack){arm(sl,hl,p.bl??1);arm(sr,hr,p.br??-1)}
 if(L.f){ // legs + skirt
  for(const[f,s]of[[fl,-1],[fr,1]]){const[k,a]=ik([hx+s*34,hy+20],[f[0],f[1]-26],226,221,s<0?1:-1);limb(x,[hx+s*34,hy+20],k,a,[60,46,32],mix(L.skin,'#e9dcc8',.3),4);shoe(x,a[0],a[1],s,'#4a2a1c')}
  const sx=p.skx||0,hm=-95+(p.sky||0),wd=190+(p.skw||0),ph=p.ph||0,N=9,top=[[cx*.0+hx-62,hy-18],[hx+62,hy-18]],bot=[];for(let i=0;i<=N;i++){const u=i/N*2-1;bot.push([hx+sx*(1+.0*u)+u*wd,hm-Math.abs(u)*Math.abs(sx)*.25-u*sx*.35+Math.sin(i*2.1+ph)*13+(1-u*u)*18])}
  const sk=new Path2D();sk.moveTo(...top[0]);sk.quadraticCurveTo(hx-wd*.62+sx*.2,hy+120,...bot[0]);for(let i=1;i<=N;i++){const a=bot[i-1],b=bot[i];sk.quadraticCurveTo((a[0]+b[0])/2,(a[1]+b[1])/2+16,...b)}sk.quadraticCurveTo(hx+wd*.62+sx*.2,hy+120,...top[1]);sk.closePath();
  ink(x,sk,grad(x,hx-wd,0,hx+wd,0,dk(L.skirt,.45),L.skirt,lt(L.skirt,.12),dk(L.skirt,.25)),5);
  clip(x,sk,()=>{for(let i=0;i<26;i++){const u=i/25*2-1,k=Math.min(N,Math.max(0,Math.round((u+1)/2*N))),b=bot[k];line(x,[hx+u*58,hy-14,hx+u*wd*.6+sx*.3,hy+140,hx+sx+u*wd*(1+.02*Math.sin(i*5)),b[1]+20],i%3?2.4:4,i%4==1?'rgba(255,230,180,.22)':'rgba(30,10,14,.38)')}
   if(L.apron){const ap=`M${hx-42},${hy-16} L${hx+42},${hy-16} Q${hx+80+sx*.4},${hy+150} ${hx+sx*.85+88},${hm-38} Q${hx+sx*.85},${hm-8} ${hx+sx*.85-88},${hm-38} Q${hx-80+sx*.4},${hy+150} ${hx-42},${hy-16} Z`;ink(x,ap,grad(x,0,hy,0,hm,L.apron,dk(L.apron,.25)),4);for(let i=-3;i<4;i++)line(x,[hx+i*10,hy,hx+i*18+sx*.3,hy+150,hx+sx*.8+i*24,hm-30],2,'rgba(60,30,30,.28)')}
   line(x,[bot[0][0],bot[0][1]-26,hx+sx,hm-6,bot[N][0],bot[N][1]-26],7,rgba(lt(L.skirt,.5),.55))})}
 else{for(const[f,s]of[[fl,-1],[fr,1]]){const[k,a]=ik([hx+s*36,hy+6],[f[0],f[1]-26],226,221,p.kb?p.kb[s<0?0:1]:(s<0?1:-1));limb(x,k,[lerp(k[0],a[0],.5),lerp(k[1],a[1],.5)],a,[46,42,30],'#cfc2a8',4,3,5);shoe(x,a[0],a[1],s,'#2b1a14');const kk=[lerp(k[0],a[0],.1),lerp(k[1],a[1],.1)];limb(x,[hx+s*36,hy+6],k,kk,[86,74,56],L.pants,4,6,L.seed+s)}}
 // torso
 const ts=`M${sl[0]-22},${sl[1]+4} Q${cx-40},${cy-34} ${cx},${cy-30} Q${cx+40},${cy-34} ${sr[0]+22},${sr[1]+4} C${sr[0]+10},${cy+110} ${hx+56},${hy-90} ${hx+(L.f?62:74)},${hy+(L.f?-8:20)} Q${hx},${hy+(L.f?8:36)} ${hx-(L.f?62:74)},${hy+(L.f?-8:20)} C${hx-56},${hy-90} ${sl[0]-10},${cy+110} ${sl[0]-22},${sl[1]+4} Z`;
 const T=ink(x,ts,L.top,5);clip(x,T,()=>{const v=L.vest;ink(x,L.f?`M${cx-100},${cy+44} Q${cx-50},${cy+86} ${cx-34},${cy+70} Q${cx},${cy+86} ${cx+34},${cy+70} Q${cx+50},${cy+86} ${cx+100},${cy+44} L${hx+120},${hy+30} L${hx-120},${hy+30} Z`:`M${cx-120},${cy-40} L${cx-34},${cy-40} L${cx-14},${cy+110} L${hx-4},${hy+60} L${hx-130},${hy+60} Z M${cx+120},${cy-40} L${cx+34},${cy-40} L${cx+14},${cy+110} L${hx+4},${hy+60} L${hx+130},${hy+60} Z`,grad(x,cx-90,0,cx+90,0,dk(v,.35),v,lt(v,.12),dk(v,.2)),4);
  if(L.f)for(let i=0;i<5;i++){const y=lerp(cy+92,hy-24,i/5),y2=lerp(cy+92,hy-24,(i+1)/5),q=lerp(cx,hx,i/5);line(x,[q-17,y,q+17,y2],3.5,'#f2e4c4');line(x,[q+17,y,q-17,y2],3.5,'#f2e4c4')}
  else{for(let i=0;i<5;i++)dot(x,lerp(cx,hx,i/5)+16,lerp(cy+112,hy-6,i/5),5,'#d2a95a',2)}
  const r=rng(L.seed);for(let i=0;i<12;i++){const X=cx+(r()-.5)*150,Y=cy+60+r()*160;line(x,[X,Y,X+6,Y+24,X+2,Y+46],2,'rgba(20,6,10,.28)')}});
 if(L.ruff){for(let i=-4;i<5;i++)dot(x,cx+i*15,cy-24+Math.abs(i)*2,14,'#f4ecdc',3,19)}else ink(x,`M${cx-46},${cy-30} L${cx-8},${cy+44} L${cx-58},${cy+20} Z M${cx+46},${cy-30} L${cx+8},${cy+44} L${cx+58},${cy+20} Z`,lt(L.top,.25),4);
 if(p.headFirst)hd();if(!p.armsBack){if(p.held)p.held(x,'back');arm(sl,hl,p.bl??1);arm(sr,hr,p.br??-1)}if(!p.headFirst)hd();if(p.front)p.front(x,{cx,cy,hx,hy})}
export function backHead(x,L){const r=rng(L.seed+3);if(L.hat||L.cap){ink(x,'M-120,-60 Q0,210 120,-60 Z',dk(L.hair,.2),8);const s=L.hat||L.cap;if(L.hat)ink(x,'M-215,-98 C-150,-148 150,-148 215,-98 C150,-50 -150,-50 -215,-98 Z',s,8);ink(x,'M-120,-100 C-140,-290 140,-290 120,-100 Q0,-60 -120,-100 Z',lt(s,.1),8);return}
 const c=L.scarf||L.hair;ink(x,'M-130,-20 C-170,-200 -90,-270 0,-270 C90,-270 170,-200 130,-20 C120,110 60,170 0,172 C-60,170 -120,110 -130,-20 Z',c,8);strands(x,r,40,(r,u)=>{const q=(u-.5)*2;return[q*40,-255,q*150,-100,q*(70),150+r()*20]},[dk(c,.35),lt(c,.15),dk(c,.2)],4,8)}
// bust for close-ups; origin = face centre. o.head..., neck bite
export function bust(x,L,o={}){const h=o.head||{},t=L.top,r=rng(L.seed+9),br=(o.breath||0)*6;
 x.save();x.translate(0,0);if(L.f&&(L.long||h.loose)){x.save();x.rotate(h.tilt||0);const q={...h};const rr=rng(8),sw=h.sway||0,hc=[L.hair,lt(L.hair,.14),dk(L.hair,.4),lt(L.hair,.25)];ink(x,`M-125,-150 C-205,0 -200,220 ${-165+sw*60},470 Q0,540 ${165+sw*60},470 C200,220 205,0 125,-150 Z`,hc[2],6);strands(x,rr,110,(r,u)=>{const X=(u-.5)*330;return[X*.8,-120,X*1.15,90,X*1.15+sw*20,300,X+sw*60+(r()-.5)*40,430+r()*90]},hc,2,6);x.restore()}
 else if(L.wig){head(x,{...L},{...h,_:0})}
 const nk=mix(L.skin,'#5a2030',.22);const N=ink(x,`M-62,110 C-60,200 -70,260 -150,300 L150,300 C70,260 60,200 62,110 Z`,nk,5);clip(x,N,()=>{x.fillStyle=grad(x,0,120,0,290,'rgba(60,15,30,.6)','rgba(60,15,30,0)');x.fillRect(-160,100,320,200);line(x,[-44,180,-30,250,-8,300],3.5,'rgba(90,30,30,.55)');line(x,[48,180,32,250,10,300],3.5,'rgba(90,30,30,.55)')});
 // chest + shoulders
 const sh=ink(x,`M-120,272 C-230,${300+br} -330,${330+br} -378,430 C-430,600 -440,900 -440,1200 L440,1200 C440,900 430,600 378,430 C330,${330+br} 230,${300+br} 120,272 Q0,420 -120,272 Z`,grad(x,-380,0,380,0,dk(t,.35),t,lt(t,.3),dk(t,.15)),7);
 ink(x,`M-122,268 Q-70,420 0,${L.ruff?300:470} Q70,420 122,268 Q0,330 -122,268 Z`,L.ruff?L.top:L.skin,0);
 if(!L.ruff)rad(x,0,330,130,mix(L.skin,'#5a2030',.6),.35);if(!L.ruff){line(x,[-90,318,-50,338,-12,330],3.5,'rgba(90,30,30,.55)');line(x,[90,318,50,338,12,330],3.5,'rgba(90,30,30,.55)')}
 clip(x,sh,()=>{for(let i=0;i<46;i++){const u=(i/45-.5)*2;line(x,[u*180,330+Math.abs(u)*20,u*260,500,u*320+(r()-.5)*40,760+r()*200],i%3?2.5:4,i%4==2?'rgba(255,250,230,.35)':'rgba(70,40,50,.26)')}
  const v=L.vest,vp=L.f?'M-300,640 C-220,560 -120,620 0,660 C120,620 220,560 300,640 L360,1250 L-360,1250 Z M-300,640 L-250,330 L-185,310 L-210,600 Z M300,640 L250,330 L185,310 L210,600 Z':'M-420,420 L-170,290 C-150,520 -60,800 -30,1250 L-460,1250 Z M420,420 L170,290 C150,520 60,800 30,1250 L460,1250 Z';
  const V=ink(x,vp,grad(x,-330,0,330,0,dk(v,.45),v,lt(v,.14),dk(v,.2)),7);clip(x,V,()=>{for(let i=0;i<70;i++){const X=(r()-.5)*800,Y=350+r()*800;line(x,[X,Y,X+8,Y+40,X+(r()-.5)*14,Y+80],2.2,r()<.5?'rgba(15,5,10,.3)':'rgba(255,220,170,.1)')}});
  if(L.f)for(let i=0;i<5;i++){const y=690+i*70;line(x,[-42,y,42,y+70],9,INK);line(x,[42,y,-42,y+70],9,INK);line(x,[-42,y,42,y+70],5,'#f2e4c4');line(x,[42,y,-42,y+70],5,'#f2e4c4');for(const s of[-1,1])dot(x,s*44,y,7,'#d8a548',3)}
  else for(let i=0;i<6;i++){dot(x,66+i*-4,560+i*95,15,'#d2a95a',4);dot(x,62+i*-4,556+i*95,5,'#fff0c0')}});
 if(L.ruff){for(const row of[0,1])for(let i=-6;i<7;i++){const X=i*(row?34:30),Y=262+row*34+i*i*-1.6+(1-row)*-4;ink(x,`M${X-20},${Y-22} Q${X},${Y-48} ${X+20},${Y-22} L${X+15},${Y+24} Q${X},${Y+36} ${X-15},${Y+24} Z`,i%2?'#fbf4e6':'#e2d6c2',4);line(x,[X,Y-26,X,Y+22],2.4,'rgba(90,70,80,.5)')}}
 else ink(x,`M-122,262 C-150,290 -170,330 -210,350 L-120,470 L-10,452 Q-80,360 -122,262 Z M122,262 C150,290 170,330 210,350 L120,470 L10,452 Q80,360 122,262 Z`,grad(x,-200,0,200,0,dk(t,.2),lt(t,.35),dk(t,.08)),6);
 if(o.neck)o.neck(x);
 x.save();x.rotate(h.tilt||0);head(x,L,{...h,noBack:true});x.restore();x.restore()}
export function welt(x,X,Y,s,t=0){const r=rng(5);x.save();x.translate(X,Y);x.scale(s,s);x.rotate(.7);const pu=1+Math.sin(t*6)*.03;x.scale(pu,pu);rad(x,0,0,92,'#a3203f',.8);rad(x,-10,8,64,'#6b1a5c',.8);rad(x,16,-10,46,'#3f1150',.7);
 for(let i=0;i<9;i++){const a=r()*TAU,q=14+r()*34;rad(x,Math.cos(a)*q,Math.sin(a)*q,14+r()*18,r()<.5?'#7a1240':'#4c1558',.45)}
 for(let i=0;i<22;i++){const a=i/22*TAU+r()*.3,q=48+r()*52;line(x,[Math.cos(a)*16,Math.sin(a)*14,Math.cos(a+.25)*q*.6,Math.sin(a+.25)*q*.6,Math.cos(a)*q,Math.sin(a)*q],1.2+r()*1.6,'rgba(84,14,66,.5)')}
 for(const d of[-1,1]){rad(x,d*9,0,10,'#ff6a5a',.7);ink(x,`M${d*9-4},-1 Q${d*9},-7 ${d*9+4},-1 Q${d*9},6 ${d*9-4},-1 Z`,'#2a0208',1.4,'#5a0614')}ink(x,'M9,5 q3,14 -1,26 q-4,7 -6,0 q0,-12 3,-25 Z','#b3122a',1.4,'#4a0510');x.restore()}
// spider, head toward +x; size ~ 300 body
export function spider(x,X,Y,ang,s,t,o={}){x.save();x.translate(X,Y);x.rotate(ang);x.scale(s,s);const r=rng(6),c=o.col||'#8a5526',d=dk(c,.55),walk=o.walk??1;
 if(o.shadow!==0){x.save();x.filter='blur(10px)';x.globalAlpha=.45;dot(x,-30,34,150,'#000',0,60);x.restore()}
 const hair=(p,q,n,l)=>{for(let i=0;i<n;i++){const u=r(),X=lerp(p[0],q[0],u),Y=lerp(p[1],q[1],u),a=Math.atan2(q[1]-p[1],q[0]-p[0])+(r()<.5?1.2:-1.2);line(x,[X,Y,X+Math.cos(a)*l,Y+Math.sin(a)*l],1.6,d)}};
 for(const sd of[-1,1])for(let i=0;i<4;i++){const b=[62-i*26,sd*34],ph=t*11*walk+(i%2?Math.PI:0)+(sd>0?Math.PI:0),sw=Math.sin(ph)*.17*walk,lift=Math.max(0,Math.cos(ph))*10*walk,base=[.5,1.1,1.85,2.6][i]+sw+(o.curl||0)*(i<2?-.3:.3);let a=sd*base;const k=[b[0]+Math.cos(a)*(92+lift),b[1]+Math.sin(a)*(92+lift)],a2=sd*(base+[-.42,-.1,.18,.42][i]),m=[k[0]+Math.cos(a2)*88,k[1]+Math.sin(a2)*88],a3=sd*(base+[-.7,-.18,.4,.75][i]),e=[m[0]+Math.cos(a3)*74,m[1]+Math.sin(a3)*74];
  limb(x,b,k,m,[27,24,15],c,4);limb(x,m,[(m[0]+e[0])/2,(m[1]+e[1])/2],e,[14,10,5],d,3);for(const[p,q]of[[b,k],[k,m]]){const M=[lerp(p[0],q[0],.55),lerp(p[1],q[1],.55)],E=[lerp(p[0],q[0],.72),lerp(p[1],q[1],.72)];line(x,[...M,...E],17,'rgba(25,10,8,.65)')}hair(b,k,14,15);hair(k,m,12,12);hair(m,e,8,8)}
 // abdomen
 const ab=ink(x,`M-28,0 C-40,-70 -110,-92 -165,-66 C-226,-36 -226,36 -165,66 C-110,92 -40,70 -28,0 Z`,grad(x,0,-80,0,80,lt(c,.25),c,d),6);clip(x,ab,()=>{for(let i=0;i<5;i++){const X=-55-i*33;ink(x,`M${X},0 L${X-24},-${38-i*4} L${X-14},0 L${X-24},${38-i*4} Z`,'#2a130c',3);line(x,[X-6,-6,X-28,-46+i*4],3,'#e6b06a');line(x,[X-6,6,X-28,46-i*4],3,'#e6b06a')}for(let i=0;i<150;i++){const X=-220+r()*190,Y=(r()-.5)*150;line(x,[X,Y,X-14,Y+(r()-.5)*6],1.5,r()<.5?'rgba(20,6,4,.5)':'rgba(255,210,150,.35)')}});for(let i=0;i<46;i++){const a=.7+r()*4.9;line(x,[-125+Math.cos(a)*96,Math.sin(a)*76,-125+Math.cos(a)*112,Math.sin(a)*90],1.8,d)}
 const ce=ink(x,`M-34,0 C-34,-52 20,-60 62,-42 C92,-30 96,30 62,42 C20,60 -34,52 -34,0 Z`,grad(x,0,-50,0,50,lt(c,.3),c,d),6);clip(x,ce,()=>{for(let i=0;i<14;i++){const a=i/14*TAU;line(x,[16+Math.cos(a)*12,Math.sin(a)*10,16+Math.cos(a)*70,Math.sin(a)*56],6,i%2?'rgba(30,12,8,.55)':'rgba(240,190,120,.4)')}});
 for(const sd of[-1,1]){limb(x,[74,sd*20],[104,sd*32],[122,sd*18],[16,13,9],c,3);ink(x,`M78,${sd*4} q34,${sd*2} 36,${sd*14} q-20,${sd*10} -36,${sd*4} Z`,d,3);ink(x,`M110,${sd*14} q18,${-sd*2} 16,${-sd*10} q-12,${sd*2} -20,${sd*6} Z`,'#1a0808',2);dot(x,70,sd*11,10,'#0a0505',2);dot(x,73,sd*13-2,3.5,'#fff');dot(x,58,sd*25,6,'#0a0505',2);dot(x,59,sd*26-2,2,'#fff');dot(x,82,sd*5,3,'#0a0505');dot(x,82,sd*16,3,'#0a0505')}
 x.restore()}

function shoe(x,X,Y,s,c){ink(x,`M${X-s*20},${Y-6} q${-s*6},32 ${s*4},32 l${s*52},0 q${s*12},-15 ${-s*12},-22 q${-s*12},-4 ${-s*20},-12 Z`,c,4)}
