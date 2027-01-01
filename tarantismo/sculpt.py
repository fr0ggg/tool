# Sculpts characters with signed distance fields -> skinned meshes in models/*.bin.  python3 sculpt.py [names]
import numpy as np,os,sys,json
from skimage.measure import marching_cubes
os.makedirs('models',exist_ok=True)
L=lambda *a:np.array(a,float)
ln=lambda v:np.sqrt((v*v).sum(-1))
clip=np.clip
sm=lambda a,b,x:(lambda t:t*t*(3-2*t))(clip((x-a)/(b-a),0,1))
def U(a,b,k=.0):  # smooth union
    if k==0:return np.minimum(a,b)
    h=clip(.5+.5*(b-a)/k,0,1);return b*(1-h)+a*h-k*h*(1-h)
def S(a,b,k=.0):return -U(-a,b,k)     # a minus b
def I(a,b,k=.0):return -U(-a,-b,k)
def ell(p,c,r):
    q=(p-L(*c));r=L(*r);k0=ln(q/r);k1=ln(q/(r*r))+1e-9;return k0*(k0-1)/k1
def cap(p,a,b,r0,r1=None):
    a,b=L(*a),L(*b);r1=r0 if r1 is None else r1;d=b-a;h=clip(((p-a)@d)/(d@d),0,1);return ln(p-a-h[...,None]*d)-(r0+(r1-r0)*h)
def ab(p):q=p.copy();q[...,0]=np.abs(q[...,0]);return q
def rot(p,ax,a,c=(0,0,0)):
    q=p-L(*c);i,j=[(1,2),(2,0),(0,1)][ax];o=q.copy();s,k=np.sin(a),np.cos(a);o[...,i]=q[...,i]*k+q[...,j]*s;o[...,j]=-q[...,i]*s+q[...,j]*k;return o
def polygon(f,lo,hi,h,chunk=48):
    ax=[np.arange(lo[i],hi[i]+h,h) for i in range(3)];D=np.empty([len(a) for a in ax],np.float32)
    for i in range(0,len(ax[0]),chunk):D[i:i+chunk]=f(np.stack(np.meshgrid(ax[0][i:i+chunk],ax[1],ax[2],indexing='ij'),-1))
    v,t,_,_=marching_cubes(D,0,spacing=(h,)*3);v=v+L(*lo);e=h*.5;n=np.stack([f(v+L(*(e*(k==i) for k in range(3))))-f(v-L(*(e*(k==i) for k in range(3)))) for i in range(3)],-1);n/=ln(n)[:,None]+1e-9
    fn=np.cross(v[t[:,1]]-v[t[:,0]],v[t[:,2]]-v[t[:,0]])
    if (fn*n[t[:,0]]).sum()<0:t=t[:,::-1]
    return v,n,t
man={}
def save(name,v,n,t,uv,bi=None,bw=None,col=None):
    # split uv seam
    if uv is not None and np.ndim(uv)==2 and uv.shape[1]==3: # third = period
        per=uv[:,2];u=uv[:,0].copy();T=u[t];bad=(T.max(1)-T.min(1))>per[t[:,0]]*.5;mid=per[t[:,0]]*0;nt=t.copy();extra={};src=[]
        for k in np.where(bad)[0]:
            for j in range(3):
                i=t[k,j]
                if u[i]<0:
                    if i not in extra:extra[i]=len(v)+len(src);src.append(i)
                    nt[k,j]=extra[i]
        src=np.array(src,int);uv2=np.concatenate([uv,uv[src]]);uv2[len(v):,0]+=per[src];v=np.concatenate([v,v[src]]);n=np.concatenate([n,n[src]]);t=nt;uv=uv2[:,:2]
        if bi is not None:bi=np.concatenate([bi,bi[src]]);bw=np.concatenate([bw,bw[src]])
        if col is not None:col=np.concatenate([col,col[src]])
    m={'n':len(v),'t':len(t)};b=[v.astype('<f4').tobytes(),n.astype('<f4').tobytes(),uv.astype('<f4').tobytes()]
    if bi is not None:m['skin']=1;b+=[bi.astype('<f4').tobytes(),bw.astype('<f4').tobytes()]
    if col is not None:m['col']=1;b+=[col.astype('<f4').tobytes()]
    b.append(t.astype('<u4').tobytes());open(f'models/{name}.bin','wb').write(b''.join(b));man[name]=m;print(name,m,flush=True)
