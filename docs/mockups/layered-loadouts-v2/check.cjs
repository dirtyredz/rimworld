const fs=require('node:fs')
const assert=require('node:assert/strict')
process.chdir(__dirname)
const files=fs.readdirSync('.').filter(n=>n.endsWith('.html'))
const gallery=fs.readFileSync('index.html','utf8')
for(const file of files){
  const html=fs.readFileSync(file,'utf8')
  const name=file.slice(0,-5)
  if(name!=='index')assert(gallery.includes('href="'+file+'"'),file)
  for(const [,link] of html.matchAll(/(?:href|src)="([^"]+)"/g)){
    if(link.startsWith('#'))assert(html.includes('id="'+link.slice(1)+'"'),file+' '+link)
    else assert(fs.existsSync(link.split('#')[0]),file+' '+link)
  }
  const png=fs.readFileSync(name+'.png')
  assert.equal(png.toString('ascii',1,4),'PNG',file)
  assert.equal(png.readUInt32BE(16),1920,file)
  if(name!=='index')assert.equal(png.readUInt32BE(20),1080,file)
  if(name.startsWith('tag-')||name==='winter'){
    const rows=html.split('class="requirements">')[1].split('class="picker">')[0]
    for(const control of ['ⓘ','class="field"','#edit','#copy','#paste','#bin'])
      assert(rows.includes(control),file+' missing '+control)
    for(const tab of ['Apparel','Melee','Ranged','Medicine','Items',name==='tag-prosthetics'?'Prosthetics':'Textiles'])
      assert(html.includes('>'+tab+'</a>'),file+' missing '+tab)
    assert(html.includes('Mass Assign to Pawns'),file)
  }
}
console.log(files.length+' gallery pages checked, local links, SVG references, PNG sizes and editor controls OK')
for(const file of ['customize','customize-fixed']){
  const html=fs.readFileSync(file+'.html','utf8')
  assert.equal(html.match(/class="track"/g)?.length,2)
  for(const label of ['Statistics','Hit points 0% - 100%','any quality','Set as default','verified against owner screenshot 13'])assert(html.includes(label),label)
  assert.equal(html.includes('class="materials"'),file==='customize')
  if(file==='customize'){
    assert(html.match(/aria-label="Disallowed"/g).length>=17)
    for(const label of ['Customize Cape','Preview Quality','Cloth','19.4F','27.5F','10.8%'])assert(html.includes(label),label)
  }
}
console.log('Customize material and fixed-item controls OK')

