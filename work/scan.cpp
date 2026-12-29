#include <algorithm>
#include <cmath>
using namespace std;
struct Vec {
 float x,y,z;
 Vec operator-(Vec b)const{return {x-b.x,y-b.y,z-b.z};}
 Vec operator+(Vec b)const{return {x+b.x,y+b.y,z+b.z};}
 Vec operator*(float s)const{return {x*s,y*s,z*s};}
 float dot(Vec b)const{return x*b.x+y*b.y+z*b.z;}
 Vec cross(Vec b)const{return {y*b.z-b.y*z,z*b.x-b.z*x,x*b.y-b.x*y};}
 Vec unit()const{return *this*(1.f/sqrtf(max(1.e-14f,dot(*this))));}
};
struct V{Vec p,c;float u,v;};
extern "C" void scan(int w,int h,Vec* img,float* z,int count,V* pts,int tw,int th,unsigned char* tex,float* cam){
 Vec from{cam[0],cam[1],cam[2]},target{cam[3],cam[4],cam[5]},f=(target-from).unit(),r=f.cross({0,1,0}).unit(),d=f.cross(r);
 float k=h*.5f/tanf(cam[6]*.008726646f);
 auto draw=[&](V a,V b,V c){
  auto project=[&](Vec p){p=p-from;float t=1.f/p.dot(f);return Vec{w*.5f+p.dot(r)*t*k,h*.5f+p.dot(d)*t*k,t};};
  Vec p=project(a.p),q=project(b.p),s=project(c.p);
  int x1=max(0,(int)ceil(min({p.x,q.x,s.x}))),x2=min(w-1,(int)floor(max({p.x,q.x,s.x})));
  int y1=max(0,(int)ceil(min({p.y,q.y,s.y}))),y2=min(h-1,(int)floor(max({p.y,q.y,s.y})));
  if(x2<x1||y2<y1)return;
  Vec n=(b.p-a.p).cross(c.p-a.p).unit();if(n.dot(a.p-from)>0)n=n*(-1);
  float l=.77f+.21f*max(0.f,n.dot({-.82f,.47f,-.322f}))+.1f*n.y;
  Vec e=q-p,g=s-p;float det=e.x*g.y-e.y*g.x;if(fabs(det)<1e-6)return;
  for(int y=y1;y<=y2;y++)for(int x=x1;x<=x2;x++){
    float u=((x-p.x)*g.y-(y-p.y)*g.x)/det,v=(e.x*(y-p.y)-e.y*(x-p.x))/det,t=1-u-v;
    if(min({u,v,t})<-.00001f)continue;
    int i=y*w+x;t*=p.z;u*=q.z;v*=s.z;float iz=t+u+v;if(iz<=z[i])continue;
    z[i]=iz;Vec col=(a.c*t+b.c*u+c.c*v)*(l/iz);
    if(tw){
     float tx=(a.u*t+b.u*u+c.u*v)/iz,ty=(a.v*t+b.v*u+c.v*v)/iz;
     int j=(int((ty-floor(ty))*th)%th*tw+int((tx-floor(tx))*tw)%tw)*3;
     col={col.x*tex[j]/255,col.y*tex[j+1]/255,col.z*tex[j+2]/255};
    }
    img[i]=col;
  }
 };
 for(int i=0;i<count;i++,pts+=3){
  V clip[5];int m=0;
  for(int j=0;j<3;j++){
   V a=pts[j],b=pts[(j+1)%3];float z0=(a.p-from).dot(f)-.08f,z1=(b.p-from).dot(f)-.08f;
   if(z0>=0)clip[m++]=a;
   if((z0>=0)!=(z1>=0)){
    float t=z0/(z0-z1);clip[m++]={a.p+(b.p-a.p)*t,a.c+(b.c-a.c)*t,a.u+(b.u-a.u)*t,a.v+(b.v-a.v)*t};
   }
  }
  for(int j=2;j<m;j++)draw(clip[0],clip[j-1],clip[j]);
 }
}
