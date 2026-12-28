# E92C. Keep the reconstructed street front, replace just the two old pixel-letter inscriptions.
def frame92():
 return np.array([-146.82,0,140.4]),axes(-9.37,-20.13)
def strip92(v,col,idx):
 B,M=frame92()
 p=((v-B)@M.T)[idx];a=p.min(1);b=p.max(1)
 cc=np.round(col[idx[:,0],:3]*255).astype('u1').copy().view('V3').ravel()
 mask=(a[:,0]>7.1)&(b[:,0]<14.5)&(a[:,2]>.45)&(b[:,2]<.48)&(a[:,1]>-1.6)&(b[:,1]<-.63)&np.isin(cc,[np.void(bytes.fromhex(c)) for c in ('120e0b','0f0706')])
 assert mask.sum()==414
 return mask
def e92():
 global A,R
 A,R=frame92()
 sign(28,9.12,-1.163,2.218,.277,'dfd7c6',[('SIMAline','Sans-Bold',.5,.469,.824,'413126')],.476)
 sign(29,12.85,-1.243,2.211,.305,'d9cdb6',[('URSZULAŃSKA 3','Sans-Bold',.5,.47,.692,'463528')],.474)
 # Cover the second gap at the junction between original pavements.
 def pt(x,z,h=0):return (x,-4.581+.0354*z-.102*(x-24.954)+h,z)
 l,r=24.925,27.18
 a,b=-.15,1.98
 solid('UrszulanskaNorth',[np.array(pt(x,z,h))@R+A for x in (l,r) for z in (a,b) for h in (0,-.275)])
 quad(pt(l,b),pt(r,b),pt(r,a),pt(l,a),'8e877e')
 quad(pt(l,b,-.217),pt(r,b,-.217),pt(r,b),pt(l,b),'928671')
 quad(pt(l,a),pt(r,a),pt(r,a,-.217),pt(l,a,-.217),'95897c')
 for k in range(10):
  for t in range(10):
   x=l+k*(r-l)/10;X=x+(r-l)/10-.004;z=a+t*(b-a)/10;Z=z+(b-a)/10-.004
   quad(pt(x,Z,.003),pt(X,Z,.003),pt(X,z,.003),pt(x,z,.003),'ad6d60' if t==9 else ['b7ae9f','b8afa0','b3aa9a','b7ad9e'][(k*7+t*t+3*t*k)%4])
 flush('E92C_Connection')
 # Continue the paving to the K14 annex. Height of the existing grade sampled at one metre intervals.
 for j in range(41):
  x=26.87+j*.221;X=x+.216
  def stone(u,t):
   z=-1.24+t*((1.93-max(0.,u-30)*.074)+1.24)
   return u,-4.767-.0161*(u-27.24)+.0342*z,z
  for k in range(15):
   a=k/15;b=a+.0652
   quad(stone(x,b),stone(X,b),stone(X,a),stone(x,a),'a97268' if k==14 else ['b6ada0','b3ad9f','b9b1a3','b7afa2'][(k*j+3*k+3*j)%4])
 flush('E92C_Walk')
