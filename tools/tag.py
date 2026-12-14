"""Model Kai's illuminated courier tag in Blender. Dimensions in metres, front at +Y."""
from pathlib import Path
from math import pi, sin, cos
import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
pieces = []

def plate(points, depth, thickness, color, radius=.0009):
    vertices = [(x, y, z) for y in (depth, depth+thickness) for x,z in points]
    n = len(points)
    faces = [list(range(n)), list(reversed(range(n, 2*n)))]
    for i in range(n):
        j = (i+1)%n
        faces.append([i, i+n, j+n, j])
    mesh = bpy.data.meshes.new("Enamel")
    mesh.from_pydata(vertices, [], faces)
    obj = bpy.data.objects.new("Tag",mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    bevel = obj.modifiers.new("Machined edge","BEVEL")
    bevel.width = radius
    bevel.segments = 2
    bpy.ops.object.modifier_apply(modifier=bevel.name)
    attrib = mesh.color_attributes.new(name="Color", type="FLOAT_COLOR",domain="POINT")
    rgba = [v/255. for v in bytes.fromhex(color)]+[1.]
    for vertex in attrib.data:
        vertex.color = rgba
    pieces.append(obj)

def disk(r,y,d,color):
    plate([(r*cos(i*pi/8),r*sin(i*pi/8)) for i in range(16)], y,d,color)
disk(.046,0,.009,"101526")
disk(.042,.008,.004,"8398af")
disk(.038,.011,.003,"233550")
disk(.029,.013,.003,"65f4eb")
disk(.021,.015,.003,"101526")
plate([(-.031,-.032),(-.019,-.032),(.031,.032),(.019,.032)],.018,.003,"ffb225")
for s in [-1,1]:
    x = s*.034
    plate([(x-.002,-.006),(x+.002,-.006),(x+.002,.006),(x-.002,.006)],.014,.002,"ffb225")
for obj in pieces:
    obj.select_set(True)
bpy.ops.object.join()
bpy.context.object.name = "CourierTag"
bpy.ops.export_scene.gltf(filepath=str(Path(__file__).with_suffix(".glb")),
                          export_format='GLB', export_vertex_color='ACTIVE',
                          export_materials='NONE', export_cameras=False, export_lights=False)
