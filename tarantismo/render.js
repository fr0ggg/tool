// node render.js out.mp4|dir fps t0 t1   — renders frames headless and pipes to ffmpeg
const {chromium}=require('playwright'),http=require('http'),fs=require('fs'),path=require('path'),{spawn}=require('child_process');
const D=__dirname,N=process.env.NM||path.join(D,'node_modules');const a=process.argv.slice(2);
const srv=http.createServer((q,r)=>{const u=q.url.split('?')[0],f=u.startsWith('/three/')?N+'/three/build/'+u.slice(7):u.startsWith('/fonts/')?N+'/@fontsource/cinzel/files/'+u.slice(7):D+u;fs.readFile(f,(e,b)=>{r.writeHead(e?404:200,{'content-type':{'.js':'text/javascript','.html':'text/html'}[path.extname(f)]||'application/octet-stream'});r.end(b)})}).listen(0,async()=>{
 const b=await chromium.launch({args:['--enable-unsafe-swiftshader']}),p=await b.newPage();p.on('pageerror',e=>{console.log('ERR',e.message,e.stack);process.exit(1)});p.on('console',m=>/error/i.test(m.type())&&console.log(m.text()));
 await p.goto(`http://localhost:${srv.address().port}/render.html`);await p.waitForFunction(()=>document.title=='ok',null,{timeout:60000});
 if(a[0]=='stills'){for(const t of a.slice(2)){const s=Date.now();try{const d=await p.evaluate(t=>grab(t),+t);fs.writeFileSync(`${a[1]}/${(+t).toFixed(2).padStart(5,'0')}.jpg`,Buffer.from(d.split(',')[1],'base64'))}catch(e){console.log(t,e.message.slice(0,500))}console.log(t,Date.now()-s,'ms')}}
 else{const[out,fps,f0,f1]=[a[0],+a[1],+a[2],+a[3]];const ff=spawn('ffmpeg',['-v','error','-y','-f','image2pipe','-c:v','mjpeg','-r',fps,'-i','-','-c:v','libx264','-preset','veryfast','-crf','14','-pix_fmt','yuv420p','-threads','1',out],{stdio:['pipe','inherit','inherit']});
  for(let f=f0;f<f1;f++){const d=await p.evaluate(t=>grab(t),f/fps);if(!ff.stdin.write(Buffer.from(d.split(',')[1],'base64')))await new Promise(r=>ff.stdin.once('drain',r));if(f%60==0)console.log(f)}ff.stdin.end();await new Promise(r=>ff.on('close',r))}
 await b.close();srv.close()});
