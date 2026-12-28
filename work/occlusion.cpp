// Bake a local visibility field from the real triangles of the pinned district.
// Input is a stream of float32 triples in the receiver's tangent coordinates.
// Output is two 8-bit channels (diffuse occlusion and light occlusion).
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <cstdlib>
#include <vector>
using namespace std;
struct P { float x,y,z; };
struct Face { P a,b,c; };
struct Field {
    int w,h;
    float ppm;
    vector<float> depth;
    Field(int w,int h,float ppm):w(w),h(h),ppm(ppm),depth(w*h,-.27f){}
    template<class Project> void render(const vector<Face>& faces,Project project) {
        for(auto f:faces) {
            P a=project(f.a), b=project(f.b), c=project(f.c);
            if(a.z<-.4f && b.z<-.4f && c.z<-.4f) continue;
            int x0=max(0,int(ceil(min({a.x,b.x,c.x}))));
            int x1=min(w-1,int(floor(max({a.x,b.x,c.x}))));
            int y0=max(0,int(ceil(min({a.y,b.y,c.y}))));
            int y1=min(h-1,int(floor(max({a.y,b.y,c.y}))));
            if(x0>x1 || y0>y1) continue;
            float dx=b.x-a.x,dy=b.y-a.y,ex=c.x-a.x,ey=c.y-a.y,det=dx*ey-dy*ex;
            if(abs(det)<1e-6f) continue;
            for(int y=y0;y<=y1;++y) for(int x=x0;x<=x1;++x) {
                float u=((x-a.x)*ey-(y-a.y)*ex)/det;
                float v=(dx*(y-a.y)-dy*(x-a.x))/det;
                if(min({u,v,1-u-v}) < -.00001f) continue;
                float z=a.z+u*(b.z-a.z)+v*(c.z-a.z);
                depth[y*w+x]=max(depth[y*w+x],z);
            }
        }
    }
    void elevation(const vector<Face>& faces,vector<float>& sky,vector<float>& high) {
        render(faces, [this](P p){return P{p.x*ppm-.5f,p.y*ppm-.5f,p.z};});
        // Horizon integration, weighted upwards for light from the sky.
        // Entries are in whole texels, with continuous falloff in metres.
        const int steps[]={1,2,3,5,7,10,14,19,26,34,45,59,76};
        for(int k=0;k<24;++k){
            float a=(k+.5f)*6.2831853f/24;
            float up=max(0.f,sinf(a));
            for(int r:steps){
                int dx=lroundf(cosf(a)*r),dy=lroundf(sinf(a)*r);
                float dist=sqrtf(float(dx*dx+dy*dy))/ppm,inv=1.f/dist;
                float wgt=1.f/(1.f+dist*dist*1.35f);
                for(int y=max(0,-dy);y<h-max(dy,0);++y) {
                    int off=dy*w+dx;
                    for(int i=y*w+max(0,-dx);i<(y+1)*w-max(dx,0);++i){
                        float slope=(depth[i+off]-depth[i]-.009f)*inv;
                        if(slope>0) temp[i]=max(temp[i],wgt*slope*slope/(1+slope*slope));
                    }
                }
            }
            for(int i=0;i<w*h;++i){
                sky[i]+=temp[i]/24;
                high[i]+=temp[i]*up*.1305262f;
                temp[i]=0;
            }
        }
    }
    vector<float> temp=vector<float>(w*h);
    void ground(const vector<Face>& faces,vector<float>& sky,vector<float>& lamps) {
        // Cosine-weighted hemisphere. For each sky direction rasterize the
        // silhouettes on the sloped receiving plane, preserving gaps below seats.
        constexpr int rays=96;
        for(int k=0;k<rays;++k){
            float angle=k*2.39996323f,r=(k+.5f)/rays,run=sqrtf(r/(1-r));
            float dx=cosf(angle)*run,dy=sinf(angle)*run;
            fill(depth.begin(),depth.end(),0.f);
            render(faces,[&](P v){
                float height=clamp(v.z,0.f,5.5f);
                return P{(v.x-dx*height)*ppm-.5f,(v.y-dy*height)*ppm-.5f,v.z};
            });
            for(int i=0;i<w*h;++i)if(depth[i]>.024f)sky[i]+=1.f/rays;
        }
        // Area samples around both actual heads of the double lantern.
        for(int k=0;k<32;++k){
            float x=(k%2?23.95f:22.85f)+.12f*cosf(k*2.399963f);
            float y=-7.5f+.12f*sinf(k*2.399963f);
            float z=(k%2?4.384f:3.764f)-(.014596f*x-.026497f*y+.103f);
            y+=32.f;
            fill(depth.begin(),depth.end(),0.f);
            render(faces,[&](P p){
                float scale=z/max(.10f,z-p.z);
                return P{(x+(p.x-x)*scale)*ppm-.5f,(y+(p.y-y)*scale)*ppm-.5f,p.z};
            });
            for(int i=0;i<w*h;++i)if(depth[i]>.024f)lamps[i]+=1.f/32;
        }
    }
};
int main(int argc,char** argv){
    if(argc!=5)return 1;
    int w=atoi(argv[1]),h=atoi(argv[2]);
    Field f(w,h,atof(argv[3]));
    vector<Face> faces;
    Face triangle;
    while(fread(&triangle,sizeof(Face),1,stdin)==1)faces.push_back(triangle);
    if(faces.empty())return 2;
    vector<float> a(w*h),b(w*h);
    if(atoi(argv[4]))f.ground(faces,a,b);
    else f.elevation(faces,a,b);
    // Small tent reconstruction filter avoids isolated sub-texel shadows.
    vector<unsigned char> data(2*w*h);
    for(int y=1;y<h-1;++y)for(int x=1;x<w-1;++x){
        int i=y*w+x;
        for(int c=0;c<2;++c){
            const auto& buf=c?b:a;
            float v=0;
            for(int j=-1;j<=1;++j)for(int k=-1;k<=1;++k)
                v+=buf[i+j*w+k]*(j?1:2)*(k?1:2);
            data[i*2+c]=(unsigned char)roundf(clamp(v*(255.f/16),0.f,255.f));
        }
    }
    return fwrite(data.data(),1,data.size(),stdout)==data.size()?0:3;
}
