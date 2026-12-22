import xml.etree.ElementTree as E,math,itertools,pathlib,zipfile
P=pathlib.Path
doc=E.Element('roblox',version='4')
for name in ['null','nil']:E.SubElement(doc,'External').text=name
cnt=itertools.count(1)
def prop(node,typ,name,val):
 x=E.SubElement(node.find('Properties'),typ,name=name)
 if isinstance(val,dict):
  for k,v in val.items(): E.SubElement(x,k).text=str(v)
 else:x.text=str(val)
def item(parent,cls,name=None,src=None):
 n=E.SubElement(parent,'Item',{'class':cls,'referent':'RBX'+str(next(cnt))})
 E.SubElement(n,'Properties')
 prop(n,'string','Name',name or cls)
 if src:prop(n,'ProtectedString','Source',P(src+'.lua').read_text())
 return n
w=item(doc,'Workspace')
preview=item(w,'Model','WorkshopPreview')
for line in open("parts"):
 x,y,z,a,b,c,r,g,bl,mat,rx,ry,rz=map(float,line.split())
 n=item(preview,"Part","Workshop")
 prop(n,"bool","Anchored","true")
 prop(n,"Vector3","size",dict(X=a,Y=b,Z=c))
 prop(n,"Color3uint8","Color3uint8",int(0xff000000+r*65536+g*256+bl))
 prop(n,"token","Material",int(mat))
 A,B,D=map(math.radians,[rx,ry,rz])
 s,t,u=map(math.sin,[A,B,D]);h,j,k=map(math.cos,[A,B,D])
 rows=[[j*k+t*s*u,t*s*k-j*u,t*h],[h*u,h*k,-s],[j*s*u-t*k,j*s*k+t*u,j*h]]
 prop(n,"CoordinateFrame","CFrame",dict(X=x,Y=y,Z=z,**{f'R{i}{l}':rows[i][l] for i in range(3) for l in range(3)}))
item(doc,'ReplicatedStorage')
server=item(item(doc,'ServerScriptService'),'Script','ShiftServer','Server')
item(server,'ModuleScript','Factory','Factory')
screen=item(item(doc,'StarterGui'),'ScreenGui','ShiftBootstrap')
prop(screen,'bool','ResetOnSpawn','false')
item(screen,'LocalScript','ShiftClient','Client')
light=item(doc,'Lighting')
prop(light,'float','Brightness',2)
prop(light,'string','TimeOfDay','14:00:00')
prop(light,'bool','GlobalShadows','true')
E.indent(doc)
file='WorkWithYourself.rbxlx'
E.ElementTree(doc).write(file,encoding='utf-8')
root=E.parse(file)
assert len(root.findall('.//ProtectedString'))==3
assert len(root.findall('.//Item[@class="Part"]'))>100
for typ,src in [('Script','Server'),('ModuleScript','Factory'),('LocalScript','Client')]:
 assert root.find(f'.//Item[@class="{typ}"]/Properties/ProtectedString').text==P(src+'.lua').read_text()
print(P(file).stat().st_size)
