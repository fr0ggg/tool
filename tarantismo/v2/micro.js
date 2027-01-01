// Spider + the three "inside the body" scenes: fang, skin, mind
import {THREE,TAU,BT,clamp,lerp,ss,out,rng,noise,V,C,cv,canvasTex,mat,mesh,inst,lathe,sph,tube,merge,key,pt,hemi,glow,view,setRim,T,boxUV} from './core.js';
const Zp=V(0,0,1),Yp=V(0,1,0),M4=new THREE.Matrix4(),Q=new THREE.Quaternion();
const once=f=>{let v;return()=>v??(v=f())};
// open cone spike, base at origin, pointing +z, length 1, slight bend
const spike=(r=.02,sides=3,bend=.12)=>{const P=[],I=[];[[0,1],[.55,.62]].forEach(([z,k])=>{for(let j=0;j<sides;j++){const a=j/sides*TAU;P.push(Math.cos(a)*r*k,Math.sin(a)*r*k-bend*z*z,z)}});P.push(0,-bend,1);for(let j=0;j<sides;j++){const n=(j+1)%sides;I.push(j,n,sides+j,sides+j,n,sides+n,sides+j,sides+n,2*sides)}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(new Float32Array(P.length/3*2),2));g.setIndex(I);g.computeVertexNormals();return g};
// planar-path loft in the xy plane: c(u)->[x,y], r(u); point(u,a): a=PI/2 faces +z. uv=(a/TAU,u)
function loft(c,r,seg,sides,{sq=1,cap=true,rough=0,seed=1}={}){const fr=u=>{const e=1e-3,a=c(Math.max(0,u-e)),d=c(Math.min(1,u+e)),l=Math.hypot(d[0]-a[0],d[1]-a[1])||1;return[-(d[1]-a[1])/l,(d[0]-a[0])/l]};
 const at=(u,a,k=1)=>{const p=c(u),n=fr(u),R=r(u)*k*(1+rough*(noise(a*2+u*9,seed)+.5*noise(u*31+a*5,seed+3)));return V(p[0]+n[0]*Math.cos(a)*R,p[1]+n[1]*Math.cos(a)*R,Math.sin(a)*R*sq)};
 const P=[],UV=[],I=[];for(let i=0;i<=seg;i++)for(let j=0;j<=sides;j++){const u=i/seg,a=j/sides*TAU,p=at(u,j==sides?0:a);P.push(p.x,p.y,p.z);UV.push(j/sides,u)}
 for(let i=0;i<seg;i++)for(let j=0;j<sides;j++){const a=i*(sides+1)+j,d=a+sides+1;I.push(a,a+1,d,d,a+1,d+1)}const g=new THREE.BufferGeometry();g.setAttribute('position',new THREE.Float32BufferAttribute(P,3));g.setAttribute('uv',new THREE.Float32BufferAttribute(UV,2));g.setIndex(I);g.computeVertexNormals();
 {const n=g.attributes.position;let s=0;const N=g.attributes.normal,i=((seg>>1)*(sides+1)+(sides>>2)),p=c((seg>>1)/seg);s=N.getX(i)*(n.getX(i)-p[0])+N.getY(i)*(n.getY(i)-p[1])+N.getZ(i)*n.getZ(i);if(s<0){for(let k=0;k<I.length;k+=3){const q=I[k];I[k]=I[k+1];I[k+1]=q}g.setIndex(I);g.computeVertexNormals()}}
 {const N=g.attributes.normal;for(let i=0;i<=seg;i++){const a=i*(sides+1),d=a+sides,q=V(N.getX(a)+N.getX(d),N.getY(a)+N.getY(d),N.getZ(a)+N.getZ(d)).normalize();N.setXYZ(a,q.x,q.y,q.z);N.setXYZ(d,q.x,q.y,q.z)}}return{g,at}}
// hairs list -> instanced spikes. each {p:V,d:V,l,w}
function hairs(parent,list,c1,c2,o={}){const g=o.g||spike(),I=new THREE.InstancedMesh(g,mat({c:'#ffffff',r:.7,rim:o.rim??1.1}),list.length),s=V(),r=rng(5);list.forEach((h,i)=>{Q.setFromUnitVectors(Zp,h.d.clone().normalize());s.set((h.w||1)*h.l,(h.w||1)*h.l,h.l);I.setMatrixAt(i,M4.compose(h.p,Q,s));I.setColorAt(i,C(c1).lerp(C(c2),r()))});I.castShadow=!!o.cast;I.receiveShadow=true;I.frustumCulled=false;parent.add(I);return I}

// ================= SPIDER =================
const furStrokes=(x,w,h,n,dir,cols,a,len=26)=>{const r=rng(3);for(let i=0;i<n;i++){const X=r()*w,Y=r()*h,d=dir(X/w,Y/h)+(r()-.5)*.6,l=len*(.5+r());x.strokeStyle=cols[r()*cols.length|0];x.globalAlpha=a*(.4+r()*.6);x.lineWidth=1+r()*2;x.beginPath();x.moveTo(X,Y);x.quadraticCurveTo(X+Math.cos(d)*l*.5+2,Y+Math.sin(d)*l*.5,X+Math.cos(d)*l,Y+Math.sin(d)*l);x.stroke()}x.globalAlpha=1};
// canvases are top views: v up = forward
const abTex=once(()=>{const w=768,h=1024,c=cv(w,h),x=c.getContext('2d');const g=x.createLinearGradient(0,0,w,0);[[0,'#3d2717'],[.2,'#6e4a2c'],[.36,'#b58a55'],[.5,'#d8b47c'],[.64,'#b58a55'],[.8,'#6e4a2c'],[1,'#3d2717']].forEach(q=>g.addColorStop(...q));x.fillStyle=g;x.fillRect(0,0,w,h);
 x.filter='blur(5px)';x.fillStyle='#3a2215';x.beginPath();x.moveTo(384,70);x.bezierCurveTo(470,120,470,330,384,430);x.bezierCurveTo(298,330,298,120,384,70);x.fill();x.fillStyle='#b98a52';x.beginPath();x.ellipse(384,230,26,110,0,0,TAU);x.fill();x.filter='blur(3px)';
 for(let i=0;i<6;i++){const y=400+i*92,k=1-i*.12,s=250*k;x.lineWidth=50*k;x.strokeStyle='#33190f';x.lineJoin='miter';x.beginPath();x.moveTo(384-s,y+92*k);x.quadraticCurveTo(384-s*.45,y+20,384,y-26);x.quadraticCurveTo(384+s*.45,y+20,384+s,y+92*k);x.stroke();x.lineWidth=13*k;x.strokeStyle='#f0d39a';x.beginPath();x.moveTo(384-s,y+124*k);x.quadraticCurveTo(384-s*.45,y+50,384,y+6);x.quadraticCurveTo(384+s*.45,y+50,384+s,y+124*k);x.stroke();for(const q of[-1,1]){x.fillStyle='#f6dfae';x.beginPath();x.arc(384+q*s*.98,y+66*k,11*k,0,TAU);x.fill()}}
 x.filter='none';furStrokes(x,w,h,9000,u=>Math.PI/2+(u-.5)*-1.2,['#2a150c','#f2d8a4','#7a5230','#1c0e08'],.34);return canvasTex(c)});
