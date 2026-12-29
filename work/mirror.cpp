#include <algorithm>
#include <cmath>
#include <cstdio>
#include <vector>

struct Point {float x,y,z;};
struct Triangle {Point a,b,c; float tint[3],layer;};

int main() {
    constexpr int width=2048, height=512;
    std::vector<unsigned char> image(width*height*8);
    std::vector<float> depth(width*height*2,100.f);
    Triangle t;
    while (std::fread(&t,sizeof(t),1,stdin)) {
        auto [a,b,c,tint,layer]=t;
        float dx=b.x-a.x,dy=b.y-a.y,ex=c.x-a.x,ey=c.y-a.y;
        float det=dx*ey-dy*ex;
        if(std::abs(det)<1e-6f)continue;
        int x0=std::max(0,int((std::min({a.x,b.x,c.x})+32)*16));
        int x1=std::min(width-1,int((std::max({a.x,b.x,c.x})+32)*16));
        int y0=std::max(0,int(std::min({a.y,b.y,c.y})*16));
        int y1=std::min(height-1,int(std::max({a.y,b.y,c.y})*16));
        for(int y=y0;y<=y1;++y)for(int x=x0;x<=x1;++x){
            float s=(x+.5f)/16-32-a.x,h=(y+.5f)/16-a.y;
            float u=(s*ey-h*ex)/det,v=(dx*h-dy*s)/det;
            if(std::min({u,v,1-u-v})<-.00001f)continue;
            float d=a.z+u*(b.z-a.z)+v*(c.z-a.z);
            int k=(y+int(layer)*height)*width+x;
            if(d<5.f||depth[k]<d)continue;
            depth[k]=d;
            for(int j=0;j<3;++j)image[4*k+j]=std::lround(255*tint[j]);
            image[4*k+3]=255;
        }
    }
    return std::fwrite(image.data(),image.size(),1,stdout)==1?0:1;
}
