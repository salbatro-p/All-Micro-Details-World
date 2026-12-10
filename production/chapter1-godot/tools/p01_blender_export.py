"""Run with Blender --background --python tools/p01_blender_export.py -- --out PRIVATE_STAGING.
Original text meshes remain Git source; GLBs are staged locally, never uploaded automatically.
"""
import argparse, hashlib, json, math, re, sys
from pathlib import Path
import bpy
ROOT=Path(__file__).resolve().parents[1]
RULES=json.loads((ROOT/'art/p01/standard.json').read_text(encoding='utf-8'))
def sha(path): return hashlib.sha256(path.read_bytes()).hexdigest()
def material(name):
    old=bpy.data.materials.get(name)
    if old: return old
    mat=bpy.data.materials.new(name); mat.use_nodes=True
    nodes=mat.node_tree.nodes; links=mat.node_tree.links
    bsdf=nodes.get('Principled BSDF')
    # Read exact canonical texture resources; never invent a map.
    source=(ROOT/'art/p02/materials'/f'{name}.tres').read_text()
    paths=re.findall(r'path="res://([^"]+\.png)"',source)
    if len(paths)!=3: raise ValueError(f'{name}: expected albedo, normal, ORM')
    textures=[]
    for i, path in enumerate(paths):
        tex=nodes.new('ShaderNodeTexImage')
        tex.image=bpy.data.images.load(str(ROOT/path),check_existing=True)
        tex.image.colorspace_settings.name='sRGB' if i==0 else 'Non-Color'
        textures.append(tex)
    links.new(textures[0].outputs['Color'],bsdf.inputs['Base Color'])
    normal=nodes.new('ShaderNodeNormalMap')
    links.new(textures[1].outputs['Color'],normal.inputs['Color'])
    links.new(normal.outputs['Normal'],bsdf.inputs['Normal'])
    separate=nodes.new('ShaderNodeSeparateColor')
    links.new(textures[2].outputs['Color'],separate.inputs['Color'])
    links.new(separate.outputs['Green'],bsdf.inputs['Roughness'])
    links.new(separate.outputs['Blue'],bsdf.inputs['Metallic'])
    # glTF exporter recognizes this named node group for occlusion.
    group=bpy.data.node_groups.get('glTF Material Output') or bpy.data.node_groups.new('glTF Material Output','ShaderNodeTree')
    if not any(item.name=='Occlusion' for item in group.interface.items_tree):
        group.interface.new_socket(name='Occlusion',in_out='INPUT',socket_type='NodeSocketFloat')
    output=nodes.new('ShaderNodeGroup'); output.node_tree=group
    links.new(separate.outputs['Red'],output.inputs['Occlusion'])
    return mat
def source_part(part):
    # Explicit coordinate conversion Godot (x,y,z) -> Blender (x,-z,y).
    v=[]; uv=[]; normals=[]; faces=[]; face_uv=[]; face_normals=[]
    for line in (ROOT/part['path']).read_text().splitlines():
        a=line.split()
        if not a: continue
        if a[0]=='v':
            x,y,z=map(float,a[1:]); v.append((x,-z,y))
        elif a[0]=='vt': uv.append(tuple(map(float,a[1:])))
        elif a[0]=='vn':
            x,y,z=map(float,a[1:]); normals.append((x,-z,y))
        elif a[0]=='f':
            corners=[tuple(int(i)-1 for i in x.split('/')) for x in a[1:]]
            faces.append(tuple(c[0] for c in corners))
            face_uv.append(tuple(c[1] for c in corners))
            face_normals.append(tuple(c[2] for c in corners))
    mesh=bpy.data.meshes.new(part['part']); mesh.from_pydata(v,[],faces); mesh.update()
    if len(mesh.polygons)!=part['triangles']: raise ValueError('triangle mismatch')
    obj=bpy.data.objects.new(part['part'],mesh); bpy.context.collection.objects.link(obj)
    layer=mesh.uv_layers.new(name='UVMap')
    loop_normals=[(0,0,1)]*len(mesh.loops)
    for polygon in mesh.polygons:
        polygon.use_smooth=True
        for corner,loop in enumerate(polygon.loop_indices):
            layer.data[loop].uv=uv[face_uv[polygon.index][corner]]
            loop_normals[loop]=normals[face_normals[polygon.index][corner]]
    mesh.normals_split_custom_set(loop_normals)
    mesh.materials.append(material(part['material']))
def main():
    parser=argparse.ArgumentParser()
    parser.add_argument('--out',required=True,type=Path)
    args=parser.parse_args(sys.argv[sys.argv.index('--')+1:] if '--' in sys.argv else [])
    out=args.out.resolve()
    if out==ROOT or ROOT in out.parents: raise ValueError('Choose private staging outside the Godot repository')
    out.mkdir(parents=True,exist_ok=True)
    report=[]
    for asset in RULES['references']:
        for lod in range(3):
            bpy.ops.object.select_all(action='SELECT'); bpy.ops.object.delete(use_global=False)
            if asset['provider']=='p02':
                bpy.ops.import_scene.gltf(filepath=str(ROOT/asset['lods'][lod]['path']))
            else:
                for part in asset['parts']:
                    if part['lod']==lod: source_part(part)
            for obj in bpy.context.scene.objects:
                if obj.type=='MESH' and any(not math.isfinite(float(c)) for vert in obj.data.vertices for c in vert.co):
                    raise ValueError('Non-finite mesh')
            path=out/f"{asset['id']}_lod{lod}.glb"
            if path.exists(): raise FileExistsError(path)
            bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_yup=True,export_normals=True,export_texcoords=True,export_tangents=True)
            report.append({'id':asset['id'],'lod':lod,'file':path.name,'bytes':path.stat().st_size,'sha256':sha(path),'status':'candidate_unreviewed'})
    (out/'export_manifest.json').write_text(json.dumps(report,indent=2))
if __name__=='__main__':main()
