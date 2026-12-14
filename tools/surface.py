"""Small indexed loft and glTF writer for the original ZERO SIGNAL models.
Run from the root with Python 3 and NumPy. Units are metres, +Y up, -Z forward.
"""
from math import sin, cos, pi, tau
from pathlib import Path
import numpy as np
import struct
import json

def norm(v):
    return v / max(np.linalg.norm(v),1e-10)

def signed(v,k):
    return np.sign(v)*abs(v)**k

def matrix(rx=0,ry=0,rz=0):
    cx,sx,cy,sy,cz,sz = cos(rx),sin(rx),cos(ry),sin(ry),cos(rz),sin(rz)
    return np.array([[cy,0,sy],[0,1,0],[-sy,0,cy]]) @ np.array([[cz,-sz,0],[sz,cz,0],[0,0,1]]) @ np.array([[1,0,0],[0,cx,-sx],[0,sx,cx]])

class Mesh:
    def __init__(self):
        self.bones = {}
        self.parts = {}
        self.active = None
        self.group('Body')
        self.pivot = np.zeros(3)
        self.mat = matrix()

    def group(self,name):
        self.batch = self.parts.setdefault(name, [[],[],[],[],[]])

    def bone(self,name,parent,pos):
        self.bones[name]=(parent,np.array(pos))
        self.active=name

    def transform(self,pos=(0,0,0),rot=(0,0,0)):
        self.pivot=np.array(pos)
        self.mat=matrix(*rot)

    def mesh(self,verts,faces,col,bone=None):
        v,f,c,j,w=self.batch
        pts=np.array(verts) @ self.mat.T + self.pivot
        f.extend(np.array(faces)+len(v))
        v.extend(pts)
        rgb=np.array(list(bytes.fromhex(col)))/255.0
        # The toon shaders use a hand-authored sRGB palette as vertex data.
        c.extend([rgb]*len(pts))
        if self.bones:
            ids=list(self.bones)
            for x,y,z in pts:
                link=bone or self.active
                if callable(link): link=link(x,y,z)
                if isinstance(link,tuple):
                    a,b,t=link
                    j.append([ids.index(a),ids.index(b),0,0])
                    w.append([1-t,t,0,0])
                else:
                    j.append([ids.index(link),0,0,0])
                    w.append([1,0,0,0])

    def rings(self,rings,col,bone=None,cap=True):
        n=len(rings[0])
        verts=[p for r in rings for p in r]
        faces=[]
        for i in range(len(rings)-1):
            for k in range(n):
                a=i*n+k
                b=i*n+(k+1)%n
                faces.extend([(a,b,b+n),(a,b+n,a+n)])
        if cap:
            for r,flip in [(rings[0],True),(rings[-1],False)]:
                start=len(verts)
                verts.extend(r[::-1] if flip else r)
                for k in range(1,n-1): faces.append((start,start+k,start+k+1))
        self.mesh(verts,faces,col,bone)

    def loft(self,profiles,col,n=16,k=1,bone=None,rot=(0,0,0),center=(0,0,0),warp=None):
        rows=[]
        m=matrix(*rot)
        for y,rx,rz,*offs in profiles:
            ox,oz=offs or [0,0]
            row=[]
            for a in range(n):
                angle=tau*(a+0.5)/n
                x=ox+rx*signed(sin(angle),k)
                z=oz+rz*signed(cos(angle),k)
                p=warp(x,y,z,angle) if warp else [x,y,z]
                row.append(m @ p + center)
            rows.append(row)
        self.rings(rows,col,bone)

    def oval(self,pos,dims,col,rot=(0,0,0),k=1,n=14,h=8,bone=None,warp=None):
        x,y,z=dims
        rings=[]
        for i in range(h+1):
            a=pi*(i/h-.5)*.995
            u=cos(a)**k
            rings.append([signed(sin(a),k)*y*.5,x*.5*u,z*.5*u])
        self.loft(rings,col,n,k,bone,rot,pos,warp)

    def bevel(self,pos,dims,r,col,rot=(0,0,0),bone=None,res=3):
        x,y,z=np.array(dims)*.5
        r=min(x*.98,y*.98,z*.98,r)
        m=matrix(*rot)
        rows=[]
        for v in [-pi*.5,-pi*.27,0,0,pi*.27,pi*.5]:
            side=-1 if len(rows)<3 else 1
            row=[]
            for i in range(4):
                t=pi*.5*i
                for a in range(res+1):
                    theta=t+pi*.5*a/res
                    dx=(x-r)*np.sign(sin(t+pi*.25)) + sin(theta)*r*max(.015,cos(v))
                    dz=(z-r)*np.sign(cos(t+pi*.25)) + cos(theta)*r*max(.015,cos(v))
                    row.append(m @ [dx,side*(y-r)+sin(v)*r,dz]+pos)
            rows.append(row)
        self.rings(rows,col,bone)

    def path(self,pts,widths,col,n=8,bone=None,ref=(0,0,1)):
        pts=np.array(pts)
        rows=[]
        for i,p in enumerate(pts):
            t=norm(pts[min(i+1,len(pts)-1)]-pts[max(i-1,0)])
            if abs(np.dot(t,ref))>.99: ref=(1,0,0)
            side=norm(np.cross(t,ref))
            ref=norm(np.cross(side,t))
            w=widths[i] if isinstance(widths,list) else widths
            a,b=w if isinstance(w,tuple) else (w,w)
            rows.append([p+sin(tau*j/n)*a*side+cos(tau*j/n)*b*ref for j in range(n)])
        self.rings(rows,col,bone)

    def save(self,name):
        buf=bytearray()
        nodes=[]
        gltf=dict(asset=dict(version='2.0',generator='ZERO SIGNAL loft tools'),scene=0,
                  scenes=[dict(nodes=[])],nodes=nodes,meshes=[],accessors=[],bufferViews=[])
        def accessor(data,kind,ctype=5126):
            arr=np.array(data,dtype={5126:'<f4',5125:'<u4',5123:'<u2'}[ctype])
            while len(buf)%4: buf.append(0)
            acc=dict(bufferView=len(gltf['bufferViews']),componentType=ctype,count=len(arr),type=kind)
            if kind=='VEC3':
                acc.update(min=arr.min(axis=0).tolist(),max=arr.max(axis=0).tolist())
            gltf['bufferViews'].append(dict(buffer=0,byteOffset=len(buf),byteLength=arr.nbytes))
            buf.extend(arr.tobytes())
            gltf['accessors'].append(acc)
            return len(gltf['accessors'])-1
        roots=gltf['scenes'][0]['nodes']
        if self.bones:
            inv=[]
            for b,(parent,pos) in self.bones.items():
                rel=pos.copy()
                if parent:
                    rel=pos-self.bones[parent][1]
                    nodes[list(self.bones).index(parent)].setdefault('children',[]).append(len(nodes))
                else: roots.append(len(nodes))
                nodes.append(dict(name=b,translation=rel.tolist()))
                m=np.eye(4)
                m[3,:3]=-pos
                inv.append(m.flatten())
            gltf['skins']=[dict(joints=list(range(len(nodes))),inverseBindMatrices=accessor(inv,'MAT4'))]
        for group,(v,f,c,j,w) in self.parts.items():
            if not f: continue
            v=np.array(v)
            f=np.array(f)
            fn=np.cross(v[f[:,1]]-v[f[:,0]],v[f[:,2]]-v[f[:,0]])
            fn/=np.maximum(1e-12,np.linalg.norm(fn,axis=1)[:,None])
            normals=np.zeros_like(v)
            for i in range(3): np.add.at(normals,f[:,i],fn)
            normals/=np.maximum(1e-12,np.linalg.norm(normals,axis=1)[:,None])
            attrs=dict(POSITION=accessor(v,'VEC3'),NORMAL=accessor(normals,'VEC3'),COLOR_0=accessor(c,'VEC3'))
            if self.bones:
                attrs.update(JOINTS_0=accessor(j,'VEC4',5123),WEIGHTS_0=accessor(w,'VEC4'))
            mesh=dict(name=group,primitives=[dict(attributes=attrs,indices=accessor(f.flatten(),'SCALAR',5125))])
            node=dict(name=group,mesh=len(gltf['meshes']))
            if self.bones: node['skin']=0
            roots.append(len(nodes))
            nodes.append(node)
            gltf['meshes'].append(mesh)
            print(name,group,len(v),'vertices',len(f),'triangles')
        gltf['buffers']=[dict(byteLength=len(buf))]
        data=json.dumps(gltf,separators=(',',':')).encode()
        data+=b' '*(-len(data)%4)
        buf+=bytes(-len(buf)%4)
        body=struct.pack('<I4s',len(data),b'JSON')+data+struct.pack('<I4s',len(buf),b'BIN\0')+buf
        Path('tools/'+name+'.glb').write_bytes(struct.pack('<4sII',b'glTF',2,len(body)+12)+body)
