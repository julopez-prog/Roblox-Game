// Validate text and artwork on the no-network importer without a live document.
const assert=require('node:assert/strict')
const sheet={children:[],appendChild(o){this.children.push(o)},resize(w,h){this.width=w;this.height=h}}
let imported=false
global.figma={
 viewport:{center:{x:0,y:0},scrollAndZoomIntoView(){}},currentPage:{},
 loadFontAsync:async()=>{},createFrame:()=>sheet,
 createNodeFromSvg(src){
  assert(src.startsWith('<svg')&&src.endsWith('</svg>'))
  assert(!src.includes('<text')&&src.includes('<polygon'))
  return {...sheet,children:[]}
 },
 createText(){return {get width(){return this.characters.length*this.fontSize*.66},get height(){return this.fontSize*1.3}}},
 closePlugin(message){
  assert.equal(message,'Crown Passage added')
  assert.deepEqual(sheet.children.map(o=>o.children.length),[8,5,4,32,21,11,36,14,13,13,19,6,12,10,10,11,11,11,11,11,11,11,11,17])
  for(const frame of sheet.children){
   assert(frame.x>=0&&frame.x+920<=sheet.width&&frame.y+520<=sheet.height)
   for(const t of frame.children)assert(t.x>=0&&t.y>=0&&t.x+t.width<=920&&t.y+t.height<=520)
  }
  imported=true
 }
}
require('./code.js')
setImmediate(()=>{assert(imported);console.log('Local mock passed for 24 panels and 319 text labels')})
