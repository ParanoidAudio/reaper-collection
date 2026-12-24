-- @description CLARITY — Auto Pop & Click Remover | Reversible Spectral & WAV Restoration
-- @version 3.2
-- Creado por Julio Guzman
-- REAPER 7.51+ (IP_SPECEDIT API). No SWS or ReaImGui required.
-- Supports normal source trimming; never overwrites original audio files.
-- Local FFT spectrogram, bilingual EN/ES UI & manual, WAV reconstruction & A-B difference.
local r = reaper
local P = {sens=65, maxms=12, minDb=-70, protect=60, gain=22, pad=1}
local presets = {
  {'Clicks digitales',65,12,-70,60,22,1},
  {'Voz / mouth clicks',58,20,-64,72,18,1},
  {'Instrumentos',45,12,-60,88,14,4},
  {'Pops graves',55,35,-58,72,16,7},
  {'Busqueda intensa',82,30,-75,40,20,5},
  {'Voz delicada / legato',42,9,-62,94,12,0},
  {'Voz cercana / podcast',68,16,-68,78,20,1},
  {'Vinilo / microclicks',78,6,-78,65,24,0},
  {'Guitarra limpia',43,8,-65,93,12,0},
  {'Piano / ataques protegidos',38,8,-60,96,10,0},
  {'Plosivas suaves',45,30,-62,80,12,3},
  {'Clicks aislados fuertes',55,5,-55,85,28,0}
}
local mode=1
local ui={
  page=1,preset=1,autoPlay=true,render=nil,cancel=false,stage="",progress=0,path=nil,lastError="",
  lang=(r and r.GetExtState and r.GetExtState('AutoPopClickRemover','lang')=='en') and 'en' or 'es',
  presetEn={
    'Digital clicks','Vocal / mouth clicks','Instruments','Low-end pops','Intensive search',
    'Delicate vocal / legato','Close vocal / podcast','Vinyl / micro-clicks','Clean guitar',
    'Piano / protected attacks','Soft plosives','Isolated loud clicks'
  }
}
ui.tr=function(es,en) return ui.lang=='en' and en or es end
ui.pName=function(i) return ui.lang=='en' and ui.presetEn[i] or presets[i][1] end
local sourceOffset,playrate=0,1
local specCache, specDrag, manualOpen, manualScroll, showSpec = nil,nil,false,0,true
local soloBand=false
local wavPath,wavAudible,wavStale=nil,false,false
local differencePath,differenceAudible,originalWavPath=nil,false,nil
local bandRepair=false -- opcion independiente; Natural de v2.4 sigue siendo el valor inicial
local repairMode=3 -- 1: Natural estricto; 2: AR corto; 3: Natural + rescate; 4: rescate espectral
local wavStrength=100
local wavFadeMs=1.5 -- fundidos en muestras limpias fuera del tramo danado
local wavReport=""
local wavToggle,wavCommit,generateWav
local scanPeak=0
local audioBlocks=0
local jobReply=nil
local scanBuffer=nil
local item,take,proj,base,preview=false,nil,nil,nil,false
local origin, length, a0,a1,sr,ch=0,0,0,0,48000,1
local events,frames={},{}
local chosen,scroll=0,0
local status=ui.tr('Selecciona un item de audio y pulsa Analizar.','Select an audio item and click Analyze.')
ui.toggleLang=function()
  local wasIdle=(status=='Selecciona un item de audio y pulsa Analizar.' or status=='Select an audio item and click Analyze.')
  ui.lang=(ui.lang=='en') and 'es' or 'en'
  if r and r.SetExtState then r.SetExtState('AutoPopClickRemover','lang',ui.lang,true) end
  if wasIdle then status=ui.tr('Selecciona un item de audio y pulsa Analizar.','Select an audio item and click Analyze.') end
end
local job,accessor,progress=nil,nil,0
local dirty=false
local closing=false
local lastcap=0
local activeSlider=nil
local expectedChunk=nil
local lastUpdate=0
local skipped=0
local floor,ceil,abs,sqrt,exp,log=math.floor,math.ceil,math.abs,math.sqrt,math.exp,math.log
local function clamp(v,a,b) return math.max(a,math.min(b,v)) end
local function db(x) return 20*log(math.max(1e-12,x),10) end
local function amp(x) return 10^(x/20) end
local function now() return r.time_precise() end
local function valid() return proj and item and r.ValidatePtr2(proj,item,'MediaItem*') end
local function currentTake() if valid() then return r.GetActiveTake(item) end end
local function countEd(tk) return r.GetMediaItemTakeInfo_Value(tk,'IP_SPECEDIT:CNT') end
local function readchunk() if not valid() then return nil end local ok,s=r.GetItemStateChunk(item,'',false); return ok and s or nil end
-- Ignore item selection and spectral edit selection, which can change during listening.
local function canonical(s) if not s then return nil end return (s:gsub('\n%s*SEL%s+[^\n]*',''):gsub('\r','')) end
local function restore(force)
  if not preview then return true end
  if not valid() then preview=false; wavAudible=false; differenceAudible=false; return false end
  -- Do not silently overwrite edits made externally during preview.
  if not force and expectedChunk and canonical(readchunk())~=canonical(expectedChunk) then
    status=ui.tr('El item cambio fuera del script. Usa Cancelar y confirma la restauracion.','Item changed outside the script. Click Cancel and confirm restore.')
    return false
  end
  if not base or not r.SetItemStateChunk(item,base,false) then status=ui.tr('Error al restaurar el item.','Error restoring item.'); return false end
  take=currentTake(); preview=false; wavAudible=false; differenceAudible=false; expectedChunk=nil;specCache=nil
  r.UpdateItemInProject(item); r.UpdateArrange()
  return true
end
local function stopjob()
  if accessor then r.DestroyAudioAccessor(accessor); accessor=nil end
  job=nil;jobReply=nil;scanBuffer=nil
end
local function finishCancel()
  if preview and not restore(false) then
    if r.MB(ui.tr('El item cambio mientras la vista previa estaba activa. Restaurar el estado anterior al analisis? Esto tambien revierte los cambios externos en este item.','The item changed while preview was active. Restore the pre-analysis state? This also reverts external edits on this item.'),'CLARITY | Auto Pop & Click Remover',4)~=6 then return false end
    if not restore(true) then return false end
  end
  wavPath=nil;wavAudible=false;wavStale=false;wavReport="";differencePath=nil;differenceAudible=false;originalWavPath=nil
  stopjob(); events={}; frames={}; chosen=0; scroll=0; base=nil; dirty=false; soloBand=false; specCache=nil
  status=ui.tr('Cancelado. Se descarto la sesion de reparacion.','Cancelled. Repair session discarded.')
  return true
end
-- REAPER API and reaper.array operations are executed only by the main deferred loop.
-- The coroutine performs numerical processing on ordinary Lua tables.
local function readBlock(aa,rate,channels,pos,ns,buf)
  buf=buf or r.new_array(ns*channels)
  buf.clear()
  local ret=r.GetAudioAccessorSamples(aa,rate,channels,pos,ns,buf)
  if type(ret)~='number' then
    error(string.format(ui.tr('GetAudioAccessorSamples devolvio %s (SR=%d, CH=%d, t=%.6f, muestras=%d).','GetAudioAccessorSamples returned %s (SR=%d, CH=%d, t=%.6f, samples=%d).'),tostring(ret),rate,channels,pos,ns),0)
  end
  if ret<0 then error(string.format(ui.tr('Error de lectura de audio en %.6f s (codigo %d).','Audio read error at %.6f s (code %d).'),pos,ret),0) end
  return {code=ret,data=ret>0 and buf.table() or nil}
end
local function serviceScan(req)
  if req.kind=='open' then
    accessor=r.CreateTakeAudioAccessor(req.take)
    if not accessor then error(ui.tr('No se pudo abrir el audio.','Could not open audio.'),0) end
    local as,ae=r.GetAudioAccessorStartTime(accessor),r.GetAudioAccessorEndTime(accessor)
    if type(as)~='number' or type(ae)~='number' then error(ui.tr('El lector no devolvio limites de tiempo validos.','Audio accessor returned invalid time bounds.'),0) end
    scanBuffer=r.new_array(req.capacity)
    return {start=as,finish=ae}
  elseif req.kind=='read' then
    return readBlock(accessor,req.rate,req.channels,req.pos,req.ns,scanBuffer)
  elseif req.kind=='close' then
    if accessor then r.DestroyAudioAccessor(accessor);accessor=nil end
    scanBuffer=nil
    return true
  end
  error(ui.tr('Solicitud de lectura desconocida.','Unknown read request.'),0)
