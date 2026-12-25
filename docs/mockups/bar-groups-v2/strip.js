const marks = {
  Swords: '<path d="M3 2l7 2 16 18-4 4L4 9zM16 30l14-14 3 3-14 14zM25 28l3-3 7 7-3 3z"/><path transform="translate(36) scale(-1 1)" d="M3 2l7 2 16 18-4 4L4 9zM16 30l14-14 3 3-14 14zM25 28l3-3 7 7-3 3z"/>',
  Hammer: '<path d="M7 33l-4-4 15-15 4 4zM7 12L17 2l5 5-1 2 6 6 3-1 4 5-10 10-5-5 1-3-6-6-2 2z"/>',
  Pickaxe: '<path d="M3 29l4 4 15-17-3-3zM8 3Q32 2 33 28Q26 11 8 3M21 8l4-5 5 4-5 6z"/>',
  Leaf: '<path d="M6 26Q-1 10 19 7L32 2Q34 33 10 29L4 35 2 32Q10 23 24 13Q14 17 6 26"/>',
  Medical: '<path d="M13 3h10v10h10v10H23v10H13V23H3V13h10z"/>',
  Shield: '<path fill-rule="evenodd" d="M18 2L32 7Q32 28 18 34Q4 28 4 7zM18 7v22Q27 23 27 10z"/>',
  Bow: '<path d="M3 6Q29 7 30 33L24 24Q22 14 12 12zM3 30L30 3M22 4l10-2-2 10zM3 26l6-6v7l-6 6zM10 27h6l-6 6H3z"/><path fill="none" stroke="currentColor" stroke-width="2" d="M3 6L30 33M4 29L28 6"/>',
  Flask: '<path fill-rule="evenodd" d="M11 3h14v4h-2v8l10 15-2 3H5l-2-3 10-15V7h-2zM16 7v9l-4 6q4-4 12 0l-4-6V7zM18 26a2 2 0 1 0 .1 0"/>',
  Paw: '<ellipse cx="6" cy="16" rx="3.5" ry="5"/><ellipse cx="14" cy="9" rx="3.5" ry="5"/><ellipse cx="23" cy="9" rx="3.5" ry="5"/><ellipse cx="31" cy="16" rx="3.5" ry="5"/><path d="M10 23Q18 9 27 23Q35 37 18 31Q2 37 10 23"/>',
  Pot: '<path d="M5 18h26v8l-5 6H10l-5-6zM3 15q2-6 12-6V5h6v4q10 0 12 6zM1 19h4v4H1zM31 19h4v4h-4z"/>',
  Crate: '<path fill-rule="evenodd" d="M2 4h32v28H2zM6 8v20h24V8z"/><path stroke="currentColor" stroke-width="3" d="M6 8l24 20M6 28L30 8"/>',
  Book: '<path d="M2 6Q10 4 16 9v22Q9 26 2 28zM34 6Q26 4 20 9v22q7-5 14-3z"/>',
  Star: '<path d="M18 1l5 11 12 1-9 9 2 12-10-6-11 6 3-12-9-9 12-1z"/>',
  Skull: '<path fill-rule="evenodd" d="M10 25C0 24 1 2 18 2s18 22 8 23v7h-4v-4h-2v4h-4v-4h-2v4h-4zM8 14q0 10 8 5v-3zM28 14q0 10-8 5v-3zM18 20l-2 5h4z"/>',
  Moon: '<path d="M23 2A16 16 0 1 0 34 23A14 14 0 0 1 23 2"/>',
  Flag: '<path d="M5 3h4v31H5zM11 6Q17 1 23 5Q27 8 33 4v16q-6 4-12 0-4-3-10 1z"/>'
}
const colours = ['#346da8','#ae443b','#42834d','#ac7927','#8253ab','#248585','#ac507f','#686e72']
const glyph = key => `<svg viewBox="0 0 36 36" fill="currentColor">${marks[key]}</svg>`
function tile(key, colour, count = '') {
  const face = key === '+' ? '<b>+</b>' : marks[key] ? glyph(key) : key
  return `<div class="tile ${count ? 'hidden' : ''}" style="--paint:${colours[colour] || '#30363a'}">${face}${count && '<strong>'+count+'</strong>'}</div>`
}
function group(name, key, colour, count) {
  const eye = `<svg viewBox="0 0 18 16"><path fill="none" stroke="currentColor" stroke-width="1.6" d="M1 8Q9 -2 17 8Q9 18 1 8Z"/><circle cx="9" cy="8" r="3" fill="currentColor"/>
    ${count ? '<path stroke="#151719" stroke-width="5" d="M2 15L16 1"/><path stroke="currentColor" stroke-width="2" d="M2 15L16 1"/>' : ''}</svg>`
  return `<div class="group">${tile(key,colour,count)}<div class="name">${eye}${name}</div></div>`
}
const hair = [
  'M10 21Q7 4 23 4Q39 3 37 23L29 12Q28 19 19 18L21 13Z',
  'M9 19Q5 13 11 10Q9 3 17 5Q21 -2 27 4Q35 1 35 8Q43 14 36 21L32 15Q20 20 14 14Z',
  'M9 19Q3 9 13 10L9 5L19 6Q31 -3 37 10L39 18L29 14L31 18L16 13Z',
  'M7 32Q1 2 23 4Q43 3 40 33L33 28L31 17L22 10L14 20L14 32Z',
  'M10 18Q7 4 24 3Q41 5 36 22L30 12L28 15L17 12Z',
  'M9 22Q6 6 21 5Q18 -1 29 0Q35 3 31 7Q42 10 36 24L26 12L13 19Z'
]
const people = [
  ['Mira','#edc29b','#43332e','#497888'],['Kazrov','#a76943','#291f1d','#996247'],
  ['Georg','#f4cba3','#c7c4b7','#556472'],['Lynx','#d6a67c','#923f25','#777343'],
  ['Rafe','#86533c','#302929','#775262'],['Tess','#e9bfa1','#b38a48','#477769']
]
function portrait([name,skin,h,coat],i) {
  return `<div class="pawn"><svg viewBox="0 0 48 48" stroke="#100f0d" stroke-width="1.8" stroke-linejoin="round">
    <path fill="${coat}" d="M12 46Q7 28 24 28Q41 28 36 46Q24 50 12 46Z"/>
    <path fill="#282729" d="M16 31L24 43L32 31Z"/>
    <path fill="${skin}" d="M11 18Q11 6 24 6Q37 6 37 18L35 27Q24 41 13 27Z"/>
    <path fill="#50271f33" stroke="none" d="M12 18Q14 36 32 29Q25 37 13 27Z"/>
    <path fill="${h}" d="${hair[i]}"/>
    ${i===1||i===4 ? '<path fill="'+h+'" d="M12 21L20 27L24 25L29 27L36 21L34 30L25 36L15 31Z"/>' : ''}
    <path stroke-width="2.6" stroke-linecap="round" d="M19 21v2M30 21v2"/>
    </svg><span>${name}</span></div>`
}
function bar(size = 48, pawns = 6) {
  return `<div class="bar" style="--size:${size}px">${people.slice(0,pawns).map(portrait).join('')}
    ${group('Guard','Swords',0)}${group('Docs','Medical',1,3)}${group('Farm','Leaf',2)}${tile('+')}</div>`
}
