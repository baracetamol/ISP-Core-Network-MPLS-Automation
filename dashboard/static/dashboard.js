'use strict';
const $=s=>document.querySelector(s);
const el=(tag,cls,text)=>{const n=document.createElement(tag);if(cls)n.className=cls;if(text!==undefined)n.textContent=text;return n};
const color=['#48df91','#45c9f4','#be96ff','#f7cb62','#f891ae','#60a7ff','#fb9a64','#4ec4b8','#e5acff','#97d26b','#e1b283'];
const definitions=[
['cpu','CPU utilization','%','#48df91','Mean of available router values'],
['memory','Memory utilization','%','#ba92ff','Mean of available router values'],
['inbound','Inbound traffic','kbps','#44c9f1','One monitored interface per router'],
['outbound','Outbound traffic','kbps','#60a7ff','One monitored interface per router'],
['latency','Network latency','ms','#f4c85b','Mean ICMP response time'],
['loss','Packet loss','%','#f891ae','Mean ICMP loss'],
['bgp','BGP sessions','', '#48df91','Established sessions · endpoints'],
['ospf','OSPF neighbors','', '#44c9f1','Full neighbors · endpoints'],
['ldp','MPLS LDP neighbors','', '#ba92ff','Operational neighbors · endpoints']];
let current=null,busy=false,failed=false,chartRecords=[];
const f=(n,d=1)=>Number.isFinite(n)?n.toLocaleString(undefined,{maximumFractionDigits:d}):'—';
const when=t=>new Date(t*1000).toLocaleString([],{hour:'2-digit',minute:'2-digit',second:'2-digit'});
function append(parent,...children){parent.append(...children);return parent}
function stat(title,value,detail,accent,ratio,icon){
 const card=el('article','kpi');card.style.setProperty('--accent',accent);
 append(card,append(el('div','key'),el('b','',icon),el('span','',title)),el('div','value',value),el('div','detail',detail));
 const meter=el('div','meter'),bar=el('span');bar.style.width=Math.max(0,Math.min(100,ratio*100))+'%';card.append(append(meter,bar));return card;
}
function kpis(data){
 const r=data?.routers||[],up=r.filter(x=>x.reach==='up').length,down=r.filter(x=>x.reach==='down').length,snmp=r.filter(x=>x.snmp==='up').length,sd=r.filter(x=>x.snmp==='down').length;
 const pc=data?.problem_count; const lv=r.map(x=>x.metrics.latency).filter(x=>x?.state==='ok'&&Number.isFinite(x.value)).map(x=>x.value); const avg=lv.length?lv.reduce((a,b)=>a+b,0)/lv.length:null;
 $('#kpis').replaceChildren(
 stat('Router availability',data?up+'/'+TOTAL_ROUTERS:'—',data?`${down} down · ${TOTAL_ROUTERS-up-down} unknown · ICMP`:'Awaiting live data',!data?'#93a5bb':down?'#ff7887':up===TOTAL_ROUTERS?'#48df91':'#f4c85b',up/TOTAL_ROUTERS,'◉'),
 stat('Active problems',pc==null?'—':f(pc,0),pc==null?'Awaiting complete event data':pc===0?'No unresolved events':'Unresolved Zabbix events',pc==null?'#93a5bb':pc?'#ff7887':'#48df91',pc===0?1:0,'△'),
 stat('SNMP status',data?snmp+'/'+TOTAL_ROUTERS:'—',data?`${sd} unavailable · ${TOTAL_ROUTERS-snmp-sd} unknown`:'Awaiting live data',!data?'#93a5bb':sd?'#ff7887':snmp===TOTAL_ROUTERS?'#48df91':'#f4c85b',snmp/TOTAL_ROUTERS,'◈'),
 stat('Network latency',avg==null?'—':f(avg)+' ms',lv.length?lv.length+'/'+TOTAL_ROUTERS+' routers reporting · ICMP':'Awaiting live measurements','#44c9f1',lv.length/TOTAL_ROUTERS,'⌁'));
}
function renderRouters(data){
 const grid=$('#routers');grid.replaceChildren(); if(!data){grid.append(el('div','empty','Waiting for router status'));return}
 const selected=$('#device').value;
 for(const r of data.routers){const b=el('button','router'+(selected===r.name?' active':''));b.setAttribute('type','button');
 b.setAttribute('aria-label',r.name+' — show performance');
 append(b,el('strong','',r.name),el('small','',r.ip),append(el('span','status '+r.reach),el('i','dot '+r.reach),el('span','',r.reach==='up'?'Online':r.reach==='down'?'Offline':'Unknown')));
 b.title='ICMP: '+r.reach+' | SNMP: '+r.snmp+' | Unsupported active items: '+r.unsupported;
 b.onclick=()=>{$('#device').value=selected===r.name?'':r.name;render(data)};grid.append(b)}
}
function renderAlerts(data){
 const list=$('#alerts');list.replaceChildren(); $('#alert-count').textContent=data?.problem_count==null?'Zabbix events':data.problem_count+' unresolved';
 if(!data||data.problem_count==null){list.append(el('div','empty','Waiting for complete alert data'));if(!data)return}
 if(!data.problems.length){if(data.problem_count===0)list.append(append(el('div','empty'),el('span','check','✓'),append(el('div'),el('strong','','No active problems'),el('div','small','No unresolved Zabbix events'))));return}
 const severities=['Not classified','Information','Warning','Average','High','Disaster'];
 for(const p of data.problems){const dot=el('i','dot');dot.style.background=p.severity>=4?'#ff7887':p.severity>=2?'#f4c85b':'#44c9f1';
 list.append(append(el('div','alert'),dot,append(el('div'),el('b','',p.name),el('small','',severities[p.severity]+' · '+p.host+' · '+when(p.clock)+(p.suppressed?' · Suppressed':'')))))}
 if(data.problem_count>100)list.append(el('div','small','Showing first 100 problems'));
}
function makeChart(def,data,routers){
 const [key,title,unit,accent,note]=def,protocol=['bgp','ospf','ldp'].includes(key),isTraffic=['inbound','outbound'].includes(key);
 const box=el('article','panel chart');box.style.setProperty('--accent',accent);
 const series=(data?.charts?.[key]||[]).filter(s=>routers.some(r=>r.name===s.name));const vals=routers.map(r=>r.metrics[key]).filter(v=>v?.state==='ok').map(v=>v.value).filter(Number.isFinite);
 let expected=protocol?routers.reduce((s,r)=>s+(r.expected[key]||0),0):0;
 let expectedDevices=protocol?routers.filter(r=>r.expected[key]!=null).length:routers.length;
 let val=vals.length?(protocol||isTraffic?vals.reduce((a,b)=>a+b,0):vals.reduce((a,b)=>a+b,0)/vals.length):null;
 const complete=vals.length===expectedDevices && expectedDevices>0;
 const value=el('div','metric-value',f(val,protocol?0:1));value.append(el('small','',protocol?(expectedDevices?'/ '+expected:'N/A'):unit));
 if(protocol && !complete)value.style.color='#f4c85b';else if(protocol&&val<expected)value.style.color='#ff7887';
 const extra=val==null?'No current data':protocol&&!complete?'Partial count · '+vals.length+'/'+expectedDevices+' reporting':!complete?'Partial data · '+vals.length+'/'+expectedDevices+' reporting':isTraffic?'Sum · '+note:note;
 const header=append(el('div','panel-head'),el('h2','',title),el('span','small',protocol?'COUNT':unit));
 const canvas=el('canvas');canvas.setAttribute('aria-label',title+' history');canvas.setAttribute('role','img');
 const tip=el('div','chart-tooltip');tip.hidden=true;box.append(tip);
 const legend=el('div','legend');
 for(const s of series){const n=el('span');const dot=el('i');dot.style.background=color[(data?.routers||[]).findIndex(r=>r.name===s.name)%color.length]||accent;n.title=s.item;append(n,dot,el('span','',s.name));legend.append(n)}
 append(box,header,value,el('div','chart-note',extra),canvas,legend);
 const rec={canvas,key,series,span:data?.span||Number($('#range').value),end:data?.timestamp||Math.floor(Date.now()/1000),accent,unit};
 chartRecords.push(rec);
 canvas.addEventListener('pointermove',e=>{
   const rect=canvas.getBoundingClientRect(),x=Math.max(0,Math.min(1,(e.clientX-rect.left-35)/(rect.width-45))),t=rec.end-rec.span+x*rec.span;
   const lines=[];
   for(const s of rec.series){if(!s.points.length)continue;const closest=s.points.reduce((a,b)=>Math.abs(b[0]-t)<Math.abs(a[0]-t)?b:a);if(Math.abs(closest[0]-t)<=600)lines.push(s.name+' · '+f(closest[1])+' '+unit)}
   if(!lines.length){tip.hidden=true;return}tip.replaceChildren(el('strong','',when(t)),...lines.map(l=>el('div','',l)));tip.hidden=false;
 });
 canvas.addEventListener('pointerleave',()=>tip.hidden=true);
 return box;
}
function plot(rec){
 const {canvas,key,series,span,end,accent,unit}=rec;const rect=canvas.getBoundingClientRect();if(rect.width<1)return;
 const dpr=window.devicePixelRatio||1,w=rect.width,h=rect.height;canvas.width=Math.round(w*dpr);canvas.height=Math.round(h*dpr);
 const c=canvas.getContext('2d');c.scale(dpr,dpr);const left=35,right=10,top=8,bottom=23,W=w-left-right,H=h-top-bottom;
 const start=end-span;const valid=series.flatMap(s=>s.points.filter(p=>p[0]>=start&&p[0]<=end&&Number.isFinite(p[1])));
 const maximum=Math.max(0,...valid.map(p=>p[1]));let ceil=['cpu','memory','loss'].includes(key)?100:Math.max(1,Math.ceil(maximum*1.15/Math.pow(10,Math.floor(Math.log10(maximum||1))))*Math.pow(10,Math.floor(Math.log10(maximum||1))));
 if(key==='cpu')ceil=Math.min(100,Math.max(5,Math.ceil(maximum*1.2/5)*5));
 if(key==='memory')ceil=100;
 if(['bgp','ospf','ldp'].includes(key))ceil=Math.max(5,Math.ceil(maximum));
 c.font='10px system-ui';c.textBaseline='middle';c.strokeStyle='#26394e';c.fillStyle='#95adc1';c.lineWidth=1;
 for(let k=0;k<=3;k++){const y=top+H*k/3;c.beginPath();c.moveTo(left,y);c.lineTo(w-right,y);c.stroke();c.textAlign='right';c.fillText(f(ceil*(1-k/3),1),left-5,y)}
 for(let k=0;k<=2;k++){const x=left+W*k/2;c.textAlign=k===0?'left':k===2?'right':'center';c.fillText(new Date((start+span*k/2)*1000).toLocaleTimeString([],{hour:'2-digit',minute:'2-digit'}),x,h-8)}
 if(!valid.length){c.fillStyle='#9badc3';c.textAlign='center';c.fillText('No history for this period',left+W/2,top+H/2);return}
 c.save();c.beginPath();c.rect(left-2,top-2,W+4,H+4);c.clip();
 for(const s of series){const a=s.points.filter(p=>p[0]>=start&&p[0]<=end&&Number.isFinite(p[1]));if(!a.length)continue;
 const col=color[(current?.routers||[]).findIndex(r=>r.name===s.name)%color.length]||accent;
 const X=t=>left+W*(t-start)/span,Y=v=>top+H*(1-v/ceil);
 c.strokeStyle=col;c.fillStyle=col;c.lineWidth=series.length>1?1.75:2.5;c.lineJoin='round';c.lineCap='round';c.beginPath();
 let last=null;for(const p of a){const x=X(p[0]),y=Y(p[1]);if(last===null||p[0]-last> (['bgp','ospf','ldp'].includes(key)?900:600))c.moveTo(x,y);else c.lineTo(x,y);last=p[0]}
 c.stroke();for(const p of a){if(a.length<=12||p===a.at(-1)){c.beginPath();c.arc(X(p[0]),Y(p[1]),2.3,0,Math.PI*2);c.fill()}}
 }c.restore();
}
const positions={
 "ISP1":[27,9],"NOC-RTR":[52,9],"ISP2":[77,9],
 "BGP-EDGE":[31,29],"BGP-EDGE2":[77,29],
 "P1":[31,49],"P2":[77,49],
 "PE1":[31,69],"PE2":[77,69],
 "CE1":[19,89],"CE2":[42,89],"CE3":[65,89],"CE4":[88,89]
};
const TOTAL_ROUTERS=Object.keys(positions).filter(n=>!n.startsWith('ISP')).length;
const links=[
 ["ISP1","BGP-EDGE",[],["ether1-ISP"]],["ISP2","BGP-EDGE2",[],["ether1-ISP2"]],
 ["NOC-RTR","BGP-EDGE",["ether1"],["ether4-NOC"]],["NOC-RTR","BGP-EDGE2",["ether2"],["ether4-NOC"]],
 ["BGP-EDGE","P1",["ether2-P1"],["-BGP-EDGE","-EDGE"]],["BGP-EDGE","P2",["ether3-P2"],["-BGP-EDGE","-EDGE"]],
 ["BGP-EDGE2","P1",["ether2-P1"],["-BGP-EDGE2","-EDGE2"]],["BGP-EDGE2","P2",["ether3-P2"],["-BGP-EDGE2","-EDGE2"]],
 ["P1","P2",["-P2"],["-P1"]],
 ["P1","PE1",["-PE1"],["ether1-P1"]],["P1","PE2",["-PE2"],["ether1-P1"]],
 ["P2","PE1",["-PE1"],["ether2-P2"]],["P2","PE2",["-PE2"],["ether2-P2"]]
,
 ["PE1","CE1",["ether3-CE1"],["ether1-PE1","ether1"]],
 ["PE1","CE2",["ether4-CE2"],["ether1-PE1","ether1"]],
 ["PE2","CE3",["ether3-CE3"],["ether1-PE2","ether1"]],
 ["PE2","CE4",["ether4-CE4"],["ether1-PE2","ether1"]]
];
function portState(r,aliases){
 if(!r||!r.ports)return {status:'unknown',port:''};
 for(const a of aliases){
  const n=Object.keys(r.ports).find(k=>a[0]==='-'?k.toLowerCase().endsWith(a.toLowerCase()):k.toLowerCase()===a.toLowerCase());
  if(n)return {status:r.ports[n].status,port:n};
 }return {status:'unknown',port:''};
}
const stateLabel=s=>s==='up'?'UP':s==='down'?'DOWN':'UNKNOWN';
function mapStatus(data,a,b,aa,bb){
 const rs=data?.routers||[],pa=portState(rs.find(r=>r.name===a),aa),pb=portState(rs.find(r=>r.name===b),bb);
 const statuses=[pa.status,pb.status];
 if(statuses.includes('down'))return 'down';
 if(a==='ISP1'||a==='ISP2')return pb.status;
 if(statuses.every(x=>x==='up'))return 'up';
 if(statuses.includes('up'))return 'partial';
 return 'unknown';
}
function topologyLines(data){
 const canvas=$('#link-canvas'),rect=canvas.getBoundingClientRect();if(!rect.width||!rect.height)return;
 const dpr=window.devicePixelRatio||1,w=rect.width,h=rect.height;
 canvas.width=Math.round(w*dpr);canvas.height=Math.round(h*dpr);const c=canvas.getContext('2d');c.scale(dpr,dpr);
 for(const [a,b,aa,bb] of links){
  const [ax,ay]=positions[a],[bx,by]=positions[b],st=mapStatus(data,a,b,aa,bb);
  c.beginPath();c.moveTo(w*ax/100,h*ay/100);c.lineTo(w*bx/100,h*by/100);
  c.strokeStyle={up:'#3bdca1',down:'#fc7187',partial:'#52b9df',unknown:'#49667e'}[st];
  c.lineWidth=st==='up'?2.2:1.65;c.setLineDash(st==='unknown'||st==='partial'?[5,5]:[]);
  if(st==='up'){c.shadowColor='#39e3b0';c.shadowBlur=6}else c.shadowBlur=0;
  c.stroke();c.shadowBlur=0;
 }c.setLineDash([]);
}
function chooseRouter(name){$('#device').value=$('#device').value===name?'':name;render(current)}
function renderTopology(data){
 const rs=data?.routers||[],nodes=$('#nodes');nodes.replaceChildren();
 for(const [name,[x,y]] of Object.entries(positions)){
  const isWan=name.startsWith('ISP'),r=rs.find(r=>r.name===name);
  const edge=name==='ISP1'?'BGP-EDGE':'BGP-EDGE2';
  const st=isWan?portState(rs.find(r=>r.name===edge),[name==='ISP1'?'ether1-ISP':'ether1-ISP2']).status:r?.reach||'unknown';
  const box=el(isWan?'div':'button','node '+st+(isWan?' wan':name==='NOC-RTR'?' noc':'')+($('#device').value===name?' selected':''));
  box.style.left=x+'%';box.style.top=y+'%';
  if(!isWan){const symbol=el('div','router-symbol');symbol.append(el('i'),el('i'),el('i'));box.append(symbol)}
  append(box,el('strong','node-name',isWan?(name==='ISP1'?'ISP 1 · PRIMARY':'ISP 2 · BACKUP'):name));
  if(!isWan)box.append(el('span','node-ip',r?.ip||'Waiting…'));
  append(box,append(el('span','node-state'),el('i','dot '+st),el('span','',isWan?('WAN '+stateLabel(st)):(st==='up'?'Online':st==='down'?'Offline':'Unknown'))));
  if(!isWan){box.setAttribute('type','button');box.setAttribute('aria-label','Inspect '+name);box.onclick=()=>chooseRouter(name);box.title='ICMP: '+st+' · SNMP: '+(r?.snmp||'unknown')+' · View metrics'}
  else box.title='Edge-facing WAN interface; not an end-to-end internet test';
  if(/^CE[1-4]$/.test(name)){const vrf=(name==='CE1'||name==='CE3')?'VRF-A':'VRF-B';box.classList.add('customer-edge',vrf==='VRF-A'?'vrf-a':'vrf-b');box.append(el('span','node-vrf',vrf));}
  nodes.append(box)
 }requestAnimationFrame(()=>topologyLines(data));
}
function renderUpstreams(data){
 const rs=data?.routers||[],box=$('#upstreams');box.replaceChildren();
 for(const [name,edge,port,ip] of [['ISP 1 · Primary','BGP-EDGE','ether1-ISP','203.0.113.1'],['ISP 2 · Backup','BGP-EDGE2','ether1-ISP2','198.51.100.1']]){
  const r=rs.find(a=>a.name===edge),st=portState(r,[port]).status,bgp=r?.metrics.bgp;
  const row=el('div','upstream-card'),left=el('div'),right=el('div','upstream-status');
  append(left,append(el('div','upstream-title'),el('i',st),el('span','',name)),el('div','upstream-sub',edge+' · '+ip));
  append(right,el('strong',st,'WAN '+stateLabel(st)),el('small','',bgp?.state==='ok'?'BGP total: '+f(bgp.value,0)+'/4':'BGP: unknown'));
  row.append(left,right);box.append(row)
 }
}
function average(routers,key){
 const vals=routers.map(r=>r.metrics[key]).filter(v=>v?.state==='ok'&&Number.isFinite(v.value)).map(v=>v.value);
 return [vals.length?vals.reduce((a,b)=>a+b,0)/vals.length:null,vals.length];
}
function gauge(label,value,text,accent,caption){
 const box=el('div','gauge'),ring=el('div','gauge-ring');ring.style.setProperty('--accent',accent);ring.style.setProperty('--fill',Math.max(0,Math.min(100,value??0))+'%');
 ring.append(el('span','gauge-value',text));box.append(ring,el('div','gauge-name',label),el('div','gauge-caption',caption));return box;
}
function renderGauges(routers,data){
 const [cpu,cpuN]=average(routers,'cpu'),[mem,memN]=average(routers,'memory');
 const up=routers.filter(r=>r.reach==='up').length,n=routers.length;
 $('#gauge-source').textContent=$('#device').value||'All routers';
 $('#gauges').replaceChildren(
 gauge('Availability',n?up/n*100:null,n?f(up/n*100,0)+'%':'—','#48df91',n?up+'/'+n+' reachable':'No current data'),
 gauge('CPU',cpu,cpu==null?'—':f(cpu)+'%','#44c9f1',cpuN+'/'+n+' reporting'),
 gauge('Memory',mem,mem==null?'—':f(mem)+'%','#ba92ff',memN+'/'+n+' reporting'));
}
function protoCard(key,title,icon,accent,routers){
 const expected=routers.reduce((s,r)=>s+(r.expected[key]||0),0),relevant=routers.filter(r=>r.expected[key]!=null);
 const vals=relevant.map(r=>r.metrics[key]).filter(x=>x?.state==='ok'&&Number.isFinite(x.value));
 const count=vals.length?vals.reduce((s,x)=>s+x.value,0):null;
 const complete=relevant.length>0&&vals.length===relevant.length;
 const color=count==null?'#859db1':!complete?'#f9c568':count<expected?'#fc7187':accent;
 const card=el('div','proto-card');card.style.setProperty('--accent',color);
 const value=append(el('div','proto-value',count==null?'—':f(count,0)),el('small','',expected?' / '+expected:' N/A'));
 const meter=el('div','meter'),bar=el('span');bar.style.width=(count==null||!expected?0:Math.min(100,count/expected*100))+'%';meter.append(bar);
 const detail=count==null?'No applicable current data':!complete?vals.length+'/'+relevant.length+' routers reporting':count===expected?'All expected endpoints established':count<expected?'Degraded: below expected count':'Above expected count · review';
 append(card,el('div','proto-icon',icon),append(el('div'),append(el('div','proto-head'),el('span','proto-title',title),value),el('div','proto-status',detail),meter));return card;
}
function render(data){
 kpis(data);renderTopology(data);renderUpstreams(data);renderRouters(data);renderAlerts(data);chartRecords=[];
 const selected=$('#device').value,routers=(data?.routers||[]).filter(r=>!selected||r.name===selected);
 renderGauges(routers,data);
 $('#protocols').replaceChildren(protoCard('bgp','BGP sessions','BGP','#48df91',routers),protoCard('ospf','OSPF neighbors','OSPF','#44c9f1',routers),protoCard('ldp','MPLS LDP neighbors','LDP','#ba92ff',routers));
 const defs=[definitions[2],definitions[3],definitions[0],definitions[1],definitions[4],definitions[5]];
 $('#charts').replaceChildren(...defs.map(d=>makeChart(d,data,routers)));
 $('#history-charts').replaceChildren(...definitions.slice(6).map(d=>makeChart(d,data,routers)));
 requestAnimationFrame(()=>chartRecords.forEach(plot));
}
function status(message,state){const n=$('#connection');n.className='connection '+state;n.replaceChildren(el('i'),document.createTextNode(message))}
async function refresh(){
 if(busy){return}busy=true;$('#refresh').disabled=true;
 try{
  const response=await fetch('/api/dashboard?span='+$('#range').value,{cache:'no-store'});const d=await response.json();if(!response.ok)throw new Error(d.error||'API unavailable');
  current=d;failed=false;status('Live · Zabbix','live');$('#updated').textContent='Updated '+when(d.timestamp);
  if($('#device').options.length===1)for(const r of d.routers){const o=el('option','',r.name);o.value=r.name;$('#device').append(o)}
  const notes=[];if(d.visible_hosts<TOTAL_ROUTERS)notes.push('Only '+d.visible_hosts+'/'+TOTAL_ROUTERS+' hosts visible to the API.');if(d.truncated)notes.push('History limit reached; shorten the time range.');
  $('#notice').hidden=!notes.length;$('#notice').textContent=notes.join(' ');render(d);
 }catch(e){failed=true;status('Data connection failed','error');$('#notice').hidden=false;$('#notice').textContent='Unable to refresh: '+e.message+(current?' · Showing previous snapshot from '+when(current.timestamp)+'.':'');$('#updated').textContent=current?'Stale · '+when(current.timestamp):'No live data';}
 finally{busy=false;$('#refresh').disabled=false}
}
$('#routing-history').addEventListener('toggle',()=>requestAnimationFrame(()=>chartRecords.forEach(plot)));
$('#refresh').onclick=refresh;$('#device').onchange=()=>render(current);$('#range').onchange=refresh;
$('#fullscreen').onclick=()=>{const on=!document.body.classList.contains('tv');document.body.classList.toggle('tv',on);$('#fullscreen').querySelector('span').textContent=on?'Exit TV':'TV mode';if(on&&!document.fullscreenElement)document.documentElement.requestFullscreen?.().catch(()=>{});if(!on&&document.fullscreenElement)document.exitFullscreen?.().catch(()=>{});requestAnimationFrame(()=>{topologyLines(current);chartRecords.forEach(plot)})};
document.addEventListener('fullscreenchange',()=>{if(!document.fullscreenElement){document.body.classList.remove('tv');$('#fullscreen').querySelector('span').textContent='TV mode'}requestAnimationFrame(()=>{topologyLines(current);chartRecords.forEach(plot)})});
let timer;window.addEventListener('resize',()=>{clearTimeout(timer);timer=setTimeout(()=>{topologyLines(current);chartRecords.forEach(plot)},100)});
render(null);refresh();setInterval(refresh,30000);
