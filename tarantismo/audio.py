# python3 audio.py music.wav(44.1k stereo) out.wav — re-cuts the track to the scene grid and adds synthesized SFX
import sys,wave,numpy as np
sr=44100;w=wave.open(sys.argv[1]);x=np.frombuffer(w.readframes(-1),np.int16).reshape(-1,2)/32768.
bt=60/134.05;T=lambda k:.4053+k*bt;S=lambda t:int(round(t*sr));N=S(60)
def cut(a,b,f=.012):
    y=x[S(a-f):S(b)].copy();n=S(f);r=np.linspace(0,1,n)[:,None];y[:n]*=r;tail=x[S(b):S(b+f)]*0;y[-n:]*=r[::-1];return y
out=np.zeros((N+sr*3,2));st=T(20)-4.48;f=.012
def put(y,t):
    i=S(t);j=max(0,-i);i=max(0,i);out[i:i+len(y)-j]+=y[j:][:len(out)-i]
put(x[S(st):S(T(68))]*np.minimum(1,np.arange(S(T(68))-S(st))[::-1]/S(f))[:,None],0)
put(cut(T(52),min(59.9,len(x)/sr-.01)),T(68)-st-f)
B=lambda n:4.48+n*4*bt;r=np.random.default_rng(1)
env=lambda n,a,d:np.minimum(1,np.arange(n)/sr/a)*np.exp(-np.arange(n)/sr/d)
def whoosh(t,d=.6,g=.3):
    n=S(d);z=r.standard_normal(n);u=np.linspace(0,1,n);o=np.zeros(n);l=b=0.
    fc=300+3200*np.sin(u*np.pi)**2
    for i in range(n):
        k=2*np.sin(np.pi*fc[i]/sr);h=z[i]-l-.5*b;b+=k*h;l+=k*b;o[i]=b
    o*=np.sin(u*np.pi)**2*g;put(np.stack([o*(1-u*.7),o*(.3+u*.7)],1),t)
def boom(t,g=.5,f0=95):
    n=S(1.1);q=np.arange(n)/sr;o=np.sin(2*np.pi*(38*q+(f0-38)*.07*(1-np.exp(-q/.07))))*env(n,.003,.32)*g;put(np.stack([o,o],1),t)
def sting(t,g=.13):
    n=S(.7);q=np.arange(n)/sr;o=sum(np.sin(2*np.pi*f*q*(1-.05*q)) for f in(622,659,933,988))*env(n,.002,.18)*g;put(np.stack([o,o],1),t)
whoosh(4.1,.5,.25);boom(4.48,.55);whoosh(B(2)-.35,.7,.4);whoosh(B(14)-.3,.6,.35)
boom(4.03,.35);sting(B(5)+2*bt);boom(B(5)+2*bt,.45);boom(B(7)+.85,.4,70);boom(B(19)+.1,.3);boom(B(19)+.1+2*bt,.3);sting(B(19)+.9,.08)
for n in(4,6,8,10,17,24,26):whoosh(B(n)-.14,.3,.13)
for c in np.arange(B(20)+.6,B(22)-.5,.62):   # crickets over the silence
    for p in range(3):
        n=S(.045);q=np.arange(n)/sr;o=np.sin(2*np.pi*4350*q)*np.sin(np.pi*np.arange(n)/n)*(.5+.5*np.sin(2*np.pi*90*q))*.075;put(np.stack([o*.5,o],1),c+p*.06)
out=out[:N];n=S(.5);out[-n:]*=np.linspace(1,0,n)[:,None];out[:S(.02)]*=np.linspace(0,1,S(.02))[:,None]
out=np.tanh(out*1.25)*.94
o=wave.open(sys.argv[2],'wb');o.setnchannels(2);o.setsampwidth(2);o.setframerate(sr);o.writeframes((out*32767).astype(np.int16).tobytes())
