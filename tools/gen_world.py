#!/usr/bin/env python3
"""EvoGen test world generator: 200x150 cells, writes tile_map_data into scenes/main.tscn."""
import random, math, struct, base64, collections
from PIL import Image, ImageDraw
import os as _o
_root=_o.path.join(_o.path.dirname(_o.path.abspath(__file__)),'..')
_os_path_tiles=_o.path.join(_root,'tilesets','evogen_test_tiles.png')
_os_path_preview=_o.path.join(_root,'tools','world_preview.png')

W, H = 200, 150          # interior incl. border: cells x -1..198, y -1..148
OX, OY = -1, -1
SEED = 7
rng = random.Random(SEED)

# ---- tiles (atlas coords in a 4x4 sheet of 16px) ----
T = dict(
    grass=(0,0), flowers=(1,0), path=(2,0), sand=(3,0),
    wood_floor=(0,1), stone_floor=(1,1), cave_floor=(2,1), bridge=(3,1),
    water=(0,2), tree=(1,2), rock=(2,2), brick=(3,2),
    wood_wall=(0,3), border=(1,3), crops=(2,3), campfire=(3,3),
)
SOLID = {'water','tree','rock','brick','wood_wall','border','campfire'}
COLORS = dict(
    grass=(88,140,74), flowers=(98,150,80), path=(150,118,78), sand=(214,196,140),
    wood_floor=(170,120,70), stone_floor=(150,150,150), cave_floor=(70,62,58), bridge=(130,90,50),
    water=(52,104,170), tree=(34,82,40), rock=(100,96,92), brick=(130,60,50),
    wood_wall=(96,62,34), border=(30,30,34), crops=(186,170,70), campfire=(220,110,40),
)

g = [['grass']*W for _ in range(H)]
def inb(x,y): return 0<=x<W and 0<=y<H
def put(x,y,t):
    if inb(x,y): g[y][x]=t

# ---- smooth value noise ----
def make_noise(scale, seed):
    r = random.Random(seed); grid = {}
    def v(ix,iy):
        if (ix,iy) not in grid: grid[(ix,iy)] = r.random()
        return grid[(ix,iy)]
    def n(x,y):
        fx, fy = x/scale, y/scale; ix, iy = math.floor(fx), math.floor(fy)
        tx, ty = fx-ix, fy-iy; sx, sy = tx*tx*(3-2*tx), ty*ty*(3-2*ty)
        a = v(ix,iy)+(v(ix+1,iy)-v(ix,iy))*sx
        b = v(ix,iy+1)+(v(ix+1,iy+1)-v(ix,iy+1))*sx
        return a+(b-a)*sy
    return lambda x,y: 0.6*n(x,y)+0.4*make_inner(n,x,y)
def make_inner(n,x,y): return n(x*2.1+50,y*2.1+50)
forest_n = make_noise(18, SEED+1)
flower_n = make_noise(6, SEED+2)

SPAWN = (1,6)   # local cell (world cell); grid index = cell - O
def gi(cx,cy): return cx-OX, cy-OY

# ---- regions ----
# Lake (center-east)
LAKE = (120, 70, 17, 12)
for y in range(H):
    for x in range(W):
        dx=(x-LAKE[0])/LAKE[2]; dy=(y-LAKE[1])/LAKE[3]
        d = dx*dx+dy*dy + (flower_n(x,y)-0.5)*0.5
        if d<1: g[y][x]='water'
        elif d<1.6: g[y][x]='sand'

# Mountains (south-east corner)
for y in range(H):
    for x in range(W):
        m = (x-150)/45 + (y-95)/45 + (forest_n(x+300,y+300)-0.5)*0.8
        if m>0.55 and x>120 and y>85: g[y][x]='rock'

# Forest (north + west strip)
for y in range(H):
    for x in range(W):
        if g[y][x]!='grass': continue
        f = forest_n(x,y)
        region = (y<45 and x>40) or (x<35 and y>60)
        if region and f>0.48 and rng.random()<0.7: g[y][x]='tree'
        elif f>0.7 and rng.random()<0.35: g[y][x]='tree'
        elif flower_n(x,y)>0.72: g[y][x]='flowers'

# Desert (south-west)
for y in range(H):
    for x in range(W):
        if x<70 and y>110 and g[y][x] in ('grass','flowers','tree') and forest_n(x+90,y+90)>0.3:
            g[y][x]='sand'
for _ in range(60):
    x,y=rng.randint(2,68),rng.randint(112,H-3)
    if g[y][x]=='sand': g[y][x]='rock'

