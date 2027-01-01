# Tileable painted textures + normal maps, all synthesised. python3 textures.py -> tex/*.jpg
import numpy as np,os
from PIL import Image
from scipy.ndimage import gaussian_filter as gf, map_coordinates
from scipy.spatial import cKDTree
S=1024;os.makedirs('tex',exist_ok=True);R=np.random.default_rng(7)
Y,X=np.mgrid[0:S,0:S]/S
def noise(beta=2.,ax=1.,ay=1.,lo=1,seed=None):   # periodic spectral noise, 0..1; ax/ay stretch along x/y
    r=np.random.default_rng(seed) if seed is not None else R
    fy=np.fft.fftfreq(S)[:,None]*S*ay;fx=np.fft.fftfreq(S)[None]*S*ax;fx,fy=fx/ax*ay,fy/ay*ax;f=np.hypot(fx,fy);f[0,0]=1
    a=f**(-beta/2);a[f<lo]=0;n=np.fft.ifft2(np.fft.fft2(r.standard_normal((S,S)))*a).real;n=(n-n.mean())/n.std();return np.clip(.5+n*.18,0,1)
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
C=lambda h:np.array([int(h[i:i+2],16) for i in(1,3,5)])/255.
def ramp(t,*cs):
    t=np.clip(t,0,1)*(len(cs)-1);i=np.clip(t.astype(int),0,len(cs)-2);f=(t-i)[...,None];c=np.array([C(q) for q in cs]);return c[i]*(1-f)+c[i+1]*f
mixc=lambda a,c,m:a*(1-m[...,None])+(C(c) if isinstance(c,str) else c)*m[...,None]
def warp(x,y,amt,b=2.4):return x+(noise(b)-.5)*amt,y+(noise(b)-.5)*amt
def save(n,col,h,k=6.):
    h=gf(h,.7,mode='wrap');gx=(np.roll(h,-1,1)-np.roll(h,1,1))*k*S/256;gy=(np.roll(h,-1,0)-np.roll(h,1,0))*k*S/256
    nn=np.stack([-gx,gy,np.ones_like(h)],-1);nn/=np.linalg.norm(nn,axis=-1,keepdims=True)
    Image.fromarray((np.clip(col,0,1)*255).astype(np.uint8)).save(f'tex/{n}.jpg',quality=92);Image.fromarray(((nn*.5+.5)*255).astype(np.uint8)).save(f'tex/{n}_n.jpg',quality=92)
def strokes(col,n,a=.10,ln=60,ang=0.):  # hand-drawn hatching
    from PIL import ImageDraw
    im=Image.new('L',(S,S),128);d=ImageDraw.Draw(im)
    for _ in range(n):
        x,y=R.random(2)*S;l=ln*(.4+R.random());t=ang+R.normal()*.25;v=int(128+R.choice([-1,-1,1])*R.random()*127)
        for ox in(-S,0,S):
            for oy in(-S,0,S):d.line([x+ox,y+oy,x+ox+np.cos(t)*l,y+oy+np.sin(t)*l],fill=v,width=R.integers(1,4))
    return col*(1+(gf(np.asarray(im)/255.,.6)[...,None]-.5)*2*a)
def bricks(rows,cols,jit=.25):
    wx,wy=warp(X,Y,.012);r=wy*rows;i=np.floor(r).astype(int)%rows;cx=wx*cols+(i%2)*.5+np.random.default_rng(3).random(rows)[i]*jit;j=np.floor(cx).astype(int)%cols
    fx=cx%1;fy=r%1;d=np.minimum(np.minimum(fx,1-fx)/cols,np.minimum(fy,1-fy)/rows);return d,np.random.default_rng(5).random((rows,cols))[i,j],np.random.default_rng(6).random((rows,cols))[i,j]
