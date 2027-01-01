"""Bake the title from the included OFL Fredoka font.

Run with Python 3, fonttools 4.61 and shapely 2.1 followed by inscription.gd.
Only the resulting sculpture is used by the game. World units equal pixels at
the nominal 780 x 404 display size. Positive Y is up, positive Z faces you.
"""
import json
from pathlib import Path
import math
from fontTools.ttLib import TTFont
from fontTools.pens.basePen import BasePen
import shapely as geo
from shapely import affinity as xf

ROOT = Path(__file__).resolve().parents[2]
FONT = TTFont(ROOT / "assets/fonts/Fredoka.ttf")
GLYPHS = FONT.getGlyphSet(location={"wght":700, "wdth":94})
UPM = FONT["head"].unitsPerEm
OUT = ROOT / "build" / "lettering.json"


class Outline(BasePen):
    """Sample the quadratic curves at a resolution of ~0.1 logical pixel."""
    def __init__(self):
        super().__init__(GLYPHS)
        self.loops=[]
        self.loop=[]

    def _moveTo(self, p):
        self.loop = [p]

    def _lineTo(self, p):
        self.loop.append(p)

    def _qCurveToOne(self, control, p):
        start = self.loop[-1]
        n = max(3, round(.7*math.sqrt(math.dist(start,p))))
        for j in range(1,n+1):
            t = j/n
            self.loop.append(tuple(a*(1-t)**2+2*b*t*(1-t)+c*t*t for a,b,c in zip(start,control,p)))

    def _closePath(self):
        self.loops.append(geo.Polygon(self.loop))

    def shape(self, ch):
        GLYPHS[FONT.getBestCmap()[ord(ch)]].draw(self)
        shape = geo.symmetric_difference_all(self.loops).buffer(0)
        x,y,u,v = shape.bounds
        return xf.translate(shape,-(x+u)/2,-(y+v)/2)


def arrange(title, height, center, tilt, arc, spacing, widths, twists):
    letters=[]
    length=0
    for ch,warp,angle in zip(title,widths,twists,strict=True):
        shape=Outline().shape(ch)
        factor=height/(shape.bounds[3]-shape.bounds[1])
        shape=xf.scale(shape,factor*warp,factor,origin=(0,0))
        shape=xf.rotate(shape,angle,origin=(0,0))
        start,_,end,_=shape.bounds
        letters.append(xf.translate(shape,length-start,0))
        length+=end-start+spacing
    line=[]
    for shape in letters:
        mid=(shape.bounds[0]+shape.bounds[2]-length+spacing)*.5
        ratio=mid/length*2
        y=center[1]+mid*tilt-arc*ratio*ratio
        line.append(xf.translate(shape,center[0]-(length-spacing)*.5,y))
    print(title,round(length-spacing,2),len(line),[round(x,2) for x in geo.union_all(line).bounds])
    return geo.union_all(line).simplify(.17)


def mix(a,b,t):
    return [int(a[i:i+2],16)/255*(1-t)+int(b[i:i+2],16)/255*t for i in (0,2,4)]