const cpTex=once(()=>{const w=768,h=768,c=cv(w,h),x=c.getContext('2d');x.fillStyle='#6b4527';x.fillRect(0,0,w,h);x.filter='blur(6px)';for(let i=0;i<22;i++){const a=i/22*TAU;x.strokeStyle=i%2?'#2c170e':'#a87b4a';x.lineWidth=i%2?30:20;x.beginPath();x.moveTo(384+Math.cos(a)*40,430+Math.sin(a)*40);x.quadraticCurveTo(384+Math.cos(a+.1)*200,430+Math.sin(a+.1)*200,384+Math.cos(a)*420,430+Math.sin(a)*420);x.stroke()}x.fillStyle='#dcb67c';x.beginPath();x.moveTo(350,0);x.lineTo(418,0);x.quadraticCurveTo(460,330,400,470);x.lineTo(410,768);x.lineTo(358,768);x.lineTo(368,470);x.quadraticCurveTo(308,330,350,0);x.fill();x.fillStyle='#1d0f08';x.fillRect(376,400,16,90);for(const q of[-1,1]){x.strokeStyle='#e5c48c';x.lineWidth=34;x.beginPath();x.moveTo(384+q*150,20);x.quadraticCurveTo(384+q*400,380,384+q*170,760);x.stroke()}x.filter='none';furStrokes(x,w,h,7000,(u,v)=>Math.atan2(v-.56,u-.5),['#24120a','#f0d6a6','#7d5531','#150a06'],.34);return canvasTex(c)});
const legTex=once(()=>{const c=cv(64,512),x=c.getContext('2d');const g=x.createLinearGradient(0,0,0,512);[[0,'#2c170d'],[.1,'#a87c4e'],[.32,'#d0a46c'],[.42,'#3a2012'],[.58,'#3a2012'],[.68,'#cb9f68'],[.88,'#a0764a'],[1,'#28140b']].forEach(q=>g.addColorStop(...q));x.fillStyle=g;x.fillRect(0,0,64,512);furStrokes(x,64,512,900,()=>-Math.PI/2,['#22110a','#efd5a4','#6b4527'],.4,20);return canvasTex(c)});
const topUV=(g,sx,sz)=>{const p=g.attributes.position,u=g.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,.5+p.getX(i)/sx*.5,.5+p.getZ(i)/sz*.5);return g};
const deform=(g,f)=>{const p=g.attributes.position,v=V();for(let i=0;i<p.count;i++){v.fromBufferAttribute(p,i);f(v);p.setXYZ(i,v.x,v.y,v.z)}g.computeVertexNormals();return g};
const SEG=[['femur',.165,.0195,.0165],['patella',.072,.0168,.0158],['tibia',.14,.0155,.0125],['meta',.14,.0118,.0088],['tarsus',.085,.0088,.005]];
const segGeo=(len,r0,r1,sides)=>{const prof=u=>lerp(r0,r1,u)*(1+.1*Math.sin(u*Math.PI))*(u<.05?.86+u*2.8:1)*(u>.96?1-(u-.96)*4:1),n=8,P=[[0,0,0]];const g=lathe([[.0001,0],...[...Array(n+1)].map((_,i)=>[prof(i/n),i/n*len]),[.0001,len*1.01]],sides);g.rotateX(Math.PI/2);return g};
const segHair=(len,r0,r1,n,seed,lh)=>{const r=rng(seed),L=[];for(let i=0;i<n;i++){const u=.04+r()*.92,a=r()*TAU,R=lerp(r0,r1,u)*1.02,big=r()<.14,l=lh*(big?1.8:.55+r()*.6);const g=spike(big?.05:.045,3,.1);const d=V(Math.cos(a),Math.sin(a),big?.35:.9).normalize();g.applyMatrix4(M4.compose(V(Math.cos(a)*R,Math.sin(a)*R,u*len),Q.setFromUnitVectors(Zp,d),V(l,l,l)));L.push(g)}return merge(L)};
const GEO={};
export function spider(parent,{scale=1,detail=1}={}){
 const g=new THREE.Group();g.scale.setScalar(scale);parent.add(g);const B=new THREE.Group();g.add(B);const hi=detail>0,S=hi?40:16;
 const G=GEO[detail]||(GEO[detail]={ab:topUV(deform(sph(1,S,hi?30:12),v=>{const z=v.z;v.x*=.092*(1-.10*z);v.y=v.y*.084+(.012*(1-z*z));v.z=z*.135;if(z>.75)v.multiplyScalar(1-(z-.75)*.15)}),.1,.145),
  cp:topUV(deform(sph(1,S,hi?30:12),v=>{const z=v.z,h=ss(.25,.9,z);v.x*=lerp(.08,.054,h);v.y=v.y*(v.y>0?lerp(.045,.064,h):.036)-(v.y>0?.014*Math.exp(-Math.pow((z+.15)*5,2)):0);v.z=z*.108}),.084,.11),
  seg:SEG.map(([,l,a,d])=>segGeo(l,a,d,hi?12:6)),hr:hi?SEG.map(([,l,a,d],i)=>segHair(l,a,d,[120,50,130,120,70][i],i+2,[.024,.021,.025,.023,.016][i])):null});
 const fur=(map,c='#ffffff',n=1.1,r=.82)=>mat({t:'fur',rep:3,map:map||T('fur',2),c,n,r,rim:1.15});
 const AB=new THREE.Group();AB.position.set(0,.158,-.175);AB.rotation.x=.12;B.add(AB);mesh(AB,G.ab,fur(abTex()));mesh(B,G.cp,fur(cpTex()),{p:[0,.135,.035]});
 mesh(B,tube([[0,.135,-.055],[0,.14,-.085]],.018,3,8),fur(null,'#7a5030'),{ink:.6});
 // sternum and coxae
 mesh(B,sph(1,16,10),fur(null,'#4a2c1a'),{p:[0,.112,.03],s:[.058,.026,.075],ink:0});
 // spinnerets
 for(const q of[-1,1])mesh(AB,lathe([[.012,0],[.009,.02],[0,.034]],8),fur(null,'#8a5f38'),{p:[q*.014,-.012,-.128],r:[-1.75,0,0],ink:.5});
 // eyes: 2 big front, 2 upper, 4 small row
 const em=mat({c:'#080406',r:.06,rim:.5,emissive:'#1a0e08',emissiveIntensity:.5}),hl=new THREE.MeshBasicMaterial({color:'#fff6e0',fog:false}),ring=mat({c:'#3a2013',r:.7});
 const eye=(x,y,z,r)=>{mesh(B,sph(r,20,14),em,{p:[x,y,z],ink:.45,cast:false});if(hi)mesh(B,new THREE.TorusGeometry(r*1.02,r*.22,6,18),ring,{p:[x,y,z-r*.12],r:[-.2,Math.atan2(x,.06),0],ink:0,cast:false});mesh(B,sph(r*.26,8,6),hl,{p:[x-r*.3,y+r*.48,z+r*.8],ink:0,cast:false,recv:false});if(r>.008)mesh(B,sph(r*.11,6,5),hl,{p:[x+r*.4,y-r*.25,z+r*.88],ink:0,cast:false,recv:false})};
 for(const q of[-1,1]){eye(q*.0205,.174,.126,.0158);eye(q*.034,.19,.092,.0125);eye(q*.0095,.1515,.137,.0062);eye(q*.027,.1525,.131,.0055)}
 // chelicerae + fangs, pivot for rear
 const CH=[];for(const q of[-1,1]){const k=new THREE.Group();k.position.set(q*.0215,.137,.127);k.rotation.set(.26,0,q*.05);B.add(k);CH.push(k);mesh(k,deform(sph(1,hi?20:10,hi?16:8),v=>{v.x*=.0205*(1-.12*v.y);v.z*=.021;v.y=v.y*.04-.034}),fur(null,'#a8552a'));mesh(k,tube([[0,-.066,.006],[-q*.004,-.083,.011],[-q*.01,-.094,.003],[-q*.014,-.098,-.008]],u=>.0068*(1-u*.9),10,8),mat({c:'#1c0906',r:.18,rim:1.6}),{ink:.5});
  if(hi){const r=rng(4),L=[];for(let i=0;i<150;i++){const a=r()*TAU,y=r()*2-1,c=Math.sqrt(1-y*y);if(Math.sin(a)<-.5)continue;L.push({p:V(Math.cos(a)*c*.0205,y*.04-.034,Math.sin(a)*c*.021),d:V(Math.cos(a)*c,-.9,Math.sin(a)*c),l:.012+r()*.012,w:1.5})}hairs(k,L,'#3b1a0d','#e39a58')}}
 // body fur
 if(hi){const r=rng(9),L=[],add=(c,R,n,l0,tilt)=>{for(let i=0;i<n;i++){const y=r()*1.5-.5,a=r()*TAU,k=Math.sqrt(Math.max(0,1-y*y)),d=V(k*Math.cos(a),y,k*Math.sin(a));L.push({p:V(c[0]+d.x*R[0]*.99,c[1]+d.y*R[1]*.99,c[2]+d.z*R[2]*.99),d:V(d.x/R[0],d.y/R[1],d.z/R[2]).normalize().add(V(0,0,-tilt)),l:l0*(.6+r()*.9),w:1.1})}};
  const ab=[];add([0,.006,0],[.092,.083,.135],1500,.019,1.0);hairs(AB,L.splice(0),'#3b2112','#e8c791');add([0,.135,.035],[.076,.05,.104],620,.012,.5);hairs(B,L.filter(h=>h.p.z<.11),'#3a2012','#d9b27a')}
 // legs + palps as instanced segments
 const HIP=[[.05,.118,.088],[.061,.116,.052],[.061,.115,.012],[.051,.116,-.026]],REST=[[.235,.455],[.415,.235],[.385,-.085],[.3,-.475]];
 const N=8,mk=(i)=>{const m=fur(legTex(),'#ffffff',.8);const I=new THREE.InstancedMesh(G.seg[i],m,N+2);return m};
 const SI=G.seg.map((sg,i)=>inst(B,sg,mat({t:'fur',rep:2,map:legTex(),c:i>2?'#c9a078':'#ffffff',n:.8,r:.8,rim:1.15}),[...Array(N+2)].map(()=>({p:[0,0,0]})),{ink:.8,cast:true}));
 const HI=hi?G.hr.map((h,i)=>{const I=new THREE.InstancedMesh(h,mat({c:'#8a623c',r:.8,rim:1.3}),N+2);I.instanceMatrix=SI[i].instanceMatrix;I.frustumCulled=false;B.add(I);return I}):[];
 inst(B,sph(1,10,8),fur(null,'#6b4426'),[...HIP.flatMap(h=>[-1,1].map(q=>({p:[q*h[0]*.92,h[1],h[2]],s:[.026,.02,.02]})))],{ink:.7});
 const sc=V(),d=V();const put=(si,idx,a,b_)=>{d.subVectors(b_,a);const l=d.length();d.divideScalar(l||1);sc.set(1,1,l/SEG[si][1]);if(idx>7)sc.set(.62,.62,l/SEG[si][1]);Q.setFromUnitVectors(Zp,d);SI[si].setMatrixAt(idx,M4.compose(a,Q,sc))};
 const stride=.24;
 function leg(idx,hip,foot,lift,k=1){ // vertical-plane chain: femur+patella up, tibia+meta+tarsus down
  const h=V(foot.x-hip.x,0,foot.z-hip.z),L=h.length(),e=h.clone().divideScalar(L||1),dy=foot.y-hip.y,A=.222*k,Bq=.335*k,D=clamp(Math.hypot(L,dy),.14*k,(A+Bq)*.985),base=Math.atan2(dy,L),al=Math.acos(clamp((A*A+D*D-Bq*Bq)/(2*A*D),-1,1)),th=base+al;
  const at=(r,y)=>V(hip.x+e.x*r,hip.y+y,hip.z+e.z*r);const kx=Math.cos(th)*A,ky=Math.sin(th)*A;const K=at(kx,ky),f=V(foot.x,foot.y,foot.z);
  const nx=-Math.sin(th),ny=Math.cos(th);const P1=at(kx*.7+nx*.022*k,ky*.7+ny*.022*k); // femur end bulges up
  const ex=L-kx,ey=dy-ky,el=Math.hypot(ex,ey)||1,ox=-ey/el,oy=ex/el;const P3=at(kx+ex*.42+ox*.022*k,ky+ey*.42+oy*.022*k),P4=at(kx+ex*.79+ox*.012*k,ky+ey*.79+oy*.012*k);
  put(0,idx,hip,P1);put(1,idx,P1,K);put(2,idx,K,P3);put(3,idx,P3,P4);put(4,idx,P4,f)}
 function update(t,o={}){const w=o.walk??0,rear=o.rear||0,ph=o.dist!=null?o.dist/stride:t*w*2.1,mv=clamp(w*3),by=Math.sin(ph*TAU*2)*.004*mv+noise(t*1.6)*.0025;
  B.position.set(0,by+rear*.05,-rear*.02);B.rotation.set(-rear*.55+noise(t*1.1,2)*.01,Math.sin(ph*TAU)*.022*mv,Math.sin(ph*TAU+.8)*.014*mv);AB.rotation.x=.12+rear*.2+.02*Math.sin(t*3.1);AB.rotation.y=-Math.sin(ph*TAU)*.05*mv;
  CH.forEach((c,i)=>{c.rotation.x=.26-rear*.55-.04*Math.max(0,noise(t*5,i));c.rotation.z=(i?1:-1)*(.05+rear*.16)});
  B.updateMatrix();const inv=B.matrix.clone().invert();let n=0;
  for(let i=0;i<4;i++)for(const q of[-1,1]){const set=((i%2)^(q>0?1:0)),u=(((ph+(set?.5:0)+i*.04)%1)+1)%1,st=.62;let z,lf=0;if(u<st)z=lerp(.5,-.5,u/st);else{const s=(u-st)/(1-st);z=lerp(-.5,.5,ss(0,1,s));lf=Math.sin(s*Math.PI)}
   const f=V(q*REST[i][0],.004+lf*.075*mv,REST[i][1]+z*stride*st*mv);f.x+=q*lf*.015;if(rear&&i<2){const R=rear*(i?.55:1);f.lerp(V(q*(i?.36:.2),.42+.02*noise(t*4,i+q),i?.36:.36),R)}f.y+=mv<.2&&i==0?Math.max(0,noise(t*2.3,q*4)-.55)*.06:0;
   f.applyMatrix4(inv);leg(n++,V(q*HIP[i][0],HIP[i][1],HIP[i][2]),f,lf)}
  for(const q of[-1,1]){const f=V(q*(.052+.012*noise(t*3,q)),.03+.03*Math.max(0,noise(t*5.3,q+3))+rear*.16,.225+.012*noise(t*3.7,q)).applyMatrix4(inv);leg(n++,V(q*.034,.122,.115),f,0,.42)}
  SI.forEach(I=>I.instanceMatrix.needsUpdate=true)}
 update(0,{});return{g,update,stride}}
