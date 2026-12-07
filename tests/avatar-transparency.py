"""Verify real alpha and retained light-colored subjects in the 42-avatar atlas."""
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[1]
im=Image.open(root/'assets/avatars/shane-sheet-v3.png')
assert im.mode=='RGBA' and im.size==(1122,1402)
for i,cy in enumerate([151,335,518,702,886,1071,1259]):
 for j,cx in enumerate([128,302,475,648,820,994]):
  pixels=list(im.crop((cx-79,cy-79,cx+79,cy+79)).getdata())
  edge=[p[3] for n,p in enumerate(pixels) if n//158<10 or n//158>=148 or n%158<10 or n%158>=148]
  assert sum(edge)/len(edge)<1,('background remains',i,j)
  assert sum(p[3]>200 for p in pixels)>500,('subject removed',i,j)
  if (i,j) in [(1,0),(1,2),(5,3),(5,4)]:
   assert sum(min(p[:3])>210 and p[3]>200 for p in pixels)>100,('white subject lost',i,j)
print('PASS all 42 avatars: transparent margins, opaque subjects, panda/rabbit/dove/lamb white parts retained')