# ---------- heads (head units: chin y=-1.14, crown y=1.17, eyes at (+-.31,.05))
HEADS={'woman':dict(jaw=-.035,nose=.80,brow=-.4,cheek=.95,lips=1.12,chin=.80,thin=0,age=0,hol=.0),'man':dict(jaw=.10,nose=1.12,brow=1.,cheek=.9,lips=.9,chin=1.12,thin=0,age=.2),'old':dict(jaw=.03,nose=1.25,brow=1.,cheek=1.15,lips=.7,chin=1.1,thin=.07,age=1),'doctor':dict(jaw=-.02,nose=1.2,brow=.8,cheek=1.1,lips=.85,chin=1.05,thin=.06,age=.35)}
def headf(P,neck=True):
    q0=P
    def f(p):
        a=ab(p);d=ell(p,(0,.36,-.14),(.80,.82,.94));w=.60+P['jaw']*.7-P['thin']*.6
        d=U(d,ell(p,(0,-.22,.20),(w,.80,.66)),.22)
        d=U(d,cap(a,(w*.72,-.55,.02),(.10,-.93,.50),.14,.15),.26)                      # jaw line
        d=U(d,ell(p,(0,-.95*(1+.03*(P['chin']-1)),.55),(.19*P['chin'],.18*P['chin'],.17)),.16)  # chin
        d=U(d,ell(a,(.41,-.20,.55),(.17,.14,.15)),.20*P['cheek'])                       # cheekbone
        d=S(d,ell(a,(.47+.05*(1-P.get('hol',1)),-.58,.66+.07*(1-P.get('hol',1))),(.15,.22,.12)),.16+P['thin'])                        # hollow under cheek
        d=U(d,cap(a,(.14,.30,.80),(.50,.27,.62),.055+.022*P['brow'],.04),.13)           # brow
        d=S(d,ell(a,(.31,.05,.93),(.215,.145,.17)),.10)                                 # socket
        N=P['nose'];d=U(d,cap(p,(0,.20,.80),(0,-.20,.93+.11*N),.055,.075),.09)
        d=U(d,ell(p,(0,-.245,.95+.12*N),(.088*N**.5,.078,.095)),.06);d=U(d,ell(a,(.098,-.275,.90+.06*N),(.058,.058,.085)),.045)
        d=S(d,ell(a,(.05,-.325,.95+.085*N),(.026,.03,.045)),.02)
        d=U(d,ell(p,(0,-.56,.74),(.33,.20,.17)),.12)                                    # muzzle
        d=S(d,cap(p,(0,-.35,.99),(0,-.45,.965),.022),.035)                              # philtrum
        k=P['lips'];bow=.02*np.cos(clip(a[...,0]/.12,0,3))
        z_=.885-.55*a[...,0]**2
        d=U(d,cap(np.stack([a[...,0],p[...,1]+.52-bow*.8+.05*a[...,0],p[...,2]-z_],-1),(0,0,0),(.20,0,0),.036*k,.008),.03)
        d=U(d,cap(np.stack([a[...,0],p[...,1]+.632,p[...,2]-z_+.012],-1),(0,0,0),(.17,0,0),.047*k,.010),.03)
        sl=np.maximum(np.abs(p[...,1]+.570+.05*a[...,0]**2*2)-.012,np.maximum(a[...,0]-.225,.45-p[...,2]));d=S(d,sl,.006)
        d=S(d,ell(p,(0,-.58,.60),(.20,.10,.17)),.01)                                     # mouth cavity
        e=rot(a,1,-.35,(.745,-.06,-.10));e=rot(e,0,.12);ear=ell(e,(0,0,0),(.05,.215,.135));ear=S(ear,ell(e,(.055,.02,.01),(.045,.145,.085)),.02);ear=U(ear,ell(e,(.01,-.17,.02),(.045,.065,.055)),.03);ear=U(ear,ell(e,(.015,-.01,.085),(.03,.05,.03)),.02);d=U(d,ear,.05)
        nr=.335+P['jaw']*.9-.01*(P is HEADS['woman']);d=U(d,cap(p,(0,-.55,-.20),(0,-2.05,-.16),nr,nr*1.04),.16)
        d=U(d,cap(a,(.50,-.45,-.22),(.07,-1.72,.17),.055-.03*(1-P.get('hol',1)),.05-.03*(1-P.get('hol',1))),.14)                       # neck tendons
        if P['jaw']>.02 or P['thin']:d=U(d,ell(p,(0,-1.38,.20),(.07,.10,.07)),.09)
        if P['age']>.5:
            for s,y in((1,.48),(1,.58),(1,.68)):d=d+.010*np.exp(-((p[...,1]-y-.03*np.cos(p[...,0]*7))/.018)**2)*(p[...,2]>.3)*sm(.5,.3,a[...,0])
            d=S(d,cap(a,(.14,-.28,1.0),(.31,-.56,.84),.010),.05)
        return d
    return f