// ================= shared bits for micro scenes =================
const blob=(r,a,b_,amp,f,seed)=>deform(sph(r,a,b_),v=>{const n=v.clone().normalize();v.multiplyScalar(1+amp*(Math.sin(n.x*f+seed)*Math.sin(n.y*f*1.1+seed*2)+.6*Math.sin(n.z*f*1.3+seed*3+n.x*3)))});
const backdrop=(s,z,w,h,stops,tx,c)=>{const m=new THREE.Mesh(new THREE.PlaneGeometry(w,h),new THREE.ShaderMaterial({depthWrite:true,uniforms:{a:{value:C(stops[0])},b_:{value:C(stops[1])},c_:{value:C(stops[2])},m:{value:T(tx,1)}},vertexShader:'varying vec2 u;void main(){u=uv;gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',fragmentShader:'varying vec2 u;uniform vec3 a,b_,c_;uniform sampler2D m;void main(){vec3 k=mix(a,b_,smoothstep(0.,.55,u.y));k=mix(k,c_,smoothstep(.5,1.,u.y));float l=dot(texture2D(m,u*vec2(2.,2.6)).rgb,vec3(.33));k*=.45+1.3*l;k*=1.-.5*length(u-.5);gl_FragColor=vec4(k,1.);}'}));m.position.z=z;s.add(m);return m};
const wander=(r,a,b_,n,j)=>[...Array(n+1)].map((_,i)=>{const u=i/n,e=Math.sin(u*Math.PI)>.05||1;return V(lerp(a[0],b_[0],u)+(r()-.5)*j*e,lerp(a[1],b_[1],u)+(r()-.5)*j*e,lerp(a[2],b_[2],u)+(r()-.5)*j*.5*e)});

