#!/usr/bin/env bash
set -euo pipefail

run() { /usr/bin/time -p "$@"; }
SCRIPT_PATH="${BASH_SOURCE[0]}"
[[ "$SCRIPT_PATH" == */* ]] || SCRIPT_PATH="./$SCRIPT_PATH"
PROJECT_DIR="$(cd "$(run dirname -- "$SCRIPT_PATH")" && pwd -P)"
BUILD_DIR="$PROJECT_DIR/dist"
PORT="${PORT:-3000}"
DEPLOYMENT_JSON="/home/runner/work/_temp/omgithub-web/deployment-output.json"
export PROJECT_DIR BUILD_DIR PORT

cd "$PROJECT_DIR"

if [[ -f "$PROJECT_DIR/package.json" ]]; then
  if [[ ! -d "$PROJECT_DIR/node_modules" ]]; then
    if [[ -f "$PROJECT_DIR/package-lock.json" ]]; then
      run npm ci --no-audit --no-fund
    else
      run npm install --no-audit --no-fund
    fi
  fi
  if run node -e 'process.exit(require(process.argv[1]).scripts?.build ? 0 : 1)' "$PROJECT_DIR/package.json"; then
    run npm run build
  fi
  if [[ -f "$BUILD_DIR/index.html" ]]; then
    :
  elif [[ -f "$PROJECT_DIR/build/index.html" ]]; then
    BUILD_DIR="$PROJECT_DIR/build"
  elif [[ -f "$PROJECT_DIR/index.html" ]]; then
    run mkdir -p "$BUILD_DIR"
    run bash -c 'tar -C "$1" --exclude=./.git --exclude=./node_modules --exclude=./dist --exclude=./.agents -cf - . | tar -C "$2" -xf -' _ "$PROJECT_DIR" "$BUILD_DIR"
  else
    echo 'Build did not produce a static index.html in dist/, build/, or the project root.' >&2
    exit 1
  fi
elif [[ -f "$PROJECT_DIR/index.html" ]]; then
  run mkdir -p "$BUILD_DIR"
  run bash -c 'tar -C "$1" --exclude=./.git --exclude=./node_modules --exclude=./dist --exclude=./.agents -cf - . | tar -C "$2" -xf -' _ "$PROJECT_DIR" "$BUILD_DIR"
else
  # This repository has no app source yet; provide a small built-in playable fallback
  # so the static preview and its deployment metadata remain usable on a fresh checkout.
  run mkdir -p "$BUILD_DIR"
  run tee "$BUILD_DIR/index.html" >/dev/null <<'HTML'
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,viewport-fit=cover"><meta name="theme-color" content="#101510"><title>Nightwatch — Monster Defense</title><style>
:root{color-scheme:dark;--bg:#101510;--panel:#1a211a;--line:#354437;--lime:#b6ee70;--muted:#9ba895}*{box-sizing:border-box}body{margin:0;background:radial-gradient(ellipse at 50% -20%,#2d432a,#101510 58%);color:#eff5e8;font:15px/1.45 system-ui,sans-serif;min-height:100vh}.wrap{max-width:1120px;margin:auto;padding:20px clamp(12px,3vw,34px) 28px}.top{display:flex;align-items:center;justify-content:space-between;gap:14px;margin-bottom:16px}.brand{display:flex;align-items:center;gap:12px}.sigil{width:42px;height:42px;border-radius:13px;background:#b6ee70;color:#162111;display:grid;place-items:center;font-size:24px;box-shadow:0 0 25px #a4e65d42}.eyebrow{font-size:10px;letter-spacing:.2em;color:var(--lime);font-weight:800}.brand h1{font-size:20px;margin:2px 0 0;letter-spacing:.07em}.stats{display:flex;gap:8px}.stat,.card{background:#1a211ae8;border:1px solid var(--line);border-radius:13px}.stat{padding:9px 14px;min-width:76px;text-align:center}.stat small{display:block;color:var(--muted);font-size:10px;letter-spacing:.12em}.stat b{font-size:18px}.layout{display:grid;grid-template-columns:minmax(0,1fr) 230px;gap:14px;align-items:start}.board{position:relative;overflow:hidden;border:1px solid #536648;border-radius:16px;background:#293b28;box-shadow:0 20px 70px #0007}.board:after{content:"";pointer-events:none;position:absolute;inset:0;background:linear-gradient(130deg,#ffffff0a,transparent 35%,#0002);border-radius:inherit}canvas{display:block;width:100%;height:auto;touch-action:none}.side{display:grid;gap:12px}.card{padding:15px}.card h2{font-size:11px;letter-spacing:.15em;color:#dce7d4;margin:0 0 12px}.tower-choice{display:flex;align-items:center;gap:10px;width:100%;text-align:left;background:#252e24;color:inherit;border:1px solid #3c4939;border-radius:10px;padding:10px;margin:7px 0;cursor:pointer}.tower-choice.active{border-color:var(--lime);box-shadow:inset 0 0 0 1px #b6ee7050}.tower-icon{font-size:21px}.tower-choice b{display:block;font-size:13px}.tower-choice small{display:block;color:var(--muted);font-size:11px}.actions{display:grid;gap:8px}.button{border:0;border-radius:10px;padding:11px 12px;background:var(--lime);color:#192315;font-weight:800;font-size:13px;cursor:pointer}.button.secondary{background:#293329;border:1px solid #485647;color:#e8f0e2}.button:disabled{opacity:.42;cursor:not-allowed}.hint{margin:10px 0 0;color:var(--muted);font-size:11px}.message{min-height:20px;color:var(--lime);font-size:12px}.footer{display:flex;justify-content:space-between;color:var(--muted);font-size:11px;padding:11px 4px 0}.mobile-actions{display:none}
@media(max-width:740px){.wrap{padding:12px 10px 18px}.top{align-items:flex-start;flex-wrap:wrap;margin-bottom:10px}.brand h1{font-size:16px}.sigil{width:36px;height:36px}.stats{width:100%;justify-content:space-between}.stat{flex:1;padding:6px 8px}.stat b{font-size:15px}.layout{grid-template-columns:1fr;gap:9px}.board{border-radius:12px}.side{grid-template-columns:1fr 1fr;gap:8px}.card{padding:10px}.card h2{margin-bottom:7px}.tower-choice{padding:7px;margin:5px 0}.tower-choice small{font-size:10px}.actions{grid-template-columns:1fr 1fr}.actions .message{grid-column:1/-1}.hint{display:none}.footer{font-size:10px}.footer span:last-child{display:none}}
</style></head><body><main class="wrap"><header class="top"><div class="brand"><div class="sigil">✦</div><div><div class="eyebrow">FRONTIER OUTPOST · NIGHT 01</div><h1>NIGHTWATCH <span style="color:#b6ee70">/ MONSTER DEFENSE</span></h1></div></div><div class="stats"><div class="stat"><small>WAVE</small><b id="wave">01</b></div><div class="stat"><small>SUPPLIES</small><b id="gold">180</b></div><div class="stat"><small>OUTPOST</small><b id="lives">❤ 10</b></div></div></header><section class="layout"><div><div class="board"><canvas id="field" width="840" height="560" aria-label="Monster defense battlefield"></canvas></div><div class="footer"><span>▰ <span style="color:#b6ee70">PATH</span> &nbsp; · &nbsp; Click open ground to deploy</span><span>THE WOODS ARE MOVING</span></div></div><aside class="side"><section class="card"><h2>DEFENSES</h2><button class="tower-choice active" data-kind="sprout"><span class="tower-icon">🌿</span><span><b>Thorn Spitter</b><small>70 supplies · balanced</small></span></button><button class="tower-choice" data-kind="ember"><span class="tower-icon">🔥</span><span><b>Ember Shrine</b><small>110 supplies · heavy hit</small></span></button><p class="hint">Choose a defense, then tap a clear tile. Keep the trail open.</p></section><section class="card"><h2>COMMAND</h2><div class="actions"><button class="button" id="waveBtn">BEGIN WAVE</button><button class="button secondary" id="upgradeBtn" disabled>UPGRADE · 60</button><div class="message" id="message" aria-live="polite">Prepare your defenses.</div></div><p class="hint">Defeat each wave before the monsters reach the outpost. Tap a tower to select it.</p></section></aside></section></main><script>
(()=>{const c=document.querySelector('#field'),ctx=c.getContext('2d'),cols=14,rows=9,cell=60;
// Explicit route points in canvas coordinates.
const route=[[-30,270],[150,270],[150,90],[330,90],[330,390],[510,390],[510,150],[690,150],[690,450],[870,450]];let towers=[],enemies=[],shots=[],gold=180,lives=10,wave=0,spawning=0,spawnTimer=0,selected=null,kind='sprout',paused=false,last=0,over=false;const $=s=>document.querySelector(s),say=t=>$('#message').textContent=t;
function onPath(x,y){for(let i=1;i<route.length;i++){let [a,b]=[route[i-1],route[i]],dx=b[0]-a[0],dy=b[1]-a[1],t=Math.max(0,Math.min(1,((x-a[0])*dx+(y-a[1])*dy)/(dx*dx+dy*dy))),d=Math.hypot(x-a[0]-t*dx,y-a[1]-t*dy);if(d<35)return true}return false}
function startWave(){if(spawning||enemies.length||over)return;wave++;spawning=5+wave*2;spawnTimer=0;$('#wave').textContent=String(wave).padStart(2,'0');$('#waveBtn').textContent='WAVE IN PROGRESS';say('Wave '+wave+' is coming through the trees…')}
function place(e){const r=c.getBoundingClientRect(),x=(e.clientX-r.left)*840/r.width,y=(e.clientY-r.top)*560/r.height,gx=Math.floor(x/cell),gy=Math.floor(y/cell),cx=gx*cell+30,cy=gy*cell+30;if(gx>=cols||gy>=rows)return;let t=towers.find(v=>Math.hypot(v.x-cx,v.y-cy)<23);if(t){selected=t;say('Defense selected. Upgrade it for 60 supplies.');ui();return}if(onPath(cx,cy)){say('Keep the trail clear.');return}if(towers.some(v=>Math.hypot(v.x-cx,v.y-cy)<38)){say('That tile is occupied.');return}let cost=kind==='sprout'?70:110;if(gold<cost){say('Not enough supplies.');return}gold-=cost;let nt={x:cx,y:cy,kind,level:1,cd:0};towers.push(nt);selected=nt;say(kind==='sprout'?'Thorn Spitter deployed.':'Ember Shrine deployed.');ui()}
function ui(){$('#gold').textContent=gold;$('#lives').textContent='❤ '+lives;$('#upgradeBtn').disabled=!selected||gold<60||selected.level>=3;document.querySelectorAll('.tower-choice').forEach(b=>b.classList.toggle('active',b.dataset.kind===kind));if(!spawning&&!enemies.length&&!over)$('#waveBtn').textContent=wave?'NEXT WAVE':'BEGIN WAVE'}
c.addEventListener('pointerdown',place);document.querySelectorAll('.tower-choice').forEach(b=>b.onclick=()=>{kind=b.dataset.kind;ui()});$('#waveBtn').onclick=startWave;$('#upgradeBtn').onclick=()=>{if(!selected||gold<60||selected.level>=3)return;gold-=60;selected.level++;say('Defense upgraded to level '+selected.level+'.');ui()};
function draw(){ctx.clearRect(0,0,840,560);for(let y=0;y<rows;y++)for(let x=0;x<cols;x++){ctx.fillStyle=(x+y)%2?'#31472f':'#354c32';ctx.fillRect(x*60,y*60,60,60);ctx.strokeStyle='#ffffff0b';ctx.strokeRect(x*60,y*60,60,60);if((x*7+y*13)%17===1){ctx.fillStyle='#77905a66';ctx.beginPath();ctx.arc(x*60+17,y*60+38,2,0,7);ctx.fill()}}ctx.lineCap='round';ctx.lineJoin='round';ctx.beginPath();route.forEach(([x,y],i)=>i?ctx.lineTo(x,y):ctx.moveTo(x,y));ctx.strokeStyle='#152318';ctx.lineWidth=57;ctx.stroke();ctx.strokeStyle='#88734b';ctx.lineWidth=45;ctx.stroke();ctx.setLineDash([4,13]);ctx.strokeStyle='#c2a77355';ctx.lineWidth=2;ctx.stroke();ctx.setLineDash([]);
for(let i=0;i<route.length-1;i++){let [x,y]=route[i];if(i%2===0){ctx.fillStyle='#496447';ctx.beginPath();ctx.arc(Math.max(18,Math.min(822,x+12)),Math.max(18,Math.min(542,y-20)),12,0,7);ctx.fill()}}
for(const t of towers){let range=(t.kind==='sprout'?145:125)+t.level*10;ctx.beginPath();ctx.arc(t.x,t.y,range,0,7);ctx.fillStyle='#b6ee7009';ctx.fill();ctx.strokeStyle='#b6ee7030';ctx.stroke();ctx.fillStyle='#162117';ctx.beginPath();ctx.arc(t.x,t.y,22,0,7);ctx.fill();ctx.strokeStyle=selected===t?'#d8ff9b':'#95b46b';ctx.lineWidth=selected===t?3:2;ctx.stroke();ctx.font='22px sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(t.kind==='sprout'?'🌿':'🔥',t.x,t.y+1);ctx.fillStyle='#e7ffd1';ctx.font='bold 10px sans-serif';ctx.fillText(''+t.level,t.x+17,t.y-17)}
for(const e of enemies){ctx.fillStyle='#0007';ctx.beginPath();ctx.ellipse(e.x,e.y+13,14,5,0,0,7);ctx.fill();ctx.font='25px sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(e.type==='brute'?'👹':'👾',e.x,e.y);ctx.fillStyle='#201b18';ctx.fillRect(e.x-15,e.y-22,30,4);ctx.fillStyle='#ef7966';ctx.fillRect(e.x-15,e.y-22,30*Math.max(0,e.hp/e.max),4)}for(const s of shots){ctx.fillStyle=s.color;ctx.beginPath();ctx.arc(s.x,s.y,5,0,7);ctx.fill()}}
function tick(now){let dt=Math.min(.04,(now-last)/1000||0);last=now;if(!paused&&!over){if(spawning>0){spawnTimer-=dt;if(spawnTimer<=0){let hp=3+wave*.9;enemies.push({x:0,y:270,seg:0,progress:0,hp,max:hp,speed:47+wave*2,type:Math.random()<.25?'brute':'imp'});spawning--;spawnTimer=.75}}for(let e of enemies){let a=route[e.seg],b=route[e.seg+1];if(!b)continue;let dx=b[0]-a[0],dy=b[1]-a[1],len=Math.hypot(dx,dy);e.progress+=e.speed*dt;if(e.progress>=len){e.seg++;e.progress=0;if(!route[e.seg+1]){e.hp=0;lives--;say('A monster reached the outpost!');ui();if(lives<=0){over=true;say('The outpost has fallen. Refresh to try again.')}}continue}e.x=a[0]+dx/len*e.progress;e.y=a[1]+dy/len*e.progress}
for(let t of towers){t.cd-=dt;let range=(t.kind==='sprout'?145:125)+t.level*10,target=enemies.filter(e=>e.hp>0&&Math.hypot(e.x-t.x,e.y-t.y)<range).sort((a,b)=>a.seg-b.seg||b.progress-a.progress)[0];if(target&&t.cd<=0){let speed= t.kind==='sprout'?290:220;shots.push({x:t.x,y:t.y,target,damage:(t.kind==='sprout'?1:2.4)*t.level,speed,color:t.kind==='sprout'?'#d6ff80':'#ffb35e'});t.cd=t.kind==='sprout'?.55:.95}}
for(let s of shots){if(s.target.hp<=0){s.dead=true;continue}let dx=s.target.x-s.x,dy=s.target.y-s.y,d=Math.hypot(dx,dy),step=s.speed*dt;if(d<step+8){s.target.hp-=s.damage;s.dead=true;if(s.target.hp<=0){gold+=s.target.type==='brute'?20:12;ui()}}else{s.x+=dx/d*step;s.y+=dy/d*step}}shots=shots.filter(s=>!s.dead);enemies=enemies.filter(e=>e.hp>0);if(!spawning&&!enemies.length&&wave){gold+=25;say('Wave clear! +25 supply. Ready when you are.');ui()}}draw();requestAnimationFrame(tick)}requestAnimationFrame(tick);ui()})();
</script></body></html>
HTML
fi

run mkdir -p /home/runner/work/_temp/omgithub-web
if [[ ! -f "$BUILD_DIR/index.html" ]]; then
  echo "Static build is missing $BUILD_DIR/index.html" >&2
  exit 1
fi
run node -e 'process.stdout.write(JSON.stringify({project: process.env.PROJECT_DIR, directory: process.env.BUILD_DIR}))' > "$DEPLOYMENT_JSON"

# Keep the server in the foreground so the controller can monitor its lifecycle.
run node - "$BUILD_DIR" "$PORT" <<'NODE'
const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const root = path.resolve(process.argv[2]);
const port = Number(process.argv[3]);
const types = {'.html':'text/html; charset=utf-8','.css':'text/css; charset=utf-8','.js':'application/javascript; charset=utf-8','.json':'application/json','.svg':'image/svg+xml','.png':'image/png','.jpg':'image/jpeg','.webp':'image/webp','.ico':'image/x-icon'};
http.createServer((req,res) => {
  let pathname;
  try { pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname); }
  catch { res.writeHead(400).end('Bad request'); return; }
  const file = path.resolve(root, '.' + pathname);
  if (file !== root && !file.startsWith(root + path.sep)) { res.writeHead(403).end('Forbidden'); return; }
  let target = file;
  try { if (fs.statSync(target).isDirectory()) target = path.join(target, 'index.html'); }
  catch { if (!path.extname(pathname)) target = path.join(root, 'index.html'); }
  fs.readFile(target, (error, body) => {
    if (error) { res.writeHead(404).end('Not found'); return; }
    res.writeHead(200, {'Content-Type':types[path.extname(target)] || 'application/octet-stream','Cache-Control':'no-cache'});
    if (req.method === 'HEAD') res.end(); else res.end(body);
  });
}).listen(port, '0.0.0.0', () => console.log(`Static preview serving ${root} on port ${port}`));
NODE