def heads():
    for n,P in HEADS.items():
        f=headf(P)
        for l,h in(('',.021),('_lo',.038)):
            v,nn,t=polygon(f,(-1,-2.2,-1.2),(1,1.3,1.35),h);uv=np.stack([v[:,0]/2.4+.5,(v[:,1]+2.1)/3.4],-1);save('head_'+n+l,v,nn,t,uv)
def kerchief(tail):
    def f(p):
        a=ab(p);ph=np.arctan2(p[...,0],-p[...,2]);r=.018*np.sin(ph*9+p[...,1]*5)*sm(.9,-.2,p[...,1])+.012*np.sin(ph*17-p[...,1]*9);o=ell(p,(0,.36,-.15),(.915,.915,1.05))-r
        q=((p[...,1]-.72)*.80-(p[...,2]-.70)*.60);sh=I(np.maximum(o,-(o+.085)),-q,.03)
        d=sh;band=np.sqrt(np.maximum(np.abs(o+.02)-.01,0)**2+(q-.035)**2)-.055;d=U(d,band,.03)
        k=U(ell(p,(0,-.42,-1.02),(.15,.12,.12)),U(cap(a,(.05,-.45,-1.04),(.24,-1.0,-1.02),.04,.12),cap(a,(.02,-.5,-1.02),(.1,-1.25,-1.),.04,.10),.04),.04);return U(d,k,.05) if tail else U(d,U(cap(p,(0,-.1,-.75),(0,-1.35,-.72),.52,.66)+.02*np.sin(ph*10),9,0),.18)
    def g(p):
        d=f(p)
        return d if tail else S(d,U(headf(HEADS['woman'])(p)-.05,cap(p,(0,-.3,.1),(0,-2,.2),.62,.75),.05),.03)
    return g
def scarves():
    for n,t_ in(('kerchief',1),('veil',0)):
        v,nn,t=polygon(kerchief(t_),(-1.15,-1.75,-1.5),(1.15,1.45,1.1),.034);a=np.arctan2(v[:,0],v[:,2]);save(n,v,nn,t,np.stack([a*.8,v[:,1],np.full(len(v),TAU*.8)],-1))
