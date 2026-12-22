local preview=workspace:FindFirstChild("WorkshopPreview")
if preview then preview:Destroy() end
local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local F=require(script.Factory)
local bus=Instance.new("RemoteEvent")
bus.Name="Shift"
bus.Parent=RS
local V,C,RGB=Vector3.new,CFrame.new,Color3.fromRGB
local dark,steel,white=RGB(23,32,48),RGB(59,77,96),RGB(232,244,255)
local colors={RGB(255,156,54),RGB(255,89,66),RGB(57,211,244),RGB(84,248,161)}
local names={"ШАХТА","ПЕЧЬ","ПРЕСС","СБЫТ"}
local sessions,occupied={},{}
local function part(parent,p,size,color,mat)
 local b=Instance.new("Part")
 b.Anchored=true
 b.Size=size
 b.Position=p
 b.Color=color
 b.Material=mat or Enum.Material.SmoothPlastic
 b.TopSurface=Enum.SurfaceType.Smooth
 b.BottomSurface=Enum.SurfaceType.Smooth
 b.Parent=parent
 return b
end
local function sign(b,str,color,w,y)
 local g=Instance.new("BillboardGui")
 g.Size=UDim2.fromOffset(w,28)
 g.StudsOffset=V(0,y,0)
 g.MaxDistance=55
 g.Parent=b
 local t=Instance.new("TextLabel")
 t.Size=UDim2.fromScale(1,1)
 t.BackgroundColor3=dark
 t.BackgroundTransparency=.1
 t.TextColor3=color
 t.Text=str
 t.Font=Enum.Font.GothamBold
 t.TextSize=14
 t.Parent=g
 Instance.new("UICorner",t)
 return t
end
local function build(s)
 local o,m=s.origin,s.model
 local function block(x,y,z,a,b,c,col,mat)
  return part(m,o+V(x,y,z),V(a,b,c),col,mat)
 end
 block(0,-1,0,62,2,40,dark)
 for x=-27,27,6 do
  for z=-15,15,6 do block(x,0,z,5.92,.1,5.92,steel) end
 end
 for _,k in ipairs({-1,1}) do
  block(k*30,2,0,1,4,39,dark)
  block(k*30,4,0,1,.2,39,colors[3],Enum.Material.Neon)
  block(0,2,k*19,61,4,1,dark)
  block(0,4,k*19,61,.2,1,colors[3],Enum.Material.Neon)
 end
 for i,col in ipairs(colors) do
  local x=(i-2.5)*14
  s.points[i]=o+V(x,3,-3)
  block(x,.1,-3,9,.12,6,col)
  block(x,.18,-3,8.5,.08,5.5,dark)
  local base=block(x,1,-10,10,2,7,dark)
  base.Name=names[i]
  block(x,2,-10,10,.4,7,col)
  for _,k in ipairs({-1,1}) do
   block(x+k*4,4,-10,1,4,5,steel)
   block(x+k*4,4,-7.4,.3,3,.2,col,Enum.Material.Neon)
  end
  local top=block(x,6.3,-10,10,1,6,dark)
  sign(top,i.."  "..names[i],col,103,1.6)
  if i==1 then
   for n=-1,1 do
    local ore=block(x+n*1.9,3.3,-10,2.2,2.2,2.2,col,Enum.Material.Slate)
    ore.Orientation=V(25,30,n*30)
   end
  elseif i==2 then
   block(x,4,-10,6,4,4,steel)
   block(x,3.6,-7.9,5,2,.25,col,Enum.Material.Neon)
   for n=-2,2,2 do block(x+n,8,-11,1,3,1,dark) end
  elseif i==3 then
   block(x,5,-10,2,2,3,white)
   block(x,4,-10,6,1,4,col)
   block(x,2.5,-10,4,.5,3,white)
  else
   block(x,3.6,-10,4,3,4,col)
   block(x,3.6,-10,1,3.1,4.1,white)
  end
  s.lights[i]=block(x,1,-6.4,6,.35,.25,col)
  if i<4 then
   for j=1,3 do
    for _,a in ipairs({-1,1}) do
     local bar=block(x+5+j,.15,-3+a*.4,.26,.12,1.2,white)
     bar.Orientation=V(0,-a*42,0)
    end
   end
  end
 end
end
local function root(p)
 local ch=p.Character
 local h=ch and ch:FindFirstChildOfClass("Humanoid")
 return h and h.Health>0 and ch:FindFirstChild("HumanoidRootPart")
end
local function nearby(s,r)
 if r then
  for i,pos in ipairs(s.points) do
   if (r.Position-pos).Magnitude<=6.4 then return i end
  end
 end
 return 0
end
local function message(s,str)
 s.note=str
 s.untilTime=os.clock()+2
end
local function work(s,i)
 if not F.act(s.data,i) then return false end
 s.lights[i].Material=Enum.Material.Neon
 s.flash[i]=os.clock()+.32
 return true
