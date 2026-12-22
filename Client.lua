local player=game:GetService("Players").LocalPlayer
local bus=game:GetService("ReplicatedStorage"):WaitForChild("Shift")
local gui=Instance.new("ScreenGui")
gui.Name="WorkWithYourself"
gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local rgb=Color3.fromRGB
local ink,blue,mint,white,amber=rgb(17,26,43),rgb(85,208,255),rgb(97,247,173),rgb(240,246,255),rgb(255,180,73)
local function box(parent,x,y,w,h,bg,fg,txt,cmd)
 local a=Instance.new(cmd and "TextButton" or "TextLabel")
 a.Position=UDim2.fromScale(x,y)
 a.Size=UDim2.fromScale(w,h)
 a.BackgroundColor3=bg
 a.TextColor3=fg
 a.Text=txt
 a.TextScaled=true
 a.Font=Enum.Font.GothamBold
 a.BorderSizePixel=0
 local cap=Instance.new("UITextSizeConstraint",a)
 cap.MaxTextSize=16
 cap.MinTextSize=8
 local pad=Instance.new("UIPadding",a)
 pad.PaddingLeft=UDim.new(0,6)
 pad.PaddingRight=UDim.new(0,6)
 pad.PaddingTop=UDim.new(0,4)
 pad.PaddingBottom=UDim.new(0,4)
 Instance.new("UICorner",a).CornerRadius=UDim.new(0,9)
 if cmd then a.Activated:Connect(function() bus:FireServer(cmd) end) end
 a.Parent=parent
 return a
end
local function panel(y,anchor,w,h,maxWidth,maxHeight)
 local f=Instance.new("Frame")
 f.BackgroundTransparency=1
 f.AnchorPoint=Vector2.new(.5,anchor)
 f.Position=UDim2.fromScale(.5,y)
 f.Size=UDim2.fromScale(w,h)
 local lim=Instance.new("UISizeConstraint",f)
 lim.MaxSize=Vector2.new(maxWidth,maxHeight)
 f.Parent=gui
 return f
end
local top=panel(.015,0,.96,.28,620,118)
local stats=box(top,0,0,1,.29,ink,white,"WORK WITH YOURSELF")
local tip=box(top,0,.32,1,.3,ink,mint,"Иди к шахте слева")
local price=box(top,0,.65,.33,.35,ink,amber,"","price")
local slots=box(top,.34,.65,.32,.35,ink,blue,"","slot")
local undo=box(top,.67,.65,.33,.35,ink,white,"","undo")
local bottom=panel(.966,1,.51,.28,330,128)
local use=box(bottom,0,0,1,.44,mint,ink,"","use")
local finish=box(bottom,0,.5,1,.48,blue,ink,"","finish")
local touch=game:GetService("UserInputService").TouchEnabled
local verbs={"Добыть руду","Плавить руду","Сделать деталь","Продать"}
local function update(d,i,n,time,note)
 stats.Text=string.format("$%d    |    Руда %d    Металл %d    Детали %d    |    Клоны %d/%d",d.cash,d.ore,d.metal,d.gear,n,d.slots)
 price.Text=d.level<5 and ("Цена +$10 · $"..d.level*50) or "Цена MAX"
 slots.Text=d.slots<10 and "+1 клон · $80" or "Клоны MAX"
 undo.Visible=time>0 or n>0
 undo.Text=time>0 and "Отменить запись" or "Удалить №"..n
 use.Visible=i>0
 if i>0 then use.Text=(touch and "" or "[E]  ")..verbs[i]..(i==4 and " +$"..d.level*10 or "") end
 finish.Visible=time>0
 finish.Text=string.format("%sКлон сейчас · %.1f с",touch and "" or "[R] ",time)
 local hint="1  Встань на оранжевую площадку и добудь руду"
 if d.sold>0 then hint="Продано "..d.sold.."  •  Цена детали $"..d.level*10 .."  •  Цель 50 продаж"
 elseif d.gear>0 then hint="4  Отнеси деталь на зелёную площадку"
 elseif d.metal>0 then hint="3  Сделай деталь на голубом прессе"
 elseif d.ore>0 then hint="2  Переплавь руду у красной печи" end
 if d.sold>=50 then hint="План выполнен! Продано "..d.sold.." деталей" end
 if time>0 then hint="Повторяй действие или иди дальше • запись до 15 с"
 elseif n==d.slots and d.sold==0 then hint="Все клоны заняты • работай вручную или освободи место" end
 tip.Text=note~="" and note or hint
end
bus.OnClientEvent:Connect(update)
game:GetService("UserInputService").InputBegan:Connect(function(input,handled)
 if handled then return end
 if input.KeyCode==Enum.KeyCode.E then bus:FireServer("use")
 elseif input.KeyCode==Enum.KeyCode.R then bus:FireServer("finish") end
end)