// ================= 17 FANG =================
export function fang(s){
 s.background=C('#2a0f4a');hemi(s,'#b48cff','#7a2a50',1.25);const K=key(s,'#ffd0a0',3.2,[2.4,4.4,5],[0,1.2,0],{map:1024,soft:5});const in_=pt(s,'#c060ff',5,[0,1.95,.7],4,1.2),lo=pt(s,'#d070ff',2.5,[.8,-.9,1.2],4,1.2);
 backdrop(s,-7,15,18,['#6a1c48','#48206e','#9a3a66'],'flesh');
 {const r=rng(5),A=[],D=[];for(let i=0;i<22;i++){const x=(r()-.5)*8,z=-5.5+r()*3.2;(i%3?A:D).push(tube(wander(r,[x,-4,z],[x+(r()-.5)*4,5,z],6,1.5),.05+r()*.12,26,8))}mesh(s,merge(A),mat({t:'flesh',rep:[1,.6],c:'#b03a78',r:.35}),{cast:false,ink:0});mesh(s,merge(D),mat({t:'flesh',rep:[1,.6],c:'#5a50c8',r:.35}),{cast:false,ink:0})}
 {const r=rng(8);inst(s,blob(1,16,12,.08,3,2),mat({t:'flesh',c:'#9a78e0',r:.4,rim:1.6}),[...Array(26)].map(()=>({p:[(r()-.5)*6.5,-3.4+r()*7,-4.4+r()*1.8],s:[.18+r()*.25,.14+r()*.2,.18]})),{cast:false})}
 const A=new THREE.Group();s.add(A);
 // chelicera: window cut out of the front by discard, rim of flesh around it
 const cc=u=>[lerp(-.22,.06,u)+.10*Math.sin(u*2.6),lerp(3.9,.72,u)],cr=u=>(.80+.13*Math.sin(u*Math.PI*1.05))*(u>.8?Math.sqrt(Math.max(0,1-Math.pow((u-.8)/.215,2)))*.96+.04:1);
 const L=loft(cc,cr,70,56,{rough:.012,sq:.9}),wa=.98,uc=.60,wu=.235,head='varying vec2 wU;',vert='wU=uv;';
 const shell=mat({t:'fur',rep:[5,5],c:'#c07a48',n:1.5,r:.72,rim:1.5,side:THREE.DoubleSide,head,vert,fhead:'varying vec2 wU;',frag:`{float a=(wU.x-.25)*6.28318;float e=a*a/${(wa*wa).toFixed(4)}+pow((wU.y-${uc})/${wu},2.);if(e<1.)discard;if(!gl_FrontFacing)outgoingLight=vec3(.34,.07,.16)*(.5+.5*dot(diffuseColor.rgb,vec3(1.)));}`});
 mesh(A,L.g,shell,{cast:false,ink:1.5});
 const ring=(at,uc,wu,wa,k,n=60)=>[...Array(n)].map((_,i)=>{const q=i/n*TAU;return at(uc+Math.sin(q)*wu,Math.PI/2+Math.cos(q)*wa,k)});
 const closed=(pts,r,sd=10)=>new THREE.TubeGeometry(new THREE.CatmullRomCurve3(pts,true),110,r,sd,true);
 mesh(A,closed(ring(L.at,uc,wu,wa,.975),.062),mat({t:'flesh',rep:[14,1],c:'#ffb48c',r:.5}),{cast:false});mesh(A,closed(ring(L.at,uc,wu*.90,wa*.9,.90),.035),mat({t:'flesh',rep:[10,1],c:'#e0607a',r:.45}),{cast:false,ink:.6});
 // muscle fibres lining the cavity
 {const r=rng(6),F=[];for(let i=0;i<26;i++){const a=-Math.PI/2+(i/25-.5)*3.7;F.push(tube([...Array(7)].map((_,k)=>L.at(.34+k*.083,a+.05*Math.sin(k+i),.86)),u=>.05*(.5+.5*Math.sin(u*Math.PI)),14,7))}mesh(A,merge(F),mat({t:'flesh',rep:[1,2],c:'#e8556a',r:.5}),{cast:false,ink:.5})}
 // gland
 const gc=V(.0,2.03,.12),GL=new THREE.Group();GL.position.copy(gc);A.add(GL);
 const gm=mat({t:'flesh',rep:[2,2],c:'#c078ff',r:.16,emissive:'#7a18d8',emissiveIntensity:.75,transparent:true,opacity:.5,depthWrite:false,rim:2.2}),glG=deform(blob(1,48,36,.03,4,1),v=>{v.x*=.45*(1+.16*v.y);v.z*=.40;v.y*=.62;if(v.y<-.3)v.x*=1-(-.3-v.y)*1.5});
 const core=mesh(GL,glG,mat({t:'flesh',rep:3,c:'#a040ff',r:.5,emissive:'#8a22ff',emissiveIntensity:.85,rim:.6}),{s:[.8,.84,.55],p:[0,0,-.1],ink:0,cast:false});
 const br=rng(4),BU=[...Array(46)].map(()=>({x:(br()-.5)*.6,z:.12+br()*.2,p:br(),s:.018+br()*.045,v:.25+br()*.3}));const bub=inst(GL,sph(1,14,10),mat({c:'#f4d8ff',r:.08,emissive:'#c870ff',emissiveIntensity:.8,rim:2}),BU.map(()=>({p:[0,0,0]})),{cast:false,ink:.35});
 const memb=mesh(GL,glG,gm,{cast:false,ink:1});memb.renderOrder=2;
 {const F=[];for(let i=0;i<7;i++){const a=(i-3)*.42;F.push(tube([...Array(9)].map((_,k)=>{const q=lerp(-1.25,1.25,k/8);return V(Math.sin(a)*.47*Math.cos(q)*(1+.16*Math.sin(q)),Math.sin(q)*.64,Math.cos(a)*.42*Math.cos(q))}),.011,18,6))}mesh(GL,merge(F),mat({c:'#ff88c0',r:.4}),{ink:.4,cast:false})}
 // fang
 const fc=u=>{const a=u*1.02;return[.10-.0*u+1.02*(1-Math.cos(a))*.62-.16*Math.sin(u*3.1),lerp(1.02,-.98,u)]},fr=u=>.335*Math.pow(1-u*.985,.68)*(u<.08?.86+u*1.75:1)+.008;
 const F=loft(fc,fr,80,36,{rough:.006}),fu=.44,fw=.36,fa=.62;
 mesh(A,F.g,mat({c:'#4a1c12',r:.13,rim:2.6,side:THREE.DoubleSide,head,vert,fhead:'varying vec2 wU;',frag:`{float a=(wU.x-.25)*6.28318;if(a*a/${(fa*fa).toFixed(3)}+pow((wU.y-${fu})/${fw},2.)<1.)discard;if(!gl_FrontFacing)outgoingLight=vec3(.16,.03,.09);float g=smoothstep(.25,1.,wU.y);outgoingLight+=vec3(.10,.025,.012)*g+vec3(.05,.01,.0)*sin(wU.y*70.)*.25;}`}),{cast:false,ink:1.3});
 mesh(A,closed(ring(F.at,fu,fw,fa,.98),.019,8),mat({c:'#c8703a',r:.3,rim:1.5}),{cast:false,ink:.6});
 mesh(A,loft(u=>{const p=cc(.955+u*.0),q=fc(0);return[q[0],lerp(1.12,.86,u)]},u=>.40-.05*Math.cos(u*TAU),8,36).g,mat({t:'flesh',rep:[4,1],c:'#a4502c',r:.5}),{cast:false});
 const dpt=[V(.0,1.58,.14),V(.03,1.38,.13),V(.08,1.12,.1),...[.1,.25,.4,.55,.7,.82,.93,.995].map(u=>{const p=fc(u);return V(p[0],p[1],.02*(1-u))})],dc=new THREE.CatmullRomCurve3(dpt);
 mesh(A,tube(dc,u=>lerp(.088,.014,Math.pow(u,.8)),60,14),mat({c:'#b45cff',r:.15,emissive:'#9a30ff',emissiveIntensity:1,rim:1.5,head,vert,fhead:'varying vec2 wU;',frag:'{float q=fract(wU.y*1.3-uT*1.15);outgoingLight+=vec3(.95,.45,1.5)*pow(smoothstep(0.,.5,q)*smoothstep(1.,.5,q),3.)*1.2;}'}),{cast:false,ink:.6});
 // bristles
 const mkH=(at,n,seed,win)=>{const r=rng(seed),H=[];while(H.length<n){const u=.05+r()*.89,a=r()*TAU;if(win){const q=Math.atan2(Math.sin(a-Math.PI/2),Math.cos(a-Math.PI/2));if(q*q/(wa*wa*1.1)+Math.pow((u-uc)/wu,2)/1.12<1)continue}const p=at(u,a),c=cc(u),d=V(p.x-c[0],0,p.z).normalize().add(V(0,-.9-r()*.7,0));const big=r()<.16;H.push({p,d,l:(big?.36:.13)+r()*.14,w:big?.8:.62})}return H};
 const sp=spike(.045,4,.16);hairs(A,mkH(L.at,2300,3,true),'#3a160c','#f0a868',{g:sp,rim:1.8});
 {const r=rng(12),H=[];for(let i=0;i<120;i++){const a=r()*TAU;const p=V(.1+Math.cos(a)*.36,.97+r()*.1,Math.sin(a)*.34);H.push({p,d:V(Math.cos(a)*.8,-1,Math.sin(a)*.8),l:.28+r()*.3,w:.9})}hairs(A,H,'#7a2a14','#ffb070',{g:sp,rim:1.8})}
 // its twin, behind
 const tw=new THREE.Group();tw.position.set(-1.75,.25,-1.7);tw.rotation.set(.1,.3,-.1);s.add(tw);mesh(tw,L.g,mat({t:'fur',rep:5,c:'#9a5a38',n:1.5,rim:1.6}),{cast:false});mesh(tw,F.g,mat({c:'#3a140e',r:.15,rim:2.4}),{cast:false});hairs(tw,mkH(L.at,500,7,false),'#3a160c','#d08850',{g:sp,rim:1.6});
 // drops
 const tip=V(fc(1)[0],fc(1)[1],0),DG=lathe([[0,1.55],[.05,1.36],[.16,1.1],[.36,.74],[.72,.3],[.95,-.1],[1,-.42],[.88,-.78],[.58,-1.05],[.26,-1.17],[0,-1.2]].reverse(),30),dm=mat({c:'#a848ff',r:.05,emissive:'#8a2cff',emissiveIntensity:.75,rim:3.2});
 const DR=[0,1,2].map(()=>{const g=new THREE.Group();mesh(g,DG,dm,{ink:.9,cast:false});mesh(g,sph(1,12,8),new THREE.MeshBasicMaterial({color:'#fff4ff'}),{p:[-.4,.02,.78],s:[.13,.24,.06],r:[0,-.4,.35],ink:0,cast:false,recv:false});mesh(g,sph(1,10,8),new THREE.MeshBasicMaterial({color:'#f0c8ff'}),{p:[.42,-.62,.66],s:[.12,.06,.05],r:[0,.5,.5],ink:0,cast:false,recv:false});A.add(g);g.userData.gl=glow(A,[0,0,-.15],1,'#b050ff',.55);return g});
 const q=new THREE.Object3D();setRim('#ff9ad8',[.8,.45,-.1],'#7a8cff',[-.8,.3,-.2]);
 return{tick(t){const bt=.5+.5*Math.sin(t/BT*Math.PI),sq=1+.05*bt;GL.scale.set(sq,1/sq,sq);in_.intensity=4+3*bt;gm.emissiveIntensity=.55+.4*bt;core.material.emissiveIntensity=.7+.5*bt;
   BU.forEach((o,i)=>{const u=(o.p+t*o.v)%1,y=lerp(-.5,.5,u),k=Math.sqrt(1-Math.pow(y/.6,2));q.position.set(o.x*k+.03*Math.sin(t*3+i),y,o.z*k+.05);q.scale.setScalar(o.s*Math.sin(u*Math.PI));q.updateMatrix();bub.setMatrixAt(i,q.matrix)});bub.instanceMatrix.needsUpdate=true;
   const P=BT*3;DR.forEach((g,i)=>{const u=(((t+.75)/P+i)/3)%1*3,gw=ss(0,.82,u),f=Math.max(0,u-.85)*P,r=.16*gw,y=tip.y-r*1.35-1.1*f*f-.16*f;g.visible=u<2.2&&r>.006;g.position.set(tip.x,y,0);const st=f>0?1+.22*Math.exp(-f*6)*Math.cos(f*26):1+.12*gw;g.scale.set(r/Math.sqrt(st),r*st,r/Math.sqrt(st));const G=g.userData.gl;G.visible=g.visible;G.position.set(tip.x,y,-.2);G.scale.setScalar(r*7+.01);if(i==0||f<=0)lo.position.set(tip.x+.3,y,.8)});
   A.rotation.y=Math.sin(t*.8-.6)*.13;tw.rotation.z=-.1+.03*noise(t)},
  view(t){const u=ss(0,2.5,t);view(lerp(-1.5,.55,ss(0,3.58,t)),lerp(2.3,-.35,u),lerp(4.3,3.55,ss(.3,3.58,t)),lerp(0,.2,u),lerp(1.85,-1.0,u),0,{fov:38,ap:.06,focus:lerp(4.2,3.35,ss(.3,3.58,t)),roll:lerp(.08,-.05,u)})}}}

