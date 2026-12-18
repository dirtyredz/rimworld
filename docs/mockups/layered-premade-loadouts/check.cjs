const fs = require('node:fs')
const assert = require('node:assert/strict')
process.chdir(__dirname)
const read = file => fs.readFileSync(file, 'utf8')
const gallery = read('index.html')
const controls = {
  index: ['Premade loadouts'],
  assign: ['Edit Loadout States','Manage Loadouts','States　↕','Loadout　↕','Paint Standard kit',"icon('copy')","icon('paste')"],
  'pawn-picker': ['Dan only','8 linked','Edit shared loadout','Customize a copy','Save as new loadout'],
  manager: ['Rename','Used by 8 pawns','From pawn','Delete Standard kit?','Add Tag','Save','Cancel'],
  custom: ['Loadout: Custom','Save as new loadout','Pawn Stats','Add Tag','Coverage','275/35 kg']
}
for(const [name,labels] of Object.entries(controls)){
  const file = name+'.html'
  const html = read(file)
  if(name!=='index') assert(gallery.includes('href="'+file+'"'),file)
  for(const label of labels) assert(html.includes(label),file+' missing '+label)
  for(const [,link] of html.matchAll(/(?:href|src)="([^"]+)"/g)){
    if(link.startsWith('#')) assert(html.includes('id="'+link.slice(1)+'"'),file+' '+link)
    else assert(fs.existsSync(link),file+' '+link)
  }
  const png = fs.readFileSync(name+'.png')
  assert.equal(png.toString('ascii',1,4),'PNG',file)
  assert.equal(png.readUInt32BE(16),1920,file)
  assert.equal(png.readUInt32BE(20),1080,file)
}
const script = read('gallery.js')
for(const label of ["Edit Dan's Loadout",'Current states','Soldier + High Archist + Slave','Cold','AUTO','-2.65','-5%'])
  assert(script.includes(label),label)
assert.match(script,/Winter.*High Archist.*Soldier.*Standard.*Medicine/s)
console.log('5 gallery pages checked, local links, PNG sizes and loadout controls OK')
