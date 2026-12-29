"""Read the same world transforms as the MultiMesh upload in a QA copy.

Headless get_instance_transform() may return identity after upload. The
instrumentation observes the original transforms immediately on submission.
It never changes the batch data or placement.
"""
def install(path):
    text=path.read_text(encoding="utf-8")
    before='   mm.set_instance_transform(i,b[1][i])'
    assert text.count(before)==1
    text=text.replace('func flush():\n','''func flush():
 if not has_meta("qa_facade_boxes"):set_meta("qa_facade_boxes",[])
 var ft:Array=get_meta("qa_facade_boxes")
''')
    text=text.replace(before,before+'''
   var tf:Transform3D=global_transform*b[1][i]
   var ay:=tf.basis.y
   if absf(ay.y)>.098:
    var ax:=tf.basis.x
    var az:=tf.basis.z
    if maxf(ax.length(),az.length())>.22 and minf(ax.length(),az.length())>.051:
     var o:=tf.origin
     var mat:Material=b[0]
     var tone:String=mat.albedo_color.to_html(false) if mat is StandardMaterial3D else str(mat.resource_name)
     ft.append([o.x,o.y,o.z,ax.x,ax.y,ax.z,ay.x,ay.y,ay.z,az.x,az.y,az.z,tone,b[2][i].to_html(false)])''')
    path.write_text(text,encoding="utf-8")