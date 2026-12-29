"""Town plan calibrated to shared OSM junctions. Preserve earlier route evidence."""
import json,csv
from pathlib import Path
src=Path(__file__).parent
plan='https://tarnow.pl/content/download/211134/file/1_starowka_statut.pdf'
bridge='https://www.tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Sciezka-nad-Watokiem-z-nowa-nawierzchnia'
def update(roads):
    roads.update({
      '255866954':['Eliasza Goldhammera','residential',[[290.684,-285.874],[302.895,-344.859],[308.526,-372.366],[313.317,-395.638],[315.621,-407.627]],'asphalt'],
      '255879307':['','footway',[[287.815,-286.542],[290.684,-285.874]],'paving_stones'],
      '926389941':['','footway',[[316.713,-395.383],[309.458,-362.097],[300.157,-311.426],[296.429,-288.872],[314.893,-286.928],[357.429,-284.967],[389.743,-284.279],[392.474,-284.763],[399.455,-285.982],[404.264,-285.921],[405.432,-285.908],[457.853,-283.753]],''],
      '212696581':['Ludwika Waryńskiego','residential',[[399.454,-281.18],[362.001,-281.397],[290.684,-285.874]],'asphalt'],
      'P11':['Kupiecka','service',[[354.77,-221.3],[355.65,-229.36],[357.41,-241.56],[359.81,-258.99],[362.001,-281.397]],'asphalt'],
      'P12':['Ludwika Waryńskiego','residential',[[456.2,-280.24],[428.04,-280.79],[399.454,-281.18]],'asphalt'],
      'P1':['Szeroka','unclassified',[[419.39,-124.501],[422.48,-102.3],[425.8,-80.2],[428.05,-63.7],[430.26,-45.9],[432.4,-21.975]],'asphalt'],
      'P2':['Franciszkańska','unclassified',[[374.881,-5.151],[383.42,3.8],[393.54,14.23],[401.21,21.5],[410.6,34.34],[418.72,44.0],[425.53,48.56],[433.1,49.12],[443.02,50.48],[480.61,38.94],[508.16,29.3],[525.04,24.14],[526.88,2.1],[525.27,-39.42]],'asphalt'],
      'P3':['Przesmyk','unclassified',[[443.02,50.48],[443.75,83.0],[437.39,106.34],[441.56,133.0],[446.24,160.8]],'paving_stones'],
      'P4':['','pedestrian',[[392,-32],[395.5,-29],[399.4,-17.2],[401.2,-12.84]],''],
      'P5':['Bernardyńska','residential',[[432.4,-21.975],[445.91,-18.96],[455.35,-21.45],[501.45,-37.4],[525.27,-39.42]],'asphalt'],
      'P6':['Lwowska','tertiary',[[419.39,-124.501],[433.04,-125.31],[457.82,-129.77],[506.64,-140.6],[529.9,-146.77],[550.12,-153.22],[580.87,-160.45],[616.68,-168.87],[652.91,-177.38],[689.51,-185.98]],'asphalt'],
      'P7':['Szewska','residential',[[446.09,183.65],[438.28,217.51],[419.82,252.38],[415.5,283.1],[414.52,312.71]],'asphalt'],
      'P8':['Kładka nad Wątokiem','footway',[[446.24,160.8],[446.17,171.04],[446.09,183.65]],'paving_stones'],
      'P9':['Bulwary nad Wątokiem','footway',[[446.24,160.8],[453.5,160.93],[458.,160.9],[466.5,160.31],[472.,159.17],[482.6,154.02],[490.,149.67],[510.4,135.22],[530.7,125.19],[550.,120.64],[572.,119.54],[602.,122.45],[616.8,127.8]],'paving_stones'],
      'P10':['Bulwary nad Wątokiem','footway',[[446.24,160.8],[435.2,161.8],[424.9,164.45],[404.6,165.43],[387.54,168.68],[367.3,174.78],[340.9,184.84],[310.8,195.88],[284.8,202.49],[267.,204.13]],'paving_stones']
    })
    points=roads['539253496'][2]
    if [374.881,-5.151] not in points:
        j=points.index([382.409,-7.341])
        points.insert(j,[374.881,-5.151])
if __name__=='__main__':
    path=src/'v660/ways.json'
    roads=json.loads(path.read_bytes())
    update(roads)
    path.write_text(json.dumps(roads,ensure_ascii=False,separators=(',',':')),encoding='utf-8')
    f=src/'docs/v660/street_inventory.csv'
    rows={r['id']:r for r in csv.DictReader(f.open(encoding='utf-8-sig'))}
    for key,(name,kind,p,surface) in roads.items():
        row=rows.setdefault(key,dict.fromkeys(next(iter(rows.values())).keys(),''))
        if not key.startswith('P') and key not in ('539253496','212696581','255866954','255879307','926389941'):continue
        row.update(id=key,street=name,type=kind,surface=surface,path_xz=json.dumps(p),reference='https://mapa.targeo.pl/kupiecka-4--ul/tarnow-33-100/ulica' if key in ['P11','P12'] else bridge if key in ['P8','P9','P10'] else plan if key.startswith('P') else 'https://www.openstreetmap.org/way/'+key,validation='NOT VERIFIED')
    with f.open('w',encoding='utf-8-sig',newline='') as fp:
        w=csv.DictWriter(fp,fieldnames=next(iter(rows.values())).keys());w.writeheader();w.writerows(rows.values())
    print(len(roads),'sections')