end
-- Band energy from simple complementary one-pole filters; residual curvature detects abrupt changes.
-- All samples are read before FX. No files are written or overwritten.
local function scanFrames(tk, start, finish, rate, channels)
  local N=math.max(1,floor(rate*0.002+0.5)); local dt=N/rate
  local step=math.max(1,floor(rate/N))
  local info=coroutine.yield({kind='open',take=tk,capacity=step*N*channels})
  local as,ae=info.start,info.finish
  -- Take accessors normally use take-local time. Accommodate accessors that report project time.
  local accOrigin=as
  scanPeak=0;audioBlocks=0
  local span=ae-as
  if span+0.02<finish then error(ui.tr('El accessor no cubre la region del item.','Audio accessor does not cover the item range.')) end
  local total=floor((finish-start)*rate/N)
  if total<20 then error(ui.tr('La region es demasiado corta (minimo 40 ms).','Region is too short (minimum 40 ms).')) end
  local lp1,lp2,lp3,prev,prev2={},{},{},{},{}
  local k1,k2,k3=1-exp(-2*math.pi*250/rate),1-exp(-2*math.pi*1500/rate),1-exp(-2*math.pi*5000/rate)
  for c=1,channels do lp1[c]=0;lp2[c]=0;lp3[c]=0;prev[c]=0;prev2[c]=0 end
  local out={}; local n=0
  while n<total do
    local nf=math.min(step,total-n); local ns=nf*N
    local block=coroutine.yield({kind='read',rate=rate,channels=channels,pos=accOrigin+start+n*dt,ns=ns})
    local ret,buf=block.code,block.data
    if ret>0 then audioBlocks=audioBlocks+1 end
    for f=0,nf-1 do
      local bands,curv,pk,lo,hi={},{},{},{},{}
      for c=1,channels do
        local e1,e2,e3,e4,er,peak,respeak,mn,mx=0,0,0,0,0,0,0,0,0
        local l1,l2,l3,pr,pr2=lp1[c],lp2[c],lp3[c],prev[c],prev2[c]
        for j=0,N-1 do
          local x=ret==0 and 0 or buf[(f*N+j)*channels+c]
          l1=l1+k1*(x-l1); l2=l2+k2*(x-l2); l3=l3+k3*(x-l3)
          local b1,b2,b3,b4=l1,l2-l1,l3-l2,x-l3
          local d=x-2*pr+pr2; pr2=pr;pr=x
          e1=e1+b1*b1;e2=e2+b2*b2;e3=e3+b3*b3;e4=e4+b4*b4;er=er+d*d
          peak=math.max(peak,abs(x));scanPeak=math.max(scanPeak,peak);respeak=math.max(respeak,abs(d));mn=math.min(mn,x);mx=math.max(mx,x)
        end
        lp1[c],lp2[c],lp3[c],prev[c],prev2[c]=l1,l2,l3,pr,pr2
        bands[c]={sqrt(e1/N),sqrt(e2/N),sqrt(e3/N),sqrt(e4/N)}
        curv[c]={sqrt(er/N),respeak};pk[c]=peak;lo[c]=mn;hi[c]=mx
      end
      out[#out+1]={t=start+(n+f+0.5)*dt,b=bands,d=curv,p=pk,lo=lo,hi=hi}
    end
    n=n+nf; progress=0.72*n/total; coroutine.yield()
  end
  coroutine.yield({kind='close'})
  if audioBlocks==0 then error(ui.tr('No hay muestras de audio en la region seleccionada.','No audio samples in the selected region.'),0) end
  return out,dt
end
local function median(v)
  if #v==0 then return 0 end
  table.sort(v); return v[floor((#v+1)/2)]
end
local edges={0,250,1500,5000,24000}
local function detect(F,dt,params,profile,channels,rate)
  local result={}; local n=#F
  local threshold=23-0.19*params.sens -- dB excess above local context
  local minamp=amp(params.minDb); local maxlen=params.maxms/1000
  local guard=math.max(2,ceil(maxlen/(2*dt)))
  local radius=guard+math.max(8,ceil(0.030/dt))
  local function context(i,c,b)
    local l,rr={},{}
    for j=i-radius,i-guard,2 do if j>=1 then l[#l+1]=b==5 and F[j].d[c][1] or F[j].b[c][b] end end
    for j=i+guard,i+radius,2 do if j<=n then rr[#rr+1]=b==5 and F[j].d[c][1] or F[j].b[c][b] end end
    -- Require contrast on both sides, helps reject genuine sustained note attacks.
    return math.max(median(l),median(rr),1e-7)
  end
  local function metrics(i,c)
    local f=F[i]; local ratios={}; local maxr=-100;local nb=0
    for b=1,4 do
      ratios[b]=db(f.b[c][b]/context(i,c,b))
      if ratios[b]>=threshold-3 and f.b[c][b]>minamp*0.35 then nb=nb+1 end
      if (profile==4 and b<=2) or profile~=4 then maxr=math.max(maxr,ratios[b]) end
    end
    local sharp=db(f.d[c][1]/context(i,c,5)); local crest=f.d[c][2]/math.max(1e-9,f.d[c][1])
    local score=profile==4 and maxr or math.max(sharp,maxr-2)
    -- Una discontinuidad de pocas muestras puede diluirse en el RMS de 2 ms.
    local impulse=db(f.d[c][2]/(context(i,c,5)*3+1e-8))
    if profile~=4 and crest>=3.2 then score=math.max(score,impulse-2) end
    local candidate=f.p[c]>=minamp and score>=threshold
    if profile==4 then candidate=candidate and math.max(ratios[1],ratios[2])>=threshold
    else
      candidate=candidate and (sharp>=threshold-2 or (nb>=2 and maxr>=threshold+3) or (crest>=3.2 and impulse>=threshold+2))
      if params.protect>=60 and sharp<threshold and nb<3 and not (crest>=3.8 and impulse>=threshold+5) then candidate=false end
      if params.protect>=85 and crest<2.8 and sharp<threshold+5 then candidate=false end
    end
    return candidate,score,ratios
  end
  for c=1,channels do
    local group=nil
    local function flush()
      if not group then return end
      local width=(group.last-group.first+1)*dt
      if width<=maxlen+dt then
        local low,high=nil,nil
        for b=1,4 do
          if group.ratios[b]>=threshold-3 and (profile~=4 or b<=2) then low=low or b; high=b end
        end
        if not low then low,high=3,4 end
        local l=math.max(0,edges[low]*0.75)
        local h=math.min(rate/2,edges[high+1]*1.25)
        if profile==4 then h=math.min(h,1800) end
        if h>l+20 then
          result[#result+1]={t=F[group.peak].t,start=F[group.first].t-dt/2,finish=F[group.last].t+dt/2,
            score=group.score,low=l,high=h,chan=c-1,on=true,manual=false}
        end
      end
      group=nil
    end
    for i=2,n-1 do
      local f=F[i]
      -- Cheap prefilter saves context calculation for very quiet frames.
      local yes,sc,ratios=false,nil,nil
      if f.p[c]>=minamp then yes,sc,ratios=metrics(i,c) end
      if yes then
        if group and i-group.last>2 then flush() end
        if not group then group={first=i,last=i,peak=i,score=sc,ratios=ratios}
        else
          group.last=i
          if sc>group.score then group.peak=i;group.score=sc end
          for b=1,4 do group.ratios[b]=math.max(group.ratios[b],ratios[b]) end
        end
      elseif group and i-group.last>2 then flush() end
      if i%350==0 then progress=0.72+0.28*((c-1)+i/n)/channels;coroutine.yield() end
    end
    flush()
  end
  table.sort(result,function(a,b) return a.t<b.t end)
  return result
end
local function analyze()
  if job then return end
  if preview and not restore(false) then return end
  wavPath=nil;wavAudible=false;wavStale=false;wavReport="";differencePath=nil;differenceAudible=false;originalWavPath=nil
  base=nil;events={};frames={};chosen=0;scroll=0;dirty=false;specCache=nil;soloBand=false
  proj=r.EnumProjects(-1,'')
  item=r.GetSelectedMediaItem(proj,0)
  local selected=r.CountSelectedMediaItems(proj)
  if selected==0 then
    -- A time selection alone is enough if it identifies just one audio item.
    local ts,te=r.GetSet_LoopTimeRange2(proj,false,false,0,0,false)
    if te-ts>.001 then
      local matches={};local trackMatches={}
      for i=0,r.CountMediaItems(proj)-1 do
        local it=r.GetMediaItem(proj,i);local tk=r.GetActiveTake(it)
        local st=r.GetMediaItemInfo_Value(it,'D_POSITION');local en=st+r.GetMediaItemInfo_Value(it,'D_LENGTH')
        if tk and not r.TakeIsMIDI(tk) and math.min(te,en)-math.max(ts,st)>=.04 then
          matches[#matches+1]=it
          if r.IsTrackSelected(r.GetMediaItemTrack(it)) then trackMatches[#trackMatches+1]=it end
        end
      end
      if #trackMatches==1 then item=trackMatches[1] elseif #trackMatches==0 and #matches==1 then item=matches[1] end
    end
  end
  if selected>1 or not item then status=ui.tr('Selecciona un solo item de audio (clic sobre el clip), ademas de la region temporal.','Select a single audio item (click the clip), plus an optional time selection.');return end
  take=r.GetActiveTake(item)
  if not take or r.TakeIsMIDI(take) then status=ui.tr('Selecciona un item de audio, no MIDI.','Select an audio item, not MIDI.');return end
  sourceOffset=r.GetMediaItemTakeInfo_Value(take,'D_STARTOFFS')
  playrate=r.GetMediaItemTakeInfo_Value(take,'D_PLAYRATE')
  if abs(playrate-1)>1e-6 or r.GetTakeNumStretchMarkers(take)>0 or abs(r.GetMediaItemTakeInfo_Value(take,'D_PITCH'))>1e-6 then
    status=ui.tr('Item con cambio de velocidad, pitch o stretch markers: consolida una copia con Glue.','Item has playrate, pitch, or stretch markers: consolidate a copy with Glue.');return
  end
  if r.GetMediaItemTakeInfo_Value(take,'I_CHANMODE')~=0 then status=ui.tr('Modo de canal especial: consolida una copia con Glue.','Special channel mode active: consolidate a copy with Glue.');return end
  if r.GetMediaItemInfo_Value(item,'C_LOCK')~=0 then status=ui.tr('Desbloquea el item para analizarlo.','Unlock the item before analyzing.');return end
  local source=r.GetMediaItemTake_Source(take)
  local sourceLen,isQN=r.GetMediaSourceLength(source)
  origin=r.GetMediaItemInfo_Value(item,'D_POSITION');length=r.GetMediaItemInfo_Value(item,'D_LENGTH')
  if not isQN and (sourceOffset<0 or sourceOffset+length>sourceLen+0.02) then status=ui.tr('Item con loops: consolida una copia con Glue.','Looped item: consolidate a copy with Glue.');return end
  sr=r.GetMediaSourceSampleRate(source);if sr<8000 then sr=48000 end
  ch=r.GetMediaSourceNumChannels(source)
  if ch<1 or ch>8 then status=ui.tr('Se admiten fuentes de 1 a 8 canales.','Only 1 to 8 channel sources are supported.');return end
  a0,a1=0,length
  local ts,te=r.GetSet_LoopTimeRange2(proj,false,false,0,0,false)
  if te-ts>0.001 then a0=math.max(0,ts-origin);a1=math.min(length,te-origin) end
  if a1-a0<0.04 then status=ui.tr('La seleccion temporal no intersecta el item o es muy corta.','Time selection does not intersect the item or is too short.');return end
  if a1-a0>180 then status=ui.tr('Analiza regiones de hasta 180 s por vez.','Analyze regions up to 180 s at a time.');return end
  base=readchunk(); if not base then status=ui.tr('No se pudo guardar el estado original.','Could not store original item state.');return end
  if countEd(take)<0 then status=ui.tr('API espectral no disponible; actualiza REAPER.','Spectral editing API unavailable; update REAPER.');return end
  events={};frames={};chosen=0;scroll=0;progress=0;dirty=false;skipped=0
  local pp={};for k,v in pairs(P) do pp[k]=v end
  local profile=mode
  jobReply=nil
  job=coroutine.create(function()
    local dt;frames,dt=scanFrames(take,a0,a1,sr,ch)
    events=detect(frames,dt,pp,profile,ch,sr)
    chosen=#events>0 and 1 or 0;progress=1
    status=string.format(ui.tr('%d candidatos | %.2f s analizados | pico %.1f dBFS%s','%d candidates | %.2f s analyzed | peak %.1f dBFS%s'),#events,a1-a0,db(scanPeak),#events==0 and ui.tr(' | Aumenta sensibilidad o usa + Cursor.',' | Increase sensitivity or use + Cursor.') or '')
  end)
  status=ui.tr('Analizando audio...','Analyzing audio...')
end
local function setval(tk,key,value)
  if not r.SetMediaItemTakeInfo_Value(tk,key,value) then error(ui.tr('REAPER rechazo ','REAPER rejected ')..key) end
end
-- Frequency boundary is a constant curve. Add a point, then remove the defaults.
local function flatFreq(tk,idx,side,value)
  local prefix='I_SPECEDIT:'..idx..':'..side..'FREQ_'
  local readprefix='F_SPECEDIT:'..idx..':'..side..'FREQ_FREQ:'
  local count=r.GetMediaItemTakeInfo_Value(tk,prefix..'CNT')
  if count==1 and abs(r.GetMediaItemTakeInfo_Value(tk,readprefix..'0')-value)<1 then return end
  local added=r.GetMediaItemTakeInfo_Value(tk,prefix..'ADD:0:'..string.format('%.6f',value))
  local after=r.GetMediaItemTakeInfo_Value(tk,prefix..'CNT')
  if added<0 or added>=after then error(ui.tr('No se pudo establecer la banda espectral.','Could not set spectral band.')) end
  for i=after-1,0,-1 do if i~=added then r.GetMediaItemTakeInfo_Value(tk,prefix..'DEL:'..i) end end
  if abs(r.GetMediaItemTakeInfo_Value(tk,readprefix..'0')-value)>2 then error(ui.tr('La API no confirmo la frecuencia espectral.','API did not confirm spectral frequency.')) end
end
local function selectedCount() local n=0;for _,e in ipairs(events) do if e.on then n=n+1 end end;return n end
local function bounds(e)
  local pad=(e.pad or P.pad)/1000
  return math.max(a0,e.start-pad),math.min(a1,e.finish+pad)
end
local function spectralRows(chunk)
  local out={}
  for line in (chunk or ''):gmatch('[^\r\n]+') do
    local p,l=line:match('^%s*SPECTRAL_EDIT%s+([%+%-%.%deE]+)%s+([%+%-%.%deE]+)')
    if p and l then out[#out+1]={line=line,p=tonumber(p),l=tonumber(l)} end
  end
  return out
end
local function rawNewPosition(before,after)
  local seen={};for _,v in ipairs(spectralRows(before)) do seen[v.line]=(seen[v.line] or 0)+1 end
  local new={};for _,v in ipairs(spectralRows(after)) do if (seen[v.line] or 0)>0 then seen[v.line]=seen[v.line]-1 else new[#new+1]=v end end
  if #new==1 then return new[1].p end
end
local function addEdits()
  local tk=currentTake();if not tk then error(ui.tr('El take ya no existe.','Take no longer exists.')) end
  local n=0
  local coordinateMode=nil
  for _,e in ipairs(events) do if e.on and (not soloBand or e==events[chosen]) then
    local s,z=bounds(e)
    if z-s>0.0005 then
      local before=countEd(tk)
      local beforeChunk=(coordinateMode==nil and abs(sourceOffset)>1e-6) and readchunk() or nil
      local idx=r.GetMediaItemTakeInfo_Value(tk,'IP_SPECEDIT:ADD')
      if idx<0 or countEd(tk)~=before+1 then error(ui.tr('No se pudo crear una edicion espectral. Actualiza REAPER.','Could not create spectral edit. Update REAPER.')) end
      idx=math.floor(idx)
      local function put(kind,prop,val) setval(tk,kind..'_SPECEDIT:'..idx..':'..prop,val) end
      put('D','POSITION',coordinateMode=='source' and s+sourceOffset or s);put('D','LENGTH',z-s)
      if beforeChunk then
        -- REAPER chunk stores source coordinates. Determine whether native API already maps offset.
        local raw=rawNewPosition(beforeChunk,readchunk())
        if raw and abs(raw-(s+sourceOffset))<0.002 then coordinateMode='item'
        elseif raw and abs(raw-s)<0.002 then
          coordinateMode='source';put('D','POSITION',s+sourceOffset)
          local check=rawNewPosition(beforeChunk,readchunk())
          if not check or abs(check-(s+sourceOffset))>=0.002 then error(ui.tr('No se pudo verificar la posicion del recorte.','Could not verify trimmed source position.')) end
        else error(ui.tr('No se pudo verificar la posicion espectral del item recortado. Usa Glue en una copia.','Could not verify spectral position on trimmed item. Use Glue on a copy.')) end
      end
      put('F','GAIN',amp(-(e.gain or P.gain)))
      put('F','FADE_IN',0.18);put('F','FADE_OUT',0.18)
      put('F','FADE_LOW',0.08);put('F','FADE_HI',0.08)
      put('I','CHAN',e.chan);put('I','FLAGS',soloBand and 2 or 0)
      local low=clamp(e.low,0,sr/2-25);local high=clamp(e.high,low+20,sr/2)
      flatFreq(tk,idx,'TOP',high);flatFreq(tk,idx,'BOT',low)
      n=n+1
    end
  end end
  r.GetMediaItemTakeInfo_Value(tk,'IP_SPECEDIT:SORT')
  r.UpdateItemInProject(item);r.UpdateArrange()
  return n
end
local function ready()
  if job or not base or not valid() or r.EnumProjects(-1,'')~=proj then status=ui.tr('Analiza primero un item valido en este proyecto.','Analyze a valid item in this project first.');return false end
  if not preview and canonical(readchunk())~=canonical(base) then status=ui.tr('El item ha cambiado. Vuelve a analizar antes de aplicar.','The item has changed. Re-analyze before applying.');return false end
  return true
end
local function applyPreview()
  if not ready() then return false end
  if preview and not restore(false) then return false end
  wavPath=nil;wavStale=false;wavAudible=false;differencePath=nil;differenceAudible=false;originalWavPath=nil
  if selectedCount()==0 then status=ui.tr('No hay candidatos activados.','No active candidates.');dirty=false;return true end
  r.PreventUIRefresh(1)
  local ok,n=pcall(addEdits)
  if not ok then
    local restored=r.SetItemStateChunk(item,base,false);take=currentTake();r.UpdateItemInProject(item);r.UpdateArrange()
    preview=not restored;expectedChunk=preview and readchunk() or nil
  end
  r.PreventUIRefresh(-1)
  if not ok then status='Error: '..tostring(n)..(preview and ui.tr(' | Usa Cancelar para restaurar.',' | Click Cancel to restore.') or '');dirty=false;return false end
  preview=true;expectedChunk=readchunk();dirty=false;lastUpdate=now()
  status=soloBand and ui.tr('SOLO: banda afectada (no es la diferencia exacta A-B).','SOLO: affected band (not exact A-B difference).') or string.format(ui.tr('B | %d ediciones temporales. Escucha y ajusta.','B | %d temporary spectral edits. Audition and adjust.'),n)
  return true
end
local function toggleAB()
  if wavPath then return wavToggle() end
  soloBand=false
  if preview then
    if restore(false) then status=ui.tr('A | Original. Pulsa A/B para escuchar la reparacion.','A | Original. Press A/B to audition the repair.');dirty=false end
  else applyPreview() end
end
local function commit()
  if wavPath then return wavCommit() end
  if not ready() then return end
  soloBand=false
  if preview and not restore(false) then return end
  if selectedCount()==0 then status=ui.tr('No hay candidatos activados.','No active candidates.');return end
  r.Undo_BeginBlock2(proj);r.PreventUIRefresh(1)
  local ok,n=pcall(addEdits)
  if not ok then r.SetItemStateChunk(item,base,false);r.UpdateItemInProject(item);r.UpdateArrange() end
  r.PreventUIRefresh(-1)
  r.Undo_EndBlock2(proj,ok and 'CLARITY - Auto Pop & Click Remover' or ui.tr('CLARITY - Auto Pop & Click Remover (sin cambios)','CLARITY - Auto Pop & Click Remover (no changes)'),4)
  if not ok then status='Error: '..tostring(n);return end
  base=nil;preview=false;dirty=false;expectedChunk=nil
  status=string.format(ui.tr('Confirmado: %d ediciones espectrales. Ctrl+Z deshace.','Committed: %d spectral edits. Ctrl+Z undoes.'),n)
end
local function choose(i,seek)
  if #events==0 then chosen=0;return end
  chosen=clamp(i,1,#events)
  if chosen<=scroll then scroll=chosen-1 end
  specCache=nil
  if soloBand and preview then dirty=true end
  if seek and valid() and r.EnumProjects(-1,'')==proj then r.SetEditCurPos2(proj,origin+math.max(a0,events[chosen].t-0.10),true,true) end
end
local function markDirty()
  if wavPath then wavStale=true;dirty=false;status=ui.tr('WAV desactualizado: pulsa Generar WAV para escuchar los ajustes.','WAV out of date: click Regenerate WAV to hear changes.')
  elseif preview then dirty=true end
end
local function addManual()
  if not ready() then return end
  local t=r.GetCursorPositionEx(proj)-origin
  if t<a0 or t>a1 then status=ui.tr('Coloca el cursor dentro de la region analizada.','Place the edit cursor inside the analyzed region.');return end
  local e={t=t,start=math.max(a0,t-0.002),finish=math.min(a1,t+0.002),score=0,low=mode==4 and 0 or 1500,high=mode==4 and math.min(1200,sr/2) or sr/2,chan=-1,on=true,manual=true}
  events[#events+1]=e;table.sort(events,function(a,b)return a.t<b.t end)
  for i,v in ipairs(events) do if v==e then choose(i,false);break end end
  markDirty();status=ui.tr('Candidato manual agregado. Ajusta sus parametros.','Manual candidate added. Adjust its parameters.')
end
local function playNear()
  if chosen==0 or not valid() or r.EnumProjects(-1,'')~=proj then return end
  if (r.GetPlayStateEx(proj)&1)==1 then r.OnStopButtonEx(proj);return end
  r.SetEditCurPos2(proj,origin+math.max(a0,events[chosen].t-0.30),true,false);r.OnPlayButtonEx(proj)
end
-- UI gfx -----------------------------------------------------------
local nativeGfx=gfx
local uiScale=1
local gfx=setmetatable({}, {
  __index=function(_,k)
    if k=='w' or k=='h' or k=='mouse_x' or k=='mouse_y' or k=='x' or k=='y' then return nativeGfx[k]/uiScale end
    if k=='rect' or k=='line' then return function(a,b,c,d,...) return nativeGfx[k](a*uiScale,b*uiScale,c*uiScale,d*uiScale,...) end end
    if k=='setfont' then return function(i,n,z,...) return nativeGfx.setfont(i,n,math.max(9,math.floor(z*uiScale+.5)),...) end end
    if k=='measurestr' then return function(v) local a,b=nativeGfx.measurestr(v);return a/uiScale,b/uiScale end end
    return nativeGfx[k]
  end,
  __newindex=function(_,k,v) nativeGfx[k]=(k=='x' or k=='y') and v*uiScale or v end
})
local C={bg={.075,.065,.11},panel={.13,.105,.19},line={.27,.22,.38},text={.94,.92,.98},muted={.70,.66,.79},cyan={.74,.58,1},gold={.99,.72,.31},green={.25,.65,.46},red={.70,.28,.36}}
local function col(c,a) gfx.set(c[1],c[2],c[3],a or 1) end
local function rect(x,y,w,h,c,a) col(c,a);gfx.rect(x,y,w,h,1) end
local function text(x,y,s,c,sz,bold) col(c or C.text);gfx.setfont(1,'Segoe UI',sz or 14,bold and 98 or 0);gfx.x=x;gfx.y=y;gfx.drawstr(tostring(s)) end
local function hit(x,y,w,h) return gfx.mouse_x>=x and gfx.mouse_x<=x+w and gfx.mouse_y>=y and gfx.mouse_y<=y+h end
local click,held=false,false
local hints={
  es={sens='Aumenta si quedan clicks sin detectar; reduce si aparecen falsos positivos.',dur='Duracion maxima de un candidato; WAV solo reconstruye nucleos hasta 40 ms.',thr='Ignora impulsos de nivel inferior al umbral.',protect='Protege ataques musicales; valores altos reducen falsos positivos.',gain='Atenuacion de la edicion espectral, no de la reconstruccion WAV.',pad='Amplia el candidato; un margen excesivo puede impedir la reconstruccion.',low='Limite inferior del area espectral.',high='Limite superior del area espectral.',egain='Atenuacion espectral solo de este candidato.',epad='Margen solo de este candidato.',wavmix='Mezcla de la prediccion con el audio original.',wavfade='Fundidos sobre muestras limpias a ambos lados del defecto.'},
  en={sens='Raise if clicks are missed; lower to reduce false positives.',dur='Max candidate length; WAV reconstruction supports cores up to 40 ms.',thr='Ignores impulses quieter than this dBFS threshold.',protect='Protects musical attacks; higher values reduce false positives.',gain='Spectral edit attenuation (does not apply to periodic/AR WAV repair).',pad='Expands candidate margins; excessive padding can block WAV reconstruction.',low='Lower frequency bound of the spectral area.',high='Upper frequency bound of the spectral area.',egain='Spectral attenuation for this candidate only.',epad='Padding for this candidate only.',wavmix='Blends the reconstructed waveform with the original audio.',wavfade='Crossfades placed on clean samples on both sides of the defect.'}
}
local function btn(x,y,w,h,s,c,fn,enabled)
  if enabled==nil then enabled=true end
  local over=enabled and hit(x,y,w,h)
  rect(x,y,w,h,c or C.line,enabled and (over and 1 or .78) or .27)
  gfx.setfont(1,'Segoe UI',13,98);local tw,th=gfx.measurestr(s)
  local fs=13;while tw>w-8 and fs>9 do fs=fs-1;gfx.setfont(1,'Segoe UI',fs,98);tw,th=gfx.measurestr(s) end
  text(x+(w-tw)/2,y+(h-th)/2,s,enabled and C.text or C.muted,fs,true)
  if over and click then click=false;fn() end
end
local function slider(id,x,y,w,label,v,mn,mx,step,suffix,fn,enabled)
  if enabled==nil then enabled=true end
  text(x,y,label,C.muted,12);local s=string.format(step<1 and '%.1f%s' or '%.0f%s',v,suffix or '')
  gfx.setfont(1,'Segoe UI',12);local tw=gfx.measurestr(s);text(x+w-tw,y,s,C.text,12,true)
  if hit(x,y,w,35) then ui.hint=hints[ui.lang][id] end
  local sy=y+22;rect(x,sy,w,5,C.line)
  local f=clamp((v-mn)/math.max(1e-9,mx-mn),0,1);rect(x,sy,w*f,5,enabled and C.cyan or C.muted,.8);rect(x+w*f-3,sy-4,7,13,enabled and C.text or C.muted)
  if enabled and click and hit(x-5,sy-8,w+10,22) then activeSlider=id end
  if enabled and held and activeSlider==id then
    local nv=clamp(mn+floor(((mx-mn)*clamp((gfx.mouse_x-x)/w,0,1))/step+.5)*step,mn,mx)
    if nv~=v then fn(nv) end
  end
end
local function preset(i)
  ui.preset=i;mode=(i==11 and 4 or math.min(i,5));if i==6 or i==7 then mode=2 elseif i==9 or i==10 then mode=3 elseif i==8 or i==12 then mode=1 end;local a=presets[i];P.sens,P.maxms,P.minDb,P.protect,P.gain,P.pad=table.unpack(a,2,7)
  repairMode=3;wavFadeMs=(i==11 and 3 or 1.5);wavStrength=(i==6 or i==9 or i==10) and 75 or 100;bandRepair=(i==11)
  markDirty();status=ui.tr('Preset: '..ui.pName(i)..'. Pulsa Analizar para actualizar detecciones.','Preset: '..ui.pName(i)..'. Click Analyze to update detections.')
end
local function wave(x,y,w,h,lo,hi,detail)
  rect(x,y,w,h,C.panel);col(C.line);gfx.line(x,y+h/2,x+w,y+h/2)
  if #frames==0 or hi<=lo then text(x+12,y+12,ui.tr('Sin analisis','Not analyzed'),C.muted);return end
  local dt=(frames[#frames].t-frames[1].t)/math.max(1,#frames-1)
  if dt<=0 then return end
  local pk=0
  for px=0,floor(w)-1 do
    local t0=lo+px/w*(hi-lo);local t1=lo+(px+1)/w*(hi-lo)
    local i0=clamp(floor((t0-frames[1].t)/dt)+1,1,#frames);local i1=clamp(ceil((t1-frames[1].t)/dt)+1,1,#frames)
    local mn,mx=0,0
    for i=i0,i1,math.max(1,floor((i1-i0+1)/32)) do for c=1,ch do mn=math.min(mn,frames[i].lo[c]);mx=math.max(mx,frames[i].hi[c]) end end
    col(C.cyan,.66);gfx.line(x+px,y+h/2-clamp(mx,-1,1)*h*.46,x+px,y+h/2-clamp(mn,-1,1)*h*.46)
    pk=math.max(pk,abs(mn),abs(mx))
  end
  for i,e in ipairs(events) do if e.t>=lo and e.t<=hi then
    local a,b=bounds(e);local xx=x+(e.t-lo)/(hi-lo)*w
    if detail then local l=x+clamp((a-lo)/(hi-lo),0,1)*w;local rr=x+clamp((b-lo)/(hi-lo),0,1)*w;rect(l,y,math.max(1,rr-l),h,e.on and C.gold or C.muted,.17) end
    col(i==chosen and C.gold or (e.on and C.red or C.muted),.95);gfx.line(xx,y,xx,y+h)
  end end
  if valid() and r.EnumProjects(-1,'')==proj then
    local t=((r.GetPlayStateEx(proj)&1)==1 and r.GetPlayPositionEx(proj) or r.GetCursorPositionEx(proj))-origin
    if t>=lo and t<=hi then col(C.green);local xx=x+(t-lo)/(hi-lo)*w;gfx.line(xx,y,xx,y+h) end
  end
  if click and hit(x,y,w,h) and not job then
    local t=lo+clamp((gfx.mouse_x-x)/w,0,1)*(hi-lo);local near,dist=nil,9/w*(hi-lo)
    for i,e in ipairs(events) do if abs(e.t-t)<dist then near,dist=i,abs(e.t-t) end end
    if near then choose(near,true) elseif valid() and r.EnumProjects(-1,'')==proj then r.SetEditCurPos2(proj,origin+t,true,true) end
  end
end
local function fft(re,im,N)
  local j=1
  for i=1,N do
    if i<j then re[i],re[j]=re[j],re[i];im[i],im[j]=im[j],im[i] end
    local m=N//2
    while m>=1 and j>m do j=j-m;m=m//2 end
    j=j+m
  end
  local len=2
  while len<=N do
    local a=-2*math.pi/len;local wr,wi=math.cos(a),math.sin(a)
    for i=1,N,len do
      local ur,ui=1,0
      for k=0,len//2-1 do
        local l=i+k;local m=l+len//2
        local vr,vi=re[m]*ur-im[m]*ui,re[m]*ui+im[m]*ur
        re[m],im[m]=re[l]-vr,im[l]-vi;re[l],im[l]=re[l]+vr,im[l]+vi
        ur,ui=ur*wr-ui*wi,ur*wi+ui*wr
      end
    end
    len=len*2
  end
end
local function readLocal(lo,hi)
  if not valid() or not currentTake() then return nil,ui.tr('Item no valido','Invalid item') end
  local aa=r.CreateTakeAudioAccessor(currentTake());if not aa then return nil,ui.tr('No se pudo abrir el audio','Could not open audio') end
  local N=math.max(1,floor((hi-lo)*sr+.5))
  local ok,block=pcall(function()
    local start=r.GetAudioAccessorStartTime(aa)
    if type(start)~='number' then error(ui.tr('Inicio de audio no valido.','Invalid audio start time.'),0) end
    return readBlock(aa,sr,ch,start+lo,N)
  end)
  r.DestroyAudioAccessor(aa)
  if not ok then status=ui.tr('Error de lectura local: ','Local read error: ')..tostring(block);return nil,status end
  if block.code==0 then return nil,ui.tr('No hay audio en el fragmento','No audio in fragment') end
  return block.data,N
end
local function makeSpec(lo,hi,channel)
  local data,N=readLocal(lo,hi);if not data then return nil end
  local size=512;local cols=80;local bands=64;local result={}
  for k=1,cols do
    local center=floor((k-.5)/cols*N+.5);local re,im={},{}
    for j=1,size do local ix=center+j-size//2;re[j]=(ix>=1 and ix<=N and data[(ix-1)*ch+channel] or 0)*(.5-.5*math.cos(2*math.pi*(j-1)/(size-1)));im[j]=0 end
    fft(re,im,size);local column={}
    for b=1,bands do
      local f1=(b-1)*(sr/2)/bands;local f2=b*(sr/2)/bands
      local p=0;for i=math.max(1,floor(f1/sr*size)+1),math.min(size//2+1,ceil(f2/sr*size)+1) do p=math.max(p,re[i]^2+im[i]^2) end
      column[b]=clamp((db(sqrt(p)*4/size)+80)/80,0,1)
    end
    result[k]=column
  end
  return {data=result,lo=lo,hi=hi,channel=channel}
end
local function specColor(v)
  local stops={{.035,.045,.12},{.13,.07,.43},{.54,.10,.40},{.94,.27,.15},{1,.82,.18},{1,1,.83}}
  local z=clamp(v,0,1)*(#stops-1);local i=math.min(#stops-1,floor(z)+1);local f=z-(i-1);local a,b=stops[i],stops[i+1]
  return {a[1]+(b[1]-a[1])*f,a[2]+(b[2]-a[2])*f,a[3]+(b[3]-a[3])*f}
end
local function spectralView(x,y,w,h,lo,hi,e)
  rect(x,y,w,h,C.panel)
  if #frames==0 or hi<=lo then text(x+10,y+10,ui.tr('Sin analisis','Not analyzed'),C.muted);return end
  local channel=e and e.chan>=0 and e.chan+1 or 1
  if not specCache or specCache.lo~=lo or specCache.hi~=hi or specCache.channel~=channel then specCache=makeSpec(lo,hi,channel) end
  if not specCache then text(x+10,y+10,ui.tr('No se pudo leer el espectrograma','Could not read spectrogram'),C.muted);return end
  local axis=52;local xx=x+axis;local ww=w-axis;local cols=#specCache.data;local bands=#specCache.data[1]
  for k,c in ipairs(specCache.data) do for b,v in ipairs(c) do rect(xx+(k-1)*ww/cols,y+h-b*h/bands,ww/cols+0.5,h/bands+0.5,specColor(v)) end end
  for j=0,4 do local f=j*sr/8;local yy=y+h-j*h/4;text(x,clamp(yy-7,y,y+h-15),string.format('%.1fk',f/1000),C.muted,11);col(C.text,.22);gfx.line(xx,yy,xx+ww,yy) end
  if e then
    local a,b=bounds(e);local x1=xx+clamp((a-lo)/(hi-lo),0,1)*ww;local x2=xx+clamp((b-lo)/(hi-lo),0,1)*ww
    local y1=y+h-clamp(e.high/(sr/2),0,1)*h;local y2=y+h-clamp(e.low/(sr/2),0,1)*h
    col(C.gold);gfx.rect(x1,y1,math.max(1,x2-x1),math.max(1,y2-y1),0)
    col(C.gold,.65);local xc=xx+clamp((e.t-lo)/(hi-lo),0,1)*ww;gfx.line(xc,y,xc,y+h)
  end
  if click and hit(xx,y,ww,h) and not job and e then specDrag={x=gfx.mouse_x,y=gfx.mouse_y,e=e,lo=lo,hi=hi,xx=xx,ww=ww,yy=y,hh=h} end
  if specDrag and held then col(C.cyan);gfx.rect(math.min(specDrag.x,gfx.mouse_x),math.min(specDrag.y,gfx.mouse_y),abs(specDrag.x-gfx.mouse_x),abs(specDrag.y-gfx.mouse_y),0) end
  if specDrag and not held then
    local d=specDrag;specDrag=nil
    if abs(gfx.mouse_x-d.x)>3 and abs(gfx.mouse_y-d.y)>3 and d.e==e then
      local function t(v)return d.lo+clamp((v-d.xx)/d.ww,0,1)*(d.hi-d.lo)end
      local function f(v)return (1-clamp((v-d.yy)/d.hh,0,1))*sr/2 end
      e.start,e.finish=math.min(t(d.x),t(gfx.mouse_x)),math.max(t(d.x),t(gfx.mouse_x));e.t=(e.start+e.finish)/2;e.low,e.high=math.min(f(d.y),f(gfx.mouse_y)),math.max(f(d.y),f(gfx.mouse_y));e.high=math.min(sr/2,math.max(e.high,e.low+20));e.low=math.min(e.low,e.high-20);e.pad=0;e.manual=true;markDirty()
    end
  end
end
-- Export selected local repair and exact A-minus-B difference (interpolation, not spectral attenuation).
local function writeWav(path,data,N)
  local f,err=io.open(path,'wb');if not f then return false,err end
  local ok,msg=pcall(function()
    local bytes=N*ch*4
    if bytes>0xffffffff-36 then error(ui.tr('WAV RIFF demasiado grande.','WAV RIFF exceeds 4 GB limit.'),0) end
    assert(f:write(string.pack('<c4I4c4c4I4I2I2I4I4I2I2c4I4','RIFF',36+bytes,'WAVE','fmt ',16,3,ch,sr,sr*ch*4,ch*4,32,'data',bytes)))
    local buffer={};for i=1,N*ch do buffer[#buffer+1]=string.pack('<f',data[i] or 0);if #buffer>=4096 then assert(f:write(table.concat(buffer)));buffer={} end end
    if #buffer>0 then assert(f:write(table.concat(buffer))) end;assert(f:flush())
  end)
  local closed,closeErr=f:close();if not ok or not closed then os.remove(path);return false,msg or closeErr end;return true
end
-- WAV completo: lectura de muestras fuente sin FX, copia binaria y reparacion localizada.
-- El offset, la duracion y las propiedades del take no cambian al sustituir la fuente.
local function wavInfo(f)
  local head=f:read(12)
  if not head or #head~=12 or head:sub(1,4)~='RIFF' or head:sub(9,12)~='WAVE' then error(ui.tr('Se requiere WAV RIFF (no RF64/MP3).','Standard RIFF WAV required (not RF64/MP3).'),0) end
  local size=f:seek('end');f:seek('set',12)
  local info={size=size}
  while f:seek()+8<=size do
    local h=f:read(8);local id,n=string.unpack('<c4I4',h);local pos=f:seek()
    if pos+n>size then error(ui.tr('WAV truncado o no valido.','Truncated or invalid WAV file.'),0) end
    if id=='fmt ' then
      if n<16 or n>65536 then error(ui.tr('Formato WAV no valido.','Invalid WAV format chunk.'),0) end
      local fmt=f:read(n)
      local code,nch,rate,_,align,bits=string.unpack('<I2I2I4I4I2I2',fmt)
      if code==65534 then
        if n<40 then error(ui.tr('WAV extensible incompleto.','Incomplete extensible WAV header.'),0) end
        local validbits=string.unpack('<I2',fmt,19)
        if validbits~=bits then error(ui.tr('WAV extensible con bits validos distintos al contenedor.','Extensible WAV valid bits differ from container.'),0) end
        code=string.unpack('<I4',fmt,25)
        if fmt:sub(29,40)~='\0\0\16\0\128\0\0\170\0\56\155\113' then error(ui.tr('Subformato WAV no compatible.','Unsupported WAV subformat.'),0) end
      end
      local formats=code==1 and ({[16]='<i2',[24]='<i3',[32]='<i4'}) or code==3 and ({[32]='<f',[64]='<d'}) or {}
      info.fmt=formats[bits];info.integer=code==1;info.bits=bits;info.ch=nch;info.rate=rate;info.align=align;info.bps=bits/8
      if not info.fmt or nch<1 or rate<1 or align~=nch*info.bps then error(ui.tr('WAV no compatible: PCM 16/24/32 o float 32/64.','Unsupported WAV: requires PCM 16/24/32 or float 32/64.'),0) end
    elseif id=='data' then
      if info.data then error(ui.tr('WAV con varios bloques de audio no compatible.','Multi-chunk WAV files are not supported.'),0) end
      info.data=pos;info.bytes=n
    end
    f:seek('set',pos+n+n%2)
  end
  if not info.fmt or not info.data or info.bytes%info.align~=0 then error(ui.tr('WAV sin datos completos.','Incomplete WAV audio data.'),0) end
  info.N=info.bytes//info.align;return info
end
local function decode(v,info)
  if info.integer then return v/(2^(info.bits-1)) end
  if v~=v or abs(v)==math.huge then return 0 end
  return v
end
local function encode(v,info)
  if info.integer then local max=2^(info.bits-1);return string.pack(info.fmt,clamp(floor(v*max+.5),-max,max-1)) end
  return string.pack(info.fmt,v)
end
local function getChannel(f,info,a,b,c)
  if b<a then return {} end
  f:seek('set',info.data+a*info.align)
  local n=b-a+1;local str=f:read(n*info.align)
  if not str or #str~=n*info.align then error(ui.tr('Lectura WAV incompleta.','Incomplete WAV read.'),0) end
  local out={};for j=0,n-1 do out[j+1]=decode(string.unpack(info.fmt,str,j*info.align+(c-1)*info.bps+1),info) end
  return out
end
-- Predictor AR regularizado. Coeficientes ajustados en el contexto limpio.
local function predict(x,n,rate)
  local m=#x;local order=math.min(48,math.max(8,floor(rate*.0007)),floor(m/5))
  if order<3 then return nil end
  local mean=0;local pk=0;for _,v in ipairs(x) do mean=mean+v;pk=math.max(pk,abs(v)) end;mean=mean/m
  local R={};for k=0,order do local z=0;for j=k+1,m do z=z+(x[j]-mean)*(x[j-k]-mean) end;R[k]=z/m end
  if R[0]<1e-14 then local out={};for i=1,n do out[i]=mean end;return out end
  local err=R[0]*1.00001+1e-14;local a={}
  for k=1,order do
    local q=R[k];for j=1,k-1 do q=q-a[j]*R[k-j] end
    local refl=clamp(q/err,-.995,.995);local new={};for j=1,k-1 do new[j]=a[j]-refl*a[k-j] end;new[k]=refl;a=new
    err=math.max(R[0]*1e-8,err*(1-refl*refl))
  end
  local hist={};for j=1,order do hist[j]=x[m-order+j]-mean end
  local out={};local bound=math.max(1e-5,pk*1.5)
  for i=1,n do
    local v=0;for j=1,order do v=v+a[j]*hist[#hist-j+1] end
    if v~=v or abs(v+mean)>bound then return nil end
    hist[#hist+1]=v;out[i]=v+mean
  end
  return out
end
-- Natural repair: periodic continuation with phase alignment, and short AR fallback.
-- No silence/linear fallback. Clean shoulders are held out for validation.
local function rmsRange(x,a,b)
  local s=0;for i=a,b do s=s+x[i]*x[i] end;return sqrt(s/math.max(1,b-a+1))
end
local function reverseSamples(x)
  local y={};for i=#x,1,-1 do y[#y+1]=x[i] end;return y
end
local function interpSample(x,t)
  local i=floor(t);local f=t-i
  local a=x[clamp(i-1,1,#x)];local b=x[clamp(i,1,#x)]
  local c=x[clamp(i+1,1,#x)];local d=x[clamp(i+2,1,#x)]
  return b+.5*f*(c-a+f*(2*a-5*b+4*c-d+f*(3*(b-c)+d-a)))
end
local function periodEstimate(x,rate)
  local m=#x;local minLag=math.max(3,floor(rate/850));local maxLag=math.min(floor(rate/65),floor(m*.42))
  if maxLag<=minLag+2 then return nil end
  local span=math.min(floor(rate*.035),m-maxLag-2)
  if span<maxLag*.65 then return nil end
  local stride=math.max(1,floor(rate/16000));local scores={};local best=-1
  local function corr(lag)
    local aa,bb,ab,sa,sb,n=0,0,0,0,0,0
    for j=m-span+1,m,stride do local a,b=x[j],x[j-lag];aa=aa+a*a;bb=bb+b*b;ab=ab+a*b;sa=sa+a;sb=sb+b;n=n+1 end
    return (ab-sa*sb/n)/sqrt(math.max(1e-20,(aa-sa*sa/n)*(bb-sb*sb/n)))
  end
  for lag=minLag-1,maxLag+1 do scores[lag]=corr(lag);if lag>=minLag and lag<=maxLag then best=math.max(best,scores[lag]) end end
  if best<.76 then return nil end
  for lag=minLag,maxLag do
    local a,b,c=scores[lag-1],scores[lag],scores[lag+1]
    if b>=a and b>=c and b>=math.max(.76,best-.045) then
      local den=a-2*b+c;local frac=abs(den)>1e-12 and clamp(.5*(a-c)/den,-.5,.5) or 0
      return lag+frac,b
    end
  end
  return nil
end
-- Repeat phase-matched cycles from the closest clean context, never the damaged core.
local function periodicSampler(x,p)
  local m=#x
  return function(t)
    local pos=m+t
    if pos>=1 and pos<=m then return interpSample(x,pos) end
    -- Keep cubic interpolation away from the unsupported right edge.
    pos=pos-math.ceil((pos-(m-2))/p)*p
    if pos<2 or pos>m-1 then return nil end
    return interpSample(x,pos)
  end
end
local function coherence(a,b,n,shift,stride)
  local aa,bb,ab=0,0,0
  for j=1,n,stride do local x,y=a(j),b(j+shift);if not x or not y then return -1 end;aa=aa+x*x;bb=bb+y*y;ab=ab+x*y end
  return ab/sqrt(math.max(1e-20,aa*bb))
end
local function periodicBridge(left,right,n,rate)
  local rev=reverseSamples(right);local pl,cl=periodEstimate(left,rate);local pr,cr=periodEstimate(rev,rate)
  if not pl or not pr or abs(pl-pr)/math.max(pl,pr)>.18 then return nil end
  local L,R0=periodicSampler(left,pl),periodicSampler(rev,pr)
  local function R(t) return R0(n-t+1) end
  local p=(pl+pr)/2;local limit=floor(p*.30);local stride=math.max(1,floor(rate/12000));local best,shift=-1,0
  for d=-limit,limit,stride do local c=coherence(L,R,n,d,stride);if c>best then best,shift=c,d end end
  local coarse=shift;for d=coarse-stride,coarse+stride do if abs(d)<=limit then local c=coherence(L,R,n,d,stride);if c>best then best,shift=c,d end end end
  if best<.75 then return nil end
  local out={}
  for j=1,n do
    local u=(j-1)/math.max(1,n-1);local w=.5-.5*math.cos(math.pi*u)
    local l,rr=L(j-w*shift),R(j+(1-w)*shift)
    if not l or not rr then return nil end
    out[j]=(1-w)*l+w*rr
  end
  return out,p
end
local function arBridge(left,right,n,rate)
  local f=predict(left,n,rate);local b=predict(reverseSamples(right),n,rate)
  if not f or not b then return nil end
  local out={};for j=1,n do local u=j/(n+1);local w=.5-.5*math.cos(math.pi*u);out[j]=(1-w)*f[j]+w*b[n-j+1] end
  return out
end
-- Quality gate: check held-out clean shoulders and energy over pitch-length windows.
local function acceptable(out,left,right,old,rate,fi,fo,period)
  local n=#old;local core=n-fi-fo
  local span=math.max(8,floor(period or rate*.008));local la=math.max(1,#left-span+1);local rb=math.min(#right,span)
  local l,r=rmsRange(left,la,#left),rmsRange(right,1,rb);local ref=math.max(l,r,1e-8)
  local peak=0;for i=la,#left do peak=math.max(peak,abs(left[i])) end;for i=1,rb do peak=math.max(peak,abs(right[i])) end
  for j=1,n do local v=out[j];if not v or v~=v or abs(v)>math.max(peak*1.6,1e-7) then return false end end
  -- A poorly phase-matched prediction must not be crossfaded with clean audio.
  local function shoulder(a,b)
    local err,energy=0,0;for j=a,b do err=err+(out[j]-old[j])^2;energy=energy+old[j]^2 end
    return sqrt(err/math.max(1,b-a+1))<=.70*math.max(sqrt(energy/math.max(1,b-a+1)),ref*.35)
  end
  if not shoulder(1,fi) or not shoulder(n-fo+1,n) then return false end
  -- Very short intervals may legitimately coincide with a zero crossing.
  if core>=span then
    local minR=math.min(l,r)*.72;local maxR=ref*1.45
    local j=fi+1;while j+span-1<=n-fo do local q=rmsRange(out,j,j+span-1);if q<minR or q>maxR then return false end;j=j+math.max(1,floor(span/2)) end
  elseif core>=floor(rate*.003) and math.min(l,r)>.0001 then
    local q=rmsRange(out,fi+1,n-fo);if q<math.min(l,r)*.40 or q>ref*1.6 then return false end
  end
  return true
end
local function repairWithFades(left,right,old,rate,method,mix,fadeIn,fadeOut)
  local n=#old;local core=n-fadeIn-fadeOut
  if core<1 or #left<16 or #right<16 then return nil,ui.tr('contexto insuficiente','insufficient context') end
  local out,p,kind
  if method==1 then
    out,p=periodicBridge(left,right,n,rate)
    if out and acceptable(out,left,right,old,rate,fadeIn,fadeOut,p) then kind='periodico' else out=nil end
  end
  if not out and core<=floor(rate*.003) then
    out=arBridge(left,right,n,rate)
    if out and acceptable(out,left,right,old,rate,fadeIn,fadeOut,nil) then kind='AR corto' else out=nil end
  end
  if not out then return nil,ui.tr('sin reconstruccion fiable','no reliable reconstruction') end
  for j=1,n do
    local w=1
    if j<=fadeIn then w=.5-.5*math.cos(math.pi*(j-1)/fadeIn)
    elseif j>n-fadeOut then w=.5-.5*math.cos(math.pi*(n-j)/fadeOut) end
    out[j]=old[j]+(out[j]-old[j])*mix*w
  end
  return out,kind
end
-- FFT inversa del residuo de restauracion. La mascara es simetrica y sin fase adicional.
-- No se sintetiza toda la voz en frecuencia: se limita la diferencia A-B a las bandas elegidas.
local function bandLimitedRepair(old,repaired,rate,fi,fo,bands)
  local n=#old;local ny=rate/2
  for _,b in ipairs(bands) do if b[1]<=0 and b[2]>=ny then return repaired end end
  local N=1;while N<4*n do N=N*2 end
  local offset=floor((N-n)/2);local re,im={},{}
  for j=1,N do local k=j-offset;re[j]=(k>=1 and k<=n) and (old[k]-repaired[k]) or 0;im[j]=0 end
  fft(re,im,N)
  local transition=math.max(120,2*rate/N)
  local function smooth(v) v=clamp(v,0,1);return .5-.5*math.cos(math.pi*v) end
  for j=1,N do
    local f=math.min(j-1,N-j+1)*rate/N;local g=0
    for _,b in ipairs(bands) do
      local lo,hi=clamp(b[1],0,ny),clamp(b[2],0,ny)
      local a=lo<=0 and 1 or smooth((f-lo+transition/2)/transition)
      local z=hi>=ny and 1 or smooth((hi+transition/2-f)/transition)
      g=math.max(g,a*z)
    end
    re[j]=re[j]*g;im[j]=-im[j]*g
  end
  fft(re,im,N) -- conjugacion + FFT directa = IFFT (parte real / N)
  local out={};local pk=0
  for j=1,n do pk=math.max(pk,abs(old[j]),abs(repaired[j])) end
  for j=1,n do
    local w=1
    if j<=fi then w=smooth((j-1)/fi) elseif j>n-fo then w=smooth((n-j)/fo) end
    local v=old[j]-w*re[offset+j]/N
    if v~=v or abs(v)>math.max(1e-7,pk*1.15) then return nil end
    out[j]=v
  end
  -- Avoid broad cancellation or a new hole in relatively long voiced patches.
  local span=math.max(8,floor(rate*.008))
  for j=fi+1,n-fo-span+1,math.max(1,floor(span/2)) do
    if rmsRange(out,j,j+span-1)<.65*rmsRange(repaired,j,j+span-1) then return nil end
  end
  return out
end
-- Rescate independiente de la prediccion: atenuacion espectral LOCAL del audio real.
-- No reemplaza toda la banda ni promete reconstruccion exacta de la forma de onda.
local function spectralRescue(left,right,old,rate,fi,fo,bands,mix)
  local n=#old;local core=n-fi-fo
  if core<1 or core>floor(rate*.040) or #left<16 or #right<16 or mix<=0 then return nil,ui.tr('contexto o mezcla insuficiente','insufficient context or mix') end
  local ny=rate/2;local usable={}
  for _,b in ipairs(bands) do
    -- Protect fundamentals and low harmonics even if the selected band starts at 0.
    local lo,hi=math.max(1000,b[1] or 0),math.min(ny,b[2] or ny)
    local gain=clamp(b[3] or P.gain,0,12)
    if hi-lo>=100 and gain>0 then usable[#usable+1]={lo,hi,1-amp(-gain)} end
  end
  if #usable==0 then return nil,ui.tr('banda sin agudos reparables (minimo 1 kHz) o atenuacion cero','band has no repairable highs (>= 1 kHz) or zero attenuation') end
  local lc=math.min(#left,math.max(16,floor(rate*.015)))
  local rc=math.min(#right,math.max(16,floor(rate*.015)))
  local total=lc+n+rc;local N=1;while N<total*2 do N=N*2 end
  local offset=floor((N-total)/2);local re,im={},{}
  for j=1,N do re[j]=0;im[j]=0 end
  for j=1,lc do local w=.5-.5*math.cos(math.pi*(j-1)/math.max(1,lc-1));re[offset+j]=left[#left-lc+j]*w end
  for j=1,n do re[offset+lc+j]=old[j] end
  for j=1,rc do local w=.5+.5*math.cos(math.pi*(j-1)/math.max(1,rc-1));re[offset+lc+n+j]=right[j]*w end
  fft(re,im,N)
  local transition=math.max(120,rate/N*2)
  local function smooth(v) return .5-.5*math.cos(math.pi*clamp(v,0,1)) end
  for j=1,N do
    local f=math.min(j-1,N-j+1)*rate/N;local g=0
    for _,b in ipairs(usable) do
      local a=smooth((f-b[1])/transition)
      local z=b[2]>=ny and 1 or smooth((b[2]-f)/transition)
      g=math.max(g,a*z*b[3])
    end
    re[j]=re[j]*g;im[j]=-im[j]*g
  end
  fft(re,im,N)
  local out={};local oldpk,newpk,change=0,0,0
  for j=1,n do
    local w=1
    if j<=fi then w=smooth((j-1)/fi) elseif j>n-fo then w=smooth((n-j)/fo) end
    local v=old[j]-w*mix*re[offset+lc+j]/N
    if v~=v or abs(v)==math.huge then return nil,ui.tr('resultado no finito','non-finite output') end
    out[j]=v;oldpk=math.max(oldpk,abs(old[j]));newpk=math.max(newpk,abs(v));change=math.max(change,abs(v-old[j]))
  end
  -- Do not introduce a new appreciable peak, or remove most of the core energy.
  if newpk>math.max(oldpk*1.05,0.0000001) then return nil,ui.tr('rescate produciria un pico nuevo','rescue would introduce a new peak') end
  if change<math.max(0.00000001,oldpk*.0001) then return nil,ui.tr('sin cambio significativo en la banda','no significant change in band') end
  local oldR=rmsRange(old,fi+1,n-fo);local newR=rmsRange(out,fi+1,n-fo)
  if newR<oldR*.25 then return nil,ui.tr('rescate produciria una caida excesiva de energia','rescue would cause excessive energy drop') end
  return out,'rescate espectral'
end
local function repairRegion(left,right,old,rate,method,mix,fi,fo,bands)
  local data,kind,reason
  if mix<=0 then return nil,ui.tr('Mezcla WAV en cero','WAV mix is 0%') end
  if method~=4 then
    data,kind=repairWithFades(left,right,old,rate,method==2 and 2 or 1,mix,fi,fo)
    reason=kind
    if data and bandRepair then
      data=bandLimitedRepair(old,data,rate,fi,fo,bands)
      if not data then reason=ui.tr('prediccion limitada a banda rechazada','band-limited prediction rejected') end
    end
    if data then return data,kind end
  end
  if method>=3 then
    data,kind=spectralRescue(left,right,old,rate,fi,fo,bands,mix)
    if data then return data,kind end
    reason=(reason and reason..'; ' or '')..tostring(kind)
  end
  return nil,reason or ui.tr('sin reconstruccion fiable','no reliable reconstruction')
end
local function exportInterpolation()
  local e=events[chosen];if not e or not ready() then return end
  if preview and not restore(false) then return end;soloBand=false
  local a,b=bounds(e)
  if b-a>.040 then status=ui.tr('Reconstruccion solo para impulsos de hasta 40 ms; usa edicion espectral.','Reconstruction supports impulses up to 40 ms; use spectral editing.');return end
  local lo,hi=math.max(a0,a-.15),math.min(a1,b+.15)
  local data,N=readLocal(lo,hi);if not data then status=ui.tr('No se pudo leer el fragmento: ','Could not read fragment: ')..tostring(N);return end
  local first,last=math.max(2,floor((a-lo)*sr)+1),math.min(N-1,ceil((b-lo)*sr))
  if last<first then status=ui.tr('Region insuficiente para interpolar.','Region too small to interpolate.');return end
  local fade=math.max(2,floor(sr*wavFadeMs/1000+.5))
  local fi,fo=math.min(fade,first-2),math.min(fade,N-last-1)
  if fi<2 or fo<2 then status=ui.tr('No hay contexto suficiente para fundidos del WAV local.','Insufficient clean context for local WAV fades.');return end
  local pa,pb=first-fi,last+fo
  local ctx=math.max(64,floor(sr*.075))
  local clean,delta={},{};for i,v in ipairs(data) do clean[i]=v;delta[i]=0 end
  for c=1,ch do if e.chan<0 or c==e.chan+1 then
    local left,right,old={},{},{}
    for j=math.max(1,pa-ctx),pa-1 do left[#left+1]=data[(j-1)*ch+c] end
    for j=pb+1,math.min(N,pb+ctx) do right[#right+1]=data[(j-1)*ch+c] end
    for j=pa,pb do old[#old+1]=data[(j-1)*ch+c] end
    local repaired,why=repairRegion(left,right,old,sr,repairMode,wavStrength/100,fi,fo,{{e.low,e.high,e.gain or P.gain}})
    if not repaired then status=ui.tr('WAV local omitido: ','Local WAV skipped: ')..tostring(why);r.MB(status,ui.tr('CLARITY | WAV local','CLARITY | Local WAV'),0);return end
    for j=pa,pb do local i=(j-1)*ch+c;clean[i]=repaired[j-pa+1];delta[i]=data[i]-clean[i] end
  end end
  local folder=r.GetProjectPathEx(proj,'');if not folder or folder=='' then folder=r.GetResourcePath() end
  local sep=package.config:sub(1,1);local stem=folder..sep..'PopRepair_'..os.date('%Y%m%d_%H%M%S')..'_'..floor(now()*1000)
  local p1,p2=stem..'_interpolado.wav',stem..'_diferencia.wav'
  local ok1,err1=writeWav(p1,clean,N);local ok2,err2=writeWav(p2,delta,N)
  if not ok1 or not ok2 then status=ui.tr('Error al exportar: ','Export error: ')..tostring(err1 or err2);return end
  status=ui.tr('WAV exportados; el item original no cambio.','WAV files exported; original item unchanged.')
  r.MB(ui.tr('Archivos WAV (32-bit float) del fragmento local, no se insertan automaticamente.\n\nReparado: '..p1..'\n\nDiferencia exacta original - interpolado: '..p2..'\n\nImportalos en REAPER para escuchar. Inicio en proyecto: ','Local fragment WAV files (32-bit float), not inserted automatically.\n\nRepaired: '..p1..'\n\nExact Original - Repaired difference: '..p2..'\n\nImport them into REAPER to audition. Project start: ')..string.format('%.3f s',origin+lo),ui.tr('CLARITY | Interpolacion / diferencia','CLARITY | Interpolation / Difference'),0)
end
local function rangesFor(info)
  local out={};for c=1,info.ch do out[c]={} end
  local itemA=math.max(0,ceil(sourceOffset*info.rate-1e-8))
  local itemB=math.min(info.N-1,ceil((sourceOffset+length)*info.rate-1e-8)-1)
  for _,e in ipairs(events) do if e.on then
    local a,b=bounds(e);local first=math.max(itemA,floor((sourceOffset+a)*info.rate));local last=math.min(itemB,ceil((sourceOffset+b)*info.rate)-1)
    if last>=first then for c=1,info.ch do if e.chan<0 or e.chan==c-1 then out[c][#out[c]+1]={first,last,bands={{e.low,e.high,e.gain or P.gain}}} end end end
  end end
  for c=1,info.ch do
    table.sort(out[c],function(a,b)return a[1]<b[1]end);local merged={}
    for _,v in ipairs(out[c]) do local last=merged[#merged];if last and v[1]<=last[2]+1 then last[2]=math.max(last[2],v[2]);for _,band in ipairs(v.bands) do last.bands[#last.bands+1]=band end else merged[#merged+1]=v end end
    out[c]=merged
  end
  return out,itemA,itemB
end
local function renderCheckpoint(stage,fraction)
  if not ui.render then return end
  if ui.cancel then error(ui.tr('Generacion cancelada.','Generation cancelled.'),0) end
  ui.stage=stage;ui.progress=clamp(fraction,0,1)
  coroutine.yield()
  if ui.cancel then error(ui.tr('Generacion cancelada.','Generation cancelled.'),0) end
end
local function copyRepair(srcpath,destpath)
  local src=assert(io.open(srcpath,'rb'));local dest;local patched,omitted,fallback,rescued=0,0,0,0;local reasons={}
  local ok,err=pcall(function()
    local info=wavInfo(src)
    if info.ch~=ch or info.rate~=sr then error(ui.tr('El WAV no coincide con los canales o frecuencia del take.','WAV channels or sample rate do not match the take.'),0) end
    local ranges,itemA,itemB=rangesFor(info);local patches={};local ctx=math.max(64,floor(info.rate*.075))
    local fade=math.max(2,floor(info.rate*wavFadeMs/1000+.5))
    for c=1,ch do for i,v in ipairs(ranges[c]) do
      renderCheckpoint(ui.tr('Reconstruyendo canal ','Reconstructing channel ')..c..' / '..ch, .05+.65*((c-1)+(i-1)/math.max(1,#ranges[c]))/ch)
      local a,b=v[1],v[2]
      local prev,next=ranges[c][i-1],ranges[c][i+1]
      -- Repartir el espacio limpio entre candidatos cercanos: nunca solapar parches.
      local leftLimit=prev and (prev[2]+1) or itemA
      local rightLimit=next and (next[1]-1) or itemB
      local fi=math.min(fade,prev and floor((a-leftLimit)/2) or a-leftLimit-1)
      local fo=math.min(fade,next and floor((rightLimit-b)/2) or rightLimit-b-1)
      local pa,pb=a-fi,b+fo
      if b-a+1>floor(info.rate*.040) or fi<2 or fo<2 or pa<=leftLimit or pb>=rightLimit then omitted=omitted+1;reasons[#reasons+1]=string.format(ui.tr('CH%d %.3f s: duracion o contexto insuficiente','CH%d %.3f s: duration > 40 ms or insufficient context'),c,a/info.rate)
      else
        local left=getChannel(src,info,math.max(leftLimit,pa-ctx),pa-1,c)
        local right=getChannel(src,info,pb+1,math.min(rightLimit,pb+ctx),c)
        local old=getChannel(src,info,pa,pb,c)
        local data,pred=repairRegion(left,right,old,info.rate,repairMode,wavStrength/100,fi,fo,v.bands)
        if data then
          if pred=='AR corto' then fallback=fallback+1 elseif pred=='rescate espectral' then rescued=rescued+1 end
          patches[#patches+1]={a=pa,b=pb,c=c,data=data};patched=patched+1
        else omitted=omitted+1;reasons[#reasons+1]=string.format(ui.tr('CH%d %.3f s (%.2f ms con margen): %s','CH%d %.3f s (%.2f ms with padding): %s'),c,a/info.rate,(b-a+1)*1000/info.rate,tostring(pred)) end
      end
    end end
    if patched==0 then error(ui.tr('No se pudo reparar ningun candidato. Original intacto.\n','No candidates could be repaired. Original untouched.\n')..table.concat(reasons,'\n',1,math.min(8,#reasons))..ui.tr('\nPrueba margen 0 ms, rescate espectral o Vista espectral.','\nTry 0 ms padding, Spectral Rescue, or Spectral Preview.'),0) end
    dest=assert(io.open(destpath,'w+b'));src:seek('set',0)
    while true do local block=src:read(1024*1024);if not block then break end;assert(dest:write(block));renderCheckpoint(ui.tr('Copiando fuente original','Copying original source'),.70+.20*src:seek()/info.size) end
    -- Patch channel samples in the copied file; other bytes remain identical.
    for idx,p in ipairs(patches) do
      renderCheckpoint(ui.tr('Escribiendo reparaciones','Writing repairs'),.90+.09*(idx-1)/#patches)
      local off=info.data+p.a*info.align;local count=p.b-p.a+1
      assert(dest:seek('set',off));local str=dest:read(count*info.align);if not str or #str~=count*info.align then error(ui.tr('Copia WAV incompleta.','Incomplete WAV copy.'),0) end
      local parts={};local bps=info.bps;local align=info.align;local c0=(p.c-1)*bps
      for j=0,count-1 do local start=j*align+1;parts[#parts+1]=str:sub(start,start+c0-1)..encode(p.data[j+1],info)..str:sub(start+c0+bps,start+align-1) end
      assert(dest:seek('set',off));assert(dest:write(table.concat(parts)))
    end
    assert(dest:flush())
  end)
  src:close();if dest then dest:close() end
  if not ok then if dest then os.remove(destpath) end;error(err,0) end
  return patched,omitted,fallback,rescued,table.concat(reasons,"\n")
end
-- Exportacion de diferencia fuente A-B, con la misma longitud y canales.
-- Se calcula sobre el WAV realmente guardado (incluye su cuantizacion), no sobre la prediccion.
local function writeDifference(original,repaired,destpath)
  local a,b,out
  local ok,err=pcall(function()
    a=assert(io.open(original,'rb'));b=assert(io.open(repaired,'rb'))
    local ia,ib=wavInfo(a),wavInfo(b)
    if ia.N~=ib.N or ia.ch~=ib.ch or ia.rate~=ib.rate then error(ui.tr('Las fuentes A/B no coinciden.','A/B sources do not match.'),0) end
    local bytes=ia.N*ia.ch*4
    if bytes>0xffffffff-36 then error(ui.tr('Diferencia demasiado grande para WAV RIFF.','Difference file exceeds 4 GB WAV RIFF limit.'),0) end
    out=assert(io.open(destpath,'wb'))
    assert(out:write(string.pack('<c4I4c4c4I4I2I2I4I4I2I2c4I4','RIFF',36+bytes,'WAVE','fmt ',16,3,ia.ch,ia.rate,ia.rate*ia.ch*4,ia.ch*4,32,'data',bytes)))
    a:seek('set',ia.data);b:seek('set',ib.data)
    local remaining=ia.N
    while remaining>0 do
      local n=math.min(8192,remaining);local aa,bb=a:read(n*ia.align),b:read(n*ib.align)
      if not aa or not bb or #aa~=n*ia.align or #bb~=n*ib.align then error(ui.tr('Lectura A/B incompleta.','Incomplete A/B read.'),0) end
      if ia.fmt==ib.fmt and aa==bb then assert(out:write(string.rep('\0',n*ia.ch*4)))
      else
        local parts={};local pa,pb=1,1
        for j=1,n*ia.ch do
          local x,y;x,pa=string.unpack(ia.fmt,aa,pa);y,pb=string.unpack(ib.fmt,bb,pb)
          parts[j]=string.pack('<f',decode(x,ia)-decode(y,ib))
        end
        assert(out:write(table.concat(parts)))
      end
      remaining=remaining-n
    end
    assert(out:flush())
  end)
  if a then a:close() end;if b then b:close() end;if out then out:close() end
  if not ok then if out then os.remove(destpath) end;error(err,0) end
end
local function installWav(path)
  local tk=currentTake();if not tk then error(ui.tr('El take original ya no existe.','Original take no longer exists.'),0) end
  local old=r.GetMediaItemTake_Source(tk);local n=countEd(tk)
  local new=r.PCM_Source_CreateFromFile(path);if not new then error(ui.tr('REAPER no pudo abrir el WAV reparado.','REAPER could not open repaired WAV.'),0) end
  if not r.SetMediaItemTake_Source(tk,new) then r.PCM_Source_Destroy(new);error(ui.tr('No se pudo sustituir la fuente.','Could not replace take source.'),0) end
  if old and old~=r.GetMediaItemTake_Source(tk) then r.PCM_Source_Destroy(old) end
  if abs(r.GetMediaItemTakeInfo_Value(tk,'D_STARTOFFS')-sourceOffset)>1e-6 then setval(tk,'D_STARTOFFS',sourceOffset) end
  if countEd(tk)~=n then error(ui.tr('REAPER cambio las ediciones espectrales existentes; se cancela para protegerlas.','REAPER altered existing spectral edits; aborted to protect them.'),0) end
  take=tk;specCache=nil;r.UpdateItemInProject(item);r.UpdateArrange()
end
local function safeInstall(path)
  local ok,err=pcall(installWav,path)
  if not ok then
    local restored=r.SetItemStateChunk(item,base,false);take=currentTake();preview=not restored;wavAudible=false;differenceAudible=false;expectedChunk=preview and readchunk() or nil
    r.UpdateItemInProject(item);r.UpdateArrange();status=ui.tr('Error WAV: ','WAV Error: ')..tostring(err);return false
  end
  return true
end
local function canWav()
  if not ready() then return false end
  if (r.GetPlayStateEx(proj)&4)~=0 then status=ui.tr('Deten la grabacion antes de cambiar la fuente.','Stop recording before replacing the source.');return false end
  return true
end
local function listenDifference()
  if not wavPath or not originalWavPath or not canWav() then return end
  if wavStale then status=ui.tr('Regenera el WAV antes de escuchar la diferencia.','Regenerate WAV before auditioning the difference.');return end
  if (r.GetPlayStateEx(proj)&1)~=0 then r.OnStopButtonEx(proj) end
  local returnToB=differenceAudible
  if preview and not restore(false) then return end
  if returnToB then
    if safeInstall(wavPath) then preview=true;wavAudible=true;differenceAudible=false;expectedChunk=readchunk();dirty=false;status=ui.tr('B | WAV reparado.','B | Repaired WAV.');if chosen>0 then playNear() end end
    return
  end
  if not differencePath then
    local path=wavPath:gsub('%.wav$','_delta.wav')
    local ok,err=pcall(writeDifference,originalWavPath,wavPath,path)
    if not ok then status=ui.tr('Error diferencia: ','Difference error: ')..tostring(err);return end
    differencePath=path
  end
  if not safeInstall(differencePath) then return end
  preview=true;differenceAudible=true;wavAudible=false;expectedChunk=readchunk();dirty=false
  status=ui.tr('DELTA | Original - reparado (antes de FX). Pulsa Diferencia para regresar a B.','DELTA | Original - Repaired (pre-FX). Click Return to B to switch back.')
  if chosen>0 then playNear() end
end
local function showWav()
  if not canWav() then return false end
  if wavStale then status=ui.tr('Regenera el WAV para aplicar los ultimos ajustes.','Regenerate WAV to apply the latest changes.');return false end
  if preview and not restore(false) then return false end
  if not safeInstall(wavPath) then return false end
  preview=true;wavAudible=true;differenceAudible=false;expectedChunk=readchunk();dirty=false
  status=ui.tr('B | WAV reparado. ','B | Repaired WAV. ')..wavReport..ui.tr(' | A/B compara; Confirmar WAV conserva.',' | A/B compares; Confirm WAV keeps it.');return true
end
wavToggle=function()
  if not canWav() then return end
  if wavAudible or differenceAudible then if restore(false) then specCache=nil;status=ui.tr('A | Original. A/B WAV vuelve a la copia reparada.','A | Original. Press A/B to switch back to the repaired WAV.') end
  else showWav() end
end
wavCommit=function()
  if not canWav() then return end
  if wavStale then status=ui.tr('Regenera el WAV antes de confirmar.','Regenerate WAV before confirming.');return end
  -- Evitar un click transitorio al sustituir la fuente mientras suena.
  if (r.GetPlayStateEx(proj)&1)~=0 then r.OnStopButtonEx(proj) end
  if preview and not restore(false) then return end
  local path=wavPath
  if r.MB(ui.tr('Usar el WAV reparado como fuente activa del item?\n\nSe conserva el archivo original y se puede deshacer con Ctrl+Z.\n\n','Use the repaired WAV as the active take source?\n\nThe original file is preserved and Ctrl+Z undoes this action.\n\n')..path,ui.tr('CLARITY | Confirmar WAV','CLARITY | Confirm WAV'),4)~=6 then status=ui.tr('No confirmado; el original sigue activo. A/B permite volver a escuchar.','Not confirmed; original remains active. Press A/B to audition again.');return end
  r.Undo_BeginBlock2(proj);local ok=safeInstall(path);r.Undo_EndBlock2(proj,ok and 'CLARITY - Repaired WAV' or 'CLARITY - WAV (no changes)',4)
  if not ok then return end
  base=nil;preview=false;wavAudible=false;wavPath=nil;wavStale=false;dirty=false;expectedChunk=nil;differencePath=nil;differenceAudible=false;originalWavPath=nil
  status=ui.tr('WAV confirmado en el mismo item. Original intacto. Ctrl+Z deshace.','WAV confirmed on the item. Original untouched. Ctrl+Z undoes.')
end
generateWav=function()
  if ui.render then return end
  if not canWav() then return end
  if selectedCount()==0 then status=ui.tr('Activa al menos un candidato antes de generar.','Enable at least one candidate before generating.');return end
  if (r.GetPlayStateEx(proj)&1)~=0 then r.OnStopButtonEx(proj) end
  if preview and not restore(false) then return end
  soloBand=false;wavPath=nil;wavStale=false;wavAudible=false;differencePath=nil;differenceAudible=false;originalWavPath=nil;dirty=false
  local tk=currentTake();if not tk then status=ui.tr('No hay take activo. Vuelve a analizar.','No active take. Re-analyze first.');return end
  local source=r.GetMediaItemTake_Source(tk)
  if not source or (r.GetMediaSourceParent and r.GetMediaSourceParent(source)) then status=ui.tr('WAV con seccion/reversa no compatible: usa Glue en una copia.','Section/reversed WAV not supported: use Glue on a copy.');return end
  local path=r.GetMediaSourceFileName(source,'')
  if type(path)~='string' or not path:lower():match('%.wav$') then status=ui.tr('Reconstruccion requiere archivo WAV; consolida una copia con Glue.','WAV reconstruction requires a WAV file; consolidate a copy with Glue.');return end
  local f,err=io.open(path,'rb');if not f then status=ui.tr('No se puede abrir la fuente WAV: ','Cannot open WAV source: ')..tostring(err);ui.lastError=status;return end;f:close()
  local folder=ui.outputFolder or r.GetProjectPathEx(proj,'');if not folder or folder=='' then folder=path:match('^(.*)[/\\]') or r.GetResourcePath() end
  local sep=package.config:sub(1,1);local stem=folder..sep..'PopRepair_'..os.date('%Y%m%d_%H%M%S')..'_'..floor(now()*1000)
  local out=stem..'.wav';local i=0
  while true do local f=io.open(out,'rb');if not f then break end;f:close();i=i+1;out=stem..'_'..i..'.wav' end
  status=ui.tr('Generando copia WAV...','Generating WAV copy...')
  ui.cancel=false;ui.path=out;ui.stage=ui.tr('Preparando archivo','Preparing file');ui.progress=0;ui.lastError='';ui.page=3
  ui.render=coroutine.create(function() if ui.cancel then error(ui.tr('Generacion cancelada.','Generation cancelled.'),0) end;return copyRepair(path,out) end)
  ui.original=path

end

local originalGenerate=generateWav
generateWav=function()
  local ok,err=pcall(originalGenerate)
  if not ok then status=ui.tr('Error al preparar WAV: ','Error preparing WAV: ')..tostring(err);ui.lastError=status end
  if not ui.render then ui.lastError=status;r.MB(tostring(status),ui.tr('CLARITY | Generar WAV','CLARITY | Generate WAV'),0) end
end

local function serviceRender()
  if not ui.render then return end
  if not valid() or r.EnumProjects(-1,'')~=proj or canonical(readchunk())~=canonical(base) or (r.GetPlayStateEx(proj)&4)~=0 then ui.cancel=true end
  local ok,n,skip,fb,rescued,reasons=coroutine.resume(ui.render)
  if ok and coroutine.status(ui.render)~='dead' then return end
  local out,original=ui.path,ui.original
  ui.render=nil;ui.path=nil
  if not ok or ui.cancel then
    os.remove(out);ui.lastError=ui.cancel and ui.tr('Generacion cancelada; original intacto.','Generation cancelled; original untouched.') or tostring(n)
    status=ui.lastError;local wasCancel=ui.cancel;ui.cancel=false;if not wasCancel then r.MB(status,ui.tr('CLARITY | Error de WAV','CLARITY | WAV Error'),0) end;return
  end
  wavPath=out;originalWavPath=original;wavReport=string.format(ui.tr('%d periodicas | %d AR | %d rescates | %d omitidas','%d periodic | %d AR | %d rescues | %d skipped'),n-fb-rescued,fb,rescued,skip);ui.lastError=reasons or '';specCache=nil
  ui.progress=1;status=ui.tr('WAV creado: ','WAV created: ')..wavReport
  local installed=showWav()
  if not installed then ui.lastError=status;status=ui.tr('WAV guardado, pero no se pudo activar. ','WAV saved, but could not be activated. ')..status end
  if installed and ui.autoPlay then
    if chosen>0 then playNear() else r.SetEditCurPos2(proj,origin+a0,true,false);r.OnPlayButtonEx(proj) end
  end
end

local function soloSelected()
  if not events[chosen] or not events[chosen].on then status=ui.tr('Activa un candidato primero.','Enable a candidate first.');return end
  soloBand=not soloBand
  if soloBand then if applyPreview() then playNear() end else applyPreview() end
end
local manualLines={
  es={
    {'CLARITY v3.2 | flujo de trabajo','Detectar: elige perfil y analiza. Revisar: localiza candidatos, ajusta tiempo/frecuencia y activa solo los deseados. Reparar / WAV: elige reconstruccion, mezcla y carpeta; Generar WAV muestra avance y permite cancelar. Confirmar y A/B siempre en el pie. Nunca sobrescribe la fuente original.'},
    {'1. Seleccion y analisis','Selecciona un item de audio con clic. Marca una seleccion temporal si deseas analizar solo una parte (40 ms a 180 s). Pulsa Analizar. El recorte normal se admite; cambios de velocidad, pitch, loops o stretch markers requieren consolidar una copia con Glue.'},
    {'2. Ajusta la deteccion','Clicks digitales para discontinuidades; Voz para chasquidos; Pops graves para golpes de aire. Aumenta Sensibilidad y reduce Proteccion ataques si no detecta un ruido. Pulsa Analizar despues de cambiar esos parametros. El umbral es un minimo de amplitud en dBFS.'},
    {'3. Revisa candidatos','Clic en una fila para localizar. Casilla para activar o excluir. + Cursor agrega un candidato manual dentro del tramo analizado. La forma de onda general permite navegar. Espacio reproduce o detiene.'},
    {'4. Espectrograma local','El panel muestra una FFT de 512 muestras en un canal. Arrastra un rectangulo para cambiar tiempo y frecuencia del candidato seleccionado. Usa el boton Ver onda / Ver espectro para alternar vistas. Los sliders permiten ajustar frecuencia, margen y atenuacion.'},
    {'5. Escucha y confirma','Vista espectral escribe ediciones espectrales temporales en REAPER. A/B compara con el original. Solo banda usa el solo espectral nativo para escuchar la zona afectada (no es la diferencia exacta A-B). Confirmar guarda la reparacion normal, nunca el solo. Cancelar o cerrar restaura la vista previa.'},
    {'6. WAV reparado / A-B','Generar WAV crea una copia completa de la fuente WAV y reconstruye todos los candidatos activos. B escucha la copia en el mismo item; A/B alterna sin cambiar la posicion. Confirmar WAV sustituye la fuente de la toma activa con soporte de Ctrl+Z. Cancelar restaura el original. Si cambias ajustes, regenera el WAV. El archivo original nunca se sobrescribe.'},
    {'7. Rescate espectral WAV','Natural + rescate espectral es el modo inicial: intenta continuacion periodica Natural, luego AR corto y, si se rechazan, atenua localmente las frecuencias seleccionadas por encima de 1 kHz (maximo 12 dB por region). Solo rescate omite la prediccion. Siempre usa la banda elegida y los fundidos; no sirve para pops graves. Ver ruta / informe detalla metodos y omisiones.'},
    {'8. Reconstruccion natural','Natural busca el periodo en el audio limpio a ambos lados, alinea fases y reconstruye ciclos. Si no hay periodicidad fiable, intenta AR regularizado solo para nucleos de hasta 3 ms. Se validan amplitud, energia y coincidencia en los hombros limpios; nunca se silencia ni se interpola en linea recta. Usa margen 0-1 ms y fundido 1.5 ms para empezar. Admite WAV RIFF PCM 16/24/32 o float 32/64; nucleo maximo 40 ms.'},
    {'9. Banda WAV y diferencia A-B','Banda completa aplica la reconstruccion en todo el espectro. Banda seleccionada limita el residuo de restauracion a las frecuencias del candidato mediante IFFT de fase lineal. Escuchar diferencia A-B genera un WAV float32 exacto (Original menos Reparado) con silencio fuera de las correcciones. Pulsa de nuevo para volver a B. Confirmar conserva siempre el WAV reparado, nunca el residuo.'},
    {'10. Ventana e idioma','El ancho, alto, posicion, acoplamiento e idioma (ES / EN) se guardan automaticamente en REAPER y se restauran al abrir el script de nuevo.'},
    {'11. Precauciones','Un ataque musical intenso puede parecer un click. Revisa los candidatos y escucha A/B antes de confirmar. Evita editar el mismo item externamente mientras la vista previa este activa. Ctrl+Z en REAPER deshace la confirmacion.'}
  },
  en={
    {'CLARITY v3.2 | workflow','Detect: pick a preset and click Analyze. Review: locate candidates, edit time/frequency bounds, and enable only what you want repaired. Repair / WAV: choose reconstruction mode, mix, and folder; Generate WAV shows progress and can be cancelled. Confirm and A/B stay pinned in the footer. Original files are never overwritten.'},
    {'1. Selection & analysis','Click a single audio item to select it. Draw a time selection to analyze only a section (40 ms to 180 s). Click Analyze. Standard source trimming is supported; playrate, pitch, loops, or stretch markers require consolidating a copy with Glue first.'},
    {'2. Tuning detection','Use Digital clicks for sample glitches, Vocal for mouth clicks, and Low-end pops for air bursts. Raise Sensitivity and lower Attack Protection if artifacts are missed, then click Analyze again. Min Threshold sets the minimum peak level in dBFS.'},
    {'3. Reviewing candidates','Click any row to move the cursor; toggle the checkbox to include or exclude it. + Cursor inserts a manual candidate inside the analyzed range. Click the overview waveform to navigate. Spacebar plays or stops.'},
    {'4. Local spectrogram','Displays a 512-sample FFT for one channel. Drag a rectangle directly on the spectrogram to redefine time and frequency bounds of the selected candidate. Switch between Waveform and Spectrogram anytime, or fine-tune with sliders.'},
    {'5. Audition & commit','Spectral Preview writes temporary native REAPER spectral edits. A/B compares against the original. Solo Band uses REAPER native spectral solo to hear the targeted zone (not the exact A-B delta). Confirm commits the normal repair, never solo. Cancel or closing restores the original.'},
    {'6. Repaired WAV / A-B','Generate WAV creates a full binary copy of the WAV source and reconstructs every active candidate. B auditions the copy in place on the same item; A/B toggles cleanly without moving playback. Confirm WAV swaps the active take source with full Ctrl+Z undo. Cancel restores the original. Re-generate after changing settings.'},
    {'7. WAV Spectral Rescue','Natural + Spectral Rescue is the default mode: it attempts periodic Natural repair, then short AR, and if both are rejected, locally attenuates the selected band above 1 kHz (up to 12 dB per region). Spectral Rescue Only skips waveform prediction. It always uses the selected band and edge fades and is not meant for low-end pops. View Path / Report details each region.'},
    {'8. Natural reconstruction','Natural estimates pitch period from clean audio on both sides, aligns phase, and bridges cycles. Without reliable periodicity, regularized AR is tried for cores up to 3 ms. Amplitude, energy, and clean-shoulder coherence are validated; silence or straight-line interpolation is never used. Start with 0-1 ms padding and 1.5 ms fades. Supports RIFF WAV PCM 16/24/32 or float 32/64; max core 40 ms.'},
    {'9. WAV Band & A-B Difference','Full Band repairs across the entire spectrum. Selected Band restricts the restoration residual to the candidate frequency range via linear-phase IFFT. Listen A-B Difference renders an exact 32-bit float Original minus Repaired WAV (silent outside repairs). Click again to return to B. Confirm always keeps the repaired WAV, never the difference file.'},
    {'10. Window & language','Window width, height, position, docking state, and UI language (ES / EN) are automatically saved in REAPER and restored next time you run CLARITY.'},
    {'11. Precautions','Sharp musical transients can resemble clicks. Always review candidates and A/B audition before confirming. Avoid editing the same item externally while preview is active. Press Ctrl+Z in REAPER to undo committed repairs.'}
  }
}
local function wrap(s,w)
  local lines={};local line='';for word in s:gmatch('%S+') do local a=line=='' and word or line..' '..word;if gfx.measurestr(a)>w and line~='' then lines[#lines+1]=line;line=word else line=a end end;lines[#lines+1]=line;return lines
end
local function drawManual(W,H)
  rect(0,0,W,H,C.bg);text(20,15,ui.tr('MANUAL RAPIDO  |  CLARITY Auto Pop & Click Remover','QUICK MANUAL  |  CLARITY Auto Pop & Click Remover'),C.text,22,true)
  btn(W-206,14,62,32,ui.lang=='es' and 'EN' or 'ES',C.line,ui.toggleLang)
  btn(W-135,14,115,32,ui.tr('Volver','Back'),C.line,function()manualOpen=false end)
  local y=64-manualScroll;local total=0
  for _,entry in ipairs(manualLines[ui.lang]) do
    gfx.setfont(1,'Segoe UI',15);local lines=wrap(entry[2],W-64);local hh=48+#lines*22
    if y>=54 and y+hh<H-45 then rect(20,y,W-40,hh,C.panel);text(32,y+9,entry[1],C.cyan,17,true);for i,l in ipairs(lines) do text(32,y+33+(i-1)*22,l,C.text,15) end
    else
      if y+hh>=54 and y<H-45 then
        if y>=54 then text(32,y+9,entry[1],C.cyan,17,true) end
        for i,l in ipairs(lines) do local yy=y+33+(i-1)*22;if yy>=54 and yy<H-65 then text(32,yy,l,C.text,15) end end
      end
    end
    y=y+hh+12;total=total+hh+12
  end
  if gfx.mouse_wheel~=0 then manualScroll=clamp(manualScroll-(gfx.mouse_wheel>0 and 65 or -65),0,math.max(0,total-(H-112))) end
  btn(20,H-39,110,27,ui.tr('Subir','Scroll Up'),C.line,function()manualScroll=math.max(0,manualScroll-160) end)
  btn(140,H-39,110,27,ui.tr('Bajar','Scroll Down'),C.line,function()manualScroll=math.min(math.max(0,total-(H-112)),manualScroll+160) end)
  text(270,H-33,ui.tr('Rueda del mouse para desplazar','Use mouse wheel to scroll'),C.muted,13)
end
local function draw()
  ui.hint=nil
  uiScale=math.max(.45,math.min(nativeGfx.w/980,nativeGfx.h/740))
  local W,H=gfx.w,gfx.h
  if manualOpen then drawManual(W,H);return end
  rect(0,0,W,H,C.bg)
  if W<840 or H<690 then text(20,20,ui.tr('Amplia la ventana para mostrar los controles.','Enlarge the window to display all controls.'),C.gold,15,true);return end
  local pad=18;local iw=W-36;local busy=job~=nil or ui.render~=nil
  text(pad,12,'C L A R I T Y',C.cyan,23,true);text(pad,39,'POP / CLICK RESTORATION  |  v3.2 | ParanoidAudio',C.muted,12)
  btn(W-176,15,60,28,ui.lang=='es' and 'EN' or 'ES',C.line,ui.toggleLang,not busy)
  btn(W-108,15,90,28,'? Manual',C.line,function()manualOpen=true;manualScroll=0 end,not busy)
  text(W-405,23,differenceAudible and 'DELTA | A-B' or wavAudible and 'B | WAV' or preview and ui.tr('B | ESPECTRAL','B | SPECTRAL') or 'A | ORIGINAL',C.gold,13,true)
  local y=65;local pw=math.min(310,iw*.36)
  btn(pad,y,pw,30,ui.pName(ui.preset)..'  v',C.line,function() gfx.x=pad;gfx.y=y+30;local a={};for i=1,#presets do a[i]=(i==ui.preset and '!' or '')..ui.pName(i) end;local k=gfx.showmenu(table.concat(a,'|'));if k>0 then preset(k) end end,not busy)
  btn(pad+pw+8,y,132,30,job and ui.tr('Detener','Stop') or ui.tr('Analizar','Analyze'),C.line,function() if job then stopjob();frames={};events={};base=nil;chosen=0;status=ui.tr('Analisis detenido.','Analysis stopped.') else analyze() end end,not ui.render)
  text(pad+pw+154,y+7,string.format(ui.tr('%d detectados / %d activos','%d detected / %d active'),#events,selectedCount()),C.text,14,true)
  y=104;local tw=(iw-12)/3
  for i,n in ipairs(ui.lang=='en' and {'1  DETECT','2  REVIEW','3  REPAIR / WAV'} or {'1  DETECTAR','2  REVISAR','3  REPARAR / WAV'}) do btn(pad+(i-1)*(tw+6),y,tw,31,n,ui.page==i and C.line or C.panel,function()ui.page=i end,not busy) end
  y=145
  local footer=H-90;local contentEnd=footer-10
  local waveH=math.min(110,math.max(70,(H-740)*.14+76))
  text(pad,y,ui.tr('FORMA DE ONDA  |  clic para navegar','WAVEFORM  |  click to navigate'),C.muted,12,true)
  if not busy then wave(pad,y+19,iw,waveH,a0,a1,false) else rect(pad,y+19,iw,waveH,C.panel);text(pad+12,y+36,ui.render and ui.stage or ui.tr('Analizando...','Analyzing...'),C.muted,14) end
  y=y+waveH+28
  if ui.page==1 then
    local gap=15;local sw=(iw-gap*3)/4
    slider('sens',pad,y,sw,ui.tr('Sensibilidad','Sensitivity'),P.sens,0,100,1,'%',function(v)P.sens=v;status=ui.tr('Pulsa Analizar para recalcular.','Click Analyze to recalculate.') end,not busy)
    slider('dur',pad+sw+gap,y,sw,ui.tr('Duracion maxima','Max duration'),P.maxms,4,45,1,' ms',function(v)P.maxms=v;status=ui.tr('Pulsa Analizar para recalcular.','Click Analyze to recalculate.') end,not busy)
    slider('thr',pad+2*(sw+gap),y,sw,ui.tr('Umbral minimo','Min threshold'),P.minDb,-90,-30,1,' dB',function(v)P.minDb=v;status=ui.tr('Pulsa Analizar para recalcular.','Click Analyze to recalculate.') end,not busy)
    slider('protect',pad+3*(sw+gap),y,sw,ui.tr('Proteccion ataques','Attack protection'),P.protect,0,100,1,'%',function(v)P.protect=v;status=ui.tr('Pulsa Analizar para recalcular.','Click Analyze to recalculate.') end,not busy)
    y=y+53
    text(pad,y,ui.tr('FLUJO: Analizar > Revisar candidatos > Generar WAV o Vista espectral > Confirmar','FLOW: Analyze > Review candidates > Generate WAV or Spectral Preview > Confirm'),C.text,14,true);y=y+27
    btn(pad,y,190,30,ui.tr('Revisar candidatos','Review candidates'),C.line,function()ui.page=2 end,not busy and #events>0)
    y=y+41
  elseif ui.page==2 then
    local e=events[chosen];local center=e and e.t or (a0+a1)/2
    text(pad,y,showSpec and ui.tr('ESPECTROGRAMA LOCAL | arrastra el area','LOCAL SPECTROGRAM | drag selection') or ui.tr('DETALLE LOCAL','LOCAL WAVEFORM'),C.muted,12,true)
    btn(W-pad-135,y-3,135,23,showSpec and ui.tr('Ver onda','Show waveform') or ui.tr('Ver espectro','Show spectrum'),C.line,function()showSpec=not showSpec;specDrag=nil end,not busy)
    local dh=math.max(70,math.min(110,(H-740)*.2+75))
    if not busy then if showSpec then spectralView(pad,y+23,iw,dh,math.max(a0,center-.08),math.min(a1,center+.08),e) else wave(pad,y+23,iw,dh,math.max(a0,center-.08),math.min(a1,center+.08),true) end end
    y=y+dh+33
  else
    local sw=(iw-18)/2;local rx=pad+sw+18
    text(pad,y,ui.tr('RECONSTRUCCION WAV','WAV RECONSTRUCTION'),C.cyan,14,true);text(rx,y,ui.tr('OPCIONES DE ESCUCHA','AUDITION OPTIONS'),C.cyan,14,true);y=y+23
    btn(pad,y,sw,30,(ui.lang=='en' and {'Strict Natural','Short AR','Natural + Spectral Rescue','Spectral Rescue Only'} or {'Natural estricto','AR corto','Natural + rescate espectral','Solo rescate espectral'})[repairMode],C.line,function()repairMode=repairMode%4+1;markDirty()end,not busy)
    btn(rx,y,sw,30,ui.autoPlay and ui.tr('Autoescucha: ON','Auto-play: ON') or ui.tr('Autoescucha: OFF','Auto-play: OFF'),C.line,function()ui.autoPlay=not ui.autoPlay end,not busy)
    y=y+40
    slider('wavmix',pad,y,sw,ui.tr('Mezcla WAV','WAV Mix'),wavStrength,0,100,5,'%',function(v)wavStrength=v;markDirty()end,not busy)
    slider('wavfade',rx,y,sw,ui.tr('Fundido por extremo','Edge fade'),wavFadeMs,.5,10,.5,' ms',function(v)wavFadeMs=v;markDirty()end,not busy)
    y=y+46
    btn(pad,y,sw,29,bandRepair and ui.tr('Banda seleccionada','Selected band') or ui.tr('Banda completa','Full band'),C.line,function()bandRepair=not bandRepair;markDirty()end,not busy)
    btn(rx,y,sw,29,differenceAudible and ui.tr('Volver a B','Return to B') or ui.tr('Escuchar diferencia A-B','Listen A-B difference'),C.line,listenDifference,not busy and wavPath~=nil and not wavStale)
    y=y+39
    btn(pad,y,iw,39,ui.render and ui.tr('Cancelar generacion','Cancel generation') or wavStale and ui.tr('REGENERAR WAV','REGENERATE WAV') or ui.tr('GENERAR WAV','GENERATE WAV'),ui.render and C.red or C.green,function()if ui.render then ui.cancel=true;status=ui.tr('Cancelando generacion...','Cancelling generation...') else generateWav() end end,not job and (ui.render~=nil or base~=nil))
    y=y+49
    if ui.render then rect(pad,y,iw,9,C.line);rect(pad,y,iw*ui.progress,9,C.cyan);text(pad,y+15,string.format('%s | %.0f%%',ui.stage,100*ui.progress),C.text,13,true)
    elseif wavPath then text(pad,y,wavReport..(wavStale and ui.tr(' | Desactualizado',' | Out of date') or ''),C.gold,14,true)
    else text(pad,y,ui.tr('Rescate: banda elegida por encima de 1 kHz, max. 12 dB. Original intacto.','Rescue: selected band above 1 kHz, max 12 dB. Original file untouched.'),C.muted,13) end
    y=y+42
    btn(pad,y,sw,28,ui.tr('WAV local (fragmento)','Local WAV (fragment)'),C.line,function()if preview and not restore(false) then return end;exportInterpolation() end,not busy and chosen>0 and base~=nil)
    btn(rx,y,sw,28,ui.tr('Ver ruta / informe','View path / report'),C.line,function()r.MB((wavPath or ui.tr('Sin WAV generado','No WAV generated'))..'\n'..wavReport..'\n'..ui.lastError,ui.tr('CLARITY - Informe','CLARITY - Report'),0)end,not busy)
    y=y+34
    if y+28<contentEnd then btn(pad,y,iw,28,ui.outputFolder and ui.tr('Carpeta WAV: personalizada (clic para cambiar)','WAV folder: custom (click to change)') or ui.tr('Carpeta WAV: proyecto (clic para cambiar)','WAV folder: project (click to change)'),C.line,function()
      local ok,folder=r.GetUserInputs(ui.tr('Carpeta de salida WAV','WAV output folder'),1,ui.tr('Ruta existente; vacio = proyecto,extrawidth=280','Existing path; empty = project,extrawidth=280'),ui.outputFolder or '')
      if ok then ui.outputFolder=folder~='' and folder or nil;status=ui.tr('Carpeta de salida actualizada.','Output folder updated.') end end,not busy) end
  end
  if ui.page~=3 then
    local lw=math.floor(iw*.55);local rx=pad+lw+14;local rw=iw-lw-14;local ew=(rw-12)/2
    text(pad,y,ui.tr('CANDIDATOS | casilla activa / clic localiza','CANDIDATES | checkbox toggles / click locates'),C.muted,12,true)
    text(rx,y,ui.tr('AJUSTE DEL CANDIDATO','CANDIDATE SETTINGS'),C.muted,12,true)
    local listY=y+20;local rows=math.max(2,math.floor((contentEnd-listY-30)/23));rows=math.min(rows,18)
    scroll=clamp(scroll,0,math.max(0,#events-rows))
    if chosen>scroll+rows then scroll=chosen-rows elseif chosen>0 and chosen<=scroll then scroll=chosen-1 end
    rect(pad,listY,lw,rows*23,C.panel)
    for j=1,rows do local i=scroll+j;local v=events[i];if v then local yy=listY+(j-1)*23
      if i==chosen then rect(pad,yy,lw,23,C.line) end;rect(pad+5,yy+5,13,13,v.on and C.green or C.line)
      text(pad+26,yy+3,string.format('%03d  %8.3f s  %5.1f ms  %s',i,origin+v.t,(v.finish-v.start)*1000,v.chan<0 and 'ALL' or 'CH'..(v.chan+1)),v.on and C.text or C.muted,12)
      text(pad+lw-65,yy+3,v.manual and 'MANUAL' or string.format('%+.0f dB',v.score),C.gold,12)
      if click and not busy and hit(pad,yy,lw,23) then click=false;if gfx.mouse_x<pad+23 then v.on=not v.on;markDirty();choose(i,false) else choose(i,true) end end
    end end
    if not busy and gfx.mouse_wheel~=0 and hit(pad,listY,lw,rows*23) then scroll=clamp(scroll-(gfx.mouse_wheel>0 and 1 or -1),0,math.max(0,#events-rows));if chosen<=scroll then chosen=scroll+1 elseif chosen>scroll+rows then chosen=scroll+rows end end
    local by=listY+rows*23+4;local bw=(lw-15)/4
    for i,a in ipairs({{ui.tr('Anterior','Prev'),function()choose(chosen-1,true)end},{ui.tr('Siguiente','Next'),function()choose(chosen+1,true)end},{ui.tr('Todos','All'),function()for _,v in ipairs(events)do v.on=true end;markDirty()end},{ui.tr('Ninguno','None'),function()for _,v in ipairs(events)do v.on=false end;markDirty()end}}) do btn(pad+(i-1)*(bw+5),by,bw,24,a[1],C.line,a[2],not busy and #events>0) end
    local e=events[chosen];local sy=y+21
    slider('gain',rx,sy,ew,ui.tr('Atenuacion global','Global attenuation'),P.gain,1,60,1,' dB',function(v)P.gain=v;markDirty()end,not busy)
    slider('pad',rx+ew+12,sy,ew,ui.tr('Margen global','Global padding'),P.pad,0,25,1,' ms',function(v)P.pad=v;markDirty()end,not busy)
    if e and sy+82<contentEnd then
      slider('low',rx,sy+42,ew,ui.tr('Frecuencia inferior','Low frequency'),e.low,0,math.max(0,e.high-20),10,' Hz',function(v)e.low=v;markDirty()end,not busy)
      slider('high',rx+ew+12,sy+42,ew,ui.tr('Frecuencia superior','High frequency'),e.high,math.min(sr/2,e.low+20),sr/2,50,' Hz',function(v)e.high=v;markDirty()end,not busy)
    end
    if e and sy+125<contentEnd then
      slider('egain',rx,sy+84,ew,ui.tr('Atenuacion individual','Candidate atten.'),e.gain or P.gain,1,60,1,' dB',function(v)e.gain=v;markDirty()end,not busy)
      slider('epad',rx+ew+12,sy+84,ew,ui.tr('Margen individual','Candidate pad'),e.pad or P.pad,0,25,1,' ms',function(v)e.pad=v;markDirty()end,not busy)
    end
    if sy+156<contentEnd then btn(rx,sy+128,rw,27,soloBand and ui.tr('Salir de solo banda','Exit solo band') or ui.tr('Solo banda','Solo band'),C.line,soloSelected,e~=nil and base~=nil and not busy) end
  end
  rect(0,footer-3,W,93,C.panel)
  local bw=(iw-5*6)/6
  local actions={{'+ Cursor',addManual,base~=nil},{ui.tr('Escuchar','Audition'),playNear,chosen>0},{ui.tr('Vista espectral','Spectral preview'),function()soloBand=false;applyPreview()end,base~=nil},{'A / B',toggleAB,base~=nil},{ui.tr('Cancelar','Cancel'),finishCancel,base~=nil or job~=nil},{wavPath and ui.tr('Confirmar WAV','Confirm WAV') or ui.tr('Confirmar','Confirm'),commit,base~=nil and selectedCount()>0 and not wavStale}}
  for i,a in ipairs(actions) do btn(pad+(i-1)*(bw+6),footer+5,bw,32,a[1],i==6 and C.green or i==5 and C.red or C.line,a[2],a[3] and not busy) end
  if job then rect(pad,footer+44,iw,5,C.line);rect(pad,footer+44,iw*progress,5,C.cyan);text(pad,footer+53,string.format(ui.tr('Analizando... %.0f%%','Analyzing... %.0f%%'),progress*100),C.text,13)
  else gfx.setfont(1,'Segoe UI',13,98);local lines=wrap(status,iw);for i=1,math.min(2,#lines) do text(pad,footer+48+(i-1)*16,lines[i],C.text,13,true) end;if ui.hint and #lines<=1 then text(pad,footer+65,ui.hint,C.muted,12) end end
end
local windowState,lastSavedWindow,lastWindowSave=nil,nil,0
local function saveWindow(force)
  if windowState and windowState~=lastSavedWindow and (force or now()-lastWindowSave>.35) then
    r.SetExtState('AutoPopClickRemover','window_state_v3',windowState,true)
    lastSavedWindow=windowState;lastWindowSave=now()
  end
end
local function captureWindow()
  local d,x,y,w,h=nativeGfx.dock(-1,0,0,0,0)
  w,h=nativeGfx.w,nativeGfx.h
  if type(d)=='number' and type(x)=='number' and type(y)=='number' and w>=480 and h>=480 then
    windowState=string.format('%d,%d,%d,%d,%d',floor(d),floor(x),floor(y),floor(w),floor(h))
    saveWindow(false)
  end
end
local function exit()
  saveWindow(true)
  if ui.render then ui.cancel=true;coroutine.resume(ui.render);if ui.path then os.remove(ui.path) end;ui.render=nil end
  stopjob()
  if preview and not restore(false) then
    if valid() and r.MB(ui.tr('Hay una vista previa activa y el item cambio externamente. Restaurar la copia original?','Preview is active and the item changed externally. Restore the original state?'),'CLARITY | Auto Pop & Click Remover',4)==6 then restore(true) end
  end
end
local function loop()
  local key=gfx.getchar(); if key<0 then return end
  captureWindow()
  if key==27 and manualOpen then manualOpen=false;key=0 end
  if key==27 and ui.render then ui.cancel=true;key=0 end
  if key==27 then if not finishCancel() then r.defer(loop);return end;return end
  if key==32 and not ui.render and r.EnumProjects(-1,'')==proj then r.Main_OnCommand(40044,0) end
  if key==13 and not job and not ui.render and base then commit() end
  if job and (not valid() or r.EnumProjects(-1,'')~=proj or not r.ValidatePtr2(proj,take,'MediaItem_Take*')) then
    stopjob();base=nil;frames={};events={};chosen=0;status=ui.tr('Analisis cancelado: el item o proyecto cambio.','Analysis cancelled: item or project changed.')
  end
  if job then
    local ok,req=coroutine.resume(job,jobReply)
    jobReply=nil
    if ok and coroutine.status(job)~='dead' and req then
      ok,req=pcall(serviceScan,req)
      if ok then jobReply=req end
    end
    if not ok then stopjob();scanBuffer=nil;base=nil;frames={};events={};chosen=0;status=ui.tr('Error de analisis: ','Analysis error: ')..tostring(req)
    elseif coroutine.status(job)=='dead' then job=nil;scanBuffer=nil;if #events>0 then ui.page=2 end end
  end
  local cap=gfx.mouse_cap;held=(cap&1)==1;click=held and (lastcap&1)==0
  if not held then activeSlider=nil end
  draw()
  serviceRender()
  if dirty and preview and not wavPath and now()-lastUpdate>.12 then if not applyPreview() then dirty=false end end
  lastcap=cap;gfx.mouse_wheel=0;gfx.update();r.defer(loop)
end
-- Allow detector to be tested without REAPER by extracting scan/detect functions.
if not r or not r.GetMediaItemTakeInfo_Value then return end
local major,minor=(r.GetAppVersion() or ''):match('^(%d+)%.(%d+)')
major,minor=tonumber(major) or 0,tonumber(minor) or 0
if major<7 or (major==7 and minor<51) then r.MB(ui.tr('Esta herramienta requiere una version reciente de REAPER 7 con API de edicion espectral.','This tool requires REAPER 7.51+ with the native spectral editing API.'),'CLARITY | Auto Pop & Click Remover',0);return end
local stored=r.GetExtState('AutoPopClickRemover','window_state_v3') or ''
local d,x,y,w,h=stored:match('^(%-?%d+),(%-?%d+),(%-?%d+),(%d+),(%d+)$')
d,x,y,w,h=tonumber(d),tonumber(x),tonumber(y),tonumber(w),tonumber(h)
if d and x and y and w and h and w>=480 and h>=480 and w<=16000 and h<=16000 then
  nativeGfx.init('CLARITY | Auto Pop & Click Remover v3.2 |ParanoidAudio',w,h,d,x,y)
else nativeGfx.init('CLARITY | Auto Pop & Click Remover v3.2',1050,780,0) end
r.atexit(exit)
loop()