# River from north edge into lake, and from lake out to east edge
def river(points, width):
    for (x0,y0),(x1,y1) in zip(points,points[1:]):
        steps=int(max(abs(x1-x0),abs(y1-y0)))*2+1
        for i in range(steps+1):
            t=i/steps; x=x0+(x1-x0)*t; y=y0+(y1-y0)*t
            for dy in range(-width,width+1):
                for dx in range(-width,width+1):
                    if dx*dx+dy*dy<=width*width: put(int(x+dx),int(y+dy),'water')
river([(95,0),(98,20),(104,40),(112,58)],2)
river([(136,72),(160,66),(182,74),(W-1,70)],2)

# ---- roads ----
def road(a,b,width=1,tile='path'):
    x,y=a; pts=[]
    while (x,y)!=b:
        if x!=b[0] and (y==b[1] or rng.random()<0.6): x+=1 if b[0]>x else -1
        else: y+=1 if b[1]>y else -1
        pts.append((x,y))
    for (x,y) in pts:
        for dy in range(-width,width+1):
            for dx in range(-width,width+1):
                if not inb(x+dx,y+dy): continue
                t=g[y+dy][x+dx]
                if t=='water': g[y+dy][x+dx]='bridge'
                elif t in ('tree','rock','grass','flowers','sand'): g[y+dy][x+dx]=tile

# ---- builds ----
def clear(x0,y0,w,h,t='grass'):
    for y in range(y0,y0+h):
        for x in range(x0,x0+w): put(x,y,t)
def hut(x0,y0,w,h,door='s',wall='wood_wall',floor='wood_floor'):
    for y in range(y0,y0+h):
        for x in range(x0,x0+w):
            edge = x in (x0,x0+w-1) or y in (y0,y0+h-1)
            put(x,y,wall if edge else floor)
    mx,my=x0+w//2,y0+h//2
    if door=='s': put(mx,y0+h-1,floor); put(mx-1,y0+h-1,floor)
    if door=='n': put(mx,y0,floor); put(mx-1,y0,floor)
    if door=='e': put(x0+w-1,my,floor); put(x0+w-1,my-1,floor)
    if door=='w': put(x0,my,floor); put(x0,my-1,floor)

POI = {}
# Starting village around spawn (grid coords; spawn grid = (2,7))
sx,sy = gi(*SPAWN)
clear(0,0,38,30)
hut(6,2,7,6,'s'); hut(16,2,8,6,'s'); hut(27,3,7,7,'w')
hut(6,16,8,7,'n'); hut(18,18,6,6,'n')
for y in range(14,27):
    for x in range(27,36): put(x,y,'crops')
for y in range(14,27): put(26,y,'path')
put(14,12,'campfire')
for x in range(0,37): put(x,11,'path'); put(x,12 if g[12][x]!='campfire' else 12,'path' if g[12][x]!='campfire' else 'campfire')
POI['village']=(20,11)

# Ruins (north-west forest edge)
clear(48,22,22,16)
rx,ry=50,24
for x in range(rx,rx+18):
    if rng.random()<0.75: put(x,ry,'brick')
    if rng.random()<0.75: put(x,ry+11,'brick')
for y in range(ry,ry+12):
    if rng.random()<0.75: put(rx,y,'brick')
    if rng.random()<0.75: put(rx+17,y,'brick')
for y in range(ry+1,ry+11):
    for x in range(rx+1,rx+17): put(x,y,'stone_floor' if rng.random()<0.8 else 'grass')
for _ in range(10): put(rng.randint(rx+2,rx+15),rng.randint(ry+2,ry+9),'brick')
put(rx+8,ry+11,'stone_floor'); put(rx+9,ry+11,'stone_floor'); put(rx+8,ry+10,'stone_floor'); put(rx+9,ry+10,'stone_floor')
POI['ruins']=(rx+9,ry+13)

# Keep (north-east), walls + courtyard + towers
kx,ky=150,12
clear(kx-3,ky-3,34,30)
for y in range(ky,ky+24):
    for x in range(kx,kx+28):
        edge = x in (kx,kx+1,kx+26,kx+27) or y in (ky,ky+1,ky+22,ky+23)
        put(x,y,'brick' if edge else 'stone_floor')
for x in range(kx+12,kx+16):
    put(x,ky+22,'stone_floor'); put(x,ky+23,'stone_floor')
hut(kx+8,ky+5,12,8,'s',wall='brick',floor='wood_floor')
POI['keep']=(kx+14,ky+26)