// ================= 18 SKIN =================
export function skin(s){
 s.background=C('#4a1c50');const H=hemi(s,'#ffc8d8','#8a3050',1.5),K=key(s,'#ffe0b8',3.2,[2.2,4.6,4.4],[0,0,0],{map:1280,soft:5}),pv=pt(s,'#b050ff',5,[0,.35,1],3.2,1.2);
 const bd=backdrop(s,-6,18,16,['#5a2048','#8a3a6a','#c86a78'],'flesh');const cA=C('#ffffff'),sky=bd.material.uniforms;
 const top=(x,z)=>.95+.035*noise(x*2.3+z,1)+.025*noise(z*3-x,4)-.10*Math.exp(-((Math.abs(x)-.16)**2+ (z-.0)**2)*90);
 // top surface sheet
 {const g=new THREE.PlaneGeometry(6,4.6,110,70);g.rotateX(-Math.PI/2);g.translate(0,0,-2.3);const p=g.attributes.position;for(let i=0;i<p.count;i++)p.setY(i,top(p.getX(i),p.getZ(i)));g.computeVertexNormals();const u=g.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,p.getX(i),p.getZ(i));mesh(s,g,mat({t:'flesh',rep:1.2,c:'#ffd2ae',n:.9,r:.6,rim:.8}),{ink:0})}
 // cut face: layered base
 {const c=cv(512,512),x=c.getContext('2d'),gr=x.createLinearGradient(0,0,0,512);[[0,'#ffd9b0'],[.07,'#f2a487'],[.24,'#d9697a'],[.3,'#ee8a86'],[.62,'#d2566a'],[.8,'#b8455a'],[1,'#c87838']].forEach(q=>gr.addColorStop(...q));x.fillStyle=gr;x.fillRect(0,0,512,512);const r=rng(3);for(let i=0;i<420;i++){const y=150+r()*260,X=r()*512;x.strokeStyle=r()<.5?'rgba(255,200,190,.35)':'rgba(110,20,50,.28)';x.lineWidth=1+r()*4;x.beginPath();x.moveTo(X,y);x.bezierCurveTo(X+40,y-22,X+80,y+22,X+130,y+(r()-.5)*20);x.stroke()}
  const g=new THREE.PlaneGeometry(6,3.4,120,60);const p=g.attributes.position;g.translate(0,.95-1.7,0);for(let i=0;i<p.count;i++){const X=p.getX(i),Y=p.getY(i),k=clamp((Y+1)/1.9);p.setY(i,Y+(top(X,0)-.95)*k);p.setZ(i,.03*noise(X*4,Y*3)-.01)}g.computeVertexNormals();mesh(s,g,mat({t:'flesh',rep:[2,1.2],map:canvasTex(c),n:1.3,r:.5}),{ink:0,cast:false})}
 const r=rng(6),O=new THREE.Object3D();
 // epidermis cells, bulging out of the cut
 const hole=x=>Math.min(Math.abs(x-.16),Math.abs(x+.16));const CE=[];const rows=7;for(let j=0;j<rows;j++){const w=lerp(.17,.105,j/(rows-1)),h=lerp(.035,.088,Math.pow(j/(rows-1),.8)),y=[.925,.885,.832,.77,.70,.622,.538][j];for(let i=-20;i<=20;i++){const x=(i+(j%2)*.5)*w*1.02;if(Math.abs(x)>2.2||hole(x)<.075-j*.006)continue;CE.push({p:[x,y+(top(x,0)-.95)*(1-j*.1)-.018*Math.sin(x*5)*j/3,.02],s:[w*.52*(.94+r()*.1),h*.55,.07],r:[0,0,(r()-.5)*.1],c:'#'+C(['#fff0d4','#ffe6c6','#ffdaba','#ffcaae','#ffb8a4','#fba29a','#ee8a94'][j]).offsetHSL(0,0,(r()-.5)*.07).getHexString()})}}
 inst(s,new THREE.SphereGeometry(1,14,10),mat({t:'skin',rep:1,n:.6,r:.42,rim:1.2}),CE,{ink:.7});inst(s,sph(1,10,8),mat({c:'#8a2a5a',r:.35}),CE.filter(c=>c.p[1]<.84).map(c=>({p:[c.p[0],c.p[1],.075],s:[.024,.02,.02]})),{cast:false});
 // puncture channels
 const chM=mat({c:'#4a1040',r:.35,emissive:'#7a18b8',emissiveIntensity:.5});
 for(const q of[-1,1]){const pts=[[q*.16,.93,.045],[q*.15,.7,.05],[q*.12,.42,.05],[q*.10,.2,.045]];mesh(s,tube(pts,u=>.066*(1-u*.72),18,12,.6),chM,{ink:1.1,cast:false});mesh(s,new THREE.TorusGeometry(.078,.026,8,24),mat({t:'flesh',c:'#ff6a7a',r:.4}),{p:[q*.16,.915,.0],r:[Math.PI/2,0,0],ink:.5})}
 // hairs with follicles
 [-1.28,-.72,.66,1.2].forEach((x,i)=>{const y0=-.28-.12*(i%2),ln=(i%2?.16:-.14);const fx=u=>V(x+ln*u*u*.8,lerp(y0,1.0,u),.07);mesh(s,tube([0,.25,.5,.75,1].map(fx),u=>.072+.075*Math.exp(-u*9),24,12,.6),mat({t:'flesh',rep:[2,2],c:'#ffb48a',r:.45}),{ink:1,cast:false});
  mesh(s,tube([fx(.05),fx(.5),fx(1),V(x+ln*1.7,1.45,.0),V(x+ln*3.2,1.95,-.12)],u=>.042*(1-Math.pow(u,2.2)*.93),36,10),mat({t:'bark',rep:[2,1],c:'#8a5434',r:.35,rim:1.6}),{p:[0,0,.05]});mesh(s,sph(1,18,14),mat({t:'flesh',c:'#e06070',r:.35}),{p:[x,y0-.02,.1],s:[.115,.12,.085]});mesh(s,sph(1,14,10),mat({c:'#ffb060',r:.4}),{p:[x+(i<2?.17:-.17),.28,.1],s:[.1,.075,.06]});mesh(s,sph(1,14,10),mat({c:'#ffc070',r:.4}),{p:[x+(i<2?.2:-.2),.17,.1],s:[.075,.06,.05]})});
 // vessels
 {const vs=(seed,n,y0,y1,R0,R1,z)=>{const r=rng(seed),L=[];for(let i=0;i<n;i++){const y=lerp(y0,y1,(i+.5)/n),R=lerp(R0,R1,r());L.push(tube(wander(r,[-2.4,y,z],[2.4,y+(r()-.5)*.4,z],9,.24),R,60,10));for(let k=0;k<3;k++){const x=(r()-.5)*3;L.push(tube([[x,y,z],[x+.06,y+.14,z],[x-.03+r()*.1,y+.27,z-.02],[x+.1,y+.42,z-.04]],u=>R*.55*(1-u*.7),14,7))}}return merge(L)};
  const fl=c=>mat({t:'flesh',rep:[1,1.5],c,r:.2,n:.7,rim:1.7,head:'varying float wV;',vert:'wV=uv.y;',fhead:'varying float wV;',frag:'outgoingLight+=diffuseColor.rgb*.55*pow(.5+.5*sin(wV*7.-uT*9.),6.);'});
  mesh(s,vs(3,3,-.62,-.08,.045,.075,.06),fl('#ff3a4c'),{ink:1});mesh(s,vs(11,3,-.72,-.2,.04,.065,.05),fl('#5a70ff'),{ink:1})}
 // fat
 {const L=[];const rr=rng(14);for(let j=0;j<4;j++)for(let i=-7;i<=7;i++)L.push({p:[(i+(j%2)*.5)*.31+(rr()-.5)*.07,-.98-j*.24+(rr()-.5)*.05,.06+rr()*.07],s:[.165+rr()*.02,.15+rr()*.02,.13],r:[rr(),rr(),rr()],c:['#ffd25e','#ffbe48','#ffe08a'][rr()*3|0]});inst(s,blob(1,18,14,.03,3,1),mat({r:.2,rim:1.6,emissive:'#a85010',emissiveIntensity:.25}),L,{ink:1,cast:false});inst(s,sph(1,8,6),mat({c:'#a8481c',r:.4}),L.map(l=>({p:[l.p[0]+.07,l.p[1]-.05,l.p[2]+.115],s:[.035,.028,.02]})),{cast:false})}
 // little body hairs on the surface
 {const H=[],q=rng(8);for(let i=0;i<150;i++){const x=(q()-.5)*4.6,z=-q()*4;H.push({p:V(x,top(x,z)-.01,z),d:V(.5,1,.2+(q()-.5)*.5),l:.16+q()*.2,w:.7})}hairs(s,H,'#6a3a24','#c98a58',{cast:true})}
 // white blood cells
 const WB=[];{const q=rng(5);const tg=[[-.02,.1],[-.42,.28],[.42,.22],[-.3,-.16],[.3,-.2],[0,-.42],[-.68,.0],[.7,-.02],[-.62,-.42],[.62,-.46],[.02,.42]];const g=blob(1,48,36,.05,4.2,2),m=mat({t:'flesh',rep:2,map:null,c:'#eef2ff',r:.28,n:.5,rim:2,emissive:'#8a9ae8',emissiveIntensity:.3}),nm=mat({t:'flesh',rep:2,c:'#a884ff',r:.35,emissive:'#5a2ac8',emissiveIntensity:.35});delete m.map;m.map=null;
  const ngeo=merge([[-.36,.30,.84],[-.44,-.04,.86],[-.24,-.34,.88],[.10,-.42,.87],[.38,-.24,.86]].map(([x,y,z],i)=>{const e=sph([.25,.21,.27,.2,.28][i],16,12);e.scale(1,1,.55);e.translate(x,y,z);return e}));
  tg.forEach((a,i)=>{const G=new THREE.Group();s.add(G);mesh(G,g,m,{ink:1,cast:true});mesh(G,ngeo,nm,{ink:.5,cast:false});const an=i/11*TAU+.4;WB.push({G,tx:a[0],ty:a[1],fx:Math.cos(an)*(1.9+q()*.3),fy:Math.sin(an)*1.25-.25,s:.15+q()*.035,d:.3+i*.07,ph:q()*9,ri:Math.atan2(a[1]-.2,a[0])})})}
 // venom
 const q=rng(12),VN=[...Array(74)].map((_,i)=>{const sd=i%2?1:-1,a=-Math.PI/2+(q()-.5)*2.9,d=.1+Math.sqrt(q())*.66,x=sd*.1+Math.cos(a)*d,y=.18+Math.sin(a)*d*.85+.05;let w=0,bd=9;WB.forEach((c,k)=>{const e=Math.hypot(c.tx-x,c.ty-y);if(e<bd){bd=e;w=k}});return{sd,x,y,w,s:.016+q()*.03,dl:q()*.35,z:.17+q()*.12,e:1.35+q()*.7}});
 const vm=inst(s,sph(1,12,9),mat({c:'#b85cff',r:.08,emissive:'#9a30ff',emissiveIntensity:1.1,rim:2.5}),VN.map(()=>({p:[0,0,0]})),{ink:.5,cast:false});const gls=[...Array(7)].map((_,i)=>glow(s,[(i-3)*.14,.2-(i%3)*.16,.3],.8,'#a040ff',.4));
 const sp=spider(s,{scale:1.15});
 const P0=[0,0];
 return{tick(t){const calm=ss(1.5,2.5,t);setRim('#'+C('#ff9ad0').lerp(C('#fff0b0'),calm).getHexString(),[.7,.6,-.1],'#'+C('#8a7aff').lerp(C('#8af0b0'),calm).getHexString(),[-.8,.2,-.1]);H.color.set('#e8b0ff').lerp(C('#ffeed8'),calm);H.groundColor.set('#8a3078').lerp(C('#a8805a'),calm);H.intensity=lerp(1.3,1.75,calm);K.color.set('#ffc8b0').lerp(C('#ffe6c0'),calm);chM.emissiveIntensity=.5*(1-calm);chM.color.set('#4a1040').lerp(C('#b8485a'),calm);pv.intensity=6*(1-calm)*ss(0,.4,t);
   sky.a.value.set('#5a2048').lerp(C('#4f8a68'),calm);sky.b_.value.set('#7a2a78').lerp(C('#a8cc90'),calm);sky.c_.value.set('#a84a80').lerp(C('#ffe29a'),calm);
   WB.forEach((c,i)=>{const u=ss(c.d,c.d+1.15,t),eat=ss(c.d+1.1,2.2,t),w=1+.06*Math.sin(t*7+c.ph);c.G.position.set(lerp(c.fx,c.tx,u)+.025*noise(t*2,c.ph),lerp(c.fy,c.ty,u)+.05*Math.sin(u*Math.PI)*Math.sin(t*8+i)+.02*noise(t*1.7,c.ph+3),.24);c.G.scale.set(c.s*(1+.16*eat)*w,c.s*(1+.16*eat)/w,c.s);c.G.rotation.set(.1*Math.sin(t*2+i),.15*Math.sin(t*1.7+c.ph),(1-u)*2.2+c.ph*2.3+.15*Math.sin(t*1.3+c.ph))});
   VN.forEach((v,i)=>{const u=out((t+.25-v.dl)/1.1),k=ss(v.e-.35,v.e,t),c=WB[v.w].G.position,ch=ss(0,.35,u);const x=lerp(lerp(v.sd*.16,v.sd*.1,ch),v.x,ss(.3,1,u)),y=lerp(lerp(.85,.2,ch),v.y,ss(.3,1,u));O.position.set(lerp(x+.015*noise(t*3,i),c.x,k),lerp(y+.015*noise(t*3.3,i+5),c.y,k),v.z);O.scale.setScalar(u<=0?0:v.s*(1-k)*(1+.15*Math.sin(t*9+i)));O.updateMatrix();vm.setMatrixAt(i,O.matrix)});vm.instanceMatrix.needsUpdate=true;gls.forEach((g,i)=>g.material.opacity=.42*(1-calm)*ss(0,.5,t)*(.8+.2*Math.sin(t*6+i)));
   const w=ss(.3,.7,t),d=Math.max(0,t-.45)*.62*w,ang=lerp(.35,1.25,ss(.25,.8,t)),px=.05+Math.sin(ang)*d,pz=-.34-.12*d;sp.g.position.set(px,top(clamp(px,-3,3),pz)-.005,pz);sp.g.rotation.y=ang;sp.update(t,{walk:w,dist:d/1.15})},
  view(t){const u=ss(0,2.1,t),z=lerp(4.15,3.75,ss(0,3.58,t));view(lerp(-.75,.35,ss(0,3.58,t)),lerp(1.95,.95,u),z,lerp(0,.03,u),lerp(.72,.05,u),0,{fov:38,ap:.035,focus:z-.1,roll:lerp(-.05,.02,u)})}}}