TAU=2*np.pi
# ---------- hand: wrist at 0, fingers +x, palm -y, thumb +z. 16 bones: palm, then 3 per finger (thumb,index..pinky)
FB=[[(.020,-.004,.022),(.048,-.010,.050),(.075,-.012,.066),(.098,-.011,.076)]]+[[(x,.002-.002*abs(i-1.3),z),(x+l*.45,.001,z*1.16),(x+l*.74,-.002,z*1.25),(x+l,-.005,z*1.3)] for i,(x,z,l) in enumerate([(.086,.029,.072),(.090,.0095,.081),(.087,-.0105,.075),(.080,-.029,.058)])]
FR=[(.0125,.0105,.0098,.0082)]+[(.0098*k,.0088*k,.0080*k,.0066*k) for k in(1,1.03,.98,.86)]
def handf(p):
    a=p.copy();a[...,1]*=1.25
    d=cap(a,(-.085,0,0),(.0,0,0),.0265,.0245);q=p-L(.046,0,-.001);e=np.maximum(np.abs(q)-L(.038,.0045,.0285),0);d=U(d,ln(e)-.0095,.018)
    d=U(d,cap(p,(.018,-.006,.020),(.050,-.010,.040),.0155,.012),.014);d=U(d,ell(p,(.035,-.008,-.026),(.030,.011,.012)),.014)
    for j in range(1,5):x=FB[j][0];d=U(d,ell(p,(x[0]-.002,.0085,x[2]),(.009,.0048,.0066)),.007)
    for j in range(1,5):d=U(d,cap(p,(.02,.0095,FB[j][0][2]*.5),(FB[j][0][0]-.01,.0108,FB[j][0][2]*.95),.0018,.0022),.006) # tendons
    F=None
    for b,r in zip(FB,FR):
        k=U(U(cap(p,b[0],b[1],r[0],r[1]),cap(p,b[1],b[2],r[1]*1.03,r[2]),.003),cap(p,b[2],b[3],r[2]*1.02,r[3]),.003)
        for m in(1,2):k=U(k,ell(p,(b[m][0],b[m][1]+r[m]*.72,b[m][2]),(.006,.0032,.0056)),.004)
        t,u=L(*b[3]),L(*b[3])-L(*b[2]);u/=ln(u);c=t+u*.0005+L(0,r[3]*.78,0);k=U(k,ell(p,c,(.0082,.0022,r[3]*.80)),.0008)
        F=k if F is None else np.minimum(F,k)
    return U(d,F,.0075)
def handskin(v):
    n=len(v);D=np.stack([np.minimum.reduce([cap(v,b[i],b[i+1],r[i],r[i+1]) for i in range(3)]) for b,r in zip(FB,FR)],1);f=D.argmin(1);W=np.zeros((n,17));nail=np.zeros(n);kn=np.zeros(n)
    for j in range(5):
        b=[L(*q) for q in FB[j]];m=f==j;u=np.zeros(n);x=np.zeros((n,4))
        for i in range(3):
            d=b[i+1]-b[i];l=ln(d);h=((v-b[i])@d)/l;x[:,i]=h
            x[:,3]=l if i==2 else x[:,3]
        w=.009 if j else .011
        s0=sm(-w,w*.9,x[:,0]);s1=sm(-w*.6,w*.6,x[:,1]);s2=sm(-w*.5,w*.5,x[:,2]);near=sm(.016,.002,D[:,j]) if j==0 else 1
        W[m,0]=(1-s0*near)[m] if j==0 else (1-s0)[m];k=1-W[:,0];W[m,1+3*j]=(k*(1-s1))[m];W[m,2+3*j]=(k*s1*(1-s2))[m];W[m,3+3*j]=(k*s1*s2)[m]
        t,u_=b[3],(b[3]-b[2]);u_=u_/ln(u_);c=t+u_*.0005+L(0,FR[j][3]*.78,0);q=(v-c)/L(.0086,.0032,FR[j][3]*.84);nail=np.maximum(nail,sm(1.25,1.0,ln(q)))
        for i in(0,1,2):kn=np.maximum(kn,np.exp(-(ln(v-b[i]-L(0,FR[j][i],0))/.006)**2))
    fo=sm(.008,-.022,v[:,0]);W*=(1-fo)[:,None];W[:,16]=fo
    o=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,o,1);w/=w.sum(1,keepdims=True)
    red=.5*sm(.07,.17,v[:,0]);col=1-np.outer(kn*.35+red*.25,[.12,.42,.40]);col=col*(1-nail[:,None])+nail[:,None]*L(1.18,1.02,.98);return o,w,col
def hands():
    for l,h in(('',.0014),('_lo',.0034)):
        v,n,t=polygon(handf,(-.095,-.045,-.06),(.19,.035,.10),h);bi,bw,c=handskin(v);save('hand'+l,v,n,t,np.stack([v[:,0]*6,v[:,2]*6+v[:,1]*4],-1),bi,bw,c)
