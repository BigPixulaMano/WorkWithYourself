local f=io.open('Server.lua')
local source=f:read("*a")
local code=source:match("local V,C,RGB.-local function root")
local env=setmetatable({
 Vector3={new=function(...) return {...} end}, CFrame={},Color3={fromRGB=function(...)return {...}end},
 Enum={Material={Neon=288,Slate=800}}
},{__index=_G})
code=code:match("^(.-)local function part")..[[
local function part(m,p,s,c,mat)
 local b={p=p,s=s,c=c,mat=mat or 272}
 table.insert(m,b)
 return b
end
local function sign() end
]]..code:match("(local function build.-)local function root").."return build"
local build=assert(load(code,"builder","t",env))()
local m={}
local v=setmetatable({0,10,0},{__add=function(a,b) return {b[1],10+b[2],b[3]} end})
build({origin=v,model=m,points={},lights={}})
for _,b in ipairs(m) do
 print(table.concat(b.p," "),table.concat(b.s," "),table.concat(b.c," "),b.mat,table.concat(b.Orientation or {0,0,0}," "))
end
