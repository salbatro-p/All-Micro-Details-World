"""Create an offline preview atlas from the canonical shared PBR maps.
Requires Pillow. It does not rewrite existing tiled UVs or publish files.
"""
import argparse,json,re
from pathlib import Path
from PIL import Image
ROOT=Path(__file__).resolve().parents[1]
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--out',required=True,type=Path)
    p.add_argument('--tile',type=int,default=512,choices=[256,512,1024])
    a=p.parse_args(); out=a.out.resolve()
    if out==ROOT or ROOT in out.parents:raise ValueError('Private staging outside repository required')
    out.mkdir(parents=True,exist_ok=True)
    names=['bark','limestone','iron','canvas','fern','weathered_oak']
    edge=8; step=a.tile+2*edge
    channels=[Image.new('RGB',(3*step,2*step),c) for c in [(0,0,0),(128,128,255),(255,255,0)]]
    mapping={}
    for i,name in enumerate(names):
        paths=re.findall(r'path="res://([^"]+\.png)"',(ROOT/'art/p02/materials'/f'{name}.tres').read_text())
        if len(paths)!=3:raise ValueError(name)
        x=(i%3)*step+edge;y=(i//3)*step+edge
        for target,path in zip(channels,paths):
            im=Image.open(ROOT/path).convert('RGB').resize((a.tile,a.tile),Image.Resampling.LANCZOS)
            target.paste(im,(x,y))
            # Extend edge texels including corners: atlas-safe padding.
            target.paste(im.crop((0,0,1,a.tile)).resize((edge,a.tile)),(x-edge,y))
            target.paste(im.crop((a.tile-1,0,a.tile,a.tile)).resize((edge,a.tile)),(x+a.tile,y))
            band=target.crop((x-edge,y,x+a.tile+edge,y+1)).resize((step,edge))
            target.paste(band,(x-edge,y-edge))
            band=target.crop((x-edge,y+a.tile-1,x+a.tile+edge,y+a.tile)).resize((step,edge))
            target.paste(band,(x-edge,y+a.tile))
        mapping[name]={'uv_offset':[x/(3*step),1-(y+a.tile)/(2*step)],'uv_scale':[a.tile/(3*step),a.tile/(2*step)],'padding_px':edge}
    for name,im in zip(['albedo','normal','orm'],channels):
        path=out/f'p01_preview_{name}.png'
        if path.exists():raise FileExistsError(path)
        im.save(path)
    (out/'atlas_mapping.json').write_text(json.dumps(mapping,indent=2))
if __name__=='__main__':main()