// ================= 19 MIND =================
export function mind(s){
 s.background=C('#161048');s.fog=new THREE.Fog('#2a2080',6,20);hemi(s,'#8a9aff','#5a2a9a',1.5);key(s,'#b8a8ff',2.2,[-3,6,6],[0,1,0],{shadow:false});const gp=pt(s,'#ffb040',6,[0,1.1,-1.6],6,1.3);
 backdrop(s,-15,34,40,['#1a1058','#3a2ca8','#2a1a78'],'flesh');const slot=new THREE.Group();s.add(slot);
 const beat=(1/(2*BT)).toFixed(5),head='varying float wV;',vert='wV=uv.y;',pulse=(k,g)=>`{float q=fract(wV*${k}-uT*${beat});float p=pow(smoothstep(.7,.97,q)*smoothstep(1.,.97,q),1.8);outgoingLight=mix(outgoingLight,vec3(2.2,.82,.10),clamp(p*${g},0.,1.));}`;
 const mk=(seed,det)=>{const r=rng(seed),G=[],nd=7+(r()*2|0),e=blob(.2,det?28:14,det?22:10,.07,5,seed),tips=[];const uv=e.attributes.uv;for(let i=0;i<uv.count;i++)uv.setXY(i,uv.getX(i)*2,0);G.push(e);
  for(let i=0;i<nd;i++){const y=1-2*(i+.5)/nd,a=i*2.4+r()*.5,k=Math.sqrt(1-y*y),d=V(k*Math.cos(a),y,k*Math.sin(a)*.75),L=.75+r()*.7,bend=V(r()-.5,r()-.5,r()-.5).multiplyScalar(.7);const at=u=>d.clone().multiplyScalar(.10+L*u).addScaledVector(bend,u*u*L).add(V(Math.sin(u*7+i)*.03,Math.cos(u*6+i)*.03,0));G.push(tube([0,.2,.45,.7,1].map(at),u=>.088*Math.pow(1-u,1.6)+.014*(1-u*.5),det?18:9,det?8:5));
   for(let b=0;b<(det?4:2);b++){const u0=.3+b*.16+r()*.08,p=at(u0),d2=d.clone().add(V(r()-.5,r()-.5,r()-.5).multiplyScalar(2)).normalize(),l=L*(.5-.07*b);const g=tube([p,p.clone().addScaledVector(d2,l*.4),p.clone().addScaledVector(d2,l*.75).addScaledVector(d,.1),p.clone().addScaledVector(d2,l).addScaledVector(d,.25)],q=>.028*Math.pow(1-q,1.2)+.007,det?9:5,det?6:4),w=g.attributes.uv;for(let m=0;m<w.count;m++)w.setY(m,w.getY(m)+u0*L);G.push(g);if(det){const q=p.clone().addScaledVector(d2,l*.5),d3=d2.clone().add(V(r()-.5,r()-.5,r()-.5).multiplyScalar(1.6)).normalize();G.push(tube([q,q.clone().addScaledVector(d3,l*.25),q.clone().addScaledVector(d3,l*.5).add(V(0,.04,0))],h=>.012*(1-h)+.005,5,4))}}}return merge(G)};
 // positions: ring around the free slot, receding in depth
 const r=rng(33),near=[],far=[],all=[];const ok=(x,y,z)=>Math.abs(z)>1.7||Math.abs(x)>1.55||y>3.1||y<-.9;
 const put=(x,y,z,sc,ar)=>{const n={p:[x,y,z],r:[r()*6,r()*6,r()*6],s:sc,c:['#8a78ff','#a07cff','#6a8cff','#c084ff'][r()*4|0]};ar.push(n);all.push(n)};
 [[-1.25,2.55,-2],[1.3,2.9,-2.2],[-1.5,.9,-2.3],[1.55,1.0,-2.1],[-.2,3.5,-2.6],[1.0,-.75,-2],[-1.1,-.9,-1.9],[.25,1.9,-3.4]].forEach(a=>put(...a,.95+r()*.3,near));[[-1.3,2.95,1.9],[1.28,-.35,2.1]].forEach(a=>put(...a,.62,near));
 for(let i=0;i<34;i++){const z=-4.2-r()*8;put((r()-.5)*(5+-z*.75),1+(r()-.5)*(6.5-z*.8),z,1.1+r()*.6,far)}
 const nm=k=>mat({t:'flesh',rep:[1,2],c:'#ffffff',n:.8,r:.35,rim:2,emissive:'#3a20c0',emissiveIntensity:.45,head,vert,fhead:head,frag:pulse('.55',k)});
 const gA=mk(3,1),gB=mk(8,1),gC=mk(5,0);inst(s,gA,nm('.8'),near.filter((_,i)=>i%2),{cast:false,ink:1});inst(s,gB,nm('.8'),near.filter((_,i)=>!(i%2)),{cast:false,ink:1});inst(s,gC,nm('.6'),far,{cast:false,ink:1});
 // glowing nuclei (shine through the soma front)
 const nu=inst(s,sph(1,14,10),mat({c:'#ffd070',r:.3,emissive:'#ff9a20',emissiveIntensity:1.3}),all.map(n=>{const d=V(-n.p[0]*.2,1.2-n.p[1],5-n.p[2]).normalize().multiplyScalar(.165*n.s);return{p:[n.p[0]+d.x,n.p[1]+d.y,n.p[2]+d.z],s:.075*n.s}}),{cast:false,ink:.5});
 // axons between neighbours, phase baked in uv.y
 {const L=[];all.forEach((n,i)=>{const o=all.map((m,j)=>[V(...m.p).distanceTo(V(...n.p)),j]).filter(q=>q[1]!=i).sort((a,b_)=>a[0]-b_[0]);for(const k of[1,3]){if(k==3&&i%2)continue;const m=all[o[k][1]],a=V(...n.p),c=V(...m.p);const md=a.clone().lerp(c,.5).add(V((r()-.5)*1.2,(r()-.5)*1.2,(r()-.5)*.5));if(!ok(md.x,md.y,md.z)||Math.max(a.z,c.z)>0)continue;const g=tube([a,a.clone().lerp(md,.5).add(V(.1,-.12,0)),md,md.clone().lerp(c,.5).add(V(-.1,.12,0)),c],u=>.026+.016*Math.abs(Math.sin(u*22)),i<10?64:30,i<10?8:5),w=g.attributes.uv,of=i%2?.5/.42:0;for(let q=0;q<w.count;q++)w.setY(q,w.getY(q)+of);L.push(g)}});
  mesh(s,merge(L),mat({t:'flesh',rep:[1,2],c:'#b8a4ff',r:.3,rim:2,emissive:'#4a2ad0',emissiveIntensity:.5,head,vert,fhead:head,frag:pulse('.42','1.3')}),{cast:false,ink:.8})}
 const gl=all.slice(0,26).map((n,i)=>{const g=glow(s,[n.p[0],n.p[1],n.p[2]+.25],1.2*n.s,'#ffa838',.3);g.userData.p=(i%4)/2;return g});
 // floating transmitter motes
 const mo=inst(s,sph(1,8,6),new THREE.MeshBasicMaterial({color:'#ffd890',fog:false}),[...Array(70)].map(()=>({p:[0,0,0]})),{cast:false}),O=new THREE.Object3D(),MP=[...Array(70)].map(()=>[(r()-.5)*5,r()*6-1.5,-4+r()*5.5,r()*9,.008+r()*.014]);
 const halo=glow(s,[0,1.15,-1.5],4.4,'#7a5aff',.5);setRim('#ffc060',[.75,.5,-.2],'#6a9aff',[-.8,.3,-.2]);
 return{slot,tick(t){gl.forEach((g,i)=>{const p=Math.pow(Math.max(0,Math.cos((t/BT/2-g.userData.p*.5)*TAU)),3);g.material.opacity=.14+.55*p;g.scale.setScalar(all[i].s*(1+.7*p))});gp.intensity=4+5*Math.pow(.5+.5*Math.cos(t/BT*TAU),3);halo.material.opacity=.42+.14*Math.cos(t/BT*TAU);MP.forEach(([x,y,z,p,q],i)=>{O.position.set(x+.15*Math.sin(t+p),-1.5+((y+1.5+t*.35)%6),z);O.scale.setScalar(Math.abs(O.position.x)<.9&&Math.abs(z)<.8?0:q*(1+.4*Math.sin(t*5+p)));O.updateMatrix();mo.setMatrixAt(i,O.matrix)});mo.instanceMatrix.needsUpdate=true},
  view(t){const u=ss(0,3.58,t),a=lerp(-.26,.24,u),d=lerp(5.3,4.5,u);view(Math.sin(a)*d,lerp(.75,1.35,u),Math.cos(a)*d,0,.99,0,{fov:38,ap:.02,focus:d+.4,roll:lerp(.07,-.04,u)})}}}
