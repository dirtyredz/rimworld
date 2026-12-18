const page = location.pathname.split('/').pop().split('.')[0]
const pages = ['index','assign','pawn-picker','manager','custom']
const position = pages.indexOf(page)
const previous = pages[position-1]
const next = pages[position+1] || 'index'
document.body.insertAdjacentHTML('afterbegin', `
  <nav>
    ${position ? '<a href="index.html">‹ Gallery</a>　/　' : ''}Layered Loadouts　<b>${document.title}</b>
    <div class="end">${previous ? '<a href="'+previous+'.html">‹ Prev</a>　' : ''}
    ${position+1} / 5　<a href="${next}.html">${next==='index'?'Gallery':'Next'} ›</a></div>
  </nav>`)
document.querySelector('footer').insertAdjacentHTML('beforeend',
  `<div class="end"><a href="${page}.html">HTML</a>　<a href="${page}.png">PNG ↗</a></div>`)

function icon(id, size=21) {
  return `<svg width="${size}" height="${size}" aria-label="${id}"><use href="#${id}"/></svg>`
}

const rows = [
  ['Winter','#4891ab','❄　Cold <small>AUTO</small>', 'p v g'],
  ['High Archist','#41bcc0','High Archist','crest mask'],
  ['Soldier','#34cd7d','any','v+1 t s helm+3 b+1 formal+1'],
  ['Standard','#e2d679','any','s+6 t formal h b'],
  ['Medicine','#e6b484','any','med+2']
]
function items(list,size) {
  return '<div class="items">'+list.split(' ').map(item=>{
    const [id,qty]=item.split('+')
    return `<span class="tile">${icon(id,size)}${qty?'<small>+'+qty+'</small>':''}</span>`
  }).join('')+'</div>'
}
const pawn=document.querySelector('.pawn')
if(pawn){
  pawn.insertAdjacentHTML('afterbegin',`<div class="head">
    <span class="btn on arrow">‹</span>${icon('dan',34)}<h1>Edit Dan's Loadout</h1>
    <span class="btn on arrow end">›</span><a class="close" href="assign.html">×</a>
  </div>`)
  pawn.insertAdjacentHTML('beforeend','<div class="current"><span class="dim">Current states</span> Soldier + High Archist + Slave</div>')
  document.querySelector('.preview').innerHTML='View stats as if <span class="btn grow on">Soldier + High Archist + Slave　▾</span> were active'
  document.querySelector('.conflict').innerHTML='▲　Prestige marine armor (High Archist) blocks Flak vest (Soldier)'
}
const tags=document.querySelector('.tags')
if(tags){
  const summary=tags.classList.contains('summary')
  tags.innerHTML=rows.map(([name,color,condition,gear],i)=>`
    <div class="tag ${pawn&&!i?'faded':''}">
      <span class="grip" style="--color:${color}">⠿</span><span class="label">${name}</span>
      ${items(gear,summary?22:32)}
      <span class="${summary?'':'btn '}${!i?'auto':summary?'dim':'on'}">${condition}</span>
      ${summary?'':icon('bin')+icon('edit')}
    </div>`).join('')
}
const stats=document.querySelector('.stats')
if(stats) stats.innerHTML=`
  <div class="row">Move speed <span>-2.65</span>${items('range range b+1 mask',23)}</div>
  <div class="row">Global work speed <span>-5%</span>${items('formal+1',23)}</div>`