end
local function finish(p,s,r,now)
 local c=s.rec
 s.rec=nil
 if not c or not r or #c.actions==0 then return end
 local ch=p.Character
 local old=ch.Archivable
 ch.Archivable=true
 local copy=ch:Clone()
 ch.Archivable=old
 if not copy or not copy:FindFirstChild("HumanoidRootPart") then return end
 local core=copy.HumanoidRootPart
 copy.PrimaryPart=core
 c.joints={}
 for _,obj in ipairs(copy:GetDescendants()) do
  if obj:IsA("LuaSourceContainer") or obj:IsA("Tool") or obj:IsA("ForceField") or obj:IsA("Animator") then
   obj:Destroy()
  elseif obj:IsA("BasePart") then
   obj.CanCollide=false
   obj.CanTouch=false
   obj.CanQuery=false
   obj.Anchored=obj==core
   obj.Transparency=math.max(.32,obj.Transparency)
  elseif obj:IsA("Motor6D") then
   local side=obj.Name:find("Left") and -1 or 1
   if obj.Name:find("Hip") then c.joints[obj]={obj.C0,side}
   elseif obj.Name:find("Shoulder") then c.joints[obj]={obj.C0,-side} end
  end
 end
 local h=copy:FindFirstChildOfClass("Humanoid")
 if h then
  h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None
  h.PlatformStand=true
  h.EvaluateStateMachine=false
 end
 copy.Name="Echo_"..(#s.clones+1)
 local hl=Instance.new("Highlight")
 hl.FillColor=colors[3]
 hl.FillTransparency=.72
 hl.OutlineColor=colors[3]
 hl.DepthMode=Enum.HighlightDepthMode.Occluded
 hl.Parent=copy
 c.label=sign(core,"× "..(#s.clones+1),colors[3],65,3.3)
 c.duration=math.clamp(now-c.start,2,15)
 c.start=now
 c.next=1
 c.body=copy
 copy:PivotTo(c.frames[1])
 copy.Parent=s.model
 table.insert(s.clones,c)
 message(s,"Клон №"..#s.clones.." вышел на смену")
end
local function join(p)
 if sessions[p] then return end
 local k=1
 while occupied[k] do k=k+1 end
 occupied[k]=true
 local m=Instance.new("Model")
 m.Name="Workshop_"..p.UserId
 m.Parent=workspace
 local s={model=m,origin=V(((k-1)%5)*90,10,math.floor((k-1)/5)*75),points={},lights={},flash={},data=F.new(),clones={},last=-10,ui=0,index=k}
 sessions[p]=s
 build(s)
 local function spawnAt(ch)
  s.rec=nil
  local r=ch:WaitForChild("HumanoidRootPart",8)
  if r and sessions[p]==s then ch:PivotTo(C(s.origin+V(0,4,11))) end
 end
 p.CharacterAdded:Connect(spawnAt)
 if p.Character then task.spawn(spawnAt,p.Character) end
end
Players.PlayerAdded:Connect(join)
Players.PlayerRemoving:Connect(function(p)
 local s=sessions[p]
 if s then occupied[s.index]=nil s.model:Destroy() sessions[p]=nil end
end)
for _,p in ipairs(Players:GetPlayers()) do join(p) end
local errors={"Склад руды полон","Нужна руда или склад полон","Нужен металл или склад полон","Нужна деталь"}
bus.OnServerEvent:Connect(function(p,key)
 local s=sessions[p]
 local now=os.clock()
 if not s or now<(s.throttle or 0) then return end
 s.throttle=now+.12
 local r=root(p)
 if not r then return end
 if key=="use" then
  local i=nearby(s,r)
  if i==0 or now-s.last<.65 then return end
  if not work(s,i) then message(s,errors[i]) return end
  s.last=now
  if not s.rec and #s.clones<s.data.slots then
   s.rec={start=now,frames={r.CFrame},actions={}}
   message(s,"Запись идёт • повторяй действие")
  end
  local c=s.rec
  if c then table.insert(c.actions,{math.min(14.999,now-c.start),i}) end
 elseif key=="finish" then finish(p,s,r,now)
 elseif key=="undo" then
  if s.rec then s.rec=nil message(s,"Запись отменена")
  elseif #s.clones>0 then table.remove(s.clones).body:Destroy() message(s,"Последний клон удалён") end
 elseif key=="price" or key=="slot" then
  message(s,F.buy(s.data,key) and "Улучшение куплено" or "Не хватает монет или достигнут максимум")
 end
end)
game:GetService("RunService").Heartbeat:Connect(function()
 local now=os.clock()
 for p,s in pairs(sessions) do
  local r=root(p)
  if r and (r.Position-s.origin).Magnitude>44 then
   r.CFrame=C(s.origin+V(0,4,10))
   r.AssemblyLinearVelocity=V()
   s.rec=nil
  end
  local c=s.rec
  if c then
   if not r then s.rec=nil
   elseif now-c.start>=15 then finish(p,s,r,now)
   else
    local index=math.floor((now-c.start)*10)+1
    while #c.frames<index do table.insert(c.frames,r.CFrame) end
   end
  end
  if now>=s.ui then
   s.ui=now+.075
   for _,bot in ipairs(s.clones) do
    local t=F.replay(bot,now,function(i)
     local ok=work(s,i)
     bot.label.TextColor3=ok and colors[4] or colors[1]
    end)
    local j=math.floor(t*10)+1
    local a=bot.frames[math.min(j,#bot.frames)]
    local b=bot.frames[j+1] or a
    bot.body:PivotTo(a:Lerp(b,t*10%1))
    local swing=(a.Position-b.Position).Magnitude>.05 and math.sin(t*11)*.5 or 0
    for joint,info in pairs(bot.joints) do joint.C0=info[1]*CFrame.Angles(info[2]*swing,0,0) end
   end
   for i,deadline in pairs(s.flash) do
    if now>deadline then s.lights[i].Material=Enum.Material.SmoothPlastic s.flash[i]=nil end
   end
   bus:FireClient(p,s.data,nearby(s,r),#s.clones,s.rec and 15-(now-s.rec.start) or 0,now<(s.untilTime or 0) and s.note or "")
  end
 end
end)