# ---------- clothed bodies. rest: arm straight, 15deg below horizontal
SH,AD,UA,FA=L(.168,1.40,-.005),L(np.cos(.26),-np.sin(.26),0),.262,.245
J=dict(SH=SH.tolist(),AD=AD.tolist(),UA=UA,FA=FA)
def armc(p):   # axial coord, radial distance, angle
    a=ab(p)-SH;x=a@AD;up=L(np.sin(.26),np.cos(.26),0);y=a@up;z=a[...,2];return x,y,z
def sleeve(p,prof,fold=1.,cuff=None):
    x,y,z=armc(p);a=np.arctan2(y,z);r=np.interp(x,prof[0],prof[1]);el=np.exp(-((x-UA)/.06)**2)
    f=(.0035*np.sin(x*95+2.2*np.sin(a*2+x*9))*(.5+el*.9)+.0045*np.sin(a*7+x*16)*sm(.02,.1,x)*sm(.5,.35,x)+.003*np.sin(a*13-x*22))*fold
    d=np.sqrt((y*1.02+.004*el)**2+z*z)-r-f;e=UA+FA-.012;return np.maximum(d*.8,np.maximum(x-e,-x-.03))
def torso(p,g,o=0.):
    a=ab(p);w=1. if g=='f' else 1.1
    d=ell(p,(0,1.245,-.004),(.150*w+o,.20+o,.108*w+o));d=U(d,ell(p,(0,.965,0),((.172 if g=='f' else .158)+o,.13+o,.125+o)),.11)
    d=U(d,cap(a,(0,1.395,-.01),(.145*w,1.392,-.006),.060+o),.07);d=U(d,cap(a,(0,1.49,-.016),(.11,1.405,-.014),.038+o),.05)
    if g=='f':d=U(d,ell(a,(.066,1.225,.082),(.066+o,.064+o,.056+o)),.045)
    else:d=U(d,ell(a,(.07,1.27,.085),(.08+o,.06+o,.035+o)),.06)
    return d
neck=lambda p,r,y:cap(p,(0,y,.012),(0,y+.5,.05),r,r*1.5)
def skinw(v):  # bones: 0 hips 1 spine 2 chest 3 neck 4..7 clav,uarm,fore,hand (+x) 8..11 (-x) 12 thigh 13 shin 14 foot (+x) 15..17
    n=len(v);W=np.zeros((n,18));x,y,z=armc(v);s=(v[:,0]<0);yy=v[:,1]
    arm=sm(-.045,.075,x+.25*clip(-y-.05,0,.2)*-1)*sm(1.10,1.24,yy+np.maximum(0,np.abs(v[:,0])-.2)*9);cl=sm(.05,.15,np.abs(v[:,0]))*sm(1.24,1.38,yy)*.75
    el=sm(UA-.045,UA+.045,x);hd=sm(UA+FA-.02,UA+FA+.03,x)
    leg=sm(.93,.80,yy)*sm(.0,.03,np.abs(v[:,0]));kn=sm(.55,.45,yy);ft=sm(.12,.07,yy)
    sp=sm(.98,1.08,yy);ch=sm(1.10,1.24,yy);b=1-arm
    W[:,2]=b*ch*(1-cl);W[:,1]=b*sp*(1-ch);W[:,0]=b*(1-sp)*(1-leg);R=np.arange(n);o=np.where(s,8,4);W[R,o]+=b*ch*cl;W[R,o+1]+=arm*(1-el);W[R,o+2]+=arm*el*(1-hd);W[R,o+3]+=arm*el*hd;q=np.where(s,15,12);W[R,q]+=b*(1-sp)*leg*(1-kn);W[R,q+1]+=b*(1-sp)*leg*kn*(1-ft);W[R,q+2]+=b*(1-sp)*leg*kn*ft
    o=np.argsort(-W,1)[:,:4];w=np.take_along_axis(W,o,1);return o,w/w.sum(1,keepdims=True)