# Lakeside fishing village
for i,(hx,hy) in enumerate([(92,78),(100,84),(90,88)]):
    clear(hx-1,hy-1,9,8); hut(hx,hy,7,6,'n')
for x in range(108,112):
    for y in range(76,80): put(x,y,'bridge')  # dock
POI['fishing']=(98,76)

# Mountain caves: carve tunnels into the rock
def carve(x0,y0,steps):
    x,y=x0,y0
    for _ in range(steps):
        for dy in (-1,0,1,2):
            for dx in (-1,0,1):
                if inb(x+dx,y+dy) and 0<x+dx<W-1 and 0<y+dy<H-1: g[y+dy][x+dx]='cave_floor'
        x+=rng.choice((-1,0,1,1)); y+=rng.choice((-1,0,1,1))
        x=max(122,min(W-4,x)); y=max(88,min(H-5,y))
for _ in range(4): carve(rng.randint(130,180),rng.randint(95,140),180)
# cave chambers
for cx,cy in [(160,115),(178,135),(145,130)]:
    for y in range(cy-4,cy+5):
        for x in range(cx-6,cx+7):
            if (x-cx)**2/36+(y-cy)**2/16<1: put(x,y,'cave_floor')
POI['cave']=(128,96)
# tunnel from the cave road into the first chamber
road((128,96),(145,130),1,'cave_floor')

# Desert camp + oasis
clear(28,125,16,10,'sand')
for y in range(128,132):
    for x in range(30,34): put(x,y,'water')
for x,y in [(38,127),(40,131),(36,133)]: put(x,y,'campfire')
POI['desert']=(36,124)

# Forest campsite
clear(14,78,12,10); put(19,82,'campfire'); POI['forest_camp']=(19,77)

# Meadow standing stones
for a in range(8):
    x=int(75+9*math.cos(a*math.pi/4)); y=int(55+9*math.sin(a*math.pi/4)); put(x,y,'rock')
POI['stones']=(75,64)

# ---- connect everything with roads ----
hub=(60,60)
clear(hub[0]-3,hub[1]-3,7,7,'path')
for k in ['village','ruins','keep','fishing','cave','desert','forest_camp','stones']:
    road(hub,POI[k],1)
road(POI['keep'],(kx+14,ky+23),1,'stone_floor')

# keep spawn & surroundings clear
for y in range(sy-1,sy+4):
    for x in range(sx-1,sx+3):
        if 0<=x<W and 0<=y<H and g[y][x] in SOLID: g[y][x]='grass'

# ---- border ----
for x in range(W): g[0][x]='border'; g[H-1][x]='border'
for y in range(H): g[y][0]='border'; g[y][W-1]='border'

# ---- reachability (player ~1 cell wide, 2 cells tall) ----
def walk(x,y): return inb(x,y) and g[y][x] not in SOLID
def ok(x,y): return walk(x,y) and walk(x,y+1)
start=(sx,sy)
assert ok(*start), 'spawn blocked'
seen={start}; q=collections.deque([start])
while q:
    x,y=q.popleft()
    for dx,dy in ((1,0),(-1,0),(0,1),(0,-1)):
        n=(x+dx,y+dy)
        if n not in seen and ok(*n): seen.add(n); q.append(n)
walkable=sum(1 for y in range(H) for x in range(W) if ok(x,y))
unreached=[p for p in POI if POI[p] not in seen]
cave=[(x,y) for y in range(H) for x in range(W) if g[y][x]=='cave_floor' and ok(x,y)]
print('cave reachable %.0f%%'%(100*sum(c in seen for c in cave)/len(cave)))
print('reachable %d / %d walkable positions (%.1f%%); unreached POIs: %s'%(len(seen),walkable,100*len(seen)/walkable,unreached))

