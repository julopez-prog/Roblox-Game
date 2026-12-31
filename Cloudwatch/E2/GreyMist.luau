-- Camera-facing vapor sits above an opaque, terrain-independent fog of war.
-- Light is integrated front to back through a periodic 3D density field. Bake
-- once per match and reuse the atlas across the streamed window.
local GreyMist={}
local v=Vector3.new
local floor,exp,clamp,noise=math.floor,math.exp,math.clamp,math.noise
local tilePx,period=24,8
local size=tilePx*period
local F=require(script.Parent.Fronts)
local function phase(mu,g)
 return (1-g*g)/(1+g*g-2*g*mu)^1.5
end
local function light()
 local sun=game:GetService("Lighting"):GetSunDirection()
 local mu=workspace.CurrentCamera.CFrame.LookVector:Dot(sun)
 return clamp(.75*phase(mu,.43)+.25*phase(mu,-.15),.42,1.6),sun
end
local function bake(sun,p)
 local buf=buffer.create(size*size*4)
 local seed=Random.new(72319)
 local freq=2*math.pi/size
 local function field(x,y,z)
  -- Wrap the horizontal coordinates on a torus to keep opposite sides continuous.
  local radius=1.39+1.05*math.cos(y)
  local a=radius*math.cos(x)+.11*z+.31*math.sin(y*2+x) local b=radius*math.sin(x)+.08*z+.24*math.cos(y-x*2) local c=1.11*math.sin(y)+z*.23
  local q=noise(a,b,c)
  local fine=noise(2.41*a+.58*q,2.41*b,2.4*c)+.44*noise(5.5*a,5.5*b,5.5*c)+.17*noise(11*a,11*b,11*c)
  return clamp(.43+.8*q+.37*fine,.045,1)
 end
 for y=0,size-1 do
  for x=0,size-1 do
   local transmittance,lit=1,0
   local jitter=seed:NextNumber()
   for k=0,3 do
    local z=(k+jitter)*.25
    local u,w=(x+.5-z*2)*freq,(y+.5-z*4)*freq
    local density=field(u,w,z)
    local shadow=field(u+sun.X*.14,w+sun.Z*.14,z-.21)
    -- Beer-Lambert extinction with separate scattering and absorption.
    local opacity=1-exp(-density*(.97+.12))
    local source=87+104*p*exp(-.84*shadow)+46*(density-shadow)+32*(1-z)
    lit+=transmittance*opacity*source
    transmittance*=1-opacity
   end
   local g=clamp(floor(lit+transmittance*75+(jitter-.5)*3),69,210)
   buffer.writeu32(buf,4*(x+y*size),(g-7)+g*256+(g+9)*65536+255*16777216)
  end
 end
 return buf
end
local function veil(p,dx,h,d,tint,t,angle)
 local a=Instance.new("Attachment")
 a.Position=v(dx,0,-1.68-h) a.Parent=p
 local fog=Instance.new("BillboardGui") fog.Name="Vapor"
 fog.Size=UDim2.fromScale(d,d*.84) fog.LightInfluence=.12 fog.AlwaysOnTop=false
 fog.Adornee=a fog.Parent=a
 local cloud=Instance.new("ImageLabel") cloud.BackgroundTransparency=1 cloud.Size=UDim2.fromScale(1,1)
 cloud.Image="rbxasset://textures/particles/smoke_main.dds"
 cloud.ImageColor3=tint cloud.Rotation=angle cloud.ImageTransparency=t cloud.Parent=fog