def buv(v):
    x,y,z=armc(v);arm=(x>.01)&(v[:,1]>1.1);leg=v[:,1]<.96;a=np.where(arm,np.arctan2(z,-y),np.where(leg,np.arctan2(v[:,0]-np.sign(v[:,0])*.088,v[:,2]),np.arctan2(v[:,0],v[:,2])));r=np.where(arm,.07,np.where(leg,.09,.15));h=np.where(arm,x,v[:,1]);return np.stack([a*r,h,TAU*r],-1)
def part(name,f,lo,hi,h,lod=1.55):
    for l,k in(('',1),('_lo',lod)):
        v,n,t=polygon(f,lo,hi,h*k);bi,bw=skinw(v);save(name+l,v,n,t,buv(v),bi,bw)
PF=([-.03,.02,.09,.17,.24,.30,.38,.455,.475,.487,.5],[.050,.062,.072,.068,.057,.056,.052,.043,.034,.043,.047])
PM=([-.03,.02,.10,.2,.27,.36,.45,.475,.488,.5],[.060,.068,.070,.066,.062,.062,.060,.044,.040,.040])
PD=([-.03,.02,.07,.13,.2,.3,.4,.5],[.072,.086,.086,.062,.056,.052,.045,.040])
def blouse(g,pr):
    def f(p):
        an=np.arctan2(p[...,0],p[...,2]);d=torso(p,g,.004)+.0035*np.sin(an*26)*sm(1.22,1.36,p[...,1])*(1. if g=='f' else .4);d=U(d,sleeve(p,pr),.03);yn=1.385 if g=='f' else 1.415;n=neck(p,.082 if g=='f' else .066,yn-.02);d=S(d,n,.008)
        ring=ln(np.stack([ln(p[...,[0,2]]-L(0,.014))-(.092 if g=='f' else .072),(p[...,1]-yn-.012-(-.25 if g=='f' else -.15)*p[...,2])*.8],-1))-.010-.003*np.sin(an*30);d=U(d,ring,.01)
        if g=='m':
            a=ab(p);fl=np.maximum(np.abs((p[...,1]-1.435)+.55*(ln(p[...,[0,2]])-.08)*1.-.01)-.006,np.maximum(ln(p[...,[0,2]])-.135+.05*(p[...,2]<0),np.maximum(.07-ln(p[...,[0,2]]),.022+.25*(1.45-p[...,1])-np.where(p[...,2]>0,a[...,0],1))));d=U(d,fl,.008) # collar
            d=S(d,cap(p,(0,1.45,.11),(0,1.30,.16),.03,.008),.01)
        return np.maximum(d,1.0-p[...,1])
    return f
def bodice(g,lo=.985):
    def f(p):
        a=ab(p);an=np.arctan2(p[...,0],p[...,2]);o=torso(p,g,.014);o=o+.0015*np.cos(an*34)
        top=p[...,1]-(1.262+.9*clip(a[...,0]-.055,0,.05)+.12*clip(-p[...,2],0,.1)) if g=='f' else p[...,1]-1.46
        d=np.maximum(np.maximum(o,-(o+.012)),np.maximum(top,lo-p[...,1]-.35*clip(.04-a[...,0],0,.04)*(g=='f')*(p[...,2]>0)))
        if g=='f':st=np.maximum(np.maximum(np.maximum(o,-(o+.012)),np.abs(a[...,0]-.088+.1*(p[...,1]-1.25))-.019),1.2-p[...,1]);d=np.minimum(d,np.maximum(st,p[...,1]-1.5))
        x,_,_=armc(p);d=np.maximum(d,x+.012)
        if g=='m':d=np.maximum(d,-(np.where(p[...,2]>0,a[...,0],1)-(.030+.17*clip(p[...,1]-1.06,0,.4))));d=S(d,neck(p,.088,1.40),.01)
        e=np.abs(d)  # piping
        return d-.003
    return f
def doublet(p):
    an=np.arctan2(p[...,0],p[...,2]);d=torso(p,'m',.016);d=d+.0022*np.cos(an*22)*sm(1.0,1.1,p[...,1])*sm(1.4,1.3,p[...,1]);d=U(d,sleeve(p,PD,.6),.03)
    a=ab(p);pp=np.maximum(np.abs(p[...,0])-.013,-p[...,2]);d=np.minimum(d,np.maximum(torso(p,'m',.021),pp)) 
    sk=np.maximum(np.maximum(ell(p,(0,.94,0),(.215,.16,.17)),p[...,1]-1.02),.86-p[...,1]);d=U(d,sk,.02);d=S(d,neck(p,.062,1.43),.01);return np.maximum(d,.865-p[...,1])