# limestone blocks
d,a,b=bricks(8,4);n=noise(1.8);f=noise(.9);m=ss(.001,.007,d);pit=ss(.68,.78,noise(1.1,lo=14));st=noise(3.2,ay=.5)
c=ramp(a*.45+n*.55,'#a98a5e','#cfae7c','#e8d3a2','#f3e4bd');c=mixc(c,'#7c5a3c',ss(.52,.8,st)*.45);c=mixc(c,'#5b3b2c',pit*.5);c=mixc(c,'#3a2420',(1-m)*.85);c*=(.86+.28*f)[...,None]
save('stone',strokes(c,500,.14,50),m*.55+a*.12+n*.3-pit*.2+f*.08)
# plaster
n=noise(2.6);f=noise(1.1);cr=np.abs(noise(2.2)-.5);crk=(1-ss(.0,.006,cr))*ss(.5,.62,noise(3,lo=1));pat=ss(.60,.64,noise(2.3,lo=2))
c=ramp(n,'#b9935f','#d9bd8a','#ecd9ae');c=mixc(c,'#a9704a',pat*.55);c=mixc(c,'#4a2c20',crk*.8);c*=(.88+.24*f)[...,None];save('plaster',strokes(c,420,.12,70),n*.5+f*.14-crk*.25-pat*.16)
# cobbles / trullo slabs via worley
def worley(g,sx=1.,jit=.8,seed=1):
    r=np.random.default_rng(seed);gx,gy=g;p=np.array([((i+.5+(j%2)*.5+(r.random()-.5)*jit)/gx%1,(j+.5+(r.random()-.5)*jit)/gy) for j in range(gy) for i in range(gx)]);ids=np.arange(len(p));al=[];ai=[]
    for ox in(-1,0,1):
        for oy in(-1,0,1):al.append(p+[ox,oy]);ai.append(ids)
    al=np.concatenate(al);ai=np.concatenate(ai);sc=np.array([gx,gy]);wx,wy=warp(X,Y,.01);D,I=cKDTree(al*sc).query(np.stack([wx,wy],-1).reshape(-1,2)*sc,k=2);I=ai[I[:,0]].reshape(S,S);return (D[:,1]-D[:,0]).reshape(S,S),D[:,0].reshape(S,S),r.random(len(p))[I]
e,d0,a=worley((11,15),jit=.55);m=ss(.04,.24,e);n=noise(1.6);c=ramp(a*.6+n*.4,'#5e5250','#8c7b70','#b7a085','#cdb891');c=mixc(c,'#1e1519',1-ss(.03,.13,e));c*=(.78+.34*(1-d0))[...,None]
save('cobble',strokes(c,500,.14,26),m*.8+(1-d0)*.35+n*.16,7)
e,d0,a=worley((9,26),jit=.5,seed=4);m=ss(.03,.16,e);c=ramp(a*.7+n*.3,'#5d5853','#8a837a','#aca293','#c7bca6');c=mixc(c,'#231b1b',1-ss(.02,.1,e));save('slab',strokes(c,400,.14,40),m*.8+a*.3+n*.15,7)
# wood
def wood(pl,seed,cs,name):
    wx,wy=X+(noise(3,ay=.25,seed=seed)-.5)*.05,Y;i=np.floor(X*pl).astype(int)%pl;rr=np.random.default_rng(seed).random((3,pl));ph=rr[0][i]*9
    g=.5+.5*np.sin((wx*pl*5.5+noise(2.6,ay=.16,seed=seed+1)*5+ph)*2*np.pi*.8);fi=noise(1.1,ay=.06,seed=seed+2);fx=(X*pl)%1;d=np.minimum(fx,1-fx)/pl;m=ss(.0008,.006,d) if pl>1 else np.ones((S,S))
    c=ramp(g*.35+fi*.5+rr[1][i]*.25,*cs);c=mixc(c,'#1c0e0a',(1-m)*.9);ln=ss(.60,.72,fi);c=mixc(c,cs[0],ln*.5)
    for _ in range(pl):
        kx,ky=(R.integers(pl)+.5)/pl,R.random();q=np.hypot((X-kx)*3,((Y-ky+.5)%1-.5));c=mixc(c,'#2a130b',np.exp(-(q/.022)**2)*.85);g+=np.exp(-(q/.03)**2)*-.6
    save(name,strokes(c,420,.16,120,np.pi/2),m*.6+g*.13+fi*.3,6)