end
function GreyMist.new(root,pref)
 local sky={} local image,clouds,projection
 local phaseLight,sun=light()
 local res=pref.simple and 144 or 320
 local ok,img=pcall(function() return game:GetService("AssetService"):CreateEditableImage({Size=Vector2.new(res,res)}) end)
 local function plane()
  local p=Instance.new("Part")
  p.Name="Penumbra" p.Anchored=true p.CanCollide=false p.CanQuery=false p.CanTouch=false p.CastShadow=false
  p.Transparency=1
  local face=Instance.new("SurfaceGui")
  face.Name="Scattering" face.Face=Enum.NormalId.Front face.LightInfluence=0
  face.SizingMode=Enum.SurfaceGuiSizingMode.FixedSize face.CanvasSize=Vector2.new(res,res)
  local f=Instance.new("ImageLabel") f.Size=UDim2.fromScale(1,1) f.BackgroundTransparency=1
  f.ImageContent=Content.fromObject(image) f.Parent=face face.Parent=p p.Parent=root
  return p
 end
 if ok and img then
  image=img
  clouds=bake(sun,phaseLight)
  projection=plane()
 end
 root:SetAttribute("Mist",image and "Integrated" or "Layered")
 local last
 local function smooth(t) t=clamp(t,0,1) return t*t*(3-2*t) end
 local function mix(a,b,t) return a+(b-a)*t end
 -- Rasterize a world-space mask with a two-cell apron. It deliberately extends
 -- beyond the streamed square, so neither the ocean edge nor the discovery edge
 -- terminates on a row of straight lines. Reuse the mask for UI-only changes.
 function sky.window(s,o,cx,cy,radius)
  if not image then return end
  local span=radius*2+5
  local ox,oy=cx-radius-2,cy-radius-2
  local mask={} local stamp={ox,oy,span}
  for y=-2,span+2 do
   local row={} mask[y]=row
   for x=-2,span+2 do
    local wx,wy=ox+x,oy+y
    local obscured=x>=2 and y>=2 and x<span-2 and y<span-2 and wx>=0 and wy>=0 and wx<s.r.Size and wy<s.r.Size and not F.cell(s,wx+wy*s.r.Size+1)
    row[x]=obscured and 1 or 0
    if obscured then table.insert(stamp,y*span+x) end
   end
  end
  local key=table.concat(stamp,"/")
  if key==last then return end
  last=key
  local blurred={}
  for y=-1,span+1 do
   local row={} blurred[y]=row
   for x=-1,span+1 do
    row[x]=.53*mask[y][x]+.09*(mask[y][x-1]+mask[y][x+1]+mask[y-1][x]+mask[y+1][x])
     +.0275*(mask[y-1][x-1]+mask[y-1][x+1]+mask[y+1][x-1]+mask[y+1][x+1])
   end
  end
  local dst=buffer.create(res*res*4)
  local rate=span/res
  for py=0,res-1 do
   local y=(py+.5)*rate-.5 local wy=y+oy
   for px=0,res-1 do
    local x=(px+.5)*rate-.5 local wx=x+ox
    local swirl=noise(wx*.69,wy*.69,7.32)
    local dx=x+.48*swirl+.13*noise(wx*1.87,wy*1.87,.37)
    local dy=y+.49*noise(wy*.63,wx*.63,8.99)+.11*swirl
    local ix,iy=floor(dx),floor(dy)
    local u,t=dx-ix,dy-iy
    local a,b=blurred[iy],blurred[iy+1]
    if not a or not b or not a[ix] or not a[ix+1] then continue end
    local f=mix(mix(a[ix],a[ix+1],u),mix(b[ix],b[ix+1],u),t)
    if f<.002 then continue end
    local jitter=noise(7.47*wx,7.47*wy,.78)
    local alpha=smooth((f^.79+.036*swirl+.028*jitter)*1.25)
    local tx=floor((wx+swirl*.52)*tilePx)%size
    local ty=floor((wy+.36*noise(wx*.63,wy*.61,2.9))*tilePx)%size
    local d=buffer.readu8(clouds,4*(tx+ty*size)+1)
    local col=clamp(floor(d+18*swirl+19*(1-alpha)+jitter*4),65,219)
    buffer.writeu32(dst,4*(px+py*res),col-7+col*256+(col+10)*65536+floor(alpha*255+.5)*16777216)
   end
  end
  image:WritePixelsBuffer(Vector2.zero,Vector2.new(res,res),dst)
  projection.Size=v(4*span,4*span,.05)
  local look=workspace.CurrentCamera.CFrame.LookVector
  local drift=look*(1.73/math.max(.5,-look.Y))
  projection.CFrame=CFrame.fromMatrix(o+v(cx*4,1.73,cy*4)-v(drift.X,0,drift.Z),v(-1,0,0),v(0,0,-1))
 end
 function sky.cell(layer,pos,x,y)
  local n=noise(x*.24,y*.24,.26)+.39*noise(x*.67,y*.67,.85)
  local value=clamp(132+37*n+16*(phaseLight-1),94,174)
  local p=Instance.new("Part")
  p.Name="FogBank" p.Anchored=true p.CanQuery=false p.CanCollide=false p.CanTouch=false p.CastShadow=false
  p.Material=Enum.Material.SmoothPlastic p.Color=Color3.fromRGB(value-7,value,value+9)
  p.Size=v(4.01,4.01,1.52)
  p.CFrame=CFrame.fromMatrix(pos-v(0,.49,0),v(-1,0,0),v(0,0,-1))
  p.Parent=layer
  if image then p.Transparency=1 else
   p.Size=v(3.93,3.93,.18) p.Transparency=.55
  end
  local angle=(x*121+y*83)%360
  local color=Color3.fromRGB(value+33,value+36,value+43)
  veil(p,0,.85,10.4+n,color,image and .55 or .15,angle)
  if not image and not pref.simple then veil(p,.73,.54,6.7,color,.56,angle+71) end
  if pref.simple or pref.still or (x*3+y*5)%4~=0 then return end
  local wisp=Instance.new("ParticleEmitter") wisp.Name="Drift"
  wisp.Texture="rbxasset://textures/particles/smoke_main.dds"
  wisp.Color=ColorSequence.new(Color3.fromRGB(181,191,204),Color3.fromRGB(220,225,234))
  wisp.Rate=.63 wisp.Lifetime=NumberRange.new(4,6)
  wisp.Speed=NumberRange.new(.09,.25) wisp.EmissionDirection=Enum.NormalId.Front
  wisp.Rotation=NumberRange.new(0,360) wisp.RotSpeed=NumberRange.new(-5,5)
  wisp.Acceleration=v(.08,.07,-.031) wisp.LightInfluence=.12
  wisp.Size=NumberSequence.new(6,10)
  wisp.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.42,.57),NumberSequenceKeypoint.new(1,1)})
  local mount=Instance.new("Attachment",p) mount.Position=v(0,0,-2.35)
  wisp.Parent=mount wisp:Emit(2)
 end
 function sky.destroy() if image then image:Destroy() image=nil end end
 return sky
end
return GreyMist
