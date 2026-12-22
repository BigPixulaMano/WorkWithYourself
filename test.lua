assert(loadfile("Client.lua"))
assert(loadfile("Server.lua"))
local F=dofile("Factory.lua")
local s=F.new()
assert(not F.act(s,4) and not F.buy(s,"slot"))
local bots={}
for i=1,4 do bots[i]={start=0,duration=15,next=1,actions={{0,i},{7,i},{14.99,i}}} end
for tick=0,2999 do
 for _,b in ipairs(bots) do F.replay(b,tick*.1,function(i) assert(F.act(s,i)) end) end
end
assert(s.sold==59 and s.cash==590)
for _,b in ipairs(bots) do F.replay(b,300,function(i) assert(F.act(s,i)) end) end
assert(s.sold==61 and s.cash==610)
for i=1,4 do assert(F.buy(s,"price")) end
assert(not F.buy(s,"price") and s.cash==110)
assert(F.buy(s,"slot") and s.slots==5 and s.cash==30)
for i=1,50 do assert(F.act(s,1)) end
assert(not F.act(s,1))
for i=2,4 do assert(F.act(s,i)) end
assert(s.cash==80)
print("Passed: syntax, replay, warehouse, sales, upgrades")
