import {readFileSync,writeFileSync} from 'node:fs'
const read=n=>readFileSync(new URL(n,import.meta.url),'utf8').trim()
let serial=0
function item(type,name,props='',children=''){
 return `<Item class="${type}" referent="RBX${++serial}"><Properties><string name="Name">${name}</string>${props}</Properties>${children}</Item>\n`
}
function script(name,type='ModuleScript'){
 return item(type,name,'<ProtectedString name="Source"><![CDATA['+read(name+'.luau')+']]></ProtectedString>')
}
function cf(name,x,y,z,m){
 return '<CoordinateFrame name="'+name+'"><X>'+x+'</X><Y>'+y+'</Y><Z>'+z+'</Z>'+m.map((v,i)=>'<R'+i+'>'+v+'</R'+i+'>').join('')+'</CoordinateFrame>'
}
const lines=read('preview.txt').split(/\r?\n/).map(l=>l.split(' '))
function part([name,x,y,z,w,h,d,a,hex],type='Part'){
 const c=Math.cos(a),s=Math.sin(a)
 return item(type,name,'<bool name="Anchored">true</bool><bool name="CanCollide">'+(type==='SpawnLocation')+'</bool><Color3uint8 name="Color3uint8">'+(4278190080+parseInt(hex,16))+'</Color3uint8><Vector3 name="size"><X>'+w+'</X><Y>'+h+'</Y><Z>'+d+'</Z></Vector3>'+cf('CFrame',x,y,z,[c,0,s,0,1,0,-s,0,c]))
}
const cam=item('Camera','Camera',cf('CFrame',100,154,69,[1,0,0,0,.34345,.93917,0,-.93917,.34345])+cf('Focus',100,20,0,[1,0,0,0,1,0,0,0,1])+'<float name="FieldOfView">29</float>')
const world=item('Workspace','Workspace','<Ref name="CurrentCamera">RBX1</Ref>',cam+part(['Spawn',0,0,0,12,1,12,0,'FFFFFF'],'SpawnLocation')+item('Model','Tidewatch','',lines.map(v=>part(v)).join('')))
const xml='<roblox version="4"><External>null</External><External>nil</External>'+world+
item('ReplicatedStorage','ReplicatedStorage','',['TideRules','Voyage','Chart','HarborMedia','GraphicsQuality','Coast','Daylight','Charts','Admiralty','Realm','CloudKit','Vista'].map(n=>script(n)).join(''))+
item('ServerStorage','ServerStorage','',script('TideTests')+script('M2Tests')+script('RealmTests'))+item('ServerScriptService','ServerScriptService','',script('HarborServer','Script')+script('CloudServer','Script'))+
item('StarterPlayer','StarterPlayer','',item('StarterPlayerScripts','StarterPlayerScripts','',script('Helm','LocalScript')+script('CloudClient','LocalScript')))+'</roblox>'
writeFileSync(new URL('Tidewatch.rbxlx',import.meta.url),xml)
for(const [w,h,label] of [[1280,800,'Desktop'],[844,390,'Phone']]){
 const d=(h-138)/16
 let svg='<svg xmlns="http://www.w3.org/2000/svg" width="'+w+'" height="'+h+'">'
 function rect(x,y,width,height,color,r=0){svg+=`<rect x="${x}" y="${y}" width="${width}" height="${height}" fill="#${color}" rx="${r}"/>`}
 function tag(x,y,width,str,active=false){
 rect(x,y,width,42,active?'FFBD58':'10283E',9)
 svg+=`<text x="${x+width/2}" y="${y+26}" text-anchor="middle" font-family="Inter, sans-serif" font-weight="700" font-size="14" fill="${active?'#10283E':'#FFF2D3'}">${str}</text>`
 }
 rect(0,0,w,h,'12364A')
 for(const [n,x,y,z,a,b,c,angle,hex] of lines.slice(3)){
 const px=w/2+(x-100)*d/4,py=h/2+z*d/4
 rect(px-a*d/8,py-c*d/8,a*d/4,c*d/4,hex,1)
 }
 tag(12,10,220,'TIDEWATCH    01/30    LOW')
 tag(w-232,10,220,'Mint   0     /     Coral   0')
 tag(12,h-54,w-172,'Tap a mint ship. Control the most beacons on turn 30.')
 tag(w-150,h-54,138,'END TURN',true)
 tag(12,h/2-21,82,'30 turns',true)
 tag(w-80,h/2+31,68,'Bell on',true)
 tag(w-54,h/2-21,42,'+',true)
 writeFileSync(new URL(label+'.svg',import.meta.url),svg+'</svg>')
}
