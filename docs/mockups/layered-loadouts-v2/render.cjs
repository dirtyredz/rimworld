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
    await send('Emulation.setDeviceMetricsOverride',{width:1920,height:1080,deviceScaleFactor:1,mobile:false})

    for(const page of pages){
      await send('Emulation.setScrollbarsHidden',{hidden:page!=='customize'})
      if(!/^[a-z-]+$/.test(page)||!fs.existsSync(page+'.html'))throw Error(page)
      const url=pathToFileURL(path.resolve(page+'.html')).href
      await send('Page.navigate',{url})
      let result
      for(let i=0;i<100;i++){
        await new Promise(resolve=>setTimeout(resolve,40))
        const status=await send('Runtime.evaluate',{expression:`location.href===${JSON.stringify(url)} && document.readyState==='complete' && document.fonts.ready.then(()=>({
          width:document.documentElement.scrollWidth,height:document.documentElement.scrollHeight,
          broken:[...document.images].filter(i=>!i.naturalWidth).length,
          overflow:[...document.querySelectorAll('.btn,.field,.r,.win,.line,.tabbar,.cols,.head,footer')].filter(e=>e.scrollWidth>e.clientWidth+2).map(e=>e.textContent.slice(0,40))
        }))`,returnByValue:true,awaitPromise:true})
        result=status.result.value
        if(result)break
      }
      console.log(page,result)
      if(!result||result.width>1920||result.broken||result.overflow.length||(page!=='index'&&result.height>1080))throw Error('Layout check failed on '+page)
      const {data}=await send('Page.captureScreenshot',{captureBeyondViewport:true,clip:{x:0,y:0,width:1920,height:result.height,scale:1}})
      fs.writeFileSync(page+'.png',Buffer.from(data,'base64'))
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

