const fs = require('node:fs')
const path = require('node:path')
const {pathToFileURL} = require('node:url')
const {spawn} = require('node:child_process')
const {once} = require('node:events')
process.chdir(__dirname)
const pages = process.argv.slice(2)
if (!pages.length) pages.push(...fs.readdirSync('.').filter(n=>n.endsWith('.html')).map(n=>n.slice(0,-5)).sort((a,b)=>Number(a==='index')-Number(b==='index')))
const profile = fs.mkdtempSync(path.resolve('render-profile-'))
const chrome = spawn('C:/Program Files/Google/Chrome/Application/chrome.exe',[
  '--headless','--disable-gpu','--disable-crashpad','--disable-breakpad','--disable-background-networking','--disable-component-update','--disable-sync','--no-first-run',
  '--no-default-browser-check','--remote-debugging-port=0','--user-data-dir='+profile,'about:blank'
],{windowsHide:true})
const closed = once(chrome,'close')
async function render(){
  const url = await new Promise((resolve,reject)=>{
    const timer=setTimeout(()=>reject(Error('Chrome startup timeout')),15000)
    chrome.stderr.on('data',data=>{
      const match=String(data).match(/DevTools listening on (ws:\/\/\S+)/)
      if(match){clearTimeout(timer);resolve(match[1])}
    })
  })
  const ws=new WebSocket(url)
  await once(ws,'open')
  let id=0,sessionId
  const pending=new Map()
  ws.onmessage=e=>{
    const m=JSON.parse(e.data)
    pending.get(m.id)?.(m)
    pending.delete(m.id)
  }
  function send(method,params={}){
    return new Promise((resolve,reject)=>{
      const timer=setTimeout(()=>reject(Error(method+' timeout')),15000)
      pending.set(++id,m=>{
        clearTimeout(timer)
        if(m.error)reject(Error(m.error.message))
        else resolve(m.result)
      })
      ws.send(JSON.stringify({id,method,params,sessionId}))
    })
  }
  try{
    const {targetId}=await send('Target.createTarget',{url:'about:blank'})
    sessionId=(await send('Target.attachToTarget',{targetId,flatten:true})).sessionId
    await send('Network.enable')
    await send('Network.setBlockedURLs',{urls:['http://*','https://*']})
    const compact=process.env.COMPACT==='1'
    const [width,height]=compact?[1024,768]:[1920,1080]
    await send('Emulation.setDeviceMetricsOverride',{width,height,deviceScaleFactor:1,mobile:false})

    for(const page of pages){
      await send('Emulation.setScrollbarsHidden',{hidden:true})
      if(!/^[a-z-]+$/.test(page)||!fs.existsSync(page+'.html'))throw Error(page)
      const url=pathToFileURL(path.resolve(page+'.html')).href
      await send('Page.navigate',{url})
      let result
      for(let i=0;i<100;i++){
        await new Promise(resolve=>setTimeout(resolve,40))
        const status=await send('Runtime.evaluate',{expression:`location.href===${JSON.stringify(url)} && document.readyState==='complete' && document.fonts.ready.then(()=>({
          width:document.documentElement.scrollWidth,height:document.documentElement.scrollHeight,
          broken:[...document.images].filter(i=>!i.naturalWidth).length,
          missing:[...document.querySelectorAll('use')].filter(e=>!document.querySelector(e.getAttribute('href'))).length,
          overflow:[...document.querySelectorAll('.btn,.field,.row,.win,.line,.head,.tag,.tags,footer')].filter(e=>e.scrollWidth>e.clientWidth+2||(!e.matches(".paint,:has(> .menu)") && e.scrollHeight>e.clientHeight+2)).map(e=>e.textContent.trim().slice(0,40))
        }))`,returnByValue:true,awaitPromise:true})
        result=status.result.value
        if(result)break
      }
      console.log(page,result)
      if(!result||result.width>width||result.broken||result.missing||result.overflow.length||result.height>height)throw Error('Layout check failed on '+page)
      if(page==='manager' && compact){
        const test=await send('Runtime.evaluate',{expression:`(()=>{
          const visible=()=>[...document.querySelectorAll('aside .win')].filter(e=>e.offsetWidth).map(e=>e.id).join()
          if(visible())return false
          for(const id of ['source','delete']){
            document.querySelector('a[href="#'+id+'"]').click()
            if(visible()!==id)return false
            document.querySelector('#'+id+' .close').click()
            if(visible())return false
          }
          return true
        })()`})
        if(!test.result.value)throw Error('Compact manager dialog check failed')
      }
      const {data}=await send('Page.captureScreenshot')
      fs.writeFileSync(page+(compact?'.compact':'')+'.png',Buffer.from(data,'base64'))
    }
  } finally {
    sessionId=undefined
    await send('Browser.close')
    ws.close()
  }
}
render().catch(e=>{console.error(e);process.exitCode=1;chrome.kill()}).finally(async()=>{
  await closed
  if(path.dirname(profile)===__dirname && path.basename(profile).startsWith('render-profile-'))
    fs.rmSync(profile,{recursive:true,force:true,maxRetries:6})
})
