local F = {}
function F.new()
 return {ore=0,metal=0,gear=0,cash=0,sold=0,level=1,slots=4}
end
function F.act(s,i)
 local inputs={"","ore","metal","gear"}
 local outputs={"ore","metal","gear"}
 if not inputs[i] then return false end
 if i>1 and s[inputs[i]]<1 then return false end
 if i<4 and s[outputs[i]]>=50 then return false end
 if i>1 then s[inputs[i]]=s[inputs[i]]-1 end
 if i==4 then
  s.cash=s.cash+10*s.level
  s.sold=s.sold+1
 else
  s[outputs[i]]=s[outputs[i]]+1
 end
 return true
end
function F.buy(s,key)
 if key=="price" and s.level<5 and s.cash>=s.level*50 then
  s.cash=s.cash-s.level*50
  s.level=s.level+1
  return true
 elseif key=="slot" and s.slots<10 and s.cash>=80 then
  s.cash=s.cash-80
  s.slots=s.slots+1
  return true
 end
 return false
end
function F.replay(c,now,act)
 local t=now-c.start
 if t>=c.duration then
  while c.actions[c.next] do
   act(c.actions[c.next][2])
   c.next=c.next+1
  end
  c.start=c.start+math.floor(t/c.duration)*c.duration
  c.next=1
  t=now-c.start
 end
 while c.actions[c.next] and c.actions[c.next][1]<=t do
  act(c.actions[c.next][2])
  c.next=c.next+1
 end
 return t
end
return F
