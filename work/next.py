def frame(k):
 x,z,dx,dz={18:(-215.84,131.37,-17.16,9.9),20:(-233,141.27,-14.22,8.48),21:(-247.22,149.75,-.71,3.28),22:(-277.32,166.97,-15.82,9.39)}[k]
 return np.array([x,0,z]),axes(dx,dz),math.hypot(dx,dz)
def bounds(k,v,idx):
 B,M,L=frame(k);p=((v-B)@M.T)[idx];a=p.min(1);b=p.max(1)
 return (a[:,0]>-.003)&(b[:,0]<L+.003)&(a[:,2]>-.01)&(b[:,2]<1.81),a,b
def palette(col,idx):
 cc=np.round(col[idx[:,0],:3]*255).astype('u1').copy().view('V3').ravel()
 return lambda *h:np.isin(cc,[np.void(bytes.fromhex(c)) for c in h])
def remove22(n,i,v,idx,col):
 wall,a,b=bounds(22,v,idx)
 mask=wall&palette(col,idx)('0e0a06','090503','ded5c1','ffe4b2','ebd7b2')&(a[:,2]>.57)&(b[:,1]<-2.4)
 assert mask.sum()==1134,mask.sum()
 change(n,i,v,idx,mask)
def extend(n,i,v,idx,col,mask):
 wall,a,b=bounds(18,v,idx);color=palette(col,idx)
 rgb=None
 if '/render' in n:
  rm=wall&color('080f09','ffebcd','4d0c08','4a0a08','d5c09d')
  assert rm.sum()==642
  mask|=rm
  rgb=col.copy();rgb[idx[wall&color('0e0b09')&(a[:,1]>-2.1)].ravel(),:3]=[.119,.148,.096]
 if '/oak' in n:
  rm=wall&(color('20120a','070909')&(a[:,0]>15.67)&(b[:,1]<-3.18)|color('901603','d7cdb6'))
  assert rm.sum()==132
  mask|=rm
 if '/lime' in n:
  rgb=col.copy()
  for c,h in [('96835c','97ae8b'),('a79b65','bdc7b1'),('3b2f1e','706c5c')]:
   selected=wall&color(c);ids=np.unique(idx[selected])
   assert len(ids) and not np.isin(idx[~selected],ids).any()
   rgb[ids,:3]=(np.array(list(bytes.fromhex(h)))/255.)**2.2
 wall,a,b=bounds(20,v,idx)
 for mat,colors,count in [('oak',['cbc1b0'],432),('rooms',['ffffff'],12),('lime',['af9870','2e2721'],40),('render',['c9ba98','625548','5e513d'],438)]:
  if '/'+mat in n:
   rm=wall&(a[:,2]>.033)&(b[:,2]<.51)&(b[:,1]<-2.27)&color(*colors)
   assert rm.sum()==count,(n,rm.sum())
   mask|=rm
 change(n,i,v,idx,mask,color_data=rgb)
def plaque(row,x,y,z,w,h,base,s,ink,accent=None):
 top=256*row;ratio=w/h
 H=min(240,round(960/ratio));W=round(H*ratio)
 art=Image.new('RGB',(W,H),'#'+base);d=ImageDraw.Draw(art)
 for n in range(int(H*.78),1,-1):
  f=ImageFont.truetype('/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf',n)
  if d.textlength(s,font=f)<W*.93:break
 bb=d.textbbox((0,0),s,font=f);X=(W-bb[2]-bb[0])/2;Y=(H-bb[3]-bb[1])/2
 d.text((X,Y),s,fill='#'+ink,font=f)
 if accent:d.text((X+d.textlength('Szafa ',font=f),Y),'butów',fill='#'+accent,font=f)
 draw.rectangle([1536,top,2047,top+255],fill='#'+base)
 atlas.paste(art.resize((494,244),Image.Resampling.LANCZOS),(1545,top+6))
 l=x-w*.5;r=x+w*.5;U=1545/2048;V=2039/2048;t=(top+6)/8192;b=(top+250)/8192
 quad((l,y,z),(r,y,z),(r,y+h,z),(l,y+h,z),'ffffff','board',[(U,b),(V,b),(V,t),(U,t)])