# ---- outputs ----
# tileset png 64x64
sheet=Image.new('RGBA',(64,64))
d=ImageDraw.Draw(sheet)
for name,(ax,ay) in T.items():
    c=COLORS[name]; x0,y0=ax*16,ay*16
    d.rectangle([x0,y0,x0+15,y0+15],fill=c+(255,))
    dk=tuple(max(0,v-28) for v in c)+(255,); lt=tuple(min(255,v+30) for v in c)+(255,)
    r2=random.Random(name)
    if name in ('grass','flowers','sand','path','cave_floor'):
        for _ in range(10): d.point((x0+r2.randint(1,14),y0+r2.randint(1,14)),fill=dk)
    if name=='flowers':
        for _ in range(4): d.point((x0+r2.randint(2,13),y0+r2.randint(2,13)),fill=(240,220,90,255))
    if name in ('wood_floor','bridge'):
        for yy in (3,7,11,15): d.line([x0,y0+yy,x0+15,y0+yy],fill=dk)
    if name in ('stone_floor','brick'):
        d.line([x0,y0+7,x0+15,y0+7],fill=dk); d.line([x0,y0+15,x0+15,y0+15],fill=dk)
        d.line([x0+7,y0,x0+7,y0+7],fill=dk); d.line([x0+3,y0+8,x0+3,y0+15],fill=dk); d.line([x0+11,y0+8,x0+11,y0+15],fill=dk)
    if name=='water':
        d.line([x0+2,y0+5,x0+7,y0+5],fill=lt); d.line([x0+8,y0+11,x0+13,y0+11],fill=lt)
    if name=='tree':
        d.ellipse([x0+1,y0+1,x0+14,y0+14],fill=(48,110,52,255)); d.ellipse([x0+4,y0+3,x0+9,y0+8],fill=(70,140,70,255))
    if name=='rock':
        d.polygon([(x0+2,y0+13),(x0+6,y0+3),(x0+12,y0+5),(x0+14,y0+13)],fill=(130,126,120,255))
    if name=='wood_wall':
        for xx in (3,7,11): d.line([x0+xx,y0,x0+xx,y0+15],fill=dk)
    if name=='crops':
        for xx in (2,6,10,14): d.line([x0+xx,y0+1,x0+xx,y0+14],fill=(120,150,50,255))
    if name=='campfire':
        d.rectangle([x0,y0,x0+15,y0+15],fill=(88,140,74,255)); d.ellipse([x0+3,y0+3,x0+12,y0+12],fill=(90,70,60,255)); d.polygon([(x0+5,y0+11),(x0+8,y0+3),(x0+11,y0+11)],fill=(250,160,40,255))
    if name=='border':
        d.rectangle([x0+1,y0+1,x0+14,y0+14],outline=(60,60,66,255))
sheet.save(_os_path_tiles)

# preview (4px per cell) with POI labels
pv=Image.new('RGB',(W*4,H*4))
pd=ImageDraw.Draw(pv)
for y in range(H):
    for x in range(W): pd.rectangle([x*4,y*4,x*4+3,y*4+3],fill=COLORS[g[y][x]])
pd.rectangle([sx*4-3,sy*4-3,sx*4+6,sy*4+6],outline=(255,0,0))
pv=pv.resize((W*5,H*5),Image.NEAREST)
pv.save(_os_path_preview)

# tile_map_data
b=struct.pack('<H',0); n=0
for y in range(H):
    for x in range(W):
        ax,ay=T[g[y][x]]
        b+=struct.pack('<hhHHHH',x+OX,y+OY,0,ax,ay,0); n+=1
data=base64.b64encode(b).decode()

poly='PackedVector2Array(-8, -8, 8, -8, 8, 8, -8, 8)'
atlas_lines=[]
for name,(ax,ay) in sorted(T.items(),key=lambda kv:(kv[1][1],kv[1][0])):
    atlas_lines.append('%d:%d/0 = 0'%(ax,ay))
    if name in SOLID: atlas_lines.append('%d:%d/0/physics_layer_0/polygon_0/points = %s'%(ax,ay,poly))
tscn='''[gd_scene format=4]

[ext_resource type="Texture2D" path="res://tilesets/evogen_test_tiles.png" id="1_tiles"]

[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_world"]
texture = ExtResource("1_tiles")
%s

[sub_resource type="TileSet" id="TileSet_world"]
physics_layer_0/collision_layer = 1
sources/0 = SubResource("TileSetAtlasSource_world")

[node name="TileMapLayer" type="TileMapLayer"]
texture_filter = 1
position = Vector2(0, -2)
scale = Vector2(3, 3)
tile_map_data = PackedByteArray("%s")
tile_set = SubResource("TileSet_world")
''' % ('\n'.join(atlas_lines), data)
import re as _re, os as _os
_main=_os.path.join(_os.path.dirname(_os.path.abspath(__file__)),'..','scenes','main.tscn')
_m=open(_main).read()
_m=_re.sub(r'^tile_map_data = .*$', lambda _: 'tile_map_data = PackedByteArray("%s")'%data, _m, count=1, flags=_re.M)
open(_main,'w').write(_m)
print('cells',n,'tscn bytes',len(tscn))