def cuffs(p):x,y,z=armc(p);a=np.arctan2(y,z);r=np.sqrt(y*y+z*z);R0=np.interp(x,[.43,.5,.515],[.052,.046,.056])+.003*np.sin(a*16);return np.maximum(np.abs(r-R0)-.0035,np.maximum(.44-x,x-.512))
def legs(g):
    def f(p):
        a=ab(p);an=np.arctan2(a[...,0]-.09,p[...,2]);t=p[...,1]
        if g=='m':r=np.interp(t,[.40,.455,.47,.56,.75,.95],[.05,.056,.062,.092,.108,.10]);g1=lambda s:ln(np.stack([p[...,0]-s*.088,p[...,2]],-1))-r-.005*np.sin(an*9+t*12)*sm(.46,.55,t)*sm(.0,.06,a[...,0]);d=U(g1(1),g1(-1),.035);d=np.maximum(d*.8,np.maximum(t-1.0,.435-t));d=U(d,torso(p,'m',.006),.05);return np.maximum(d,t-1.03)
        r=np.interp(t,[.06,.10,.2,.33,.43,.5,.62,.9],[.034,.034,.045,.058,.050,.054,.066,.08]);d=ln(np.stack([a[...,0]-.088,p[...,2]+.012*np.exp(-((t-.33)/.1)**2)],-1))-r;return np.maximum(d*.85,np.maximum(t-.9,.05-t))
    return f
def shoe(p): # ankle at origin height .08, toe +z
    q=p;d=cap(q,(0,-.040,-.03),(0,-.048,.10),.035,.031);d=U(d,ell(q,(0,-.052,.120),(.038,.025,.050)),.03);d=U(d,cap(q,(0,0,-.022),(0,-.02,-.02),.037,.04),.03);d=S(d,cap(q,(0,.005,-.015),(0,.1,-.015),.032,.04),.008)
    d=np.maximum(d,-.070-q[...,1]);w=np.sqrt((q[...,0]/.046)**2+((q[...,2]-.043)/.138)**2);sole=U(np.maximum((w-1)*.04,np.abs(q[...,1]+.071)-.007),0*w+9);hl=np.maximum(np.maximum(np.abs(q[...,0])-.030,np.abs(q[...,2]+.058)-.026),np.abs(q[...,1]+.076)-.010);return np.minimum(d,np.minimum(sole,hl))
def bodies():
    lo,hi=(-.72,.95,-.2),(.72,1.52,.24)
    part('blouse_f',blouse('f',PF),lo,hi,.0068);part('shirt_m',blouse('m',PM),lo,hi,.0068);part('bodice_f',bodice('f'),(-.25,.9,-.22),(.25,1.5,.24),.0052);part('vest_m',bodice('m',.93),(-.28,.88,-.22),(.28,1.52,.24),.0055)
    part('doublet',doublet,(-.72,.82,-.24),(.72,1.52,.26),.0068);part('cuffs',cuffs,(-.72,1.2,-.1),(.72,1.45,.1),.0036);part('breeches',legs('m'),(-.26,.4,-.2),(.26,1.05,.2),.0075);part('stockings',legs('f'),(-.18,.04,-.1),(.18,.92,.1),.0065)
    v,n,t=polygon(shoe,(-.06,-.1,-.11),(.06,.06,.2),.0042);save('shoe',v,n,t,np.stack([v[:,0]*3,v[:,2]*3],-1))
if os.path.exists('models/index.json'):man=json.load(open('models/index.json'))['m']
for n,f in(('heads',heads),('scarves',scarves),('hands',hands),('bodies',bodies)):
    if len(sys.argv)<2 or n in sys.argv[1:]:f()
json.dump({'m':man,'J':J,'FB':FB},open('models/index.json','w'))