wood(6,11,('#4a2a19','#7b4a2b','#a56c40','#c48d58'),'planks');wood(1,15,('#3b2014','#6b3f25','#925c36'),'wood');wood(8,19,('#2e1a14','#543222','#7a4b31'),'panel')
# terracotta
d,a,b=bricks(7,7,0);i=(np.floor(Y*7)).astype(int);fx,fy=(X*7)%1,(Y*7)%1;d=np.minimum(np.minimum(fx,1-fx),np.minimum(fy,1-fy))/7+(noise(1.6)-.5)*.004;t=np.random.default_rng(2).random((7,7))[i%7,np.floor(X*7).astype(int)%7];m=ss(.002,.009,d);n=noise(2);c=ramp(t*.5+n*.5,'#8a3f28','#b9603c','#d4855a','#e0a070');c=mixc(c,'#2a1412',(1-ss(.001,.005,d))*.9);ch=ss(.68,.74,noise(1.4,lo=8));c=mixc(c,'#6b2f20',ch*.5);save('tile',strokes(c,420,.12,50),m*.8+n*.2+t*.1-ch*.15)
# cloth (neutral, tinted in the material)
def cloth(name,k,tw,fold,hi,sl):
    wx,wy=warp(X,Y,.006);u=np.sin(wx*k*2*np.pi);v=np.sin(wy*k*2*np.pi);chk=(np.floor(wx*k*2)+np.floor(wy*k*2))%2
    h=np.where(chk>0,np.abs(u),np.abs(v)) if not tw else np.abs(np.sin((wx*k+wy*k*1.0)*np.pi))*.7+np.abs(u)*.3
    sb=noise(1,ax=.05)*.5+noise(1,ay=.05)*.5;n=noise(2.8);g=.66+h*.17+(sb-.5)*sl+(n-.5)*.34;c=np.repeat(np.clip(g,0,1)[...,None],3,2)*np.array([1.,.985,.95]);save(name,strokes(c,260,.10,110,1.45),h*.28*hi+sb*.5*hi+n*fold,5)
cloth('linen',90,0,.5,1,.5);cloth('wool',52,1,.4,1.3,.45)
# striped blanket
n=noise(2.4);yy=Y*6;k=np.floor(yy)%3;f=yy%1;c=ramp(n,'#7c231f','#a83a2c','#c04a36');c=mixc(c,'#d9a441',ss(.06,.08,f)*(1-ss(.15,.17,f)));c=mixc(c,'#22406b',ss(.2,.22,f)*(1-ss(.33,.35,f)));c=mixc(c,'#efdcae',ss(.37,.385,f)*(1-ss(.41,.425,f)));zz=np.abs(((X*14)%1)*2-1);c=mixc(c,'#efdcae',(np.abs(f-.68-.07*(zz-.5))<.018)*1.);w=np.abs(np.sin(Y*160*np.pi))*.6+np.abs(np.sin(X*60*np.pi))*.4;c*=(.74+.3*w)[...,None];save('blanket',strokes(c,300,.12,60),w*.35+n*.4)
# skin, hair, fur, bark, leaves, parchment, gold, flesh
n=noise(2.2);f=noise(.5);c=np.ones((S,S,3))*(.92+(n-.5)[...,None]*.16+(f-.5)[...,None]*.07)*np.array([1,.985,.97]);save('skin',c,f*.18+n*.25,3)
h=noise(1.2,ay=.035);h2=noise(.7,ay=.02);g=.34+ss(.25,.8,h)*.62+(h2-.5)*.45;save('hair',np.repeat(np.clip(g,0,1)[...,None],3,2),h*.9+h2*.5,8)
h=noise(.8,ay=.18,lo=8);g=.4+ss(.25,.8,h)*.65;save('fur',np.repeat(np.clip(g,0,1)[...,None],3,2)*np.array([1,.96,.9]),h*1.1,8)
rd=1-np.abs(noise(1.8,ay=.3)-.5)*5;c=ramp(ss(0,1,rd),'#2c1c16','#5d4534','#8d725a');save('bark',strokes(c,400,.2,70,1.5),rd*.7,8)
e,d0,a=worley((30,30),jit=1,seed=8);c=ramp(a*.8+(1-d0)*.25,'#2f4426','#5d7838','#8ca252','#b6bf74');c=mixc(c,'#152010',1-ss(.02,.2,e));save('leaf',c,(1-d0)*.9+a*.5,8)
n=noise(2.5);f=noise(1);c=ramp(n*.7+f*.3,'#b98f54','#dfc48c','#f2e2b4');save('paper',strokes(c,300,.1,40),n*.3+f*.15)
n=noise(1.6);f=noise(1,ax=.1);c=ramp(n*.5+f*.5,'#a86a1e','#e0a63c','#ffdf86');save('gold',c,n*.3+f*.25,4)
v=np.abs(noise(2.4)-.5);v2=np.abs(noise(2.1,lo=4)-.5);ve=(1-ss(0,.022,v))*.9+(1-ss(0,.012,v2))*.6;n=noise(2);c=ramp(n,'#9c4a55','#cf7468','#eda58c');c=mixc(c,'#7a1f3c',np.clip(ve,0,1)*.7);save('flesh',c,n*.6+ve*.35,6)
n=noise(1.9);c=ramp(n,'#5b3a22','#8a5e34','#a87a46');save('soil',strokes(c,700,.25,18),n*.8+noise(.8)*.4,7)
print('ok')
