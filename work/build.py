from menu_cards import menu_atlas
from mirror import reflection_field
from compose_pck import *
from hashlib import sha256
from twilight import cloud_bytes
from bake import bake, micro_surface, powder_surface
import sys, re
ROOT=Path(__file__).parent
def build(src,out):
 if src.resolve()==out.resolve():raise ValueError("Choose a separate output file")
 assert sha256(src.read_bytes()).hexdigest()=='7b8563c0eb741ed2bfe3d202faaae79166a33752e17026f1852f7813c9c55d29'
 b,e,items=read_index(src)
 old=items.copy()
 del items['citylife/atmosphere.gd.remap']
 version=re.search(r'^const BUILD_ID="([0-9A-Za-z.\-]+)"$',(ROOT/'study.gd').read_text(),re.M)[1]
 new={'citylife/atmosphere.gd':(ROOT/'atmosphere.gd').read_bytes(),
      'override.cfg':f'[application]\nconfig/version="{version}"\n'.encode()}
 for key in ["chalk","snow","flakes","sash","interior","carpaint","mist","sobieski_stone","facade","coach","glazing","residential","wet","limestone"]:new["citylife/"+key+".gdshader"]=(ROOT/(key+".gdshader")).read_bytes()
 # The close-up snow materials receive real shadows on the square.
 new["citylife/snow_local.gdshader"]=new["citylife/snow.gdshader"].replace(b", shadows_disabled",b"")
 for key in ["photo_survey.gd","photo_walk.gd","photo_benchmark.gd"]:
  new["k63/"+key]=(ROOT/"tests"/key).read_bytes()
 new['k63/menu_cards.dat']=menu_atlas()
 new.update(bake(ROOT.parent/'dump'))
 new['k63/square_view.rgba']=reflection_field(ROOT.parent/'dump')
 new["k63/micro.rgba"]=micro_surface()
 new["k63/powder.rgba"]=powder_surface()
 new["k63/dusk.rgba"]=cloud_bytes()
 new["k63/street.gd"]=(ROOT/"street.gd").read_bytes()
 new["k63/model_detail.gd"]=(ROOT/"model_detail.gd").read_bytes()
 new["k63/tracks.gd"]=(ROOT/"tracks.gd").read_bytes()
 for key in ['targowa.gd','chalk.gd','batorego.gd','katedralna.gd','benches.gd','walowa_shop.gd','install.gd','clip.gd','lamplight.gd','sobieski.gd','square_snow.gd','ledge_snow.gd','plaza.gd','arch.gd','cafe_tables.gd','study.gd','sobieski_detail.gd','stonework.gd','coach.gd','banks.gd','minification.gd','recorder.gd','backdrop.gd','portals.gd','windows.gd','layout.bin','layout.json','signs.dat']:new['k63/'+key]=(ROOT/key).read_bytes()
 with open(src,'rb') as f,open(out,'wb') as g:
  copy_bytes(f,g,e)
  for k,v in new.items():items[k]=write_resource(g,b,v)
  write_index(g,items)
 assert read_index(out)[2]==items
 with open(out,'rb') as g:
  for k,v in new.items():assert read_resource(g,b,items[k])==v
 print(len(old.keys()-new.keys()-{'override.cfg','citylife/atmosphere.gd.remap'}),'unchanged resources',sha256(out.read_bytes()).hexdigest())
if __name__=='__main__':build(*map(Path,sys.argv[1:]))
