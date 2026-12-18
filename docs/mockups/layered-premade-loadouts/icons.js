// Local equipment and controls from layered-loadouts-v2/loadout.html
document.body.insertAdjacentHTML('afterbegin', `<svg xmlns="http://www.w3.org/2000/svg" width="0" height="0" style="position:absolute"><defs>
<linearGradient id="steel"><stop stop-color="#757269"/><stop offset=".42" stop-color="#e4dbc1"/><stop offset="1" stop-color="#827e73"/></linearGradient>
<linearGradient id="wool"><stop stop-color="#577880"/><stop offset=".4" stop-color="#88a9ae"/><stop offset="1" stop-color="#405760"/></linearGradient>
<g id="fur" fill="#e6d4af"><path d="M14 13Q18 1 32 4Q48 1 51 14L46 22L42 20L32 29L20 20L17 21Z"/><path fill="#423c34" d="M22 12Q32 5 42 12L32 22Z"/></g>
<g id="coat"><path d="M18 12L9 17L3 39L12 42L18 31L14 56Q21 61 31 59L32 51L34 59Q44 61 51 56L46 30L52 42L61 39L55 17L45 12Z"/><path fill="#000" opacity=".23" stroke="none" d="M17 20L22 34L18 54L30 59L14 56L18 30L12 42L6 40Z M45 17L42 34L47 58L51 56L46 30L52 42L57 40Z"/><path fill="none" stroke-width="1.7" d="M32 23V52M21 36L26 39M43 36L38 39"/></g>
<symbol id="p" viewBox="0 0 64 64"><use href="#coat" fill="url(#wool)"/><use href="#fur"/><path fill="#ead6ae" d="M4 36L14 39L12 45L2 42ZM50 39L60 36L62 42L52 45Z"/></symbol>
<symbol id="h" viewBox="0 0 64 64"><g transform="rotate(-13 32 32)"><path fill="#bc8956" d="M3 28Q11 36 16 30L19 15Q22 10 31 15Q43 10 45 16L49 30Q55 34 61 28Q63 48 32 48Q1 48 3 28Z"/><path fill="#513323" d="M16 27Q32 34 48 27L49 33Q32 41 15 33Z"/><path fill="none" stroke="#efcb90" d="M10 39Q32 49 54 39"/></g></symbol>
<symbol id="v" viewBox="0 0 64 64"><path fill="#696b67" d="M12 10L23 6Q32 21 41 6L52 10Q46 24 55 29L51 55Q32 62 13 55L9 29Q18 24 12 10Z"/><path fill="#424848" d="M21 17L32 23L43 17L48 30L44 46H20L16 30Z"/><path fill="#979587" d="M10 37H54V46H10Z"/><path fill="#52534d" d="M26 36H38V47H26Z"/></symbol>
<symbol id="s" viewBox="0 0 64 64"><path fill="url(#steel)" d="M23 7L10 13L3 43L13 46L19 28L16 56Q32 60 48 56L45 28L51 46L61 43L54 13L41 7Z"/><path fill="#514b43" d="M22 8Q32 4 42 8Q40 19 32 21Q24 19 22 8Z"/><path fill="none" stroke="#766e60" d="M32 21V32M20 51H44"/></symbol>
<symbol id="t" viewBox="0 0 64 64"><path fill="#8f8471" d="M14 7H50L56 55L38 58L32 27L26 58L8 55Z"/><path fill="#504940" d="M14 8H50V15H14Z"/><path fill="#bfb29c" d="M12 26L25 28L24 41L10 39ZM52 26L39 28L40 41L54 39Z"/></symbol>
<symbol id="b" viewBox="0 0 64 64"><g fill="url(#steel)"><path id="boot" d="M14 14L32 12L30 40L34 49Q26 57 3 54Q1 44 14 39ZM12 12L33 10V20L14 23ZM14 34L30 32L31 41L20 45L12 40Z"/><use href="#boot" transform="translate(63 -6) scale(-.91 1)"/></g></symbol>
<symbol id="g" viewBox="0 0 64 64"><g fill="#c6a57f"><path id="mitt" d="M11 44Q1 23 8 17Q12 14 16 17Q20 11 25 18L27 26Q34 20 35 28L28 44ZM10 44H29V54H10Z"/><use href="#mitt" transform="translate(67 -6) scale(-1 1)"/></g></symbol>

<symbol id="med" viewBox="0 0 64 64"><rect x="6" y="12" width="52" height="42" rx="6" fill="#a8bca5"/><path fill="#b95342" d="M26 17h12v10h10v12H38v10H26V39H16V27H26z"/></symbol>
<symbol id="range" viewBox="0 0 64 64"><path fill="#818789" d="M4 35l30-14 4 3L60 13l2 6-21 12 2 9-8 3-6-8-17 8z"/><path fill="#b18455" d="M4 35l21-9 4 9-11 7-5 12-9-3z"/></symbol>
<symbol id="helm" viewBox="0 0 64 64"><path fill="#b5ac85" d="M5 38Q3 7 34 7q24 0 24 30l4 6-35 1-5 11H10z"/><path d="M5 34l52-2v6L5 40z" fill="#635849"/></symbol>
<symbol id="copy" viewBox="0 0 64 64"><path fill="#bdbcb4" d="M7 6h32v41H7z"/><path fill="#eee9db" d="M23 16h21l12 12v30H23zM44 16v12h12"/></symbol>
<symbol id="paste" viewBox="0 0 64 64"><rect x="9" y="9" width="45" height="49" fill="#b3996c"/><path fill="#ddd" d="M16 18h31v33H16zM22 4h19v12H22z"/></symbol>
<symbol id="bin" viewBox="0 0 64 64"><path fill="#c8c6bc" d="M13 19h38l-5 39H18zM8 10h16V5h16v5h16v8H8zM25 25v26m13-26v26"/></symbol>
<symbol id="edit" viewBox="0 0 64 64"><path stroke="#ddd9ce" stroke-width="5" d="M6 14h52M6 32h52M6 50h52"/><g fill="#ddd9ce"><circle cx="20" cy="14" r="7"/><circle cx="43" cy="32" r="7"/><circle cx="26" cy="50" r="7"/></g></symbol>
<symbol id="formal" viewBox="0 0 64 64"><path fill="#c6bfb1" d="M6 19L19 7H45L58 19L52 43L47 41L46 58H18L17 41L12 43Z"/><path fill="#736e65" d="M19 7L32 24L45 7Z"/><path fill="#ddd7c9" d="M19 7L14 18L25 29L32 24L39 29L50 18L45 7L32 24Z"/><path d="M32 25V57M36 34h1M36 42h1M36 50h1"/></symbol>
<symbol id="dan" viewBox="0 0 48 64">
  <path fill="#666560" d="M7 56V29Q24 17 41 29V56Q24 65 7 56Z"/>
  <path fill="#aaa8a2" d="M6 21L23 38L42 21V35L26 46V59H22V46L6 35Z"/>
  <path fill="#f2cf98" d="M10 13H38L34 27Q24 36 14 27Z"/>
  <path fill="#526167" d="M5 16L11 3H36L43 16Z"/>
  <path d="M18 18v3m12-3v3"/>
</symbol>
<symbol id="mask" viewBox="0 0 64 64">
  <path fill="#eeeae4" d="M8 16Q32 -6 56 16L50 49L33 60L14 49Z"/>
  <path fill="#464648" d="M9 22L28 28H36L55 22L45 35L35 33V56H29V33L19 35Z"/>
</symbol>
<symbol id="crest" viewBox="0 0 64 64">
  <use href="#mask"/><path fill="#d6af3c" d="M1 27Q4 2 32 2Q60 2 63 27L49 30Q32 6 15 30Z"/>
</symbol>
</defs></svg>`)