class Mesh:
    def __init__(self):
        self.vertices=[]
        self.indices=[]
        self.pool={}

    def vertex(self,x,y,z,n,color,emit,shine):
        key=tuple(round(float(a),4) for a in (x,y,z,*n,*color,emit,shine))
        if key not in self.pool:
            self.pool[key]=len(self.pool)
            self.vertices.extend(key)
        self.indices.append(self.pool[key])

    def disk(self,shape,z,color,emit=.5,shine=.08):
        for piece in geo.get_parts(geo.constrained_delaunay_triangles(shape)):
            coords=list(piece.exterior.coords)[:3]
            if piece.exterior.is_ccw:
                coords.reverse()
            for x,y in coords:
                rgb=color(x,y) if callable(color) else mix(color,color,0)
                self.vertex(x,y,z,(0,0,1),rgb,emit,shine)

    def radius(self,shape,z,r,depth,hue,lum=.04):
        for part in geo.get_parts(geo.orient_polygons(shape)):
            for ring in [part.exterior,*part.interiors]:
                points=list(ring.coords)[:-1]
                n=len(points)
                normals=[]
                for j,p in enumerate(points):
                    before=points[j-1]
                    after=points[(j+1)%n]
                    t=math.atan2(after[1]-before[1],after[0]-before[0])
                    normals.append((math.sin(t),-math.cos(t)))
                def v(j,angle,drop):
                    x,y=points[j]
                    dx,dy=normals[j]
                    dr=math.sin(angle)
                    dz=math.cos(angle)
                    tint=hue(x,y) if callable(hue) else mix(hue,hue,0)
                    self.vertex(x+dx*r*dr,y+dy*r*dr,z-(1-dz)*r-drop,
                                (dx*dr,dy*dr,dz),tint,lum,.29)
                steps=[(0,0),(.68,0),(1.2,0),(1.5708,0),(1.5708,depth)]
                for j in range(n):
                    for low,high in zip(steps,steps[1:]):
                        v(j-1,*low)
                        v(j,*low)
                        v(j,*high)
                        v(j-1,*low)
                        v(j,*high)
                        v(j-1,*high)

    def data(self):
        return [self.vertices,self.indices]


def build():
    art={}
    words=[
        ("SUPER",70,(-28,101),4,6,[1.03,1.03,1.08,1.07,1.01],[7,2,0,0,-6],"fff464","ffae16","d55d08"),
        ("CHOCHODILE",83,(0,5),10,5.75,[.96,.97,.98,.98,.99,.97,.93,1,.95,1],[4,2,0,2,0,-2,-1,-1,-1,-5],"ff8a45","ff2e2f","b31b3e"),
        ("BROS",81,(-4,-105),2,7,[1,.98,1,1.05],[4,-3,1,-6],"8ff9fb","079df5","19469f")
    ]
    shapes=[]
    for title,height,center,arc,spacing,widths,twists,top,bottom,side in words:
        line=arrange(title,height,center,.072,arc,spacing,widths,twists)
        shapes.append(line)
        mesh=Mesh()
        def gradient(x,y):
            q=(y-center[1]-.072*(x-center[0]))/height
            amount=max(0,min(1,.34+q-.26*abs(math.sin(x*.019))+.16*math.cos(x*.023)))
            return mix(bottom,top,amount)
        # Multiple separate stripes give the silhouette a short cast shadow.
        bottom_edge=xf.translate(line,0,-5.7)
        mesh.disk(bottom_edge,7,side,.21)
        mesh.radius(bottom_edge,7,1.7,7,side)
        front=line.buffer(-1.6,quad_segs=3).simplify(.16)
        mesh.disk(front,15,gradient,.57,.07)
        mesh.radius(front,15,2.0,12,gradient,.15)
        art[title]=mesh.data()
    stencil=geo.union_all([shape.buffer(9.8,quad_segs=4) for shape in shapes])
    stencil=stencil.union(xf.translate(stencil,0,-6)).buffer(9).buffer(-9).simplify(.33)
    stencil=geo.union_all([geo.Polygon(p.exterior) for p in geo.get_parts(stencil)])
    trim=Mesh()
    for path,z,r,depth,c in [
        (xf.translate(stencil.buffer(6),0,-9),-12,3,14,"11143a"),
        (stencil.buffer(4.5),-5,3.8,9,"172453"),
        (stencil,1,1.7,7,"fff5d5")
    ]:
        path=path.simplify(.28)
        trim.disk(path,z,c,.81)
        trim.radius(path,z,r,depth,c,.48)
    art["backing"]=trim.data()
    OUT.parent.mkdir(exist_ok=True)
    (OUT.parent/".gdignore").touch()
    OUT.write_text(json.dumps(art,separators=(',',':')))


if __name__=="__main__":
    build()
