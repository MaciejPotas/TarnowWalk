from pathlib import Path
import math,shutil

def stage(root,dry,preview):
    import footing_angles
    source=Path(__file__).parent
    if preview:
        import school_grade, grade_join
        baseline=source.parents[2]/'qa'/'streets'/'clearance'/'1798491982409310500'
        grade_join.derive(root,baseline,root/'v660'/'motion_join.json')
        school_grade.stage(root/'v660')
        for name in ['motion_bond.gdshader','motion_clean.gdshader','motion_castle.gd','motion_school.gd']:
            shutil.copyfile(source/name,root/'v660'/name)
        script=root/'v660/motion_foundations.gd'
        text=script.read_text(encoding="utf-8")
        marker='\t\t_doors(str(row[0]),ring)'
        assert marker in text
        if "motion_castle.gd" not in text:text=text.replace(marker,marker+'\n\t\tif row[0]=="DC4C":preload("res://v660/motion_castle.gd").new().build(d,shell,ring)')
        text=text.replace(marker,marker+'\n\t\tif row[0]=="E162":preload("res://v660/motion_school.gd").entries(self,ring)')
        text=text.replace('if length<1.6 or code=="DA17"', 'if code=="E162" and i in [6,7,8,9,10,11,22]:return\n\tif length<1.6 or code=="DA17"')
        script.write_text(text,encoding="utf-8")
    main=complex(-151.085,-113.642)
    axis=complex(.728,.685)
    def frame(x,z,h,u,v,k,fov):
        p,q=main+complex(x,z)*axis,main+complex(u,v)*axis
        return [p.real,h,p.imag,q.real,k,q.imag,fov]
    shots={'DC4C':[
        frame(-1.38,8.57,1.765,-1.2,0.,6.25,84),
        frame(-14.,9.2,1.56,-4.,0.,5.4,71),
        frame(12.64,5.7,2.95,1.5,-1.,5.56,65),
        frame(-5.4,6.43,1.62,-5.,.075,4.27,77),
        frame(-1.77,6.45,14.4,-3.562,-2.337,9.54,64)]}
    footing_angles.ANGLES={
        'E162':[(21,.099,4.51,0.,1.5,1.72,68),(21,.099,5.72,-1.62,1.56,1.84,59),
                (6,.535,4.7,0.,1.6,2.34,61),(6,.535,2.73,.15,.68,1.75,76),(6,.535,11.,.4,1.69,5.21,65)],
        'DC6E':[(1,.98,4.,-.8,1.58,1.89,68),(1,.87,8.,-3.,1.52,2.2,64),(1,.96,4.91,2.83,1.61,1.7,68),
                (1,.89,2.3,.22,.59,1.42,71),(1,.96,6.,-1.6,1.79,3.8,77)]}
    original=footing_angles.cameras
    def cameras(root):
        groups,rings=original(root)
        groups.update(shots)
        groups['DC6E']=[
            [-95.,3.12,-119.,-103.,4.51,-137.,58],
            [-95.,2.96,-125.31,-104.012,2.964,-136.748,61],
            [-101.,3.42,-132.3,-104.02,3.454,-136.74,63],
            [-125.43,3.55,-130.,-117.87,6.27,-139.61,81],
            [-128.43,3.61,-139.58,-117.87,6.1,-139.61,67]]
        return groups,rings
    footing_angles.cameras=cameras
    views=footing_angles.stage(root)
    # The existing third five-shot slot is retargeted to the school
    # courtyard. Its filenames must distinguish the actual subject.
    script=root/'v660/views.gd'
    text=script.read_text(encoding="utf-8").replace('var key="views/"+r[0]+"-"','var key="views/"+("E162-Court" if r[0]=="DC6E" else r[0])+"-"')
    script.write_text(text,encoding="utf-8")
    if dry:
        script=root/'v660/views.gd'
        text=script.read_text(encoding="utf-8")
        marker=' c.make_current()'
        text=text.replace(marker,marker+"""
 var a660=qa.hub.a
 var weather=a660.city.settings.values
 weather.time=1
 weather.season=0
 weather.weather=0
 a660.quick_dusk=false
 a660.seasonal(weather)
 a660.update_light(.1,weather,c,true)
 await qa.tick(9)""")
        script.write_text(text,encoding="utf-8")
    return views