def nextfront():
 global A,R
 A,R,L=frame(18)
 plaque(0,3.08,-2.815,.601,2.573,.551,'272727','Orange','f36d23')
 plaque(1,10.998,-2.826,.601,7.886,.495,'97ae8b','ŁĄCKI BANK SPÓŁDZIELCZY','252d25')
 x=17.425;g=-6.339
 box(x,g,.027,3.176,3.153,.019,'24313a','glass')
 for k in range(3):
  X=x+(k-1)*1.034
  box(X,g+.14,.042,.918,2.218,.014,['344248','293039','3d494c'][k],'glass')
  box(X,g+2.495,.042,.918,.58,.014,'394b55','glass')
  box(X,g+.12,.057,.899,.206,.014,'414b4a')
 for k in [-1.5,-.5,.5,1.5]:box(x+k*1.034,g,.128,.071,3.131,.103,'858c87','metal')
 for b in [.026,2.378,3.082]:box(x,g+b,.151,3.162,.078,.115,'737c7c','metal')
 box(x,g,.103,.057,2.389,.083,'898e85','metal')
 for k in range(30):
  def uv(i):return (x-1.225+2.45*i/30,-3.19+.566*math.sin(math.pi*i/30),.218)
  a,b=uv(k),uv(k+1)
  tri([(x,-3.253,.218),b,a],'314c79')
  beam(*a[:2],*b[:2],.239,.034,.057,'617798')
 plaque(2,x,-3.168,.252,1.681,.27,'314c79','SOLARIUM','f0f3f5')
 for h in np.arange(-5.886,-2.837,.333):
  for l,r in [(.041,.35),(4.408,4.479),(6.201,6.402),(8.075,8.29),(12.536,12.719),(15.142,15.46),(19.39,19.51)]:
   box((l+r)*.5,h,.347,r-l,.02,.026,'788968')
 for i,x in enumerate([1.13,2.39,3.645,9.08,10.416,11.74]):
  bank=i>2
  box(x,-5.846,.064,.992,1.96,.011,'3a4849' if bank else '393c3a','glass')
  if i in (0,2,4):
   box(x,-5.423,.089,.709,1.139,.021,'d6d3bf' if bank else '302d29')
   box(x,-4.602,.102,.626,.213,.015,'52725b' if bank else 'd46c34')
   for k in range(4):box(x,-5.208+.113*k,.104,.483 if k else .25,.022,.018,'727466' if bank else 'cfc4b4')
 flush('K18_Services')
 A,R,L=frame(20)
 def level(x):return -6.515-.02524*x
 slots=[(x,w,level(x)+(.045 if i==0 else .312),-3.011) for i,(x,w) in enumerate([(1.44,1.42),(4.594,1.21),(6.53,1.21),(10.013,1.21),(11.955,1.21),(15.117,1.42)])]
 stucco14(L,slots,-8.372,-2.278,'ddd5bf')
 for a,b in [(0,.72),(2.16,L)]:
  quad((a,-8.372,.366),(b,-8.372,.366),(b,level(b)+.266,.366),(a,level(a)+.266,.366),'684b44')
  beam(a,level(a)+.265,b,level(b)+.265,.383,.059,.058,'86675b')
 for y in np.arange(-6.14,-2.57,.35):
  k=0
  for x,w,base,top in slots+[(L,0,0,0)]:
   if w and y>top+.132:continue
   end=x-.5*w
   box((end+k)/2,y,.353,end-k,.021,.022,'ae9e85')
   k=x+.5*w
 for i,(x,w,y,t) in enumerate(slots):
  c='75523b' if not i else '454441'
  box(x,y,.088,w,t-y,.076,'263139','glass')
  for s in (-1,1):
   box(x+s*(w*.5-.041),y,.223,.082,t-y,.174,c)
   box(x+s*(w*.5+.054),y-.052,.389,.107,t-y+.124,.146,'ece4ce')
   for k in range(8):box(x+s*(w*.5+.084),-5.937+.35*k,.414,.167,.305,.107,'e5dcc9')
  box(x,t,.417,w+.313,.119,.279,'ede5d3')
  for b in [y,t-.757,t-.087]:box(x,b,.215,w,.087,.139,c)
  box(x,y-.07,.455,w+.222,.113,.424,'a69c89')
  if not i:
   box(x,y+.059,.149,w-.152,t-y-.805,.095,'543725')
   box(x,t-.731,.187,.055,.644,.095,c)
   for s in [-1,1]:
    X=x+s*.296
    for b,h in [(.174,.613),(.911,1.621)]:
     box(X,y+b,.163,.502,h,.054,'94694a')
     box(X,y+b+.041,.175,.427,h-.082,.041,'68442c')
     box(X,y+b+.088,.19,.351,h-.176,.052,'785237')
    box(X-s*.213,y+.993,.266,.041,.242,.085,'b58d50','metal')
   box(x,y+.054,.215,.062,t-.773-y,.104,'966e51')
   plaque(3,2.664,y+2.146,.398,.417,.344,'243952','20','f6f7ee')
  else:
   box(x,y+.07,.196,w-.137,.236,.123,'514f49')
   box(x,y+.314,.108,w-.184,1.838,.023,['324045','3a4447','303e42'][i%3],'glass')
   for r in range(2):
    b=y+.34+r*.556
    box(x,b,.126,w-.201,.034,.038,'987d5f')
    for s in [-1,1]:
     X=x+s*.226
     h=.094+.063*((i+r+(s==1))%3)
     box(X,b+.035,.124,.367,h,.035,'b5a792' if r else '726659')
     box(X,b+.036+h,.138,.326,.032,.044,'2b2321')
     quad((X-.156,b+h+.068,.14),(X+.154,b+h+.068,.14),(X+.142,b+h+.204,.14),(X-.151,b+h+.11,.14),'956f51' if s>0 else 'dfc99e')
   if i in (1,3,5):plaque(4+i,x,t-.582,.138,1.285 if i==5 else 1.097,.325,'efeee6','Szafa butów','292422','a72727')
 flush('K20_Retail')
 A,R,L=frame(21)
 mid=L*.5
 def block(label,x1,x2,z1,z2,y1,y2):
  solid('K20_'+label,[A+np.array((x,y,z))@R for x in (x1,x2) for z,h in [(z1,y1),(z2,y2)] for y in (-7.23,h)])
 block('Steps',mid-1.024,mid+1.024,.66,1.85,-6.326,-6.973)
 block('Landing',mid-1.024,mid+1.024,.0,.66,-6.326,-6.326)
 for side in (-1,1):
  X=mid+side*1.022
  block('Rail'+str(side),X-.037,X+.037,.3,1.557,-5.43,-5.972)
  X=mid+side*1.364
  box(X,-7.07,.633,.642,.69,.34,'8d7e71')
  box(X,-6.381,.671,.65,.056,.374,'b3a293')
  for j in [-1,0,1]:box(X+j*.233,-6.326,.624,.029,.937,.038,'473f37','metal')
  box(X,-5.421,.633,.639,.049,.062,'483d35','metal')
  block('Wing'+str(side),X-.3,X+.3,.319,.647,-5.391,-5.391)
 flush('K20_Corner')
 A,R,L=frame(22)
 for j,(x,y,w,h,base,s,ink) in enumerate([
 (3.69,-3.058,7.23,.616,'467134','PASMANTERIA  Pętelka','f8eed5'),
 (14.63,-2.948,7.18,.511,'d7b683','TELEFONY KOMÓRKOWE','39271f'),
 (14.59,-3.374,5.87,.393,'efe4d5','SKUP - SPRZEDAŻ - ZAMIANA','292221'),
 (14.52,-4.513,1.86,.445,'882628','GSM Zone','ffede4'),
 (17.64,-4.462,1.014,.422,'872626','GRY','ffede4'),
 (7.42,-5.516,1.516,.352,'eee4db','Gabinet kosmetyczny','743e48'),
 (14.54,-5.617,1.35,.344,'423d34','MARGO','eee9d9'),
 (14.54,-5.885,1.35,.258,'eee9d9','SALON FRYZJERSKI','433d39')]):
  z=.617 if j<5 else .493
  box(x,y,z,w,h,z-.332,base)
  plaque(10+j,x,y+.002,z+.007,w-.008,h-.005,base,s,ink)
 flush('K22_Signs')
