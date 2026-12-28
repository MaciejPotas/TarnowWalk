shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D square_view : filter_linear_mipmap_anisotropic, repeat_disable;
uniform sampler2D rooms : filter_nearest,repeat_disable;
uniform sampler2D palette : filter_nearest,repeat_disable;
uniform sampler2D furnishings : filter_nearest,repeat_disable;
uniform float darkness=0.0;
uniform float blue_hour=0.;
uniform bool plaza_detail=false;
uniform bool winter_glass=false;
uniform bool photographic = true;
uniform float home_fraction=.55;
uniform float retail_fraction=.74;
uniform float density=.65;
uniform float schedule=0.0;
varying vec3 wp;
void vertex(){wp=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float intersect_box(vec3 ro,vec3 rd,vec3 c,vec3 halfsize,out vec3 normal){
    vec3 safe=sign(rd+vec3(.0000001))*max(abs(rd),vec3(.00001));
    vec3 a=(c-halfsize-ro)/safe,b=(c+halfsize-ro)/safe;
    vec3 enter=min(a,b),leave=max(a,b);
    float t=max(enter.x,max(enter.y,enter.z));
    normal=-sign(rd)*step(vec3(t-.00001),enter);
    return t>.001 && min(leave.x,min(leave.y,leave.z))>=t?t:999.;
}
float intersect_oval(vec3 ro,vec3 rd,vec3 c,vec3 h,out vec3 normal){
    vec3 s=(ro-c)/h,v=rd/h;
    float a=dot(v,v),b=dot(s,v),disc=b*b-a*(dot(s,s)-1.);
    float t=disc>=0.?(-b-sqrt(max(disc,0.)))/a:999.;
    normal=normalize((ro+rd*t-c)/(h*h));return t>.001?t:999.;
}
void christmas_object(vec3 ro, vec3 rd, int style, int layout, float seed, inout float nearest, inout vec3 normal, inout vec3 tint, inout float bulb){
    vec3 nn;
    float t;
    float shift=fract(seed*17.);
    vec3 foot=layout==100?vec3(.24,-.175,.27):vec3(mix(.24,.75,shift),-.175,mix(.24,.62,fract(seed*11.)));
    if(style>=5){
        float x=.18+.64*shift;
        if(style==5 || style==8){
            for(int j=0;j<3;j++){
                float h=.10+.14*fract(17.*seed+float(j)*.41);
                vec3 base=vec3(x+.09*float(j-1),.012,.12);
                t=intersect_box(ro,rd,base+vec3(0,h*.5,0),vec3(.032,h*.5,.033),nn);
                if(t<nearest){nearest=t;normal=nn;tint=style==5?vec3(.97,.84,.64):vec3(.76,.19,.12);bulb=0.;}
                t=intersect_oval(ro,rd,base+vec3(0,h+.029,0),vec3(.016,.038,.016),nn);
                if(t<nearest){nearest=t;normal=nn;tint=vec3(1.,.72,.35);bulb=1.6;}
                if(style==8){
                    for(int k=0;k<2;k++){
                        t=intersect_box(ro,rd,base+vec3(k==0?-.054:.054,h*.67,0),vec3(.007,h*.74,.007),nn);
                        if(t<nearest){nearest=t;normal=nn;tint=vec3(.23,.18,.13);bulb=0.;}
                    }
                    t=intersect_box(ro,rd,base+vec3(0,h*1.41,0),vec3(.072,.014,.056),nn);
                    if(t<nearest){nearest=t;normal=nn;tint=vec3(.28,.22,.15);bulb=0.;}
                    break;
                }
            }
        }else{
            float plane=.11/rd.z;
            vec2 q=ro.xy+rd.xy*plane-vec2(x,.54+.20*shift);
            float a=atan(q.y,q.x);
            if(plane<nearest && length(q)<(.11+.055*cos(a*(style==6?5.:8.)))){
                nearest=plane;normal=vec3(0,0,-1);tint=style==6?vec3(1.,.78,.44):vec3(.74,.87,1.);
                bulb=.55+.35*sin(a*16.);
            }
        }
    }else if(style==1 || style==2){
        float tall=style==1?mix(.55,.93,shift):mix(.87,1.14,shift);
        float spread=mix(.70,1.17,fract(seed*53.));
        t=intersect_box(ro,rd,foot+vec3(0,.057,0),vec3(.075,.063,.075),nn);
        if(t<nearest){nearest=t;normal=nn;tint=vec3(.62,.43,.27);bulb=0.;}
        for(int i=0;i<5;i++){
            float f=float(i)/5.,r=(1.-f)*tall*.29*spread;
            vec3 c=foot+vec3(.018*sin(float(i)+seed),tall*(.28+.64*f),0.);
            // Intersect the tapered bough layer as a cone between its own top and base.
            float h=tall*(.43-.13*f);vec3 tip=c+vec3(0,h*.52,0),o=ro-tip;
            float k=r*r/(h*h),a=dot(rd.xz,rd.xz)-k*rd.y*rd.y,b=dot(o.xz,rd.xz)-k*o.y*rd.y,cc=dot(o.xz,o.xz)-k*o.y*o.y;
            float disc=b*b-a*cc;
            if(disc>=0. && abs(a)>.00001){
                for(int side=0;side<2;side++){
                    t=(-b+(side==0?-1.:1.)*sqrt(disc))/a;vec3 p=o+rd*t;
                    if(t>.001 && t<nearest && p.y<=0. && p.y>=-h){
                        nearest=t;normal=normalize(vec3(p.x,-k*p.y,p.z));
                        tint=mix(vec3(.12,.29,.20),vec3(.31,.48,.32),.4+.22*sin(atan(p.z,p.x)*19.+p.y*35.)+f*.34);bulb=0.;
                    }
                }
            }
        }
        for(int j=0;j<29;j++){
            float f=float(j)/29.,angle=float(j)*2.399+seed*15.;
            float r=.25*tall*spread*(1.-f)*(.69+.26*fract(seed*float(j+3)));
            vec3 c=foot+vec3(r*cos(angle),tall*(.19+.76*f+.028*sin(angle*7.)),r*sin(angle));
            t=intersect_oval(ro,rd,c,vec3(.035+.47*r,.029+.23*r,.036+.38*r),nn);
            if(t<nearest){nearest=t;normal=nn;tint=mix(vec3(.09,.24,.13),vec3(.32,.48,.28),fract(angle));bulb=0.;}
        }
        int lights=10+int(shift*15.);
        for(int j=0;j<lights;j++){
            float f=(float(j)+.45)/float(lights),angle=float(j)*2.4+seed*9.;
            vec3 c=foot+vec3(cos(angle)*(.244*tall*spread)*(1.-f),tall*(.18+.73*f),sin(angle)*(.244*tall*spread)*(1.-f));
            t=intersect_oval(ro,rd,c,vec3(.020+.006*mod(float(j),2.)),nn);
            if(t<nearest){nearest=t;normal=nn;tint=shift>.74?mix(vec3(.48,.75,1.),vec3(.98),float(j%2)):shift<.23?(.61+.36*cos(vec3(.0,2.,4.)+float(j))):j%3==0?vec3(.72,.23,.17):vec3(.98,.77,.40);bulb=j%3==0?0.:.46+.17*sin(TIME*1.2+seed*20.+float(j)*.77);}
        }
        t=intersect_oval(ro,rd,foot+vec3(0,tall*.98,0),vec3(.036,.045,.030),nn);
        if(t<nearest){nearest=t;normal=nn;tint=vec3(1.,.82,.46);bulb=.55;}
    }else{
        for(int i=0;i<20;i++){
            float f=float(i)/19.,a=f*6.28318;
            vec3 c=style==3?vec3(.5+.22*cos(a),.62+.22*sin(a),.23):vec3(.035+.93*f,.87-.18*sin(f*3.14159),.20+.03*sin(f*6.28));
            t=intersect_oval(ro,rd,c,vec3(.046,.045,.029),nn);
            if(t<nearest){nearest=t;normal=nn;tint=vec3(.20,.38,.25);bulb=0.;}
            t=intersect_oval(ro,rd,c+vec3(0.,.011,-.027),vec3(.02),nn);
            if(t<nearest){nearest=t;normal=nn;tint=i%4==0?vec3(.80,.28,.17):vec3(1.,.80,.44);bulb=.42+.14*sin(TIME*.95+seed*35.+float(i/3));}
        }
    }
}

// Fixed in room space. Sample the wall of shelves at its own depth, then
// intersect the cabinets, desk and display pieces in front of it.
float display_rand(vec2 p){
    vec3 u=fract(vec3(p.x,p.y,p.x)*vec3(.1031,.1030,.0973));
    u+=dot(u,u.yzx+33.33);
    return fract((u.x+u.y)*u.z);
}
vec3 shelving(vec2 p, float id, float pixel){
    vec2 grid=p*vec2(2.42,5.25)+vec2(id,.18);
    vec2 bay=fract(grid);
    float row=floor(grid.y);
    float choice=display_rand(floor(grid)+id);
    float packs=4.+floor(choice*5.);
    float x=bay.x*packs;
    float book=display_rand(vec2(floor(x)+floor(grid.x)*17.,row+id));
    float height=.43+.39*book;
    float blur=clamp(pixel*6.,.015,.28);
    float cover=smoothstep(.04,.04+blur,bay.y)*(1.-smoothstep(height-blur,height+blur,bay.y));
    cover*=1.-smoothstep(.42,.55,abs(fract(x)-.5));
    vec3 cloth=mix(vec3(.29,.145,.092),vec3(.80,.64,.41),book);
    if(book<.19)cloth=vec3(.12,.23,.26);
    if(book>.91)cloth=vec3(.43,.16,.09);
    float gilt=1.-smoothstep(.0,.034+blur,abs(bay.y-.27*height));
    cloth+=vec3(.21,.17,.12)*gilt;
    vec3 tint=mix(vec3(.16,.104,.082),cloth,cover);
    float wood=(1.-smoothstep(.003,.051+blur*.2,min(bay.x,1.-bay.x)))+
               (1.-smoothstep(.024,.068+blur*.25,bay.y));
    return mix(tint*(1.-.6*bay.y),vec3(.41,.241,.124),clamp(wood,0.,1.));
}
void display_item(vec3 origin,vec3 ray,vec3 c,vec3 h,vec3 color,bool round_piece,
                  inout float distance_hit,inout vec3 normal,inout vec3 swatch){
    vec3 n;
    float t=round_piece?intersect_oval(origin,ray,c,h,n):intersect_box(origin,ray,c,h,n);
    if(t<distance_hit){
        distance_hit=t;
        normal=n;
        swatch=color;
    }
}
// Targowa 1, DC6D. Five openings, one room. Measured glazing in world
// metres, with positive x towards the end of the facade away from D658.
// Telecom and TV retail. Fittings and colours are an interpretation.
vec3 targowa_store(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=vec2(.903669,-.428232),inward=vec2(-axis.y,axis.x);
    vec2 offset=point.xz-vec2(34.,-9.76);
    vec3 o=vec3(dot(offset,axis),point.y-.92,dot(offset,inward));
    vec3 d=vec3(dot(look.xz,axis),look.y,dot(look.xz,inward));
    vec3 limit=mix(vec3(.18,-.025,.06),vec3(17.25,4.78,6.78),step(vec3(0.),d));
    vec3 t=(limit-o)/(sign(d+vec3(.0000001))*max(abs(d),vec3(.00001)));
    float h=min(t.x,min(t.y,t.z));
    vec3 n=-sign(d)*step(t,vec3(h+.00001));
    vec3 wall=o+d*h;
    vec3 white=vec3(.81,.8,.758),oak=vec3(.64,.47,.322),green=vec3(.25,.49,.332);
    vec3 ink=vec3(.108,.118,.123);
    float aa=clamp(pixel*2.9,.004,.15);
    vec3 tint=white;
    if(n.y>.5){
        vec2 tile=wall.xz*1.25;
        vec2 grout=abs(fract(tile)-.5);
        tint=vec3(.49,.478,.462)*(.88+.14*display_rand(floor(tile)));
        tint*=1.-.23*smoothstep(.486-aa,.50+aa,max(grout.x,grout.y));
        if(abs(wall.x-8.57)<1.17 && wall.z<2.1)tint=vec3(.191,.204,.189);
    }else if(abs(n.y)<.5){
        float x=abs(n.x)>.5?wall.z:wall.x;
        tint=wall.y<.14?ink:mix(white,oak,.08);
        if(n.z<-.5 && x>4.41 && x<10.68 && wall.y<3.28)tint=green;
        if(n.z<-.5 && x>10.94 && x<12.15 && wall.y<2.31)
            tint=wall.y>2.24 || x<11.01 || x>12.08?ink:oak;
        if(wall.y>3.32 && wall.y<3.45)tint=ink;
        if(abs(n.x)>.5 && x>1.08 && x<5.94 && wall.y<3.31){
            float span=aa*2.35/max(.055,abs(d.x));
            float ribs=1.-smoothstep(.01,.054+min(span,.13),abs(fract(x*1.16)-.5));
            tint=mix(oak,ink,.34*ribs*(1.-smoothstep(.11,.35,span)));
        }
        tint*=.64+.36*smoothstep(.0,.53,wall.y);
    }
    // Backlit panels recessed between side uprights on the rear wall.
    if(d.z>.01){
        float depth=(6.57-o.z)/d.z;
        vec3 rack=o+d*depth;
        if(depth<h && rack.y>.29 && rack.y<2.94 &&
            ((rack.x>1.08 && rack.x<4.2) || (rack.x>12.6 && rack.x<16.62))){
            h=depth;
            n=vec3(0.,0.,-1.);
            vec2 tile=(rack.xy-vec2(1.08,.29))/vec2(.39,.454);
            vec2 bay=abs(fract(tile)-.5);
            float item=display_rand(floor(tile));
            tint=white*(.41+.34*smoothstep(.05,.4,bay.y));
            if(bay.y>.428)tint=oak;
            if(item>.24 && bay.x<.2+.17*item && bay.y<.23+.14*item)
                tint=bay.y>.23?white:(item>.81?green:(item>.55?oak:ink));
            tint=mix(tint,white*.62,.58*smoothstep(.04,.14,aa));
            tint*=.64+.35*smoothstep(.29,1.14,rack.y);
        }
    }
    // Two service stations, with a client chair in front of each.
    for(int i=0;i<2;i++){
        vec3 c=vec3(i==0?5.45:10.35,.86,i==0?4.7:5.09);
        vec3 side;
        if(intersect_box(o,d,c,vec3(1.64,.94,1.43),side)>h)continue;
        display_item(o,d,c-vec3(0.,.46,0.),vec3(1.28,.422,.42),oak,false,h,n,tint);
        display_item(o,d,c,vec3(1.41,.054,.525),white,false,h,n,tint);
        vec3 monitor=c+vec3(i==0?-.44:.44,.322,.07);
        display_item(o,d,monitor-vec3(0.,.17,.03),vec3(.063,.115,.062),ink,false,h,n,tint);
        display_item(o,d,monitor,vec3(.325,.195,.054),ink,false,h,n,tint);
        vec3 chair=c+vec3(i==0?.58:-.58,-.38,-1.03);
        display_item(o,d,chair-vec3(0.,.22,0.),vec3(.043,.26,.043),ink,false,h,n,tint);
        display_item(o,d,chair,vec3(.329,.078,.304),green,true,h,n,tint);
        display_item(o,d,chair+vec3(0.,.238,-.224),vec3(.322,.29,.085),green,true,h,n,tint);
    }
    // Low demonstration islands. One has a TV and receiver, two have
    // different samples on individual cradles. Keep x=7.55..9.61 clear.
    for(int i=0;i<3;i++){
        vec3 c=i==0?vec3(2.07,.83,2.1):(i==1?vec3(5.78,.975,1.67):vec3(11.71,.96,1.92));
        vec3 side;
        if(intersect_box(o,d,c,vec3(1.31,1.3,.57),side)>h)continue;
        display_item(o,d,c-vec3(0.,c.y*.5,0.),vec3(1.065,c.y*.5,.356),i==1?green:oak,false,h,n,tint);
        display_item(o,d,c,vec3(1.22,.056,.48),white,false,h,n,tint);
        display_item(o,d,c-vec3(0.,.082,.362),vec3(1.06,.023,.012),vec3(1.53,1.24,.79),false,h,n,tint);
        if(i==0){
            display_item(o,d,c+vec3(0.,.142,.084),vec3(.272,.085,.077),ink,false,h,n,tint);
            display_item(o,d,c+vec3(0.,.678,.084),vec3(.864,.493,.045),ink,false,h,n,tint);
            display_item(o,d,c+vec3(0.,.686,.032),vec3(.839,.46,.01),vec3(-1.),false,h,n,tint);
            display_item(o,d,c+vec3(.33,.096,-.233),vec3(.168,.04,.109),ink,false,h,n,tint);
        }else{
            for(int j=0;j<4;j++){
                vec3 b=c+vec3(float(j)*.488-.732,.074,j==2?.04:-.08);
                display_item(o,d,b,vec3(.105,.018,.083),ink,false,h,n,tint);
                display_item(o,d,b+vec3(0.,.065,.017),vec3(.025,.06,.02),white,false,h,n,tint);
                vec3 size=i==j?vec3(.14,.099,.014):vec3(.047,.094,.012);
                b.y+=.138;
                display_item(o,d,b,size,ink,false,h,n,tint);
                if(j!=3)display_item(o,d,b-vec3(0.,0.,.014),size-vec3(.007,.012,.008),
                    i==j?vec3(1.32,.82,.39):vec3(.31,1.08,1.26),false,h,n,tint);
            }
        }
    }
    // Free-standing portrait display and weighted base in the end bay.
    display_item(o,d,vec3(15.15,.055,1.51),vec3(.69,.08,.36),ink,false,h,n,tint);
    display_item(o,d,vec3(15.15,1.215,1.51),vec3(.59,1.14,.095),ink,false,h,n,tint);
    display_item(o,d,vec3(15.15,1.337,1.41),vec3(.547,.977,.012),vec3(-2.),false,h,n,tint);
    vec3 p=o+d*h;
    vec3 lit=vec3(0.);
    if(tint.r<0.){
        bool portrait=tint.r< -1.5;
        vec2 uv=portrait?(p.xy-vec2(15.15,1.337))/vec2(.547,.977):(p.xy-vec2(2.07,1.516))/vec2(.839,.46);
        float arc=length(uv-vec2(.58,-.69));
        vec3 screen=mix(vec3(.014,.092,.146),vec3(.17,.61,.475),smoothstep(.0,1.7,arc));
        screen=mix(screen,vec3(.52,.795,.707),1.-smoothstep(.05,.34,abs(arc-1.11)));
        screen=mix(screen,vec3(.032,.122,.138),1.-smoothstep(.0,.76,arc));
        if(!portrait){
            float ridge=-.32+.19*abs(uv.x)+.051*sin(uv.x*13.)+.032*cos(uv.x*26.);
            float sun=length((uv-vec2(.36,.206))*vec2(1.82,1.));
            screen=mix(vec3(.86,.43,.20),vec3(.11,.224,.36),smoothstep(.0,.91,uv.y));
            screen+=vec3(.83,.56,.27)*(1.-smoothstep(.107,.138+aa,sun));
            screen=mix(screen,vec3(.17,.18,.228),1.-smoothstep(ridge-aa,ridge+aa,uv.y));
            float lake=-.50+.06*sin(uv.x*4.);
            screen=mix(screen,vec3(.085,.136,.173),1.-smoothstep(lake-aa,lake+aa,uv.y));
        }
        lit=screen*.81;
        tint=ink;
    }else if(max(tint.r,tint.b)>1.){
        lit=tint*.58;
        tint=white*.61;
    }
    float occlusion=.65+.35*smoothstep(.0,.42,min(p.x-.18,17.25-p.x));
    if(n.y>.5 && p.y<.02){
        for(int i=0;i<6;i++){
            vec2 c=i==0?vec2(2.07,2.1):(i==1?vec2(5.78,1.67):(i==2?vec2(11.71,1.92):
                (i==3?vec2(15.15,1.51):(i==4?vec2(5.45,4.7):vec2(10.35,5.09)))));
            vec2 dist=max(abs(p.xz-c)-vec2(i==3?.68:(i>3?1.28:1.07),.36),vec2(0.));
            occlusion*=.22+.78*smoothstep(0.,.55,length(dist));
        }
    }
    if(abs(tint.r-oak.r)<.0001 && n.z<-.5)
        tint*=1.-.18*(1.-smoothstep(.012,.041+aa,abs(fract(p.x*3.)-.5)))*(1.-smoothstep(.04,.11,aa));
    vec3 result=tint*tint*vec3(.065,.092,.139)*(.3+.7*max(-n.z,0.));
    vec3 lamps=vec3(0.);
    // Suspended track spots, alternating between demonstration islands
    // and the back counter. The same positions light the measured room.
    for(int i=0;i<6;i++){
        vec3 s=vec3(1.72+float(i)*2.77,i%2==0?3.19:3.47,i%2==0?2.12:4.84);
        vec3 delta=s-p;
        float range2=dot(delta,delta);
        float direct=max(0.,dot(n,delta)*inversesqrt(range2+.001));
        if(p.z>6.48 && i%2==1){
            float spread=.3+.24*abs(delta.y);
            float focus=exp(-delta.x*delta.x/(spread*spread));
            lamps+=vec3(.86,.715,.53)*focus*smoothstep(.0,.56,delta.y)/(1.+delta.y*delta.y*.38);
        }
        lamps+=vec3(1.,.817,.603)*(.122+direct*1.46)/(1.11+range2*.43);
        if(d.z>.001){
            float depth=(s.z-o.z)/d.z;
            if(depth>0. && depth<h){
                vec2 q=o.xy+d.xy*depth-s.xy;
                float cord=(1.-smoothstep(.004,.012+aa,abs(q.x)))*step(.0,q.y)*min(1.,.014/aa);
                float can=1.-smoothstep(-.45*aa,.46*aa,max(abs(q.x)-.111,abs(q.y-.085)-.095));
                occlusion*=1.-.87*max(cord,can);
                float lens=length(q*vec2(1.,2.34));
                lit+=vec3(1.,.78,.45)*(2.68*(1.-smoothstep(.077-aa,.103+aa,lens))+.39*exp(-dot(q,q)*13.));
            }
        }
    }
    return occlusion*(result+on*tint*tint*(lamps+vec3(.109,.092,.074)))+on*lit;
}


// Plac Sobieskiego 2. All three openings see the same room in metres.
// Use the measured front line and a clear aisle in front of the door.
// The display fixtures and colours are an interpretation, not a survey.
vec3 showroom(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=normalize(vec2(1.,-.0583));
    vec2 inward=vec2(axis.y,-axis.x);
    vec2 offset=point.xz-vec2(14.33,-33.824);
    vec3 o=vec3(dot(offset,axis),point.y-1.28,dot(offset,inward));
    vec3 d=vec3(dot(look.xz,axis),look.y,dot(look.xz,inward));
    vec3 limit=mix(vec3(-3.06,0.,-.38),vec3(7.81,3.35,6.17),step(vec3(0.),d));
    vec3 t=(limit-o)/(sign(d+vec3(.0000001))*max(abs(d),vec3(.00001)));
    float h=min(t.x,min(t.y,t.z));
    vec3 n=-sign(d)*step(t,vec3(h+.00001));
    vec3 wall=o+d*h;
    vec3 white=vec3(.81,.8,.745),ink=vec3(.102,.12,.15),wood=vec3(.53,.34,.206);
    vec3 ember=vec3(.96,.333,.04);
    vec3 tint=white;
    float blur=clamp(pixel*max(1.,h)*.59,.002,.083);
    // Stagger the porcelain courses and darken the contact with
    // display islands. Use the same coordinates from all three panes.
    if(n.y>.5){
        vec2 st=wall.xz/vec2(.62,.92);
        st.x+=mod(floor(st.y),2.)*.5;
        float variation=display_rand(floor(st));
        vec2 gap=abs(fract(st+.5)-.5)*vec2(.62,.92);
        float grout=1.-smoothstep(.0,.004+blur,min(gap.x,gap.y));
        tint=vec3(.461,.424,.399)*(.91+.14*variation-.27*grout);
        for(int i=0;i<3;i++){
            vec2 c=i==0?vec2(4.79,1.19):(i==1?vec2(-1.61,1.44):vec2(2.32,4.35));
            vec2 outside=max(abs(wall.xz-c)-vec2(.98,.37),vec2(0.));
            tint*=.46+.54*smoothstep(.0,.64,length(outside));
        }
    }

    if(abs(n.y)<.5){
        float x=abs(n.x)>.5?wall.z:wall.x;
        tint=wall.y<.14?ink:mix(white,wood,.22);
        if(wall.y>2.42 && wall.y<2.6)tint=ember;
        if(abs(n.z)>.5 && x<1.6 && wall.y<2.42){
            tint=ink;
            if(x>-.72 && x<.45 && wall.y>1.17 && wall.y<2.34)tint=ember;
        }
    }
    if(abs(n.x)>.5 && wall.z>.71 && wall.z<5.43 && wall.y>.62 && wall.y<2.31){
        // Recessed display panels in the short walls. Each panel
        // has a different product silhouette and a raised oak rail.
        float side=step(.0,n.x);
        vec2 board=vec2(wall.z,wall.y)-vec2(1.48+side*.36,1.51);
        float slot=floor((board.x+.72)/1.56);
        board.x-=slot*1.56;
        vec2 rect=abs(board)-vec2(.55,.729);
        float edge=max(rect.x,rect.y);
        vec3 paper=mix(vec3(.156,.18,.214),vec3(.823,.79,.701),step(.5,mod(slot+side,2.)));
        vec2 q=mat2(vec2(.96,-.28),vec2(.28,.96))*board;
        q.y-=.056;
        float body=length(max(abs(q)-vec2(.13,.281),vec2(.0)));
        vec3 art=mix(paper,ink,1.-smoothstep(.046-blur,.046+blur,body));
        if(slot==1.){
            float disc=length(board+vec2(.0,.018));
            art=mix(paper,ink,smoothstep(.272,.29,disc)*(1.-smoothstep(.341,.355,disc)));
            art=mix(art,vec3(.11,.166,.243),1.-smoothstep(.16,.18,disc));
            art=mix(art,ember,1.-smoothstep(.02,.04,abs(board.x+board.y*.56)));
        }
        vec3 panel=mix(vec3(.143,.267,.33),ember,smoothstep(.055,.37,length(q-vec2(.073,.092))));
        if(slot!=1.)art=mix(art,panel,1.-smoothstep(.028-blur,.028+blur,body));
        if(board.y<-.46 && board.y>-.51 && abs(board.x)<.337)art=ember;
        art=mix(art,ink,smoothstep(-.032-blur,-.032+blur,edge));
        tint=mix(tint,art,1.-smoothstep(-blur,blur,edge));
    }
    // Suspended light strips and a wall of accessories at the back.
    for(int i=0;i<2;i++){
        float z=1.27+float(i)*2.65;
        for(int k=0;k<3;k++){
            display_item(o,d,vec3(-1.08+3.68*float(k),3.125,z),vec3(.009,.232,.009),ink,false,h,n,tint);
        }
        display_item(o,d,vec3(2.56,2.868,z),vec3(4.17,.055,.12),ink,false,h,n,tint);
        display_item(o,d,vec3(2.56,2.795,z),vec3(4.14,.02,.1),vec3(.89,.83,.68),false,h,n,tint);
    }
    if(d.z>.05){
        vec3 rack=o+d*((5.99-o.z)/d.z);
        if(rack.x>1.87 && rack.x<6.45 && rack.y>.41 && rack.y<2.27){
            vec2 tile=floor((rack.xy-vec2(1.87,.41))/vec2(.34,.425));
            vec2 center=vec2(2.04,.6225)+tile*vec2(.34,.425);
            float order=display_rand(tile);
            center.y+=.026*(order-.5);
            float type=fract(dot(tile,vec2(.4721,.773)));
            if(order>.21 && tile.x!=6. && tile.x<=12. && tile.y<4.){
            vec2 half_pack=vec2(.088+.042*order,.116+.047*order);
            display_item(o,d,vec3(center,5.99),vec3(half_pack,.036),type>.73?ember:(type>.43?ink:white),false,h,n,tint);
            vec3 face=type>.43?white:ink;
            vec3 accent=type>.67?vec3(.137,.16,.22):vec3(.67,.42,.26);
            display_item(o,d,vec3(center+vec2(.0,.014),5.947),vec3(half_pack*vec2(.65,.683),.011),face,false,h,n,tint);
            display_item(o,d,vec3(center+vec2(.0,.009),5.93),vec3(.041,.074,.009),accent,type>.48,h,n,tint);
            display_item(o,d,vec3(center+vec2(.0,-.091),5.927),vec3(.043,.008,.01),white,false,h,n,tint);
            }
            display_item(o,d,vec3(4.17,(.6225+tile.y*.425)-.196,5.93),vec3(2.36,.018,.116),wood,false,h,n,tint);
        }
    }
    // A dark floor mat behind the threshold. Leave the entrance clear.
    display_item(o,d,vec3(.69,.009,.544),vec3(.74,.009,.481),vec3(.21,.225,.249),false,h,n,tint);
    for(int i=0;i<3;i++){
        vec3 c=i==0?vec3(4.79,.93,1.19):(i==1?vec3(-1.61,.91,1.44):vec3(2.32,1.07,4.35));
        vec3 m;
        if(intersect_box(o,d,c,vec3(1.26,1.09,.65),m)>h)continue;
        display_item(o,d,vec3(c.x,.071,c.z),vec3(.928,.071,.32),ink,false,h,n,tint);
        float apron=(c.y-.163)*.5;
        float old=h;
        display_item(o,d,vec3(c.x,.118+apron,c.z),vec3(.987,apron+.021,.378),wood,false,h,n,tint);
        if(h<old){
            vec3 p=o+d*h-c;
            float grain=p.x+.018*sin(p.y*6.+p.x);
            float aa=1.-smoothstep(.003,.046,pixel*h);
            float joint=1.-smoothstep(.0,.008+pixel*h,abs(fract((p.x+.984)/.492+.5)-.5)*.492);
            tint*=.90+aa*(.023*sin(grain*128.)+.037*sin(grain*47.))-.31*joint;
            tint*=.68+.32*smoothstep(.075,.22,-p.y);
        }
        display_item(o,d,c-vec3(0.,.086,.0),vec3(1.174,.022,.467),ink,false,h,n,tint);
        display_item(o,d,c-vec3(0.,.25,.39),vec3(.987,.031,.019),ember,false,h,n,tint);
        display_item(o,d,c,vec3(1.24,.071,.51),white,false,h,n,tint);
        float counter_hit=h;
        vec3 counter=o+d*h-c;
        bool on_top=abs(counter.y-.071)<.0002 && n.y>.95;
        float contact_shadow=0.;
        for(int j=0;j<4;j++){
            float seed=display_rand(vec2(float(j),float(i)+1.));
            vec3 b=c+vec3(-.84+float(j)*.555,.084,-.14+.24*(seed-.5));
            if(i==2 && j==1)continue;
            display_item(o,d,b,vec3(.098,.014,.078),ink,false,h,n,tint);
            display_item(o,d,b+vec3(.0,-.006,-.148),vec3(.061,.008,.043),white,false,h,n,tint);
            display_item(o,d,b+vec3(.0,.0001,-.15),vec3(.033,.002,.011),ink,false,h,n,tint);
            // The spindle and lip intersect the pedestal, the clamp and
            // the lower bezel. The lit label is set into the counter top.
            if(on_top){
                vec2 gap=max(abs(counter.xz-(b.xz-c.xz))-vec2(.098,.078),vec2(.0));
                float core=1.-smoothstep(.0,.049,length(gap));
                vec2 pool=(counter.xz-(b.xz-c.xz)-vec2(.018,.016))/vec2(.161,.113);
                contact_shadow=max(contact_shadow,.47*core+.28*exp(-dot(pool,pool)));
            }
            display_item(o,d,b+vec3(.0,.052,.025),vec3(.021,.043,.021),ink,false,h,n,tint);
            display_item(o,d,b+vec3(.0,.039,.008),vec3(.034,.009,.028),vec3(.276,.291,.322),false,h,n,tint);
            bool wide=(i==0 && j==2) || (i==1 && j==0) || (i==2 && j==3);
            vec3 size=wide?vec3(.137,.093,.011):vec3(.047,.094,.009);
            vec3 device=b+vec3(0.,.139,.01);
            vec3 q=o-device;
            float angle=(seed-.54)*.6;
            mat2 rot=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
            vec3 ray=d;
            q.xz=rot*q.xz;
            ray.xz=rot*d.xz;
            float hit=intersect_box(q,ray,vec3(0.),size,m);
            if(hit<h){
                h=hit;
                n=m;
                n.xz=transpose(rot)*m.xz;
                vec3 pos=q+h*ray;
                vec2 uv=pos.xy/size.xy;
                float r=length(max(abs(pos.xy)-size.xy+vec2(.012),vec2(.0)));
                tint=vec3(.085,.109,.137);
                if(m.z<-.5 && r<.006){
                    float day=smoothstep(-.63,.93,uv.y);
                    vec3 bg=mix(vec3(.021,.132,.206),vec3(.357,.678,.93),day);
                    vec3 band=j==1?vec3(.621,.263,.683):(j==0?vec3(1.,.294,.047):vec3(.069,.619,.699));
                    if(j==1)bg=mix(vec3(.43,.149,.48),vec3(.984,.544,.134),day);
                    if(j==3)bg=mix(vec3(.013,.113,.124),vec3(.107,.342,.26),day);
                    float curve=(j==1?-.61:.29)*uv.x+.19*sin(uv.x*3.+seed*9.)-.21;
                    bg=mix(band,bg,smoothstep(curve-.04,curve+.04,uv.y));
                    if(uv.y<-.69 && abs(uv.x)<.69)bg*=.28;
                    if(uv.y>.66 && abs(uv.x+.28)<.4)bg+=.169;
                    tint=(j==3 && i==0) || seed<.086?vec3(.152,.178,.207):bg;
                    tint+=vec3(.118,.132,.149)*smoothstep(.03,.38,uv.y-.44*uv.x);
                }
            }
        }
        if(on_top && h==counter_hit)tint*=1.-contact_shadow;
    }
    vec3 p=o+d*h;
    float falloff=abs(p.z-clamp(round((p.z-1.27)/2.65),0.,1.)*2.65-1.27);
    float incidence=.48+.52*max(dot(n,normalize(vec3(.24,2.8-p.y,-.71))),0.);
    float contact=.6+.4*smoothstep(.0,.32,min(p.y,6.17-p.z));
    vec3 result=tint*tint*(vec3(.044,.075,.132)+on*vec3(1.,.693,.436)*incidence*
                   (.46+.63/(1.+falloff*falloff)))*contact;
    // Wide pool of warm light under the fitting and a long cool return
    // on the front edge of the counters, attenuated under the shelves.
    float table_shadow=1.-smoothstep(.0,.28,abs(p.z-5.94));
    result*=1.-.26*table_shadow*smoothstep(.09,.16,p.y);
    float cone=exp(-.32*pow(abs(p.x-4.9),2.))+.72*exp(-.38*pow(abs(p.x+1.58),2.));
    result*=.78+.48*cone;
    if(n.z<-.7 && p.y<1.17)result+=vec3(.002,.005,.009);
    // Soft reflected ribbons around the luminaires. Project the tube
    // onto the actual ray. A cabinet or wall blocks it at the hit depth.
    if(d.y>.025){
        float t_light=(2.775-o.y)/d.y;
        vec3 hit=o+t_light*d;
        float delta_z=min(abs(hit.z-1.27),abs(hit.z-3.92));
        float blur=max(.01,pixel*t_light*2.);
        float diffuser=(1.-smoothstep(.086-blur,.105+blur,delta_z))*
            (1.-smoothstep(4.10-blur,4.14+blur,abs(hit.x-2.56)));
        float bloom=exp(-max(.0,delta_z-.105)*7.);
        if(t_light>0. && t_light<=h+.015){
            result+=on*vec3(1.,.82,.64)*(.094*bloom+2.6*diffuser);
        }
    }
    if(tint.b>1. || tint.r>1.2)result+=on*tint*.38;
    return result;
}

// The three display bays beside the passage share one floor, lights and
// back wall. Local s increases away from the restaurant, z into the shop.
vec3 framed_print(vec2 p,float seed,float footprint){
    float r=max(abs(p.x),abs(p.y));
    float aa=clamp(footprint,.002,.095);
    vec3 frame=vec3(.195,.082,.043)*(.72+.28*step(.91,r));
    if(r>.94)return frame;
    if(r>.89)return vec3(.51,.28,.093)*(1.-.52*smoothstep(.03,.17,aa));
    vec3 paper=vec3(.89,.81,.65);
    vec2 uv=p*vec2(.72,.74)+.5;
    float phase=seed*4.827;
    float ridge=.54+.17*sin(uv.x*4.93+phase)+.055*cos(uv.x*9.42+seed);
    vec3 ink=mix(vec3(.275,.445,.61),vec3(.94,.633,.31),.5+.47*sin(seed*7.));
    vec3 sky=mix(paper,ink,smoothstep(.26,1.,uv.y));
    sky=mix(sky,paper,1.-smoothstep(.107,.107+aa,length(uv-vec2(.48+.19*cos(phase),.81))));
    sky=mix(sky,ink*.57,1.-smoothstep(ridge,ridge+aa,uv.y));
    float roof=.32+.06*cos(uv.x*8.+seed)+.095*abs(fract(uv.x*3.+phase)-.5);
    float spire=abs(uv.x-.44-.28*sin(phase));
    roof=max(roof,.725-.16*smoothstep(.0,.034,spire)-.34*step(.04,spire));
    vec3 brick=mix(vec3(.053,.085,.12),vec3(.33,.096,.041),.5+.5*sin(phase));
    sky=mix(sky,brick,1.-smoothstep(roof,roof+aa,uv.y));
    sky=mix(sky,ink*.64,1.-smoothstep(.17,.18+aa,uv.y));
    // Alternate graphic landscapes with botanical linocuts and arches.
    float series=mod(floor(seed+.06),3.);
    if(series>1.5){
        vec2 leaf=uv-vec2(.5,.44);
        leaf.x+=.12*leaf.y+.042*sin(7.*leaf.y+phase);
        float stalk=1.-smoothstep(.007,.007+aa,abs(leaf.x));
        vec2 l=vec2(abs(leaf.x),fract(leaf.y*4.+.55*step(.0,leaf.x))-.5);
        float m=length(vec2((l.x-.126)*8.,(l.y-.65*l.x)*3.65));
        float frond=(1.-smoothstep(.82,.93+aa,m))*smoothstep(-.31,-.23,leaf.y);
        vec3 sage=mix(vec3(.026,.143,.112),vec3(.11,.265,.26),step(.0,leaf.x));
        sky=mix(paper*.84,sage,max(stalk,frond));
    }else if(series>.5){
        vec2 a=uv-vec2(.5,.58);
        float radius=length(vec2(a.x,min(.5,max(.0,a.y))));
        sky=mix(ink*.34,paper*.71,smoothstep(.31,.31+aa,radius));
        if(radius<.305)sky=mix(sky,ink*.97,smoothstep(.16,.18+aa,radius));
        sky=mix(sky,vec3(.71,.232,.082),1.-smoothstep(.125,.125+aa,length(a-vec2(.092,-.286))));
    }
    return mix(sky,paper,smoothstep(.66-aa,.66+aa,r));
}
vec3 display_gallery(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=vec2(-.87895,.47693);
    vec2 depth=vec2(-.47693,-.87895);
    vec2 offset=point.xz-vec2(-24.4078,-.0695);
    vec3 o=vec3(dot(offset,axis),point.y,dot(offset,depth));
    vec3 d=vec3(dot(look.xz,axis),look.y,dot(look.xz,depth));
    vec3 limit=mix(vec3(1.50,.095,.35),vec3(10.49,3.33,4.87),step(vec3(.0),d));
    vec3 ts=(limit-o)/mix(min(d,vec3(-.0001)),max(d,vec3(.0001)),step(vec3(.0),d));
    float h=min(ts.x,min(ts.y,ts.z));
    vec3 p=o+d*h;
    vec3 n=-sign(d)*step(ts,vec3(h+.00001));
    float u=abs(n.x)>.5?p.z:p.x;
    float j=floor(u/1.49)+step(.5,abs(n.x));
    float sx=mod(u,1.49)-.745;
    float fall=.25+.64*exp(-2.87*sx*sx-.67*(p.y-2.23)*(p.y-2.23));
    vec3 color=vec3(.51,.456,.33)*fall;
    if(abs(n.y)>.5){
        float plank=abs(fract(p.x*5.2)-.5);
        color=p.y<1.?vec3(.16,.092,.057)*(.6+.19*smoothstep(.0,.104,plank)):vec3(.27,.247,.19);
    }else{
        vec2 uv=vec2(sx/(.54+.082*cos(j*2.7)),(p.y-1.812)/(.60+.123*sin(j*4.)));
        if(max(abs(uv.x),abs(uv.y))<1.)color=framed_print(uv,j+.83,pixel*1.6)*fall*.79;
        if(p.y<.85)color=vec3(.052,.105,.112)*(.62+.31*smoothstep(.0,.12,abs(fract(u*2.)-.5)));
        if(abs(p.y-.85)<.028)color=vec3(.28,.164,.081);
    }
    vec3 normal;
    float bulb=0.;
    for(int k=0;k<3;k++){
        float bay=2.846+2.874*float(k);
        float b=intersect_box(o,d,vec3(bay,1.67,1.22),vec3(.985,1.61,.60),normal);
        if(b>=h)continue;
        float t=intersect_box(o,d,vec3(bay,.39,1.235),vec3(.862,.305,.315),normal);
        if(t<h){
            h=t;
            vec3 q=o+h*d;
            float slat=abs(fract(q.x*13.)-.5);
            color=vec3(.074,.141,.129)*(.63+.36*smoothstep(.0,.11,slat));
            color*=.44+.56*smoothstep(.14,.6,q.y);
        }
        t=intersect_box(o,d,vec3(bay,.707,1.235),vec3(.915,.031,.35),normal);
        if(t<h){
            h=t;
            vec3 local_hit=o+h*d-vec3(bay,.707,1.235);
            vec2 base=vec2(abs(local_hit.x-.354*(k==2?1.:-1.))-.357,abs(local_hit.z-.005)-.031);
            if(k==1)base.x=abs(local_hit.x-.08)-.537;
            float line=length(max(base,vec2(0.)));
            if(k!=1)line=min(line,length(max(vec2(abs(local_hit.x+.35*(k==2?1.:-1.))-.272,abs(local_hit.z+.205)-.031),vec2(0.))));
            color=vec3(.35,.168,.069)*(.38+.62*abs(normal.y))*(.18+.82*smoothstep(.0,.105,line));
        }
        for(int i=0;i<2;i++){
            float side=float(i);
            float width=k==1?.537:(i==0?.357:.272);
            if(k==1 && i==1)continue;
            float height=k==1?.354:(i==0?.456:.316);
            vec3 centre=vec3(bay+(k==1?.08:(k==2?1.:-1.)*(.354-.704*side)),.737+height,1.24-.21*side);
            t=intersect_box(o,d,centre,vec3(width,height,.031),normal);
            if(t<h){
                h=t;
                vec3 q=o+h*d-centre;
                color=abs(normal.z)>.5?framed_print(q.xy/vec2(width,height),float(k*2+i)+.35,pixel*3.):vec3(.14,.079,.031);
                color*=.68+.46*smoothstep(-height,.05,q.y);
            }
        }
        float lamp_x=bay+(k==1?-.45:.49);
        t=intersect_box(o,d,vec3(lamp_x,2.788,1.31),vec3(.008,.53,.008),normal);
        if(t<h){h=t;color=vec3(.042,.036,.027);}
        t=intersect_oval(o,d,vec3(lamp_x,2.19,1.31),vec3(.158,.129,.158),normal);
        if(t<h){h=t;color=vec3(.08,.063,.029);bulb=1.;}
        t=intersect_box(o,d,vec3(lamp_x,2.318,1.31),vec3(.054,.034,.054),normal);
        if(t<h){h=t;color=vec3(.32,.159,.059);bulb=0.;}
    }
    vec3 hit=o+h*d;
    float span=mod(hit.x-1.409,2.874)-1.437;
    float light=.44+.66*exp(-1.78*span*span);
    return color*(vec3(.07,.101,.153)+on*light*vec3(1.44,.976,.55))+bulb*on*vec3(4.,2.83,1.61);
}

// The two elevations of Krakowska 1 look into the same L-shaped veranda.
// Work in metres along Batorego and into the building. A ray can cross
// several bays. Only test furniture whose bounding box the ray enters.
vec3 tatrzanska(vec3 point,vec3 look,float pixel,float on){
    vec2 ux=vec2(-.4637,-.886);
    vec2 uz=vec2(ux.y,-ux.x);
    vec2 offset=point.xz-vec2(-13.21701,-6.29687);
    vec3 o=vec3(dot(offset,ux),point.y,dot(offset,uz));
    vec3 d=vec3(dot(look.xz,ux),look.y,dot(look.xz,uz));
    vec3 limit=mix(vec3(-.32,.08,-.28),vec3(32.83,3.8,12.42),step(vec3(0.),d));
    vec3 t=(limit-o)/(sign(d+vec3(.0000001))*max(abs(d),vec3(.00001)));
    float h=min(t.x,min(t.y,t.z));
    vec3 n=-sign(d)*step(t,vec3(h+.00001));
    vec3 nn;
    float inner=intersect_box(o,d,vec3(19.,1.9,8.8),vec3(14.55,2.,4.23),nn);
    if(inner<h){h=inner;n=nn;}
    vec3 p=o+h*d;
    // Keep the first room hit separate from closer chairs and crockery.
    float room_depth=h;
    bool floor_hit=n.y>.5;
    float shadow=0.;
    vec3 wood=vec3(.421,.213,.13);
    vec3 cream=vec3(.94,.89,.764);
    vec3 tint=cream*.86;
    if(abs(n.y)<.5){
        float u=abs(n.x)>.5?p.z:p.x;
        float panel=abs(fract(u*1.35)-.5);
        if(p.y<1.12)tint=wood*(.71+.28*smoothstep(.35,.47,panel));
        if(abs(p.y-1.11)<.042 || abs(p.y-3.52)<.091)tint=wood*1.28;
        // Walnut doors with a glazed fanlight and a view into the next
        // room. Trace in the local coordinates of either arm of the L.
        float jamb=mod(u+1.80,6.52)-3.26;
        float a=abs(jamb);
        float arch=length(vec2(a,max(0.,p.y-2.06)));
        if(arch<1.15){
            tint=wood*(.86+.44*smoothstep(1.055,1.108,arch));
            if(arch<1.01 && p.y>.61){
                vec3 ray=vec3(abs(n.x)>.5?d.z:d.x,d.y,max(.001,-dot(d,n)));
                vec3 entry=vec3(jamb,p.y,0.);
                vec3 end=mix(vec3(-2.66,.08,2.52),vec3(2.66,3.54,2.52),step(vec3(0.),ray));
                vec3 span=abs(end-entry)/max(abs(ray),vec3(.00001));
                vec3 inner_p=entry+ray*min(span.x,min(span.y,span.z));
                bool back=span.z<=min(span.x,span.y);
                float bay=floor((u+1.8)/6.52);
                float s=back?inner_p.x:inner_p.z;
                float y=inner_p.y;
                float vein=sin(9.*s+4.*y+2.*sin(4.*s-y)+bay);
                tint=mix(cream*.73,vec3(.76,.618,.446),.22+.16*vein);
                if(y<1.08)tint=wood*1.04;
                if(abs(y-1.09)<.037 || abs(y-3.22)<.055)tint=wood*1.39;
                if(y<.09)tint=vec3(.58,.42,.29);
                if(back){
                    // Offset sconces over the wainscot, behind the glazing.
                    vec2 lamp=vec2(s-.68*cos(bay*2.39),y-2.16);
                    tint+=on*vec3(.49,.365,.208)*exp(-dot(lamp,lamp)*1.61);
                    if(length(lamp*vec2(1.,.72))<.108)tint=cream*(.83+on*1.19);
                }else tint*=.85;
                tint=mix(tint,vec3(.47,.52,.52),.085+.28*pow(1.-min(ray.z,1.),3.));
                float edge=clamp(pixel*h*.56,.004,.046);
                float bar=min(abs(p.y-2.13)-.035,a-.033);
                if(p.y<2.13)bar=min(bar,abs(a-.557)-.016);
                tint=mix(wood, tint, smoothstep(-edge,edge,bar));
                if(abs(a-.073)<.017 && abs(p.y-1.17)<.107)tint=vec3(.876,.618,.31);
            }
        }
        if(n.x>.5 || n.z>.5)tint*=.44;
    }else if(n.y>.5){
        vec2 tile=fract(p.xz*1.9);
        float joint=min(min(tile.x,tile.y),min(1.-tile.x,1.-tile.y));
        tint=mix(vec3(.55,.278,.175),cream*.77,step(.91,abs(p.z-2.51)));
        // Approximate the footprint on a horizontal plane. The original
        // narrow grout and ceiling ribs broke up at grazing angles.
        float span=clamp(pixel*(1.+h)/max(.15,abs(d.y)),.004,.34);
        float grout=1.-smoothstep(.012-span,.025+span,joint);
        tint*=1.-.33*mix(grout,.074,smoothstep(.064,.26,span));
        vec2 wall_distance=min(p.xz+vec2(.32,.28),vec2(32.83,12.42)-p.xz);
        float wall=min(min(wall_distance.x,wall_distance.y),length(max(vec2(4.45,4.57)-p.xz,vec2(0.))));
        float base=length(max(abs(p.xz-vec2(6.91,3.58))-vec2(2.64,.41),vec2(0.)));
        shadow=.49*(1.-smoothstep(.0,.42,min(wall,base)));
    }else{
        float width=clamp(pixel*(1.+h)/max(.14,abs(d.y)),.006,.39);
        float rib=abs(mod(p.x+.0574+1.64,3.28)-1.64);
        float bevel=1.-smoothstep(.042-width,.073+width,rib);
        tint*=1.-.292*bevel*min(1.,.108/width);
    }
    // A single patisserie counter inside the corner, behind the entry aisle.
    display_item(o,d,vec3(6.91,.54,3.58),vec3(2.64,.46,.41),wood,false,h,n,tint);
    display_item(o,d,vec3(6.91,1.,3.58),vec3(2.71,.045,.47),cream,false,h,n,tint);
    display_item(o,d,vec3(6.91,1.43,3.58),vec3(2.63,.023,.41),wood*1.44,false,h,n,tint);
    for(int i=0;i<4;i++){
        float x=4.33+1.72*float(i);
        display_item(o,d,vec3(x,1.225,3.18),vec3(.024,.199,.025),wood*1.35,false,h,n,tint);
        display_item(o,d,vec3(x+.51,1.126,3.47),vec3(.302,.091,.219),i%2==0?cream:wood*1.51,true,h,n,tint);
    }
    // The stems meet a soil disc, the fronds occupy inclined planes
    // around each stalk. Trace only the six pots' local bounds. The last
    // one is on the solid strip beyond the end of the Krakowska arch.
    for(int i=0;i<6;i++){
        float j=float(i);
        vec3 root=vec3(3.82+6.52*j,.08,3.8);
        if(i==0 || i==5)root=vec3(3.7,.08,i==0?6.11:10.91);
        vec3 r=o-root;
        if(floor_hit){
            float gap=length(p.xz-root.xz);
            shadow=max(shadow,.72*(1.-smoothstep(.125,.34,gap)));
        }
        if(intersect_box(r,d,vec3(0.,1.26,0.),vec3(.764,1.27,.735),nn)>=h)continue;
        // A low spreading fern by the tea table, a tall narrow palm
        // beside the rear arch. Keep the root in each measured pier.
        bool fern=i==0 || i==3;
        float height=fern?(i==0?1.082:1.337):(i%3==1?1.579:1.876);
        vec3 clay=fern?vec3(.211,.408,.343):(i%3==1?vec3(.735,.427,.256):cream*.81);
        // Tapered clay with a raised lip and a dark surface at the stem.
        float rad=.166+.16*r.y;
        float slope=.16*d.y;
        float ac=dot(d.xz,d.xz)-slope*slope;
        float bc=dot(r.xz,d.xz)-rad*slope;
        float disc=bc*bc-ac*(dot(r.xz,r.xz)-rad*rad);
        if(disc>=0. && abs(ac)>.0001){
            float dist=(-bc-sqrt(disc))/ac;
            vec3 q=r+dist*d;
            if(dist>.001 && dist<h && q.y>=0. && q.y<.483){
                h=dist;
                n=normalize(vec3(q.x,-.036,q.z));
                tint=clay*(q.y>.429?1.23:.86+.104*cos(41.*q.y));
            }
        }
        if(d.y<-.001){
            float dist=(.481-r.y)/d.y;
            float radius=length(r.xz+dist*d.xz);
            if(dist>.001 && dist<h && radius<.243){
                h=dist;
                n=vec3(0.,1.,0.);
                tint=radius>.212?clay*1.25:wood*.42;
            }
        }
        display_item(r,d,vec3(0.,.211+.5*height,0.),vec3(.024,.5*height-.261,.024),fern?vec3(.14,.28,.119):wood,false,h,n,tint);
        float phase=j*1.29+(fern?.374:.286);
        vec2 axis=vec2(cos(phase),sin(phase));
        for(int leaf=0;leaf<13;leaf++){
            float s=float(leaf);
            axis=vec2(-.73737*axis.x-.67549*axis.y,.67549*axis.x-.73737*axis.y);
            float f=fract(.359*s+.718*j);
            float anchor=mix(fern?.515:.672,height-.059,s/12.);
            vec3 plane=vec3(-axis.y,(fern?.54:.82)*(f-.52),axis.x);
            float den=dot(d,plane);
            if(abs(den)<.018)continue;
            float depth=(anchor*plane.y-dot(r,plane))/den;
            if(depth<=.001 || depth>=h)continue;
            vec3 q=r+depth*d;
            float reach=(fern?.644-.163*f:.431+.192*f)*(1.-.22*step(10.,s));
            float u=dot(q.xz,axis)/reach;
            if(u<=0. || u>=1.)continue;
            float lift=fern?.028*s+.328*f-.321:.029*s+.382*f-.254;
            float offset=q.y-anchor-u*(lift+((fern?.927:.63)+.31*f)*(1.-u));
            float lobe=clamp((u-.17)*1.205,0.,1.);
            float width=(fern?.133:(i==5?.084:.11))*sqrt(4.*lobe*(1.-lobe))*(1.15-.53*lobe);
            // Alternating narrow leaflets and broader, gently split
            // blades. The central rib carries through the gaps.
            float tip=fract(u*(fern?9.8:6.6)-abs(offset)*7.2+.49*step(0.,offset));
            float split=fern || i%3==1?.32+.68*smoothstep(.0,.24,tip)*(1.-smoothstep(.76,1.,tip)):
                        (i%3==2?.91+.09*tip:.61+.39*smoothstep(.0,.38,tip));
            float stalk=.012*(1.-smoothstep(.28,.99,u));
            // Narrow the silhouette continuously if the blade becomes
            // subpixel at grazing angles. Avoid a detached sliver.
            float projection=abs(den)*reach;
            float spot=clamp(pixel*(.9+depth),.005,.046);
            width*=smoothstep(.01,.02+1.4*spot,projection);
            stalk*=smoothstep(.008,.015+.87*spot,projection);
            if(abs(offset)>max(stalk,width*split))continue;
            h=depth;
            n=normalize(plane*(-sign(den))+vec3(0.,.39+.72*u,0.));
            tint=mix(vec3(.107,.289,.155),vec3(.435,.631,.214),.58*f+.26*u+.16*step(0.,offset));
            tint*=abs(offset)<.011?1.18:(.79+.21*split);
            tint*=fern?vec3(.683,.912,1.27):vec3(1.019,.962,.796);
        }
    }
    vec3 glass=vec3(999.,0.,0.);
    // Three tables along Krakowska leave the passages at z=1.1 and 7.8
    // clear. Stagger the pairs along the square instead of centring them
    // on each window. All chair backs, seats and linen occupy real depth.
    for(int i=0;i<12;i++){
        float j=float(i);
        vec3 c=vec3(4.87+3.28*j+.34*sin(j*4.),0.,1.27+.336*cos(.9+j*2.7));
        if(i>=9)c=vec3(i==11?2.18:(i==10?1.661:1.381),0.,i==9?3.467:(i==10?5.732:9.46));
        // A shared rigid transform for linen, crockery, chairs, normals
        // and their shadows. The narrow end is seen along the side aisle.
        bool tea=i==10 || i==4;
        bool runner=i==9 || i==1 || i==7;
        float angle=i==11?-.113:(i==10?.351:(i==9?-.207:.159*sin(j*4.371+.91)));
        float cs=cos(angle),sn=sin(angle);
        mat2 turn=mat2(vec2(cs,-sn),vec2(sn,cs));
        vec3 r=o-c;
        if(i>=9)r=r.zyx;
        vec3 v=i>=9?d.zyx:d;
        r.xz=turn*r.xz;v.xz=turn*v.xz;
        float w=tea?.516:(i%3==0?.608:.50);
        if(floor_hit){
            vec2 floor_pos=turn*(i>=9?p.zx-c.zx:p.xz-c.xz);
            vec2 seat=floor_pos-vec2(sign(floor_pos.x)*(w+.225),floor_pos.x<0.?-.09:.38);
            // Fold both axes around the seat centre to address four feet.
            vec2 leg_gap=abs(seat)-vec2(.152,.17);
            float leg_sq=dot(leg_gap,leg_gap);
            float foot=.59*exp(-313.*leg_sq)+.21*exp(-55.*leg_sq);
            vec2 under=abs(floor_pos)-vec2(w,.41);
            float cloth=.27*(1.-smoothstep(-.25,.36,tea?length(floor_pos)-w:max(under.x,under.y)));
            float column=.57*(1.-smoothstep(.052,.227,length(floor_pos)));
            shadow=max(shadow,max(foot+.19*exp(-8.*dot(seat,seat)),cloth+column));
        }
        if(intersect_box(r,v,vec3(0.,.77,0.),vec3(1.21,.72,.92),nn)>=h)continue;
        float previous=h;
        // Circular bistro tables use a pleated edge and one turned base.
        if(tea){
            float a=dot(v.xz,v.xz);
            float b=dot(r.xz,v.xz);
            float disc=b*b-a*(dot(r.xz,r.xz)-w*w);
            if(disc>.0 && a>.0001){
                float dist=(-b-sqrt(disc))/a;
                vec3 rim=r+dist*v;
                if(dist>.001 && dist<h && rim.y>.627 && rim.y<.952){
                    h=dist;n=vec3(rim.x/w,0.,rim.z/w);
                    float wave=sin(21.*atan(n.z,n.x)+rim.y*.87);
                    tint=vec3(.749,.956,.857)*(.92+.094*wave+.105*step(.663,rim.y));
                }
            }
            if(v.y<-.001){
                float cap=(.952-r.y)/v.y;
                if(cap>.001 && cap<h && length(r.xz+cap*v.xz)<w){
                    h=cap;n=vec3(0.,1.,0.);tint=cream*1.16;
                }
            }
            display_item(r,v,vec3(0.,.116,0.),vec3(.235,.036,.235),wood,true,h,n,tint);
        }else{
            display_item(r,v,vec3(0.,.757,0.),vec3(w,.195,.41),cream*1.211,false,h,n,tint);
            if(h<previous){
                vec3 fold=r+h*v;
                if(runner && abs(fold.x)<.152)tint=vec3(.739,.194,.152)*(.86+.48*step(.134,abs(fold.x)));
                if(n.y<.5)tint*=.83+.14*sin(26.*(fold.x+fold.z)+fold.y*1.8+.61*j);
            }
        }
        display_item(r,v,vec3(0.,.376,0.),vec3(.083,.296,.083),wood,false,h,n,tint);
        for(int k=0;k<2;k++){
            float side=k==0?-1.:1.;
            float a=side*(w+.225);
            float b=k==0?-.26:.21;
            vec3 back=vec3(a,1.035,b);
            display_item(r,v,back,vec3(.255,.32,.066),wood,true,h,n,tint);
            float frame=h;
            display_item(r,v,back-vec3(0.,0.,.032),vec3(.203,.266,.057),vec3(.957,.834,.606),true,h,n,tint);
            if(h<frame){
                if(tea)tint=vec3(.713,.506,.308);
                tint*=.78+.22*smoothstep(-.36,.18,cos(74.*(r.x+h*v.x)));
            }
            display_item(r,v,vec3(a,.523,b+.17),vec3(.239,.051,.23),wood,false,h,n,tint);
            for(int leg=0;leg<2;leg++){
                float heel=a+.152*(2.*float(leg)-1.);
                display_item(r,v,vec3(heel,.43,b),vec3(.023,.35,.023),wood,false,h,n,tint);
                display_item(r,v,vec3(heel,.279,b+.34),vec3(.023,.199,.023),wood,false,h,n,tint);
            }
        }
        // Keep all the small pieces inside the same 82 cm linen depth.
        // Early reject rays below the top, even in a bay shared by tables.
        if(intersect_box(r,v,vec3(0.,1.16,0.),vec3(w+.015,.211,.413),nn)<h){
            int setting=tea?2:(runner?1:(i==11?0:i%3));
            vec3 china=vec3(1.27,1.26,1.248);
            vec3 silver=vec3(.764,.815,.856);
            vec3 napkin=tea?vec3(.147,.328,.295):(setting==0?china:vec3(.757,.229,.154));
            for(int k=0;k<2;k++){
                float side=k==0?-1.:1.;
                float z=side*(.051+.068*fract(.813*j));
                vec3 place=vec3(side*(w-.171),.952,z);
                display_item(r,v,place+vec3(0.,.015,0.),vec3(.144,.015,.144),china,true,h,n,tint);
                display_item(r,v,place+vec3(0.,.011,-.169),vec3(.118,.009,.012),silver,false,h,n,tint);
                display_item(r,v,place+vec3(-.013,.011,.172),vec3(.116,.008,.009),silver*1.35,false,h,n,tint);
                if(setting==2){
                    // Espresso cups with a dark opening on their saucers.
                    vec3 cup=place+vec3(.023*side,.088,.012);
                    display_item(r,v,cup,vec3(.073,.073,.071),k==0?china:vec3(.351,.654,.614),true,h,n,tint);
                    display_item(r,v,cup+vec3(.068*side,.001,0.),vec3(.029,.033,.014),china,true,h,n,tint);
                    display_item(r,v,cup+vec3(0.,.069,0.),vec3(.049,.005,.049),wood*.62,true,h,n,tint);
                    display_item(r,v,place+vec3(-.103*side,.016,-.24*side),vec3(.119,.013,.046),napkin,false,h,n,tint);
                }else{
                    // Standing folded linen, flaring away from the plates.
                    vec3 base=place-vec3(.154*side,0.,.233*side);
                    vec3 fold=r-base;
                    fold.x-=.19*side*fold.y;
                    vec3 ray=v-vec3(.19*side*v.y,0.,0.);
                    float cloth=intersect_box(fold,ray,vec3(0.,.147,0.),vec3(.065,.147,.044),nn);
                    if(cloth<h){
                        vec3 q=fold+cloth*ray;
                        if(q.y<.269+.37*q.x && abs(q.x)<.034+.129*q.y){
                            h=cloth;n=nn;
                            tint=napkin*(.97+.19*cos(87.*q.x-6.*q.y));
                        }
                    }
                    // Feet and stems occlude the table. The glass bowl
                    // transmits whatever is behind it. Retain the nearest
                    // highlight until all tables have contributed depth.
                    vec3 foot=place+vec3(.021*side,0.,-.231*side);
                    display_item(r,v,foot+vec3(0.,.006,0.),vec3(.052,.006,.052),silver*1.38,true,h,n,tint);
                    display_item(r,v,foot+vec3(0.,.064,0.),vec3(.008,.061,.008),silver*1.73,false,h,n,tint);
                    vec3 bowl=foot+vec3(0.,.174,0.);
                    float g=intersect_oval(r,v,bowl,vec3(.066,.082,.066),nn);
                    if(g<min(h,glass.x)){
                        float y=(r+v*g-bowl).y;
                        if(y<.052){
                            float rim=smoothstep(.031,.052,y);
                            float glint=1.-smoothstep(.01,.18,abs(dot(nn,vec3(.697,.0,-.717))-.821));
                            glass=vec3(g,.13+.52*rim,.12+rim+glint+pow(clamp(1.+dot(nn,v),0.,1.),3.));
                        }
                    }
                }
            }
            if(tea){
                // Glazed teapot, brass lid and sloping spout between two cups.
                vec3 pot=vec3(.0,1.053,.109);
                vec3 glaze=vec3(.303,.746,.687);
                display_item(r,v,pot,vec3(.118,.101,.104),glaze,true,h,n,tint);
                display_item(r,v,pot+vec3(0.,.097,0.),vec3(.082,.017,.081),cream,true,h,n,tint);
                display_item(r,v,pot+vec3(0.,.125,0.),vec3(.033,.023,.032),wood*1.65,true,h,n,tint);
                display_item(r,v,pot-vec3(.123,-.028,0.),vec3(.046,.063,.023),glaze,true,h,n,tint);
                vec3 local=r-pot;
                local.x-=.87*local.y;
                display_item(local,v-vec3(.87*v.y,0.,0.),vec3(.097,.051,.0),vec3(.027,.084,.026),glaze,false,h,n,tint);
                display_item(r,v,vec3(.0,.972,-.197),vec3(.119,.02,.074),wood,true,h,n,tint);
                display_item(r,v,vec3(.0,1.012,-.197),vec3(.081,.036,.049),vec3(1.13,.685,.189),true,h,n,tint);
            }else if(setting==0){
                vec3 vase=vec3(.045*cos(j),.952,.13+.064*cos(j*2.));
                display_item(r,v,vase+vec3(0.,.069,0.),vec3(.066,.069,.061),vec3(.221,.404,.362),false,h,n,tint);
                for(int bud=0;bud<3;bud++){
                    float a=float(bud)-1.;
                    vec3 head=vase+vec3(.092*a,.292-.055*abs(a),a==0.?0.:-.041);
                    display_item(r,v,mix(vase,head,.67),vec3(.025,.094,.031),vec3(.218,.395,.126),true,h,n,tint);
                    display_item(r,v,head-vec3(-a*.043,.061,0.),vec3(.083,.029,.054),vec3(.418,.674,.229),true,h,n,tint);
                    display_item(r,v,head,vec3(.052,.057,.049),bud==0?vec3(1.26,.837,.263):vec3(1.31,.416,.107),true,h,n,tint);
                }
            }else if(setting==1){
                vec3 bottle=vec3(.012,.952,.212);
                if(runner){
                    vec3 card=vec3(-.026,1.112,-.127);
                    display_item(r,v,card,vec3(.086,.16,.025),wood*1.53,false,h,n,tint);
                    display_item(r,v,card-vec3(0.,0.,.027),vec3(.072,.144,.006),cream,false,h,n,tint);
                    display_item(r,v,card-vec3(0.,-.073,.035),vec3(.047,.021,.005),wood,false,h,n,tint);
                }
                vec3 green=vec3(.118,.328,.202);
                display_item(r,v,bottle+vec3(0.,.092,0.),vec3(.048,.092,.046),green,false,h,n,tint);
                display_item(r,v,bottle+vec3(0.,.215,0.),vec3(.022,.058,.021),green,false,h,n,tint);
                display_item(r,v,bottle+vec3(0.,.081,0.),vec3(.049,.037,.047),cream,false,h,n,tint);
            }
        }
        if(h<previous){
            n.xz=n.xz*turn;
            if(i>=9)n=n.zyx;
        }
    }
    p=o+d*h;
    vec3 lighting=vec3(.055,.067,.088);
    vec3 emission=vec3(0.);
    // Shared pendants, including their cords and the occlusion by furniture.
    for(int i=0;i<9;i++){
        float j=float(i);
        vec3 lamp=vec3(2.31+4.68*j,2.4+.16*cos(j*3.),1.92+.48*sin(j*4.));
        if(i==7)lamp=vec3(2.173,2.237,5.529);
        if(i==8)lamp=vec3(2.62,2.547,10.45);
        vec3 amber=mix(vec3(1.,.633,.325),vec3(1.,.821,.623),fract(.617*j+.1));
        vec3 u=lamp-p;
        float r2=dot(u,u);
        float direct=max(0.,dot(n,u)*inversesqrt(r2+.001));
        lighting+=on*amber*(.23+direct)*2.12/(1.38+r2);
        // Brass ceiling cup and a weighted cord terminate on the actual
        // ceiling hit, even when the globe is outside the camera frustum.
        bool linen=i==7 || i==2 || i==5;
        float depth=dot(lamp-o,d);
        vec2 shift=lamp.xz-o.xz;
        float cord_t=dot(shift,d.xz)/max(.0001,dot(d.xz,d.xz));
        float blur=clamp(pixel*(.97+.54*max(.0,cord_t)),.003,.154);
        float cord_y=o.y+d.y*cord_t;
        if(cord_t>.01 && cord_t<h+.02 && cord_y>lamp.y+.064 && cord_y<3.824){
            float cord=length(shift-d.xz*cord_t);
            float line=1.-smoothstep(.0,.011+blur,cord);
            float neck=1.-smoothstep(.023,.042+blur,cord);
            float cup=1.-smoothstep(.058,.096+blur,cord);
            float joint=max(neck*step(cord_y,lamp.y+.182),cup*step(3.716,cord_y));
            float cable=line*min(1.,.017/blur);
            lighting*=1.-.86*max(cable,joint);
            emission+=on*amber*joint*(.091+.19*line);
        }
        if(depth<.02 || depth>h+.12)continue;
        vec3 q=o+depth*d-lamp;
        float radius=length(q*vec3(1.,1.26,1.));
        float edge=1.-smoothstep(.158-blur,.158+blur,radius);
        vec2 crossbar=normalize(vec2(d.z,-d.x)+vec2(.00001));
        float side=abs(dot(q.xz,crossbar));
        float power=edge*(1.12+2.67*exp(-radius*radius*51.));
        if(linen){
            float rim=max(side-(.201-.378*q.y),abs(q.y)-.131);
            float shade=1.-smoothstep(-blur,blur,rim);
            float seam=1.-smoothstep(.003,.016+blur,abs(abs(q.y)-.119));
            float fold=cos(side*158.)*(1.-smoothstep(.006,.026,blur));
            power=shade*(1.53+.18*fold-.91*seam+.67*exp(-radius*radius*52.));
            amber*=vec3(1.,.728,.482);
        }
        emission+=on*amber*(power+.323*exp(-radius*radius*11.));
    }
    float ambient=.77+.23*smoothstep(.15,.83,p.y);
    lighting+=on*vec3(.164,.127,.106)*exp(-abs(p.y-1.05)*2.9);
    if(floor_hit && h>=room_depth-.0001)ambient*=1.-min(shadow,.84);
    vec3 result=tint*tint*lighting*ambient+emission;
    if(glass.x<h)result=result*(1.-glass.y)+vec3(1.,.928,.81)*glass.z*(.06+.94*on);
    return result;
}

// D88B. Gallery references show pale timber, buttoned black booths,
// dark tiles, a brick return under ceiling spots and a wood counter.
// Coordinates in metres relative to Katedralna.SHORT, +z into the room.
// The table layout is estimated. Door jambs and floor are measured.
vec3 efes_room(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=vec2(.909492,-.415722),inside=vec2(-axis.y,axis.x);
    vec2 offset=point.xz-vec2(59.455,-32.258);
    vec3 o=vec3(dot(offset,axis),point.y,dot(offset,inside));
    vec3 d=vec3(dot(look.xz,axis),look.y,dot(look.xz,inside));
    vec3 limit=mix(vec3(.228,2.617,.176),vec3(6.054,6.214,6.83),step(vec3(.0),d));
    vec3 safe=mix(vec3(-1.),vec3(1.),step(vec3(.0),d))*max(abs(d),vec3(.00001));
    vec3 times=(limit-o)/safe;
    float h=min(times.x,min(times.y,times.z));
    vec3 n=-sign(safe)*step(times,vec3(h+.00001));
    vec3 wall=o+d*h;
    vec3 pale=vec3(.887,.653,.395),oak=vec3(.562,.283,.114),black=vec3(.119,.103,.096);
    vec3 leather=vec3(.148,.133,.119),enamel=vec3(.87,.833,.761);
    vec3 steel=vec3(.447,.496,.506),brick=vec3(.517,.206,.103);
    vec3 dye=vec3(.331,.341,.322);
    vec3 tmp;
    float aa=clamp(pixel,.002,.07);
    if(n.y>.5){
        vec2 st=wall.xz/.54;
        vec2 edge=abs(fract(st)-.5);
        float tile=display_rand(floor(st));
        dye=vec3(.114,.129,.135)*(.78+.36*tile);
        dye+=.059*smoothstep(.479-aa,.5+aa,max(edge.x,edge.y))*(1.-smoothstep(.006,.045,aa));
    }else if(n.y<-.5){
        dye=enamel*(.73+.22*smoothstep(.02,.137,min(abs(wall.x-2.37),abs(wall.x-4.01))));
    }else if(n.x<-.5 || (n.z<-.5 && wall.x>4.93)){
        float u=wall.x+wall.z;
        vec2 st=vec2(u/.248,wall.y/.081);
        st.x+=floor(st.y)*.5;
        float fired=display_rand(floor(st));
        vec2 joint=abs(fract(st)-.5);
        float mortar=smoothstep(.45-aa,.52+aa,max(joint.x,1.08*joint.y));
        mortar=mix(mortar,.15,smoothstep(.018,.067,aa));
        dye=mix(brick*(.71+.52*fired),vec3(.621,.494,.392),.81*mortar);
        if(wall.y<2.77 || wall.y>5.87)dye=black;
    }else if(n.x>.5){
        dye=wall.y<3.41?oak*.58:vec3(.629,.603,.527);
        if(wall.y>4.01 && wall.y<5.198 && wall.z>1.41){
            float card=fract((wall.z-1.41)*.756);
            if(card<.72)dye=card<.044 || card>.679 || wall.y<4.069 || wall.y>5.139?black:vec3(.443,.501,.448);
        }
    }
    // Side returns of the actual recessed stair. Beyond the door an
    // uninterrupted 1.22 m aisle leads towards the counter.
    if(o.z<.3){
        display_item(o,d,vec3(3.202,4.307,.615),vec3(.611,1.69,.485),vec3(.48,.418,.331),false,h,n,dye);
    }
    // Through the glass of the two outer arches the blinds are .155 m
    // behind the frames. A gap to the jambs reveals the rest of the room.
    float blind_hit=-1.;
    float roast_hit=-1.;
    float rack_hit=-1.;
    if(o.z<.3 && d.z>.01){
        float x=o.x<3.2?1.224:5.18;
        float hem=x<3.?4.617:4.886;
        float t=(.331-o.z)/d.z;
        vec3 q=o+d*t;
        float lateral=abs(q.x-x);
        if(t<h && q.y>hem && q.y<5.283 && lateral<.536){
            h=t;blind_hit=h;n=vec3(0.,0.,-1.);
            float v=q.y-hem;
            float reed=cos(148.*v)*(1.-smoothstep(.009,.033,aa));
            float joint=1.-smoothstep(.006,.019+aa,abs(fract(v/.113)-.5)*.113);
            dye=vec3(.727,.605,.431)*(.89+.054*reed-.176*joint);
            if(v<.025 || v>.25 && lateral>.503)dye=oak;
        }
        display_item(o,d,vec3(x,hem,.331),vec3(.537,.018,.018),oak,false,h,n,dye);
        display_item(o,d,vec3(x+(x<3.?1.:-1.)*.493,4.866,.303),vec3(.004,.379,.004),steel,false,h,n,dye);
    }
    // Open kitchen. Backlit panels above three vertical spits and
    // a dark steel worktop. No lettering or simulated price lists.
    if(intersect_box(o,d,vec3(3.19,4.22,5.576),vec3(2.455,1.604,1.254),tmp)<h){
        display_item(o,d,vec3(3.219,3.126,4.973),vec3(1.945,.509,.363),oak,false,h,n,dye);
        display_item(o,d,vec3(3.219,3.661,4.973),vec3(2.037,.041,.421),black,false,h,n,dye);
        display_item(o,d,vec3(3.219,3.58,4.574),vec3(1.945,.014,.028),steel,false,h,n,dye);
        display_item(o,d,vec3(3.105,3.608,6.517),vec3(1.87,.991,.281),steel*.65,false,h,n,dye);
        display_item(o,d,vec3(3.105,4.052,6.168),vec3(1.832,.506,.101),black,false,h,n,dye);
        display_item(o,d,vec3(3.198,4.84,5.922),vec3(1.965,.337,.377),black,false,h,n,dye);
        for(int j=0;j<3;j++){
            float f=float(j)-1.;
            vec3 c=vec3(3.174+.484*f,4.065,5.863);
            // The spindle and stainless casing join the drip tray
            // to the canopy. Solve the taper in local spit coordinates.
            display_item(o,d,c,vec3(.022,.461,.022),steel,false,h,n,dye);
            display_item(o,d,c+vec3(.222,0.,.122),vec3(.024,.457,.129),steel,false,h,n,dye);
            display_item(o,d,c+vec3(0.,-.404,0.),vec3(.223,.038,.181),steel,false,h,n,dye);
            display_item(o,d,c+vec3(0.,.396,0.),vec3(.217,.044,.155),steel,false,h,n,dye);
            display_item(o,d,c+vec3(0.,.011,.169),vec3(.171,.313,.021),brick,false,h,n,dye);
            vec3 uvw=o-c;
            float k=.107+.019*f;
            float r=.128+k*uvw.y;
            float qa=dot(d.xz,d.xz)-k*k*d.y*d.y;
            float qb=dot(d.xz,uvw.xz)-k*d.y*r;
            float qc=dot(uvw.xz,uvw.xz)-r*r;
            float disc=qb*qb-qa*qc;
            if(disc>.0 && qa>.001){
                float reach=(-qb-sqrt(disc))/qa;
                vec3 at=uvw+reach*d;
                if(abs(at.y)<.329-.019*f && reach>.0 && reach<h){
                    h=reach;
                    roast_hit=reach;
                    n=normalize(vec3(at.x,-k*(.128+k*at.y),at.z));
                    float stripe=sin(211.*at.y+sin(11.*at.y+at.x*28.)+f);
                    dye=j==1?vec3(.583,.255,.119):vec3(.677,.418,.213);
                    dye*=.91+.151*stripe*(1.-smoothstep(.006,.036,aa));
                }
            }
            display_item(o,d,vec3(3.19+1.285*f,4.841,5.536),vec3(.623,.281,.012),vec3(-2.),false,h,n,dye);
        }
        display_item(o,d,vec3(2.14,3.799,4.932),vec3(.146,.12,.112),black,false,h,n,dye);
        display_item(o,d,vec3(3.219,2.69,4.61),vec3(1.953,.077,.034),black,false,h,n,dye);
        display_item(o,d,vec3(3.219,3.529,4.599),vec3(1.953,.018,.016),pale,false,h,n,dye);
        if(h>0. && abs((o+h*d).z-4.61)<.003)rack_hit=h;
    }
    // The front tables are at different depths and seat pairs along
    // different axes. Farther booths share the same central aisle.
    for(int j=0;j<4;j++){
        bool across=j==0 || j==3;
        bool left=j==1 || j==3;
        vec3 table=vec3(left?5.136:1.216,3.386,j==0?1.081:(j==1?1.416:(j==2?3.386:3.47)));
        if(intersect_box(o,d,table-vec3(0.,.231,0.),vec3(.997,.545,.963),tmp)>h)continue;
        vec3 top=across?vec3(.406,.041,.509):vec3(.511,.041,.386);
        display_item(o,d,table,top,pale,false,h,n,dye);
        display_item(o,d,table-vec3(0.,.072,0.),top-vec3(.041,.009,.041),oak,false,h,n,dye);
        for(int k=0;k<4;k++){
            vec2 dir=vec2(mod(float(k),2.),floor(float(k)*.5))*2.-1.;
            vec2 leg=dir*(top.xz-.062);
            display_item(o,d,table+vec3(leg.x,-.4,leg.y),vec3(.041,.369,.041),pale,false,h,n,dye);
        }
        for(int k=0;k<2;k++){
            float a=float(2*k-1);
            vec3 side=across?vec3(a,0.,0.):vec3(0.,0.,a);
            bool chair=(j==1 && k==0) || j==2;
            vec3 seat=table+side*.61-vec3(0.,.372,0.);
            vec3 size=across?vec3(.239,.074,.448):vec3(chair?.243:.432,.074,.228);
            if(intersect_box(o,d,seat+vec3(0.,.106,0.),size+vec3(.16,.493,.16),tmp)>h)continue;
            display_item(o,d,seat,size,leather,false,h,n,dye);
            if(chair){
                // Freestanding chairs have four feet and two back rails.
                for(int l=0;l<4;l++){
                    float dx=(mod(float(l),2.)-.5)*.402;
                    float dz=(floor(float(l)*.5)-.5)*.379*a;
                    bool rear=l>=2;
                    display_item(o,d,seat+vec3(dx,rear?.079:-.203,dz),vec3(.026,rear?.474:.192,.026),oak,false,h,n,dye);
                }
                display_item(o,d,seat+side*.19+vec3(0.,.487,0.),vec3(.206,.061,.035),pale,false,h,n,dye);
                display_item(o,d,seat+side*.19+vec3(0.,.279,0.),vec3(.206,.129,.035),leather,false,h,n,dye);
            }else{
                display_item(o,d,seat-vec3(0.,.234,0.),size+vec3(-.037,.089,-.038),black,false,h,n,dye);
                display_item(o,d,seat+side*.22+vec3(0.,.28,0.),across?vec3(.071,.339,.461):vec3(.451,.339,.078),leather,false,h,n,dye);
            }
        }
        // Condiments in a shallow tray. The lower bundle of napkins
        // and the small plate are offset from the line of the mullion.
        vec3 tray=table+vec3(left?.197:-.19,.057,.105);
        display_item(o,d,tray,vec3(.145,.016,.096),oak,false,h,n,dye);
        for(int k=0;k<2;k++){
            vec3 sauce=tray+vec3(.085*float(k)-.097,.105,-.027);
            vec3 glaze=k==0?vec3(.694,.091,.063):vec3(.863,.55,.093);
            display_item(o,d,sauce,vec3(.035,.099,.037),glaze,true,h,n,dye);
            display_item(o,d,sauce+vec3(0.,.095,0.),vec3(.013,.029,.013),enamel,false,h,n,dye);
        }
        display_item(o,d,tray+vec3(.082,.081,.013),vec3(.044,.067,.067),enamel,false,h,n,dye);
        display_item(o,d,tray+vec3(.082,.057,-.054),vec3(.052,.038,.009),steel,false,h,n,dye);
        if(j!=1)display_item(o,d,table+vec3(.115,.062,-.117),vec3(.137,.024,.137),enamel,true,h,n,dye);
    }
    // Estimate a pair of amber opal wall lights in the gaps beside
    // the framed panels. The lower shade clears the roller blind from
    // street level. Both panes and the door use the same positions.
    float fixture_x=o.x+d.x*(2.526-o.z)/max(.001,d.z);
    vec3 opal=vec3(fixture_x<3.2?.395:5.887,4.76,2.526);
    float wall_side=fixture_x<3.2?-1.:1.;
    float fixture_hit=-1.;
    if(intersect_box(o,d,opal,vec3(.207,.267,.155),tmp)<h){
        display_item(o,d,opal+vec3(.145*wall_side,.053,.0),vec3(.024,.146,.069),black,false,h,n,dye);
        display_item(o,d,opal+vec3(.083*wall_side,.129,.0),vec3(.093,.016,.027),steel,false,h,n,dye);
        display_item(o,d,opal+vec3(0.,.109,0.),vec3(.076,.03,.076),black,true,h,n,dye);
        display_item(o,d,opal-vec3(0.,.125,0.),vec3(.054,.021,.054),black,true,h,n,dye);
        display_item(o,d,opal,vec3(.095,.143,.095),vec3(-1.),true,h,n,dye);
        if(dye.x<-.5 && dye.x> -1.5)fixture_hit=h;
    }
    vec3 lamps=vec3(.0);
    for(int j=0;j<4;j++){
        vec3 c=vec3(j%2==0?1.378:5.086,6.192,j<2?1.422:3.413);
        display_item(o,d,c,vec3(.137,.032,.137),steel,true,h,n,dye);
        display_item(o,d,c-vec3(0.,.021,0.),vec3(.089,.026,.089),vec3(-1.),true,h,n,dye);
    }
    vec3 p=o+d*h;
    float facing=clamp(dot(n,-d),0.,1.);
    bool menu=dye.r< -1.5;
    bool lamp=dye.r<-.5;
    bool steelwork=abs(dye.x-steel.x)<.001;
    bool upholstery=abs(dye.x-leather.x)<.001;
    bool wood=abs(dye.x-pale.x)<.001 || abs(dye.x-oak.x)<.001;
    float access=.47+.53*smoothstep(.0,.44,min(min(p.x-.222,6.064-p.x),6.85-p.z));
    float spec=.0;
    if(menu){
        vec2 st=vec2(p.x-3.19,p.y-4.841);
        vec2 uv=vec2(abs(fract(st.x/1.285+.5)-.5),st.y);
        float bold=smoothstep(.129,.163,uv.y);
        float columns=abs(fract(st.x*2.33)-.5);
        float line=smoothstep(.117,.35,abs(fract(st.y*18.)-.5))*(1.-smoothstep(.41,.437,columns));
        line*=.48+.52*(1.-smoothstep(.016,.038,aa));
        dye=mix(enamel,brick,bold*.91+line*.54*(1.-bold));
        if(uv.x>.44 || uv.y<-.205)dye=oak;
        lamps=dye*vec3(.618,.573,.521);
    }else if(lamp){
        dye=enamel;
        lamps=vec3(2.42,1.61,.908);
    }else if(upholstery){
        vec2 uv=vec2(p.x+p.z,p.y)*vec2(4.44,6.82);
        uv.x+=.5*floor(uv.y);
        vec2 button=fract(uv)-.5;
        float sag=dot(button,button);
        float tuft=exp(-sag*34.);
        dye*=.62+.58*smoothstep(.003,.084,sag);
        n=normalize(n+vec3(button.x*abs(n.z),button.y,button.x*abs(n.x))*tuft*1.76);
        spec+=.075*(1.-tuft)*pow(1.-facing,2.);
    }else if(wood){
        float grain=cos((p.y+.181*p.z)*134.+sin(p.x*12.)+3.03*cos(p.y*8.15+p.x*4.12));
        dye*=.969+.069*grain*(1.-smoothstep(.007,.041,aa));
    }
    if(abs(h-blind_hit)<.001){
        access*=.88;
        lamps+=vec3(.194,.154,.103);
    }
    if(abs(h-rack_hit)<.001){
        float rail=abs(fract(4.5*p.y)-.5);
        dye*=.75+.25*smoothstep(.0,.13,rail);
    }
    if(abs(h-roast_hit)<.001){
        lamps+=vec3(1.807,.89,.515)*(.49+.51*facing);
        spec+=.114*pow(max(0.,dot(n,normalize(vec3(.58,.13,-.804)))),5.);
    }
    if(steelwork){
        vec3 reflection=reflect(d,n);
        float strip=exp(-116.*pow(abs(reflection.x-.107),2.));
        lamps+=vec3(.612,.701,.758)*(.61+strip);
        spec+=.168*strip;
    }
    if(p.z<4.326 && p.y<3.811){
        // Warm horizontal return off pale tops and side walls.
        float side_light=1.-abs(n.y);
        lamps+=vec3(1.,.781,.518)*(.14+.45*side_light);
        if(upholstery){
            float shine=exp(-17.*pow(abs(reflect(d,n).y-.28),2.));
            spec+=.025+.054*shine;
        }
    }
    vec3 scatter=vec3(.0);
    for(int j=0;j<2;j++){
        vec3 v_wall=vec3(j==0?.395:5.887,4.76,2.526)-p;
        float span2=dot(v_wall,v_wall);
        float wash=max(.0,dot(n,v_wall)*inversesqrt(max(.0001,span2)));
        lamps+=vec3(1.,.592,.238)*(.121+.879*wash)*.952/(.129+span2);
    }
    float reach=dot(opal-o,d);
    vec3 miss=o+reach*d-opal;
    if(reach>0. && reach<h+.147){
        float r2=dot(miss,miss);
        scatter=vec3(1.,.566,.201)*(.468*exp(-r2*11.4)+.107*exp(-r2*2.36));
    }
    vec3 floor_tint=vec3(.0);
    for(int j=0;j<4;j++){
        float x=j%2==0?1.378:5.086;
        vec3 source=vec3(x,5.891,j<2?1.422:3.413);
        vec3 centre_spot=source+vec3(0.,.28,0.);
        float spot=dot(centre_spot-o,d);
        vec3 q=o+spot*d-centre_spot;
        if(spot>.0 && spot<h+.098)
            scatter+=vec3(.626,.391,.174)*(.37*exp(-dot(q,q)*17.)+.103*exp(-dot(q,q)*3.41));
        vec3 v=source-p;
        float distance2=dot(v,v);
        vec3 l=normalize(v);
        float downward=smoothstep(-.13,.77,l.y);
        float diffuse=.122+.878*max(0.,dot(n,l));
        float glare=pow(max(0.,dot(n,normalize(l-d+vec3(.00001)))),upholstery?19.:32.);
        float energy=(.54+3.46*downward)/(.76+distance2);
        if(p.y<3.343){
            vec3 centre=vec3(j%2==0?1.216:5.136,3.386,j==0?1.081:(j==1?1.416:(j==2?3.386:3.47)));
            vec2 delta=(p+v*((centre.y-p.y)/max(v.y,.013))-centre).xz;
            energy*=.23+.77*smoothstep(.309,.65,max(abs(delta.x),abs(delta.y)));
            if(p.y<2.622){
                access*=.21+.79*smoothstep(.11,.62,length(p.xz-centre.xz));
                floor_tint+=vec3(.136,.071,.032)*pow(max(0.,dot(n,normalize(l-d+vec3(.00001)))),16.);
            }
        }
        lamps+=vec3(1.,.736,.475)*energy*diffuse;
        spec+=glare*energy*(steelwork?.61:(upholstery?.211:.045));
    }
    // A row of warm accent lights rakes down the exposed brick wall.
    float station=mod(p.z-.47,1.271)-.636;
    float accent=exp(-abs(5.18-p.y)*1.03-abs(6.054-p.x)*2.68);
    lamps+=vec3(1.,.487,.178)*accent*(.265+1.754*exp(-station*station*6.));
    lamps+=vec3(.985,.714,.439)*.74*exp(-.51*abs(5.578-p.z));
    vec3 base=mix(dye*dye,dye,.135);
    vec3 lit=base*(vec3(.113,.097,.069)+lamps)*access+floor_tint+vec3(1.,.817,.611)*spec;
    if(lamp)lit=menu?mix(lit,lamps,.82):lamps;
    if(abs(h-fixture_hit)<.001)lit=vec3(3.83,2.19,.86)*(.468+.709*facing);
    return base*vec3(.039,.057,.086)*access+on*(lit+scatter);
}

// The two D88B return windows, the side of the hotel and the lower
// windows of W2 share the street. Intersect their planes in metres,
// clipping the short D88B frontage before testing the farther row.
vec3 efes_return(vec3 point,vec3 ray,float pixel,vec3 sky){
    vec2 axis=vec2(.909492,-.415722),outward=vec2(axis.y,-axis.x);
    vec2 delta=point.xz-vec2(59.455,-32.258);
    vec2 origin=vec2(dot(delta,axis),dot(delta,outward));
    vec2 r=vec2(dot(ray.xz,axis),dot(ray.xz,outward));
    float div=r.x-.08*r.y;
    float t=(6.455-origin.x+.08*origin.y)/max(div,.0001);
    float along=origin.y+r.y*t;
    bool side=t>.0 && along<6.016;
    if(!side){
        div=.395*r.y-r.x;
        t=(origin.x+12.13-.395*origin.y)/max(div,.0001);
        along=origin.y+t*r.y;
    }
    float high=point.y+t*ray.y;
    vec3 pavement=mix(vec3(.029,.044,.075),vec3(.143,.195,.312),smoothstep(-.28,.0,ray.y));
    vec3 beyond=mix(pavement,sky,smoothstep(-.064,.043,ray.y));
    if(t<.001 || along>54.56 || high>15.)return beyond;
    float edge=min(min(along-(side?-.10:11.91),(side?6.:54.3)-along),min(high-1.91,(side?12.42:14.56)-high));
    if(edge<-.27)return beyond;
    vec2 bay;
    bool wing=along>29.27;
    if(side)bay=along<3.19?vec2(1.796,1.023):vec2(4.633,1.023);
    else if(!wing){
        bay=along<16.?(vec2(13.125,.689)):(along<21.?vec2(18.849,.857):(along<26.?vec2(23.909,1.065):vec2(27.822,.844)));
    }else if(high>6.36){
        bay=vec2(along<37.?(along<32.8?30.805:34.51):(along<45.12?(along<41.?39.18:43.125):(along<49.62?47.462:52.01)),.692);
    }else{
        bay=along<38.3?(along<32.19?vec2(30.79,.912):(along<35.18?vec2(33.59,.971):vec2(36.77,.985))):
            (along<43.95?(along<41.08?vec2(39.71,.94):vec2(42.41,.926)):
            (along<47.57?vec2(45.725,1.279):(along<50.35?vec2(48.92,.926):vec2(52.08,1.31))));
    }
    float mid=side?3.97:(wing?(high>6.36?9.25:4.34):3.738);
    float half_h=side?1.605:(wing?(high>6.36?1.586:1.398):1.439);
    vec2 q=vec2(along-bay.x,high-mid);
    float blur=clamp(.024+.78*pixel+.0023*t/max(.15,abs(div)),.038,.36);
    float opening=max(abs(q.x)-bay.y,abs(q.y)-half_h);
    float pane=1.-smoothstep(-blur,blur,opening);
    float casing=1.-smoothstep(.047,.094+blur,abs(opening-.09));
    float rail=smoothstep(.011,.069+.64*blur,min(abs(q.x),abs(q.y-.528)));
    vec2 bulb=q-vec2(.366,.281);
    float halo=exp(-dot(bulb,bulb)*2.1);
    float source=exp(-dot(bulb,bulb)/(.027+blur*blur));
    float falloff=smoothstep(-half_h,.02,q.y);
    float occupancy=high>6.36?.061:.79+.207*cos(4.19*bay.x);
    vec3 wall=vec3(.089,.122,.195)*(.66+.393*smoothstep(2.1,5.69,high)+.69*casing);
    vec3 shop=vec3(.009,.019,.045)+vec3(1.,.497,.158)
        *occupancy*(.136+.629*halo+1.822*source)*(.26+.74*falloff)*rail;
    float cover=smoothstep(-.176,.176,edge)*smoothstep(.043,.16,abs(div));
    return mix(beyond,mix(wall,shop,pane),cover);
}

// D658, former district offices. Window stations and the .213 m reveal
// come from the standing facade. The furnished studies are interpretive.
// Reuse each pair's world frame for the furniture, fittings and shadows.
vec3 palace_office(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=vec2(.908136,-.418674),inside=vec2(-axis.y,axis.x);
    vec2 delta=point.xz-vec2(-.5,6.17);
    float station=dot(delta,axis);
    bool study=station>26.59;
    bool hall=!study && station>20.;
    bool small=station<7.77;
    bool west=!hall && !study;
    float start=study?26.73:(hall?26.37:(small?4.7:7.89));
    float side=hall?-1.:1.;
    float width=small?2.91:(study?6.86:6.16);
    float deep=hall?5.82:(study?4.82:(small?3.37:4.29));
    vec3 o=vec3((station-start)*side,point.y,dot(delta,inside));
    vec3 d=vec3(dot(look.xz,axis)*side,look.y,dot(look.xz,inside));
    vec3 limit=mix(vec3(.0,.47,.03),vec3(width,3.83,deep),step(vec3(0.),d));
    vec3 safe=mix(vec3(-1.),vec3(1.),step(vec3(0.),d))*max(abs(d),vec3(.00001));
    vec3 t=(limit-o)/safe;
    float h=min(t.x,min(t.y,t.z));
    vec3 n=-sign(d)*step(t,vec3(h+.00001));
    vec3 wall=o+d*h;
    float aa=clamp(pixel*1.24,.002,.091);
    vec3 oak=vec3(.532,.319,.182),walnut=vec3(.355,.185,.111),brass=vec3(.914,.634,.268);
    vec3 paper=vec3(.913,.821,.652),leather=vec3(.375,.117,.081),ink=vec3(.102,.144,.146);
    vec3 dye=hall?vec3(.818,.747,.648):(west?vec3(.695,.666,.51):vec3(.85,.788,.682));
    float recess=1.;
    float archive_depth=-1.;
    if(abs(n.y)<.5){
        float u=abs(n.x)>.5?wall.z:wall.x;
        // Woven wall cloth is quieter than the illuminated plaster behind
        // the desk. Integration along the ray keeps its seams in perspective.
        if(abs(n.x)>.5){
            float repeat_u=abs(fract(u*1.94)-.5);
            float stripe=1.-smoothstep(.008,.028+aa,repeat_u);
            dye*=vec3(.714,.79,.78)*(.92+.047*cos(u*12.19)-.18*stripe);
        }
        float mould=abs(wall.y-1.42);
        if(wall.y<1.38){
            float panel=abs(fract(u*1.42)-.5);
            dye=mix(walnut,oak,.54+.35*smoothstep(.35-aa,.43+aa,panel));
        }
        if(mould<.046 || wall.y<.59)dye=walnut;
        if(abs(mould-.047)<.009)dye=brass;
        if(wall.y>3.51)dye=paper*(.72+.21*cos(91.*(wall.y-3.51))*(1.-smoothstep(.01,.05,aa)));
        if(abs(n.x)>.5 && abs(u-deep*.62)<.58 && wall.y<2.82){
            // Closed panel door, with stepped lining and a brass knob.
            vec2 panel=abs(vec2(u-deep*.62,wall.y-1.57));
            dye=panel.x>.514 || wall.y>2.733?oak:walnut;
            if(panel.x<.4 && abs(panel.y-.551)<.395)dye=oak*.83;
            if(length(vec2(panel.x-.452,wall.y-1.49))<.037)dye=brass;
        }
    }else if(n.y>.5){
        vec2 plank=wall.xz*vec2(4.2,.68);
        plank.y+=floor(plank.x)*.413;
        float tone=display_rand(floor(plank));
        vec2 seams=abs(fract(plank)-.5);
        dye=oak*(.62+.42*tone)*(1.-.33*smoothstep(.466-aa,.51+aa,max(seams.x,seams.y)));
    }else dye=paper;

    // Archive press. Broad empty spaces alternate with individual sets
    // of ledgers. Intersect only the nearest spine and its shelf board.
    float archive=study?4.9:(hall?1.42:4.32);
    if(!small && d.z>.01){
        float z=deep-.398;
        float reach=(z-o.z)/d.z;
        vec3 q=o+d*reach;
        float span=hall?1.12:1.324;
        if(reach<h && abs(q.x-archive)<span && q.y<3.115){
            h=reach;archive_depth=reach;n=vec3(0.,0.,-1.);dye=walnut;
            float dx=q.x-archive;
            float y=q.y-1.23;
            float rail=abs(abs(dx)-span);
            if(y<0.){
                float seam=abs(fract(dx*1.55)-.5);
                if(seam<.396 && y<-.093 && y>-.683)dye=oak*.81;
                if(abs(y+.303)<.033 && seam>.286 && seam<.36)dye=brass;
            }else if(rail>.064 && y<1.787 && abs(dx)>.038){
                float row=floor(y/.447);
                float rise=mod(y,.447);
                float group=display_rand(vec2(row,sign(dx)));
                float stride=.078+.055*group;
                float col=floor(dx/stride);
                float random=display_rand(vec2(col,row*13.4));
                float height=.229+.162*random;
                float u=abs(fract(dx/stride)-.5);
                dye=walnut*.50;
                if(rise<.043)dye=oak;
                else if(rise<height+.042 && u<.48 && random>.092 && !(row==2. && dx<-.68)){
                    dye=random>.81?paper:(random>.52?leather:(random>.32?ink:oak));
                    float band=abs(rise-height*.71-.033);
                    if(band<.034 && u<.37 && random<.83)
                        dye=mix(dye,random>.52?paper:brass,.55+.23*group);
                    if(abs(rise-.082)<.008)dye=brass;
                    float roll=sqrt(max(.0,1.-u*u*4.));
                    float foil=1.-smoothstep(.009,.058,aa);
                    dye*=.59+.42*roll+.107*cos(row*13.9+col*4.5);
                    dye+=vec3(.157,.098,.043)*foil*exp(-136.*(u-.264)*(u-.264));
                    if(random>.39 && abs(rise-height*.96)<.006)dye+=brass*.33*foil;
                }
                dye=mix(dye,mix(oak,walnut,.55),.49*smoothstep(.009,.058,aa));
                // An overhanging rail keeps the upper spine and rear board
                // in shade while the lower gilding catches the task lamp.
                recess=.98-.74*smoothstep(.123,.405,rise);
            }
            if(abs(y-.022)<.053 || y>1.786)dye=oak;
            if(abs(y-.051)<.009 || abs(y-1.84)<.009)dye=brass;
            for(int j=0;j<3;j++)
                display_item(o,d,vec3(archive+float(j-1)*(span-.031),1.765,z-.045),
                    vec3(.034,1.291,.052),oak,false,h,n,dye);
            for(int j=0;j<5;j++)
                display_item(o,d,vec3(archive,1.25+.447*float(j),z-.039),
                    vec3(span,.024,.044),oak,false,h,n,dye);
        }
    }

    // Framed plan. The outer gilt slip and paper sit at three depths.
    float cx=hall?4.34:1.55;
    vec3 chart=vec3(cx,hall?2.391:2.324,deep-.082);
    vec3 tmp;
    if(intersect_box(o,d,chart,vec3(1.082,.683,.098),tmp)<h){
        display_item(o,d,chart,vec3(1.062,.653,.062),walnut,false,h,n,dye);
        display_item(o,d,chart-vec3(0.,0.,.062),vec3(1.013,.598,.012),brass,false,h,n,dye);
        display_item(o,d,chart-vec3(0.,0.,.077),vec3(.992,.577,.008),paper,false,h,n,dye);
        vec2 uv=(o+d*h-chart).xy;
        if(abs(uv.x)<.914 && abs(uv.y)<.495 && n.z<-.5){
            vec2 st=mat2(vec2(.901,.433),vec2(-.433,.901))*uv;
            vec2 street=abs(fract(st*vec2(5.,6.))-.5);
            float block=display_rand(floor(st*vec2(5.,6.)));
            float river=abs(uv.y-.23*sin(uv.x*3.4)-.067*cos(uv.x*6.2));
            float square=smoothstep(.028,.128,min(street.x,street.y));
            vec3 town=mix(oak*.81,vec3(.245,.408,.271),block);
            dye=mix(paper,town,square*.82);
            dye=mix(dye,vec3(.12,.295,.421),1.-smoothstep(.018,.038+aa,river));
        }
    }
    // Flat-file cabinet. Projecting cup pulls, moulded edges, inset
    // label holders, tied plans and a stack of buff document wallets.
    vec3 files=vec3(small?1.4:(hall?2.16:1.59),hall?1.32:1.578,hall?2.24:1.46);
    if(intersect_box(o,d,files-vec3(0.,.27,0.),vec3(1.18,.99,.63),tmp)<h){
        display_item(o,d,files-vec3(0.,.554,0.),vec3(.924,.554,.408),walnut,false,h,n,dye);
        display_item(o,d,files,vec3(.98,.043,.444),oak,false,h,n,dye);
        display_item(o,d,files-vec3(0.,.054,.437),vec3(.941,.007,.008),brass,false,h,n,dye);
        // Framed ends of the plan chest. The nearer side carries a
        // recessed field with two stepped rails beneath the overhang.
        float side_sign=sign(o.x-files.x);
        vec3 end=files+vec3(side_sign*.924,-.519,0.);
        if(intersect_box(o,d,end,vec3(.053,.472,.404),tmp)<h){
            display_item(o,d,end,vec3(.016,.411,.332),walnut*.64,false,h,n,dye);
            display_item(o,d,end+vec3(side_sign*.016,0.,0.),vec3(.008,.342,.254),oak*.69,false,h,n,dye);
            for(int j=0;j<2;j++){
                float a=float(2*j-1);
                display_item(o,d,end+vec3(0.,.411*a,0.),vec3(.041,.032,.361),oak,false,h,n,dye);
                display_item(o,d,end+vec3(0.,0.,.331*a),vec3(.039,.386,.033),oak,false,h,n,dye);
            }
            display_item(o,d,end+vec3(.023*side_sign,.195,0.),vec3(.021,.068,.084),brass,true,h,n,dye);
            display_item(o,d,end+vec3(.036*side_sign,.188,0.),vec3(.014,.039,.096),walnut,true,h,n,dye);
        }
        for(int j=0;j<5;j++){
            vec3 c=files-vec3(0.,.152+.183*float(j),.421);
            display_item(o,d,c,vec3(.867,.082,.022),oak*(.86+.113*sin(float(j)*1.41)),false,h,n,dye);
            display_item(o,d,c-vec3(0.,0.,.025),vec3(.116,.039,.008),brass,false,h,n,dye);
            display_item(o,d,c-vec3(0.,0.,.034),vec3(.092,.025,.003),paper,false,h,n,dye);
            for(int k=0;k<2;k++)
                display_item(o,d,c+vec3(float(k)-.5,.008,-.027),vec3(.083,.033,.036),brass,true,h,n,dye);
        }
        for(int j=0;j<4;j++){
            vec3 c=files+vec3(.391+.021*cos(float(j)*2.1),.072+.058*float(j),-.051);
            display_item(o,d,c,vec3(.244,.029,.177),j==2?leather:paper,false,h,n,dye);
            display_item(o,d,c-vec3(0.,.023,0.),vec3(.254,.006,.181),j==1?ink:oak,false,h,n,dye);
            display_item(o,d,c+vec3(-.093,0.,-.18),vec3(.008,.028,.004),walnut,false,h,n,dye);
        }
        for(int j=0;j<3;j++){
            vec3 c=files+vec3(-.069+.078*float(j),.25,-.163);
            display_item(o,d,c,vec3(.034,.209+.024*sin(float(j)*3.9),.121),j==2?leather:ink,false,h,n,dye);
            display_item(o,d,c+vec3(0.,.036,-.122),vec3(.025,.058,.003),paper,false,h,n,dye);
        }
    }

    // Writing desk and upholstered chair. Arch room has its own layout
    // and a different work surface, inset from the existing sill.
    vec3 desk=vec3(study?4.77:(hall?4.349:4.229),hall?1.411:1.315,hall?1.73:(study?1.48:2.23));
    if(!small && intersect_box(o,d,desk+vec3(0.,0.,.38),vec3(1.33,1.08,1.03),tmp)<h){
        display_item(o,d,desk,vec3(1.12,.042,.503),oak,false,h,n,dye);
        display_item(o,d,desk+vec3(0.,.047,.015),vec3(.943,.006,.339),hall?leather:ink,false,h,n,dye);
        display_item(o,d,desk-vec3(0.,.143,.337),vec3(1.034,.112,.104),walnut,false,h,n,dye);
        // The narrow fall-front drawer sits under a projecting lip.
        // Tapered runners at both ends leave its centre in deep shadow.
        if(study){
            display_item(o,d,desk-vec3(0.,.147,.447),vec3(.632,.094,.013),walnut*.511,false,h,n,dye);
            vec3 lid=o+h*d-desk;
            if(abs(lid.z+.46)<.0006){
                float bevel=max(abs(lid.x)-.592,abs(lid.y+.147)-.065);
                float rim=1.-smoothstep(.004,.012+aa*.39,abs(bevel));
                float curl=sin(lid.y*129.+.51*sin(lid.x*14.)+.224*sin(lid.x*31.));
                dye*=.924+.115*curl*(1.-smoothstep(.008,.025,aa));
                dye+=oak*rim*(.34-.223*sign(lid.y+.147));
            }
            display_item(o,d,desk-vec3(0.,.228,.464),vec3(.636,.011,.014),oak*.795,false,h,n,dye);
            display_item(o,d,desk-vec3(0.,.131,.468),vec3(.052,.031,.009),brass,true,h,n,dye);
            display_item(o,d,desk-vec3(0.,.134,.479),vec3(.011,.017,.007),ink,false,h,n,dye);
        }
        for(int j=0;j<2;j++){
            vec3 leg=desk+vec3(.834*float(2*j-1),-.429,0.);
            display_item(o,d,leg,vec3(.194,.422,.425),walnut,false,h,n,dye);
            display_item(o,d,leg-vec3(0.,.11,.428),vec3(.143,.216,.013),oak,false,h,n,dye);
            display_item(o,d,leg+vec3(0.,.25,-.443),vec3(.034,.031,.034),brass,true,h,n,dye);
        }
        if(hall){
            // Books on a two-tier reference rack, leaving sight of
            // the plan on the rear wall when seen from the arch.
            vec3 rack=desk+vec3(.204,.088,.231);
            display_item(o,d,rack,vec3(.54,.034,.127),walnut,false,h,n,dye);
            for(int j=0;j<7;j++){
                float f=float(j);
                float rise=.117+.06*display_rand(vec2(f,14.));
                vec3 spine=rack+vec3(.081*f-.074,rise+.034,0.);
                display_item(o,d,spine,vec3(.037,rise,.096),j==1||j==4?leather:ink,false,h,n,dye);
                display_item(o,d,spine-vec3(0.,.042,.097),vec3(.023,.037,.004),paper,false,h,n,dye);
            }
        }else{
            vec3 chair=desk+vec3(-.134,.275,.826);
            display_item(o,d,chair-vec3(0.,.50,.19),vec3(.313,.09,.289),leather,true,h,n,dye);
            display_item(o,d,chair,vec3(.315,.439,.081),oak,true,h,n,dye);
            display_item(o,d,chair-vec3(0.,0.,.052),vec3(.274,.361,.087),leather,true,h,n,dye);
            for(int j=0;j<2;j++){
                display_item(o,d,chair+vec3(.248*float(2*j-1),-.608,0.),vec3(.024,.509,.024),oak,false,h,n,dye);
            }
            for(int k=0;k<5;k++){
                float a=.464*float(k-2);
                display_item(o,d,chair+vec3(.233*sin(a),.31*cos(a),-.094),vec3(.012),brass,true,h,n,dye);
            }
        }
        // Open register, leather cover, page block and raised centre fold.
        vec3 centre=desk+vec3(-.104,.104,-.158);
        display_item(o,d,centre-vec3(0.,.037,0.),vec3(.311,.011,.183),leather,false,h,n,dye);
        for(int j=0;j<2;j++){
            vec3 c=centre+vec3(.146*float(2*j-1),0.,0.);
            display_item(o,d,c,vec3(.144,.035,.163),paper,false,h,n,dye);
            display_item(o,d,c+vec3(0.,.035,0.),vec3(.143,.016,.164),paper,true,h,n,dye);
        }
        vec3 pot=desk+vec3(hall?.37:-.546,.13,-.203);
        display_item(o,d,pot,vec3(.059,.086,.057),brass,true,h,n,dye);
        for(int j=0;j<3;j++){
            float a=float(j-1)*.231;
            mat3 tilt=mat3(vec3(cos(a),-sin(a),0.),vec3(sin(a),cos(a),0.),vec3(0.,0.,1.));
            vec3 stem;
            float dist=intersect_box((o-pot)*tilt,d*tilt,vec3(0.,.166,.013*float(j)),vec3(.007,.139,.007),stem);
            if(dist<h){h=dist;n=tilt*stem;dye=j==1?leather:ink;}
        }
    }
    // The arch reveals the side return when approached from the
    // tram. A brass clock stands clear of the plaster on a walnut rim.
    if(hall){
        vec3 centre=vec3(width-.052,2.273,1.176);
        display_item(o,d,centre,vec3(.102,.366,.366),walnut,true,h,n,dye);
        display_item(o,d,centre-vec3(.065,0.,0.),vec3(.062,.329,.329),brass,true,h,n,dye);
        display_item(o,d,centre-vec3(.109,0.,0.),vec3(.023,.288,.288),paper,true,h,n,dye);
        vec2 face=(o+d*h-centre).zy;
        float len=length(face);
        if(len<.287 && abs((o+d*h-centre).x+.122)<.021){
            float a=atan(face.x,face.y+.000001);
            float tick=abs(fract(a*1.909859+.5)-.5);
            if((tick<.058 && len>.207 && len<.259) ||
                (abs(dot(face,vec2(.932,.362)))<.009 && face.y>-.018 && len<.206) ||
                (abs(dot(face,vec2(.549,-.836)))<.013 && face.x>-.021 && len<.145))dye=ink;
            if(len<.021)dye=brass;
        }
    }

    // Side returns. In the arch the cabinet stands between the clock and
    // door. In the east study it fits between the door and the end wall.
    // Test in wall coordinates (depth into the room, height, stand-off).
    if((study || hall) && (hall?d.x>0.:d.x<0.)){
        float along=hall?2.283:4.181;
        float half_span=hall?.679:.589;
        vec3 so=vec3(o.z-along,o.y,hall?width-o.x:o.x);
        vec3 sd=vec3(d.z,d.y,hall?-d.x:d.x);
        float near_side=intersect_box(so,sd,vec3(0.,1.824,.24),vec3(half_span+.029,1.35,.244),tmp);
        if(near_side<h){
            float cap=h;
            vec3 normal=vec3(0.);
            display_item(so,sd,vec3(0.,1.818,.039),vec3(half_span,1.345,.037),walnut*.58,false,h,normal,dye);
            display_item(so,sd,vec3(0.,.953,.251),vec3(half_span,.48,.201),walnut,false,h,normal,dye);
            display_item(so,sd,vec3(0.,3.128,.223),vec3(half_span+.022,.04,.22),oak,false,h,normal,dye);
            display_item(so,sd,vec3(0.,3.067,.23),vec3(half_span,.023,.20),walnut,false,h,normal,dye);
            for(int j=0;j<2;j++){
                float sign_u=float(2*j-1);
                display_item(so,sd,vec3(sign_u*(half_span-.031),2.203,.239),vec3(.032,.845,.189),oak,false,h,normal,dye);
                display_item(so,sd,vec3(sign_u*half_span*.495,.944,.453),vec3(half_span*.426,.39,.012),oak*.86,false,h,normal,dye);
                display_item(so,sd,vec3(sign_u*.102,1.192,.474),vec3(.036,.028,.021),brass,true,h,normal,dye);
            }
            for(int j=0;j<5;j++){
                float shelf=1.425+.405*float(j);
                display_item(so,sd,vec3(0.,shelf,.258),vec3(half_span,.019,j==0?.224:.165),oak,false,h,normal,dye);
            }
            // Only visit contents of the shelf crossed by this ray.
            // Horizontal packets and leather ledgers sit at different depths.
            float enter=(.387-so.z)/sd.z;
            float row=clamp(floor((so.y+enter*sd.y-1.425)/.405),0.,3.);
            float foot=1.444+.405*row;
            float direction=mod(row+(hall?1.:0.),2.)<.5?1.:-1.;
            float edge=half_span-.073;
            for(int j=0;j<5;j++){
                float r=display_rand(vec2(float(j)+row*8.15,along));
                float tall=.113+.055*r;
                vec3 spine=vec3(direction*(edge-.046-.091*float(j)),foot+tall,.224+.047*r);
                vec3 cloth=r<.37?ink:(r<.79?leather:oak);
                display_item(so,sd,spine,vec3(.042,tall,.115),cloth,false,h,normal,dye);
                display_item(so,sd,spine+vec3(0.,.042,.115),vec3(.03,.022,.003),r>.78?ink:paper,false,h,normal,dye);
            }
            for(int j=0;j<4;j++){
                if(row==3. && j>0)break;
                float r=display_rand(vec2(row+along,float(j)));
                vec3 packet=vec3(-direction*(edge-.258+.04*r),foot+.031+.062*float(j),.238+.014*r);
                vec3 buff=r>.41?paper*(.725+.136*r):oak;
                display_item(so,sd,packet,vec3(.211+.021*r,.031,.127),buff,false,h,normal,dye);
                display_item(so,sd,packet-vec3(0.,.026,0.),vec3(.239,.005,.136),j==1?leather:ink,false,h,normal,dye);
                display_item(so,sd,packet+vec3(.09,0.,.128),vec3(.011,.031,.003),walnut,false,h,normal,dye);
            }
            if(h<cap){
                vec3 at=so+sd*h;
                n=vec3(hall?-normal.z:normal.z,normal.y,normal.x);
                float rise=mod(at.y-1.425,.405);
                float shadow=smoothstep(.22,.40,rise)*(1.-smoothstep(.115,.406,at.z));
                if(abs(at.x)<half_span-.063 && at.y>1.443 && at.y<3.041)
                    dye*=.84+.16*smoothstep(.03,.305,at.z)-.48*shadow;
                // The end panel sits outside these shelf shadows.
                if(abs(at.x)>half_span-.003 && at.y>1.443 && at.y<3.041){
                    float bevel=max(abs(at.z-.239)-.123,abs(at.y-2.242)-.704);
                    dye=mix(walnut*.82,oak,.36+.64*smoothstep(-.012-aa,.006+aa,bevel));
                    dye*=1.-.39*(1.-smoothstep(.007,.017+aa,abs(bevel)));
                }
            }
        }
        // A wall-mounted letter rack faces the second opening at a
        // steep angle. Its open pigeonholes are 24 cm deep, with dark
        // backs and staggered packets. No flat image on the window.
        if(study && intersect_box(o,d,vec3(.16,2.369,1.173),vec3(.16,.684,.647),tmp)<h){
            vec3 c=vec3(.032,2.373,1.173);
            display_item(o,d,c,vec3(.03,.636,.595),walnut*.44,false,h,n,dye);
            // The top half holds a pair of pinned memoranda.
            display_item(o,d,c+vec3(.038,.342,0.),vec3(.016,.271,.575),vec3(.394,.229,.117),false,h,n,dye);
            for(int j=0;j<2;j++){
                float sign_u=float(2*j-1);
                display_item(o,d,c+vec3(.044,.334,.567*sign_u),vec3(.061,.32,.034),oak,false,h,n,dye);
                display_item(o,d,c+vec3(.118,-.272,.566*sign_u),vec3(.137,.337,.036),walnut,false,h,n,dye);
                vec3 centre=c+vec3(.057,.317+.043*sign_u,.248*sign_u);
                display_item(o,d,centre,vec3(.003,.22,.174),j==0?vec3(.301,.471,.417):paper*.85,false,h,n,dye);
                display_item(o,d,centre+vec3(.009,.186,0.),vec3(.015),brass,true,h,n,dye);
                vec3 offset=o+h*d-centre;
                if(abs(offset.x-.003)<.0008 && abs(offset.z)<.135 && abs(offset.y)<.137){
                    float stroke=abs(fract(offset.y*26.)-.5);
                    dye*=1.-.49*(1.-smoothstep(.096,.19,stroke))*(1.-smoothstep(.004,.036,aa));
                    if(offset.y>.065)dye*=.64;
                }
            }
            display_item(o,d,c+vec3(.036,.636,0.),vec3(.084,.035,.622),walnut,false,h,n,dye);
            display_item(o,d,c+vec3(.128,-.274,-.045),vec3(.133,.318,.021),oak,false,h,n,dye);
            for(int j=0;j<3;j++){
                vec3 ledge=c+vec3(.122,.063-.337*float(j),0.);
                display_item(o,d,ledge,vec3(.153,.024,.611),walnut,false,h,n,dye);
                display_item(o,d,ledge+vec3(.149,.0,.0),vec3(.012,.009,.606),oak,false,h,n,dye);
                if(j==0)continue;
                for(int k=0;k<2;k++){
                    float a=float(2*k-1);
                    if(k==0 && j==2)continue;
                    float thick=k==0?.096:(j==1?.038:.065);
                    vec3 folder=ledge+vec3(.057+.024*a,.024+thick,.275*a-.037);
                    display_item(o,d,folder,vec3(.124,thick,.182),k==0?vec3(.381,.182,.098):paper*.79,false,h,n,dye);
                    display_item(o,d,folder+vec3(0.,thick,0.),vec3(.126,.009,.187),j==1?leather:ink,false,h,n,dye);
                    display_item(o,d,folder+vec3(.123,0.,-.042),vec3(.006,thick,.013),k==0?paper:walnut,false,h,n,dye);
                }
            }
            vec3 at=o+d*h-c;
            if(abs(at.z)<.548 && at.y<.043 && at.y>-.595){
                float under=mod(.063-at.y,.337);
                recess=.28+.72*smoothstep(.094,.255,at.x)*smoothstep(.0,.123,under);
            }
        }
    }

    // The lamp neck, shade and opal bowl share the same ray test as
    // furniture. The desktop catches spill on the underside of the shade.
    vec3 task=small?files+vec3(-.46,.635,0.):desk+vec3(hall?-.43:.45,.59,-.116);
    vec3 light_base=vec3(task.x,small?files.y+.043:desk.y+.053,task.z+.103);
    display_item(o,d,light_base+vec3(0.,.022,0.),vec3(.132,.031,.102),brass,true,h,n,dye);
    display_item(o,d,light_base+vec3(0.,.276,0.),vec3(.016,.276,.016),brass,false,h,n,dye);
    display_item(o,d,task+vec3(0.,-.052,.061),vec3(.207,.013,.046),brass,false,h,n,dye);
    display_item(o,d,task,vec3(.212,.104,.116),hall?vec3(-3.):vec3(-2.),true,h,n,dye);
    display_item(o,d,task-vec3(0.,.073,0.),vec3(.197,.057,.118),vec3(-1.),true,h,n,dye);
    vec3 first=vec3(study?4.322:4.941,hall?2.84:2.362,study?1.83:2.27);
    vec3 second=vec3(hall?2.356:1.824,hall?2.337:2.681,hall?1.77:1.872);
    for(int j=0;j<2;j++){
        if(small && j==0)continue;
        vec3 c=j==0?first:second;
        if(intersect_box(o,d,c+vec3(0.,.546,0.),vec3(.336,.87,.345),tmp)>h)continue;
        display_item(o,d,vec3(c.x,(3.83+c.y)*.5,c.z),vec3(.009,(3.83-c.y)*.5,.009),ink,false,h,n,dye);
        display_item(o,d,vec3(c.x,3.8,c.z),vec3(.111,.047,.111),brass,true,h,n,dye);
        display_item(o,d,c+vec3(0.,.163,0.),vec3(.054,.063,.054),brass,true,h,n,dye);
        if((j==1 && !hall) || west){
            display_item(o,d,c,vec3(.174,.211,.174),vec3(-1.),true,h,n,dye);
            display_item(o,d,c+vec3(0.,.161,0.),vec3(.128,.022,.128),brass,true,h,n,dye);
            display_item(o,d,c-vec3(0.,.204,0.),vec3(.052,.031,.052),brass,true,h,n,dye);
        }else{
            display_item(o,d,c+vec3(0.,.052,0.),vec3(.29,.094,.29),brass,true,h,n,dye);
            display_item(o,d,c-vec3(0.,.027,0.),vec3(.244,.133,.244),vec3(-1.),true,h,n,dye);
        }
    }

    // Keep the rear press shadow off objects passing in front of it.
    if(h<archive_depth-.001)recess=1.;
    vec3 p=o+d*h;
    float facing=clamp(dot(n,-d),0.,1.);
    bool opal=dye.r<-.5 && dye.r> -1.5;
    bool shade=dye.r< -1.5;
    vec3 emission=vec3(0.);
    if(opal){
        dye=paper;
        emission=mix(vec3(1.11,.405,.099),vec3(3.66,1.98,.779),facing);
    }
    if(shade){
        dye=dye.r< -2.5?leather:vec3(.064,.437,.287);
        emission=dye*vec3(.714,.55,.321)*(.56+.54*facing);
    }
    bool metal=abs(dye.x-brass.x)<.00025;
    if(abs(dye.x-oak.x)<.0002 || abs(dye.x-walnut.x)<.0002){
        float grain=(p.x+p.z)*16.+sin(p.y*103.+p.z*6.);
        float figure=sin(p.y*328.+sin(p.x*7.4)+cos(p.z*4.18)*6.);
        dye*=1.+.081*cos(grain)*(1.-smoothstep(.007,.032,aa))
               +.063*figure*(1.-smoothstep(.003,.014,aa));
        // Radial bevel and pinholes around the two drawer pulls.
        vec3 u=p-files;
        if(abs(u.z+.443)<.002 && abs(u.x)<.875 && u.y<-.071 && u.y>-.966){
            vec2 pull=vec2(abs(u.x)-.5,mod(u.y+.2435,.183)-.0915);
            float rim=abs(pull.y);
            dye*=.73+.27*smoothstep(.002,.059,length(pull*vec2(.58,1.)));
            dye+=vec3(.132,.082,.046)*smoothstep(.068-aa,.081+aa,rim);
        }
    }
    // Occlusion at furniture feet and along the seams of the room.
    float access=.47+.53*smoothstep(0.,.37,min(min(p.x,width-p.x),deep-p.z));
    if(p.y<.501){
        vec2 df=max(abs(p.xz-files.xz)-vec2(.924,.41),vec2(0.));
        vec2 dd=max(abs(p.xz-desk.xz)-vec2(1.04,.45),vec2(0.));
        access*=.29+.71*smoothstep(.0,.44,length(df));
        if(!small)access*=.31+.69*smoothstep(.0,.62,length(dd));
    }
    vec3 result=dye*dye*vec3(.038,.062,.105)*(.47+.32*facing);
    vec3 indirect=vec3(.19,.109,.065)*(.57+.43*access);
    vec3 light=vec3(0.);
    vec3 spec=vec3(0.);
    for(int j=0;j<3;j++){
        if(small && j==0)continue;
        vec3 source=j==0?first:(j==1?second:task);
        vec3 v=source-p;
        float range2=max(dot(v,v),.00001);
        vec3 l=v*inversesqrt(range2);
        float diffuse=max(0.,dot(n,l));
        float strength=j==2?.48/(.192+range2):2.43/(.67+range2*.59);
        if(j==2)strength*=.14+.86*smoothstep(-.046,.134,v.y);
        float vis=1.;
        if(diffuse>.0 && !opal && !shade){
            vec3 q=p+n*.006;
            float occluder=intersect_box(q,v,files-vec3(0.,.529,0.),vec3(.923,.57,.407),tmp);
            if(!small){
                occluder=min(occluder,intersect_box(q,v,desk,vec3(1.119,.041,.502),tmp));
                occluder=min(occluder,intersect_oval(q,v,desk+vec3(hall?.21:-.134,.275,.826),vec3(.303,.429,.073),tmp));
            }
            occluder=min(occluder,intersect_oval(q,v,task,vec3(.202,.093,.106),tmp));
            if(occluder<.965 && (j!=2 || occluder<.54))vis=.22+.29*smoothstep(.0,.7,occluder);
        }
        vec3 hue=j==2?vec3(1.,.659,.287):(j==1?vec3(1.,.649,.329):vec3(1.,.713,.424));
        light+=hue*strength*(.153+.847*diffuse)*vis;
        float gloss=pow(max(0.,dot(n,normalize(l-d+vec3(.00001)))),metal?38.:22.);
        spec+=hue*(metal?.63:.043)*strength*gloss*vis;
        // Only scatter light from a lamp in front of the ray hit.
        float depth=dot(source-o,d);
        vec3 miss=o+d*depth-source;
        float extent=j==2?.134:.208;
        if(depth>.0 && depth<h+extent)emission+=hue*.196*exp(-dot(miss,miss)/(extent*extent*2.7));
    }
    vec3 fabric=mix(dye*dye,dye,.156);
    vec3 lit=fabric*(indirect+light*access)*recess+spec;
    lit*=study?1.80:(west?1.25:1.74);
    // Warm bounce reaches dark cabinet fronts. Compress the diffuse
    // shoulder locally, leaving opal bulbs and the street glass intact.
    if(study)lit=1.36*lit/(1.+.461*lit);
    // Indirect light falls off rapidly under the knee hole. The two
    // desk pedestals occlude most of the reflected light from the walls.
    if(!small){
        vec3 u=p-desk;
        float knee=(1.-smoothstep(.48,.823,abs(u.x)))*(1.-smoothstep(-.297,-.149,u.y));
        float near_leg=1.-smoothstep(.12,1.31,abs(u.z-.061*cos(u.x*4.)));
        lit*=1.-.538*knee*near_leg;
        result*=1.-.43*knee*near_leg;
    }
    if(metal){
        vec3 mirror=reflect(d,n);
        float highlight=pow(max(0.,dot(mirror,normalize(vec3(.33,.56,-.63)))),18.);
        lit*=.57+.32*facing+.21*max(n.y,0.);
        float strip=exp(-66.*pow(abs(mirror.y-.193),2.))*smoothstep(.26,.69,-mirror.z);
        lit+=vec3(1.,.691,.417)*(.95*highlight+.13*pow(1.-facing,3.));
        lit+=vec3(.323,.364,.396)*strip;
    }
    // Differing light pools at the three desks. Keep the opal sources
    // separate from the diffuse shoulder, especially above the archive.
    float level=dot(lit,vec3(.261,.676,.063));
    float penumbra=smoothstep(.014,.146,level);
    lit*=mix(.21,study?1.306:1.101,penumbra);
    if(study)lit*=1.-.408*smoothstep(.192,.568,level);
    if(p.y<.501){
        // Very low sheen on the varnished boards beneath the desk.
        // Leave the plank joints visible in its shadow.
        lit+=dye*dye*vec3(.215,.154,.091)*(.46+.54*access);
    }
    if(hall)lit*=vec3(1.,.945,.849);
    if(west)lit*=vec3(.91,.982,1.046);
    return result+on*(lit+emission*(study?.662:1.));
}

// Measured shop fronts opposite D658. The recessed return intersects
// the line of sight ahead of the low-detail skyline in square_view.
// Trace the same glass planes as the cafe tram, with the point of
// incidence on the palace as origin. Lighting is an approximation.
vec3 palace_frontage(vec3 impact,vec3 ray,float cone,vec3 street){
    vec2 p=impact.xz-vec2(25.1582,-29.9772);
    vec2 axis=vec2(.93022,-.36701);
    vec2 normal=vec2(-axis.y,axis.x);
    float incidence=-dot(normal,ray.xz);
    float t=dot(normal,p)/max(incidence,.01);
    float x=dot(p+t*ray.xz,axis);
    bool hotel=x>=.0;
    if(!hotel){
        p=impact.xz-vec2(11.77,-33.684);
        axis=vec2(.99830,-.05827);
        normal=vec2(-axis.y,axis.x);
        incidence=-dot(normal,ray.xz);
        t=dot(normal,p)/max(incidence,.01);
        x=dot(p+t*ray.xz,axis);
    }
    float y=impact.y+t*ray.y;
    float edge=min(min(x,(hotel?24.07:13.13)-x),min(y-(hotel?1.83:1.04),(hotel?7.08:5.02)-y));
    if(t<.001 || edge<-.14 || incidence<.07)return street;
    vec2 bay;
    if(hotel){
        bay=x<10.25?(x<3.89?vec2(2.22,.866):(x<6.56?vec2(4.981,.553):vec2(8.211,1.035))):
            (x<14.14?vec2(11.786,.891):(x<18.04?vec2(16.162,.854):(x<21.26?vec2(19.589,1.023):vec2(22.905,.866))));
    }else{
        bay=x<1.46?vec2(.736,.741):(x<4.96?vec2(3.28,.727):(x<10.?vec2(7.52,1.39):vec2(11.28,.543)));
    }
    vec2 q=vec2(x-bay.x,y-(hotel?4.:2.846));
    float h=hotel?(bay.x<10.?1.54:1.805):1.28;
    float blur=clamp(.032+t*cone/max(.15,incidence),.048,.43);
    float limit=max(abs(q.x)-bay.y,abs(q.y)-h);
    if(hotel && bay.x>15. && q.y>h-.85)
        limit=length(vec2(q.x*.85/bay.y,q.y-h+.85))-.85;
    float panel=1.-smoothstep(-blur,blur,limit);
    float stiles=smoothstep(.012,.048+.79*blur,min(abs(q.x),abs(q.y-.45*h)));
    float frame=1.-smoothstep(.057,.122+blur,abs(limit-.101));
    float foot=smoothstep(.08,.51,q.y+h);
    vec2 cluster=vec2(q.x*.91,q.y-.24*h);
    float spread=exp(-dot(cluster,cluster)*1.6);
    float light=(.44+.31*cos(2.45*bay.x))*(.36+.8*spread)*foot*stiles;
    vec3 pane=vec3(.009,.017,.029)+vec3(.865,.355,.107)*light;
    vec3 masonry=mix(street,vec3(.046,.068,.103)*(.86+.93*frame),.71);
    float mask=smoothstep(-.123,.192,edge)*smoothstep(.07,.291,incidence);
    return mix(street,mix(masonry,pane,panel),mask);
}

// Bank vestibule. Origin on the measured centreline of HOTEL bay 1,
// at landing level. Interior dimensions and fittings are estimates.
// Keep the full-width path between the terminal and brochure stand.
vec3 bank_hall(vec3 point,vec3 look,float pixel,float on){
    vec2 axis=vec2(.923077,-.384615);
    vec3 o=vec3(dot(point.xz-vec2(25.142,-30.016),axis)-4.981,point.y-1.997,0.);
    vec3 d=vec3(dot(look.xz,axis),look.y,max(.001,dot(look.xz,axis.yx*vec2(1.,-1.))));
    vec3 span=(vec3(d.x<0.?-1.103:1.103,d.y<0.?0.:3.287,2.38)-o)
        /(sign(d+.0000001)*max(abs(d),vec3(.00001)));
    float h=min(span.x,min(span.y,span.z));
    vec3 n=h==span.z?vec3(0.,0.,-1.):(h==span.x?vec3(-sign(d.x),0.,0.):vec3(0.,-sign(d.y),0.));
    vec3 p=o+d*h;
    vec3 ivory=vec3(.867,.82,.729),ink=vec3(.108,.123,.149),wine=vec3(.637,.031,.072);
    vec3 steel=vec3(.547,.569,.57),oak=vec3(.344,.218,.153);
    vec3 tint=ivory;
    float aa=clamp(pixel*h,.002,.042);
    float face_light=.0;
    if(abs(n.y)>.5){
        vec2 grout=abs(fract(p.xz/.55+.5)-.5);
        tint=(p.y<1.?steel:ivory)*(.67+.33*smoothstep(.002,.009+aa,min(grout.x,grout.y)));
        if(p.y<1. && abs(p.x)<.528 && abs(p.z-.762)<.545)
            tint=ink*(1.+.22*cos(p.z*212.)*(1.-smoothstep(.006,.019,aa)));
        if(p.y>3. && abs(p.z-1.28)<.28 && abs(p.x)<.372)tint=vec3(2.4);
    }else{
        if(p.y<.122)tint=oak;
        if(abs(p.y-2.327)<.036)tint=wine;
        if(abs(p.y-2.965)<.041)tint=steel;
        if(n.z<-.5){
            // Aluminium frame and inner glass. Beyond it a second
            // room, the service desk and a monitor under slatted blinds.
            if(abs(p.x)<.568 && p.y<2.291)tint=ink;
            if(abs(p.x)<.531 && p.y<2.238)tint=steel;
            if(abs(p.x)<.485 && p.y>.156 && p.y<2.17){
                vec2 next_room=p.xy+d.xy*2.206/d.z;
                tint=vec3(.774,.791,.734)*(.75+.202*cos(4.6*next_room.x));
                if(abs(next_room.x)<1.02 && abs(next_room.y-1.752)<.639)
                    tint=vec3(.448,.566,.631)*(.78+.176*cos(next_room.y*76.));
                vec2 counter=p.xy+d.xy*1.257/d.z;
                if(abs(counter.x-.286)<.87 && counter.y<1.102)tint=counter.y<1.06?oak:ivory;
                if(abs(counter.x-.332)<.243 && abs(counter.y-1.318)<.157)tint=ink;
                if(abs(counter.x-.332)<.031 && abs(counter.y-1.126)<.052)tint=steel;
                tint=mix(tint,ivory,.097+.43*float(abs(p.y-1.391)<.029)+.17*smoothstep(.13,.49,abs(p.x)));
                tint+=vec3(.118,.19,.228)*exp(-185.*abs(p.x-.184-.874*d.x));
            }
            // Clock with an enamel bezel, face and hands.
            vec2 v=p.xy-vec2(.804,2.026);
            float r=length(v);
            tint*=.72+.28*smoothstep(.14,.211,length(v+vec2(.019,.032)));
            if(r<.166){
                tint=r>.146?ink:ivory;
                if((abs(v.y+.376*v.x)<.009 && v.x>-.092 && v.x<.012) ||
                   (abs(v.x-.425*v.y)<.007 && v.y>-.011 && v.y<.12))tint=ink;
                if(r>.123 && r<.138 && cos(12.*atan(v.y,v.x))>.75)tint=ink;
            }
        }else if(abs(p.z-1.517)<.373 && abs(p.y-1.755)<.476){
            vec2 q=abs(p.zy-vec2(1.517,1.755));
            tint=q.x>.354 || q.y>.456?oak:(p.y>1.832?(p.x>.0?wine:oak):ivory);
            if(q.x<.254 && q.y<.079)tint=steel*(.62+.23*cos(211.*p.y));
            if(length(p.zy-vec2(1.476,1.995))<.089)tint=ivory;
            if(q.x<.171 && abs(p.y-2.146)<.017)tint=ivory;
        }
    }
    // Projecting closer, lock rail, pull and narrow door stops.
    display_item(o,d,vec3(.519,1.129,2.352),vec3(.028,1.129,.045),ink,false,h,n,tint);
    display_item(o,d,vec3(-.519,1.129,2.352),vec3(.028,1.129,.045),ink,false,h,n,tint);
    display_item(o,d,vec3(-.299,2.136,2.284),vec3(.145,.039,.061),steel,false,h,n,tint);
    display_item(o,d,vec3(.412,1.074,2.267),vec3(.019,.276,.018),steel,false,h,n,tint);
    for(int j=0;j<2;j++)
        display_item(o,d,vec3(.412,.845+.457*float(j),2.321),vec3(.026,.019,.058),ink,false,h,n,tint);
    // Terminal with a recessed LCD, hood, ticket slot and projecting keypad.
    display_item(o,d,vec3(-.795,.797,1.781),vec3(.243,.797,.194),steel,false,h,n,tint);
    display_item(o,d,vec3(-.795,1.532,1.541),vec3(.249,.052,.079),wine,false,h,n,tint);
    display_item(o,d,vec3(-.795,1.307,1.566),vec3(.211,.163,.032),ink,false,h,n,tint);
    display_item(o,d,vec3(-.795,1.034,1.483),vec3(.211,.036,.129),ink,false,h,n,tint);
    p=o+d*h;
    vec2 panel=p.xy-vec2(-.795,1.307);
    if(abs(panel.x)<.189 && abs(panel.y)<.131 && abs(p.z-1.534)<.002){
        tint=vec3(.189,.663,1.27)*(.665+.43*panel.y);
        if(panel.y>.082 || (abs(panel.x)<.139 && abs(panel.y+.031)<.067))
            tint=panel.y>.082?vec3(1.39):vec3(.687,1.081,1.235);
        if(abs(abs(panel.x)-.071)<.053 && abs(panel.y+.023)<.027)tint=panel.x>.0?wine:vec3(.136,.316,.538);
        face_light=.55;
    }else if(abs(panel.x)<.218 && abs(p.y-1.07)<.002 && p.z<1.59){
        vec2 key=(p.xz-vec2(-.795,1.471))*vec2(21.,24.);
        if(abs(key.x)<1.5 && abs(key.y)<2. && max(abs(fract(key.x+.5)-.5),abs(fract(key.y)-.5))<.404)tint=steel;
    }else if(abs(p.z-1.587)<.002 && abs(panel.x)<.243){
        if(p.y<.921)tint=steel*(.647+.071*cos(p.x*19.56));
        if(p.y<.078 || abs(p.y-.34)<.005)tint=ink;
        if(abs(panel.x)<.146 && abs(p.y-.214)<.071)tint*=.54+.39*cos(p.y*175.);
        if(abs(p.y-.799)<.026 && abs(panel.x)<.119)tint=ink;
        if(abs(p.y-.754)<.039 && abs(panel.x)<.085)tint=ivory;
        if(abs(p.y-.939)<.013)tint=wine;
    }
    // Free-standing stepped pockets, each carrying three folded leaflets.
    display_item(o,d,vec3(.798,.033,1.405),vec3(.222,.033,.239),ink,false,h,n,tint);
    display_item(o,d,vec3(.798,.784,1.507),vec3(.032,.754,.027),steel,false,h,n,tint);
    for(int j=0;j<3;j++){
        vec3 tray=vec3(.798,.761+.271*float(j),1.209+.097*float(j));
        display_item(o,d,vec3(tray.x,tray.y,(tray.z+1.414)*.5),vec3(.199,.018,(1.596-tray.z)*.5),steel,false,h,n,tint);
        display_item(o,d,tray+vec3(0.,.064,-.074),vec3(.198,.047,.009),ink,false,h,n,tint);
        display_item(o,d,tray+vec3(0.,.137,.003),vec3(.175,.119,.052),ivory,false,h,n,tint);
        vec3 page=o+d*h-tray;
        if(abs(page.z+.049)<.002 && abs(page.x)<.175 && abs(page.y-.137)<.119){
            float column=floor(1.5+page.x/.117);
            float u=abs(page.x-.117*(column-1.));
            float tone=mod(column+2.*float(j),3.);
            vec3 cover=tone<1.?wine:(tone<2.?vec3(.119,.374,.387):oak);
            tint=page.y<.195?cover:ivory;
            if(u>.053)tint=ink;
            if(u<.039 && abs(page.y-.223)<.009)tint=cover;
            if(u<.031 && abs(page.y-.148)<.009)tint=ivory;
            tint*=1.33+.18*step(.173,page.y);
        }
    }
    p=o+d*h;
    // The light panel above the aisle casts soft shadows beyond the
    // shoulders of the machine and the sloped run of leaflet trays.
    vec3 delta=vec3(.0,3.239,1.28)-p;
    float power=(.148+.852*max(.0,dot(n,normalize(delta))))/(.53+dot(delta,delta));
    vec3 distances=vec3(1.103-abs(p.x),min(p.y,3.287-p.y),2.38-p.z);
    vec3 edges=distances+abs(n);
    float contact=.515+.485*smoothstep(.0,.284,min(edges.x,min(edges.y,edges.z)));
    vec3 screen=vec3(-.795,1.307,1.534);
    bool terminal=p.x> -1.042 && p.x<-.548 && p.z>1.349 && p.z<1.977 && p.y<1.601;
    bool stand=p.x<1.024 && p.x>.571 && p.z>1.099 && p.z<1.649 && p.y<1.563;
    if(terminal){
        float overhang=1.-smoothstep(.0,.226,1.03-p.y);
        float hood=1.-smoothstep(.0,.129,1.535-p.y);
        if(p.y<1.008)contact*=1.-.56*overhang;
        if(p.y<1.479)contact*=1.-.62*hood;
    }
    if(stand && p.y<1.29){
        float lip=mod(p.y-.761,.271);
        contact*=.31+.69*smoothstep(.0,.117,.271-lip);
    }
    if(abs(p.x)>.998 || p.y<.021){
        float left=step(p.x,0.);
        float height=mix(1.534,1.595,left);
        float station=mix(1.342,1.781,left);
        float cover=max(abs(p.z-station)-.222,p.y-height);
        contact*=.298+.702*smoothstep(-.023,.324,cover+.79*max(.0,.687-abs(p.x)));
        if(p.y<.021)contact*=.42+.58*smoothstep(.21,.57,distance(p.xz,vec2(left>.0?-.795:.798,station)));
    }
    if(abs(n.x)>.5 && abs(p.x)>1.09){
        vec2 frame=abs(p.zy-vec2(1.521,1.715))-vec2(.373,.479);
        float gap=max(frame.x,frame.y);
        if(p.y<1.28)contact*=.51+.49*smoothstep(-.031,.127,gap);
    }
    float wash=exp(-6.421*pow(abs(p.z-1.561),2.)-2.172*pow(abs(p.y-2.154),2.));
    float bounce=exp(-2.2*abs(p.z-2.38)-1.51*abs(p.y-1.734));
    vec3 light=vec3(.159,.153,.143)+vec3(3.42,3.12,2.73)*power;
    light+=vec3(.794,.553,.286)*wash+vec3(.132,.178,.227)*bounce;
    light+=vec3(.397,.284,.159)*exp(-23.*abs(3.043-p.y));
    // Radiosity from the street on upright surfaces. Add a cool LCD
    // catchlight on the key tray, a thin glint on steel and poster glass.
    float daylight=max(.0,dot(n,normalize(vec3(.13,1.61,-.3)-p)));
    vec3 reflected=reflect(d,n);
    float glint=exp(-73.*pow(abs(reflected.y-.214),2.));
    float satin=exp(-24.*pow(abs(reflected.x+.173),2.));
    vec3 spec=vec3(.0);
    if(stand || terminal || abs(p.z-2.267)<.02){
        light+=vec3(.327,.394,.425)*daylight;
        float metal=abs(tint.x-steel.x)<.001 || abs(tint.x-ink.x)<.001?.153:.033;
        spec+=vec3(.78,.883,1.)*metal*(glint*.63+satin*.64+.12)*(.659+.341*n.y);
        if(terminal && n.y>.55)
            spec+=vec3(.082,.212,.367)*exp(-35.*dot(p-screen,p-screen));
    }else if(abs(p.x)>1.09){
        light+=vec3(.329,.396,.445)*daylight;
        if(abs(p.y-1.755)<.465 && abs(p.z-1.517)<.373)
            spec+=vec3(.074,.116,.14)*exp(-11.*pow(abs(p.y-1.632-.74*d.y),2.));
    }
    light+=vec3(.418,.824,1.42)*face_light;
    vec3 base=mix(tint*tint,tint,.14);
    return contact*(base*vec3(.044,.075,.103)+on*(base*light+spec));
}

// The bank has a waiting area and a counter, with an unobstructed
// entrance between the two. Reuse the room's depth buffer and lights.
void bank_room(vec3 o,vec3 d,float id,float aspect,float pixel,
               inout float h,inout vec3 n,inout vec3 tint){
    vec3 wall=o+d*h;
    vec3 walnut=vec3(.36,.215,.142);
    vec3 ivory=vec3(.83,.805,.704);
    vec3 ink=vec3(.129,.145,.165);
    vec3 wine=vec3(.51,.037,.081);
    if(abs(n.y)<.5){
        float x=abs(n.x)>.5?wall.z:wall.x;
        tint=wall.y<.021?walnut:ivory;
        if(abs(wall.y-.577)<.012)tint=wine;
        vec2 a=abs(vec2(x-.46,wall.y-.504));
        if(a.x<.244 && a.y<.186){
            tint=ink;
            if(a.x<.226 && a.y<.175){
                tint=a.y<.081?wine:ivory;
                if(abs(wall.y-.384)<.02 && a.x<.159)tint=walnut;
            }
        }
    }
    if(id==176.){
        // Offset display with its own neck, base and keyboard.
        display_item(o,d,vec3(.57,.041,.57),vec3(.437,.159,.18),ivory,false,h,n,tint);
        display_item(o,d,vec3(.57,.217,.57),vec3(.483,.019,.221),walnut,false,h,n,tint);
        display_item(o,d,vec3(.57,.148,.38),vec3(.436,.018,.012),wine,false,h,n,tint);
        display_item(o,d,vec3(.677,.243,.566),vec3(.096,.008,.055),ink,false,h,n,tint);
        display_item(o,d,vec3(.677,.287,.566),vec3(.021,.048,.023),ink,false,h,n,tint);
        display_item(o,d,vec3(.677,.367,.566),vec3(.17,.067,.017),ink,false,h,n,tint);
        display_item(o,d,vec3(.677,.367,.548),vec3(.159,.06,.003),vec3(.28,.388,.445),false,h,n,tint);
        display_item(o,d,vec3(.677,.241,.414),vec3(.139,.006,.052),ink,false,h,n,tint);
        for(int i=0;i<3;i++){
            float f=float(i);
            display_item(o,d,vec3(.231+.057*f,.294,.443),vec3(.024,.068,.025),i==0?wine:ivory,false,h,n,tint);
        }
    }else{
        for(int i=0;i<2;i++){
            vec3 c=vec3(.184+.346*float(i),.047,.488);
            display_item(o,d,c,vec3(.154,.038,.121),wine,false,h,n,tint);
            display_item(o,d,c+vec3(0.,.144,.101),vec3(.154,.129,.034),wine,false,h,n,tint);
            for(int j=0;j<2;j++)
                display_item(o,d,c+vec3(.252*float(j)-.126,-.119,-.087),vec3(.014,.093,.017),ink,false,h,n,tint);
        }
        display_item(o,d,vec3(.879,.023,.545),vec3(.093,.131,.104),ivory,false,h,n,tint);
        display_item(o,d,vec3(.879,.257,.545),vec3(.009,.17,.009),walnut,false,h,n,tint);
        // Slender angled leaves, each anchored on the stem.
        for(int j=0;j<15;j++){
            float f=float(j);
            vec2 radial=vec2(cos(f*2.4),sin(f*2.4));
            vec3 along=normalize(vec3(radial.x,.19+.58*fract(f*.417),radial.y));
            vec3 side=vec3(-radial.y,0.,radial.x);
            mat3 basis=mat3(along,normalize(cross(side,along)),side);
            float reach=.068+.028*fract(f*.62);
            vec3 c=vec3(.879,.208+.015*f,.545)+along*reach;
            vec3 leaf;
            float b=intersect_oval((o-c)*basis,d*basis,vec3(0.),vec3(reach,.009,.038),leaf);
            if(b<h){
                h=b;n=basis*leaf;
                tint=vec3(.128,.311,.094)*(.64+.55*fract(f*.337));
            }
        }
    }
}

void shop_room(vec3 origin,vec3 ray,float id,float aspect,float pixel,bool door,
               inout float distance_hit,inout vec3 normal,inout vec3 swatch){
    vec3 wall=origin+ray*distance_hit;
    if(id>=176. && id<=178.){
        bank_room(origin,ray,id,aspect,pixel,distance_hit,normal,swatch);
        return;
    }
    // Group neighbouring displays by use. Door rays must reach the aisle.
    float theme=mod(id,3.);
    bool grocery=id>=180. && id<=182.;
    vec2 local=vec2(abs(normal.x)>.5?wall.z:wall.x,wall.y);
    if(abs(normal.y)<.5){
        vec3 paper=mix(vec3(.76,.67,.56),vec3(.37,.45,.43),fract(id*.428));
        float low=door?.18:.016;
        float cap=door?.65:.78;
        float centre=abs(local.x-.55);
        bool shelf=wall.y>low && wall.y<cap && centre<.61 && (theme<1. || (abs(normal.x)>.5 && !door));
        if(grocery && door && abs(normal.z)>.5 && abs(wall.x-.53)<.42){
            // A clear aisle and a recessed green service door at the back.
            vec2 u=abs(vec2(wall.x-.53,wall.y-.292));
            swatch=mix(vec3(.32,.33,.23),paper,smoothstep(.04,.77,wall.y));
            if(u.x<.218 && u.y<.314)swatch=vec3(.11,.097,.063);
            if(u.x<.195 && u.y<.299)swatch=vec3(.142,.217,.177);
            if(u.x<.153 && abs(wall.y-.423)<.128)
                swatch=vec3(.89,.716,.39)*(.65+.2*cos(wall.x*12.));
        }else if(grocery && wall.y<.76){
            // Set the stock forward of the lining. At grazing angles a
            // different part of each shelf is visible through the window.
            vec2 side=abs(normal.x)>.5?vec2(ray.z,ray.y):ray.xy;
            float approach=max(.15,-dot(ray,normal));
            float board=.106/approach;
            vec2 coord=local-board*side;
            float row=floor(coord.y*6.1);
            float group=display_rand(vec2(id,row));
            float rate=mix(6.,12.,group);
            vec2 grid=coord*vec2(rate,6.1);
            grid.x+=row*.417;
            vec2 f=fract(grid);
            float pick=display_rand(floor(grid)+id);
            float edge=min(.18,pixel*rate*.69);
            float neck=group>.45?.16:.027;
            float height=.57+.28*pick;
            float width=.265+.146*pick-neck*smoothstep(height-.23,height-.13,f.y);
            float side_dist=abs(f.x-.5);
            float jar=(1.-smoothstep(width-edge,width+edge+.001,side_dist))*
                (1.-smoothstep(height-edge,height+edge+.001,f.y));
            float gap=step(.12,display_rand(vec2(id+11.,floor(grid.x)+row*49.)));
            vec3 fruit=mix(vec3(.116,.312,.196),vec3(.69,.214,.071),pick);
            if(group<.35)fruit=mix(vec3(.235,.175,.113),vec3(.784,.622,.434),pick);
            float shine=exp(-92.*abs(f.x-.374))*step(.11,f.y);
            float label=smoothstep(.15,.23,f.y)*(1.-smoothstep(.38,.47,f.y));
            vec3 wrap=mix(vec3(.27,.40,.42),vec3(.92,.864,.672),fract(pick*3.48));
            fruit=mix(fruit,wrap,label);
            if(f.y>height-.089)fruit=mix(vec3(.66,.469,.223),vec3(.207,.118,.089),group);
            fruit*=.64+.42*sqrt(max(.0,1.-pow(side_dist/width,2.)));
            swatch=mix(vec3(.127,.099,.063),fruit+shine*.31,jar*gap);
            if(jar*gap>.5)distance_hit-=min(distance_hit*.72,board);
            if(f.y<.073){
                swatch=vec3(.53,.326,.158);
                distance_hit-=min(distance_hit*.72,board*1.14);
            }
        }else if(shelf)swatch=shelving(local,id,pixel);
        else{
            float trim=1.-smoothstep(.005,.021,abs(wall.y-cap));
            float panel=abs(fract(local.x*4.)-.5);
            swatch=mix(paper,vec3(.29,.18,.11),max(trim,(1.-step(.25,wall.y))*(.62+.31*panel)));
            vec2 picture=abs((local-vec2(.52,.56))*vec2(1.,aspect));
            if(max(picture.x,picture.y)<.258 && !door){
                swatch=vec3(.185,.118,.074);
                if(max(picture.x,picture.y)<.229)
                    swatch=mix(vec3(.36,.52,.57),vec3(.81,.69,.45),smoothstep(.46,.51,wall.y+.045*cos(local.x*23.+id)));
            }
        }
    }
    vec3 walnut=vec3(.37,.19,.093);
    if(door){
        // Cash desk offset from the line of sight through a double door.
        display_item(origin,ray,vec3(1.05,.125,.86),vec3(.22,.255,.145),walnut,false,distance_hit,normal,swatch);
        display_item(origin,ray,vec3(1.05,.392,.86),vec3(.241,.014,.169),walnut*1.41,false,distance_hit,normal,swatch);
        display_item(origin,ray,vec3(.956,.447,.84),vec3(.071,.044,.061),vec3(.12,.15,.17),false,distance_hit,normal,swatch);
        return;
    }
    float high=.238+.136*fract(id*.35);
    float centre=.24+.50*fract(id*.717);
    float z=.34+.29*fract(id*.53);
    // Display desk, moulded overhang and lower ledge.
    display_item(origin,ray,vec3(centre,high-.16,z),vec3(.334,.14,.12),walnut*.68,false,distance_hit,normal,swatch);
    display_item(origin,ray,vec3(centre,high,z),vec3(.36,.021,.163),walnut*1.48,false,distance_hit,normal,swatch);
    display_item(origin,ray,vec3(centre,high-.057,z-.128),vec3(.341,.009,.012),vec3(.63,.42,.18),false,distance_hit,normal,swatch);
    if(grocery){
        for(int k=0;k<7;k++){
            float f=float(k);
            float j=display_rand(vec2(id,f));
            float r=.048+.013*j;
            vec3 fruit=mix(vec3(.34,.51,.099),vec3(.88,.163,.039),j);
            vec3 c=vec3(centre-.266+.087*f,high+.022+r/aspect,z-.057+.099*fract(f*.618));
            display_item(origin,ray,c,vec3(r,r/aspect,r),fruit,true,distance_hit,normal,swatch);
        }
        display_item(origin,ray,vec3(centre,high+.034,z-.129),vec3(.338,.019,.016),walnut*1.56,false,distance_hit,normal,swatch);
        return;
    }
    for(int k=0;k<4;k++){
        if(k==3 && fract(id*.387)<.6)break;
        float f=float(k);
        float v=display_rand(vec2(f,id+floor(id*.209)*.41));
        float top=(.061+.12*v)/aspect;
        vec3 p=vec3(centre-.233+.152*f,high+.022+top,z+.036*sin(id+f));
        vec3 glaze=mix(vec3(.22,.37,.45),vec3(.88,.77,.56),v);
        if(theme<1.){
            p.y=high+.042+.009*f;
            display_item(origin,ray,p,vec3(.064,.021+.009*f,.069),glaze,false,distance_hit,normal,swatch);
        }else{
            display_item(origin,ray,p,vec3(.054,top,.054),glaze,true,distance_hit,normal,swatch);
            display_item(origin,ray,p+vec3(0.,top,0.),vec3(.023,.026,.023),glaze*.82,false,distance_hit,normal,swatch);
        }
    }
}

uniform bool christmas=false;
// Project the reflected world ray onto near and far depth slices.
// Premultiplied layers contain the real skyline, window cuts and cafe.
// Soft mip filtering covers pixel footprints at grazing angles.
vec4 reflected_layer(vec3 pos,vec3 ray,float distance_m,float layer){
    vec2 axis=vec2(.908136,-.418674);
    vec2 normal=vec2(axis.y,-axis.x);
    vec2 delta=pos.xz-vec2(-.5,6.17);
    float forward=dot(ray.xz,normal);
    float t=(distance_m-dot(delta,normal))/max(.05,forward);
    vec2 uv=vec2(dot(delta+t*ray.xz,axis)+32.,pos.y+t*ray.y)/vec2(128.,32.);
    vec2 gap=min(uv,1.-uv);
    float fade=smoothstep(.04,.31,forward)*smoothstep(.0,.06,min(gap.x,gap.y));
    return texture(square_view,vec2(uv.x,.5*(uv.y+layer)),.65)*fade;
}
void fragment(){
    vec3 dx=dFdx(wp),dy=dFdy(wp);
    vec3 face=normalize(cross(dx,dy));
    vec3 eye=normalize(CAMERA_POSITION_WORLD-wp);face=faceforward(face,-eye,face);
    vec3 right=normalize(cross(vec3(0.,1.,0.),face));
    ivec2 address=ivec2(floor(UV2*256.));
    ivec4 meta=ivec4(round(texelFetch(rooms,address,0)*255.));
    ivec4 accent=ivec4(round(texelFetch(rooms,address+ivec2(256,0),0)*255.));
    float seed=(float(meta.x)+.5)/256.;
    float rank=(float(meta.y)+.5)/256.;
    float variation=(float(accent.w)+.5)/256.;
    int layout=meta.z+256*meta.w;
    int style=accent.y;
    int kind=accent.x;
    // Whole apertures on the two square-facing elevations. A world-height
    // cut through DC6D would switch off the top metre of each shop window.
    bool palace=address.y==1 && address.x>=33 && address.x<=61;
    bool targowa=address.y==3 && ((address.x>=89 && address.x<=100) ||
                                    (address.x>=187 && address.x<=191));
    bool lodging=address.y==6 && address.x>=127 && address.x<=140;
    bool hotel=address.y==6 && address.x>=176 && address.x<=182;
    // Ground-floor panes only. The first apartment on the upper floor
    // starts in the same UV2 row at column 251.
    bool batorego=(address.y==4 && address.x>=241 && address.x<=250) ||
        (address.y==5 && address.x>=96 && address.x<=101);
    bool phones=address.y==4 && address.x>=51 && address.x<=53;
    bool gallery=address.y==5 && (address.x==68 || address.x==71 || address.x==74);
    bool corner=gallery || batorego || phones ||
        (address.y==1 && address.x>=196 && address.x<=216) ||
        (address.y==2 && address.x>=124 && address.x<=127);
    bool detailed=photographic && plaza_detail && blue_hour>.001 && (palace || targowa || (winter_glass && (hotel || lodging || corner)));
    bool storefront=hotel || corner || (palace ? address.x<=39 : address.x>=187);
    // Evaluate screen derivatives outside any per-window branch.
    vec2 ux=dFdx(UV),uy=dFdy(UV);
    vec2 footprint=abs(ux)+abs(uy);
    float aspect=1.;
    if(detailed){
        // The inverse UV Jacobian gives height/width even on oblique views.
        // Its determinant cancels in the ratio. Keep globes round on narrow
        // palace windows as well as wide shop panes.
        aspect=clamp(length(dy*ux.x-dx*uy.x)/max(.0000001,length(dx*uy.y-dy*ux.y)),.75,3.);
    }
    bool display_room=detailed && winter_glass && storefront;
    bool dc_shop=display_room && targowa;
    bool district=display_room && palace;
    bool bank_entry=display_room && hotel && address.x==177;
    bool efes=display_room && address.y==1 && address.x>=196 && address.x<=198;
    float bulb=0.;
    bool high_room=layout>=96 && layout<=99;
    vec3 ro=vec3(UV,0.);
    vec3 rd=normalize(vec3(-dot(eye,right)*.94,-eye.y*(high_room?.53:.64),max(.055,dot(eye,face))));
    if(display_room)rd=normalize(vec3(-dot(eye,right),-eye.y/aspect,max(.055,dot(eye,face))));
    vec3 back=vec3(rd.x<0.?-.26:1.26,rd.y<0.?-.18:1.10,1.20);
    vec3 ts=(back-ro)/(sign(rd+vec3(.0000001))*max(abs(rd),vec3(.00001)));
    float hit=min(ts.x,min(ts.y,ts.z));vec3 p=ro+hit*rd;
    bool solid=false;
    int object_id=-1;
    vec3 n=vec3(0.,0.,-1.);
    vec3 tint=mix(vec3(.72,.66,.55),vec3(.62,.71,.66),fract(seed*3.));
    tint*=mix(vec3(.70,.82,.95),vec3(1.12,.84,.67),fract(float(layout)*.618));
    if(hit==ts.x){n=vec3(-sign(rd.x),0.,0.);tint*=.85;}
    if(hit==ts.y){n=vec3(0.,-sign(rd.y),0.);tint=rd.y<0.?mix(vec3(.43,.34,.25),vec3(.51,.41,.29),step(.15,fract(p.x*8.))):vec3(.80,.77,.69);}
    if(!display_room)for(int j=0;j<textureSize(furnishings,0).x/3;j++){
        vec4 raw=texelFetch(furnishings,ivec2(j*3,layout),0);
        if(raw.a<.5){break;}
        if(detailed && lodging && layout==109 && (j==5 || j==8))continue;
        vec4 dim=texelFetch(furnishings,ivec2(j*3+1,layout),0);
        vec3 c=raw.rgb*1.75-.25,h=max(vec3(.003),dim.rgb*.75),nn;
        if(detailed && layout==118 && (j==11 || j==12)){h.x*=aspect*.78;}
        float t=dim.a>.5?intersect_oval(ro,rd,c,h,nn):intersect_box(ro,rd,c,h,nn);
        if(t<hit){solid=true;object_id=j;hit=t;n=nn;tint=texelFetch(furnishings,ivec2(j*3+2,layout),0).rgb;}
    }

    if(display_room && !gallery && !batorego && !phones && !dc_shop && !district && !efes && !bank_entry){
        float wall_hit=hit;
        shop_room(ro,rd,float(address.x),aspect,max(footprint.x,footprint.y),(address.y==1 && address.x==197) || (targowa && address.x==189) || (hotel && (address.x==179 || address.x==181)),hit,n,tint);
        solid=hit<wall_hit;
    }
    float active_room=1.-step(density,rank);
    if(christmas && style>0){float prior=hit;christmas_object(ro,rd,style,layout,variation,hit,n,tint,bulb);if(bulb>.0)tint=mix(tint,texelFetch(palette,ivec2(accent.z,0),0).rgb,.74);if(hit<prior){solid=true;object_id=-1;}}
    // Fabric hangs inside the glazing. Its position and folds occlude the solid furnishings.
    vec2 curtain=ro.xy+rd.xy*.072/rd.z;
    float edge=fract(variation*71.)>.89?.39:.018+.105*fract(seed*9.)+(seed>.91?.10:0.);
    bool drape=!display_room && kind<4 && curtain.x>=-.05 && curtain.x<=1.05 && (curtain.x<edge || curtain.x>1.-edge*.75);
    if(drape){
        float fold=.5+.5*cos(curtain.x*139.+.28*sin(curtain.y*5.));
        if(detailed){fold=mix(fold,.5,smoothstep(.014,.043,footprint.x));}
        tint=mix(vec3(.47,.43,.39),vec3(.83,.77,.67),fold)*(.92+.08*smoothstep(.0,.8,curtain.y));hit=.072;bulb=0.;n=vec3(0,0,-1);}
    bool blinds=!display_room && kind<=3 && !high_room && seed>.61 && curtain.y>(.57+.17*fract(seed*13.));
    if(blinds && !detailed && fract(curtain.y*23.)<.32){tint=vec3(.63,.64,.59);bulb=0.;n=vec3(0,0,-1);}
    vec3 surface=ro+rd*hit;
    vec3 lightdir=normalize(vec3(fract(seed*81.)*1.6-.8,.72,-.65));
    vec3 towards_window=normalize(vec3(.38,.80,-.38)-surface);
    float day_beam=max(0.,dot(n,towards_window));
    float form=.33+.36*day_beam+.21*max(dot(n,lightdir),0.);
    float grain=sin(surface.x*63.+sin(surface.y*25.))*sin(surface.z*36.+surface.y*81.);
    form*=1.+grain*(solid?.026:.012);
    // Window light loses intensity towards the rear and is occluded by the same furniture.
    float visibility=1.;
    vec3 shadow_start=surface+normalize(n)*.010;
    if(!display_room)for(int j=0;j<textureSize(furnishings,0).x/3;j++){
        vec4 raw=texelFetch(furnishings,ivec2(j*3,layout),0);
        if(raw.a<.5){break;}
        if(detailed && lodging && layout==109 && (j==5 || j==8))continue;
        vec4 dim=texelFetch(furnishings,ivec2(j*3+1,layout),0);
        vec3 c=raw.rgb*1.75-.25,h=max(vec3(.003),dim.rgb*.75),sn;
        if(detailed && layout==118 && (j==11 || j==12)){h.x*=aspect*.78;}
        float t=dim.a>.5?intersect_oval(shadow_start,towards_window,c,h,sn):intersect_box(shadow_start,towards_window,c,h,sn);
        if(t<1.3){visibility=min(visibility,.65+.21*smoothstep(.0,.65,t));}
    }
    form*=visibility*mix(1.,.72,smoothstep(.2,1.2,surface.z));
    float baseboard=step(-.13,surface.y)*(1.-step(-.085,surface.y));
    if(!solid && abs(n.y)<.1){tint=mix(tint,vec3(.45,.36,.28),baseboard);}
    if(!solid && n.y>.5){
        float floor_lines=abs(fract(surface.z*4.+.5*floor(surface.x*8.))-.5);
        tint*=.92+.08*smoothstep(.0,.035,floor_lines);
    }
    float evening=smoothstep(.15,.62,darkness+.12*sin(schedule+seed*27.)-.33*seed);
    float inhabited=smoothstep(.16,.38,seed+.12*sin(schedule*.58+seed*31.));
    float occ=active_room*(kind==7?.02:evening*inhabited);
    float exposure=mix(.79,(.085+occ*(.60+.29*fract(seed*12.))),darkness);
    if(kind==4 || kind==5){exposure+=.10*(1.-darkness);}
    vec3 room=pow(tint,vec3(2.2))*form*exposure*mix(vec3(1.),mix(vec3(1.22,.91,.59),vec3(.90,.98,1.13),fract(seed*7.)),occ);
    float fresnel=.085+.25*pow(1.-clamp(dot(face,eye),0.,1.),3.);
    vec3 reflected=reflect(-eye,face);
    vec3 sky_glass=mix(vec3(.071,.085,.089),vec3(.30,.40,.49),smoothstep(-.18,.63,reflected.y));
    room+=active_room*bulb*tint*mix(.28,1.15,darkness);
    if(photographic){room*=mix(vec3(1.),vec3(2.15,1.48,1.04),occ*darkness);room+=occ*darkness*vec3(.09,.043,.012);}
    if (photographic) {
        float facing = clamp(dot(face,eye),0.0,1.0);
        // Dielectric glazing with a Schlick Fresnel term. No fabricated facade reflections.
        fresnel = 0.062 + 0.68 * pow(1.0 - facing, 5.0);
        vec3 exterior = mix(vec3(0.035,0.043,0.048),vec3(0.29,0.41,0.54),
            smoothstep(-0.15,0.62,reflected.y));
        float haze_band = exp(-abs(reflected.y-0.18)*5.0);
        sky_glass = exterior + vec3(0.24,0.25,0.25)*haze_band;
        // Warm light behind the glazing, modulated by each room's occupancy.
        float warm=fract(seed*17.53);
        // Keep upper floors varied. Ground-floor displays are brighter at dusk.
        if(blue_hour>.001){
            float plaza=1.-smoothstep(21.,33.,distance(wp.xz,vec2(18.,-3.)));
            float shop=plaza*(1.-smoothstep(3.85,4.35,wp.y));
            float light=active_room*mix(occ,1.,shop)*blue_hour;
            float pool=1.-smoothstep(.06,.68,length((UV-vec2(.46,.48))*vec2(1.,.84)));
            vec3 amber=mix(vec3(1.,.43,.123),vec3(1.,.71,.35),warm);
            room*=mix(vec3(1.),vec3(.36,.51,.73),blue_hour*(1.-occ));
            room+=light*amber*(.12+form*(.73+.54*pool)+.22*bulb);
            sky_glass=mix(sky_glass,vec3(.135,.235,.42),blue_hour*.72);
        }
        vec3 tungsten=mix(vec3(1.,.51,.19),vec3(1.,.83,.56),warm);
        float falloff=1.-.34*smoothstep(.35,2.4,abs(surface.z));
        room *= mix(.94,1.,darkness);
        room += tungsten*occ*darkness*falloff*(.11+.42*fract(seed*41.7))*form;
    }
    vec3 glass=mix(room,sky_glass*mix(1.,.16,darkness),fresnel);
    if(detailed){
        // Neighbours share a layout and rank. Vary their occupancy by the
        // per-opening accent, keeping the shop displays on later than flats.
        float score=storefront ? .70*rank : fract(rank+4.02*variation-2.*seed);
        bool upper_dc=targowa && !storefront && winter_glass;
        if(upper_dc){
            // Mix the original schedules with a shared threshold in the
            // suites next to the palace. Leave a dimmer eastern stair.
            bool suite=layout==105 || layout==113 || layout==119;
            float shared_threshold=suite?.207:(layout==80?.826:mix(.146,.866,smoothstep(.71,.91,variation)));
            score=mix(score,shared_threshold,suite?.604:(layout==107 || layout==80?.63:.0));
        }
        float on=kind==7 ? 0. : 1.-step(density*(storefront?1.:.84),score);
        float warm=fract(seed*5.87+variation*.63);
        vec3 lamp=mix(vec3(1.,.361,.088),vec3(1.,.607,.252),warm);
        // Re-use the first ray hit. A lamp behind a cupboard cannot light
        // its front, and the window reveals darken towards the frame.
        vec3 source=vec3(.28+.44*variation,storefront?.66:.51+.24*warm,.32+.14*seed);
        // Layout 118 has its own opal lamp on a table, including D658's
        // main arch. Illuminate that actual object instead of adding a pendant.
        bool opal=layout==118 && !display_room;
        if(display_room)source=vec3(.31+.37*fract(float(address.x)*.377),.65+.088*fract(variation*8.),.29+.15*variation);
        if(opal){source=vec3(.731,.642,.587);}
        vec3 delta=source-surface;
        float range2=dot(delta,delta);
        float incidence=max(dot(n,delta)*inversesqrt(range2+.008),0.);
        float bounce=.22+.78*incidence;
        float illumination=visibility*bounce/(.26+range2*(storefront?2.16:1.04));
        vec3 fabric=mix(tint*tint,tint,.24);
        vec3 interior=fabric*(vec3(.057,.084,.144)*form);
        float strength=(storefront?1.04:1.39)*(.76+.46*fract(variation*3.4));
        if(palace && storefront){
            strength*=1.+.39*blue_hour;
            lamp*=mix(vec3(1.),vec3(1.,.98,.7),blue_hour);
        }
        float indirect=.052+.09*form;
        if(drape){illumination*=.58;}
        interior+=on*lamp*strength*fabric*(indirect+.98*illumination);
        // A shaded pendant in selected rooms, projected onto its own plane,
        // sharing the same parallax and depth test as the furniture.
        vec2 q=(UV+rd.xy*source.z/rd.z-source.xy)*vec2(1.,aspect);
        float r2=dot(q,q);
        float pixel=max(.001,max(footprint.x,footprint.y*aspect));
        float radius=display_room?.042:(storefront?.055:.039);
        float disc=1.-smoothstep(radius-.58*pixel,radius+.58*pixel,sqrt(r2));
        disc*=min(1.,4.*radius*radius/(pixel*pixel));
        float visible=opal?0.:step(source.z,hit*rd.z)*(storefront?1.:step(.4,variation));
        float cord=step(0.,q.y)*(1.-smoothstep(.0,.006+pixel,abs(q.x)))*min(1.,.007/pixel);
        if(lodging && layout==109){
            // Two existing fixtures have fine cords. Integrate their
            // coverage over the footprint at the fixture plane.
            vec2 line=UV+rd.xy*.5186/rd.z;
            float w=max(.001,footprint.x);
            vec2 dist=abs(vec2(line.x)-vec2(.4294,.6833));
            vec2 cover=(clamp(.0059+.5*w-dist,vec2(0.),vec2(w))-
                clamp(-.0059+.5*w-dist,vec2(0.),vec2(w)))/w;
            cover*=smoothstep(vec2(.751,.81),vec2(.765,.826),vec2(line.y));
            interior*=1.-.54*max(cover.x,cover.y)*step(.516,hit*rd.z);
            visible=0.;
        }
        interior*=1.-.72*cord*visible;
        interior+=on*visible*(lamp*.17*exp(-r2*43.)+mix(lamp,vec3(1.),.32)*disc*2.7);
        float glow=step(source.z-.105,hit*rd.z);
        interior+=on*glow*lamp*(opal?.41:.19)*exp(-r2*(opal?19.:38.));
        if(opal && !drape && (object_id==11 || object_id==12)){
            float globe=.64+.36*max(0.,dot(n,-rd));
            interior+=on*globe*vec3(3.2,1.77,.61);
        }
        interior+=bulb*tint*active_room;
        if(blinds && !drape){
            float span=footprint.y*23.;
            float slat=1.-smoothstep(.16-.5*span,.16+.5*span+.001,abs(fract(curtain.y*23.)-.5));
            slat=mix(slat,.32,smoothstep(.38,1.,span));
            interior=mix(interior,vec3(.017,.024,.035)+on*lamp*.135,.88*slat);
        }
        if(district){
            // Preserve all seven existing density thresholds and the
            // four street bounce lights selected by plaza.gd.
            interior=palace_office(wp,-eye,pixel,on);
            glow=0.;
            visible=0.;
            solid=true;
        }else if(bank_entry){
            interior=bank_hall(wp,-eye,pixel,on);
            glow=0.;
            visible=0.;
            solid=true;
        }else if(efes){
            on=step(.24,density);
            interior=efes_room(wp,-eye,pixel,on);
            glow=0.;
            visible=0.;
            solid=true;
        }else if(gallery || batorego || phones || dc_shop){
            // A single occupancy switch and lighting state for this restaurant.
            on=step(.24,density);
            interior=gallery?display_gallery(wp,-eye,pixel,on):
                dc_shop?targowa_store(wp,-eye,pixel,on):
                phones?showroom(wp,-eye,pixel,on):tatrzanska(wp,-eye,pixel,on);
            glow=0.;
            visible=0.;
            solid=true;
        }
        vec2 gap=min(UV,1.-UV)*vec2(1.,aspect);
        float reveal=.55+.45*smoothstep(.0,.127,min(gap.x,gap.y));
        // Reduce indirect light just under the head and behind the sill.
        reveal*=.61+.39*smoothstep(.04,.31,gap.y);
        vec3 outside=mix(vec3(.049,.084,.14),vec3(.198,.314,.54),
                         smoothstep(-.19,.42,reflected.y));
        float shine=fresnel+.044*(1.-UV.y)+.034*(1.-on);
        if(winter_glass){
            // Reflect the two real lanterns in the individual panes. Their
            // highlights move across the glazing as the observer walks by.
            vec3 first=normalize(vec3(23.95,4.384,-7.50)-wp);
            vec3 second=normalize(vec3(22.85,3.764,-7.50)-wp);
            float alignment=max(dot(first,reflected),dot(second,reflected));
            float angular=max(.0006,pixel*pixel*.14);
            float highlight=exp((alignment-1.)/angular)*min(1.,.001/angular);
            float haze=exp((alignment-1.)*39.);
            float sill=smoothstep(.04,.44,UV.y)*(1.-smoothstep(.85,1.,UV.y));
            vec3 amber=vec3(1.,.49,.18);
            outside*=vec3(.69,.85,1.02)*(.56+.52*UV.y);
            outside+=amber*(highlight*4.2+haze*.48);
            // Room radiance is linear. Shape the lamp shoulder before the
            // glass reflection, so the shelves stay legible near lights.
            float top=smoothstep(.54,.99,UV.y);
            interior*=1.-top*.42;
            interior*=mix(vec3(.7,.82,.94),vec3(.81,.88,.86),on);
            interior+=on*amber*(.009+.028*sill)*visibility*float(!solid);
            interior+=on*lamp*exp(-r2*19.)*glow*.052;
            if(display_room && !gallery && !batorego && !phones && !dc_shop && !district && !efes && !bank_entry)interior+=on*disc*visible*vec3(.98,.86,.61);
            interior=interior/(1.+.69*interior);
            float horizon=smoothstep(-.25,.25,reflected.y);
            outside+=vec3(.08,.119,.162)*horizon;
            shine+=.04+.037*(1.-sill);
            shine+=.024*(1.-on)+.042*smoothstep(.15,.69,reflected.y);
            // The dark upper sash sees less sky under the stone hood.
            float hood=1.-smoothstep(.82,1.,UV.y)*.45;
            vec4 row=reflected_layer(wp,reflected,32.,0.);
            vec4 car=reflected_layer(wp,reflected,11.9,1.);
            if(hotel || lodging || corner){
                row=vec4(0.);
                // From the hotel the tram is in the reverse hemisphere.
                // Its atlas already contains world-space lateral coordinates.
                vec2 axis=vec2(.908136,-.418674);
                vec2 away=vec2(axis.y,-axis.x);
                float forward=-dot(away,reflected.xz);
                vec2 offset=wp.xz-vec2(-.5,6.17);
                float travel=(dot(offset,away)-11.9)/max(.05,forward);
                vec2 uv=vec2(dot(offset+travel*reflected.xz,axis)+32.,wp.y+travel*reflected.y)/vec2(128.,32.);
                float fade=smoothstep(.04,.33,forward)*smoothstep(0.,.08,travel)
                    *smoothstep(.0,.04,min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y)));
                // Use a minimum filter footprint over fine foliage, while
                // preserving the larger footprint of distant reflections.
                vec2 mirror_uv=vec2(uv.x,.5*(uv.y+1.));
                float lod=clamp(log2(max(pixel*365.,1.)),1.78,4.);
                car=(hotel||lodging||phones)?textureLod(square_view,mirror_uv,lod)*fade*.58:vec4(0.);
                if(hotel || lodging)shine+=.085;
            }
            outside=outside*(1.-row.a)+row.rgb;
            outside=(outside*(1.-car.a)+car.rgb)*hood;
            outside*=mix(.62,.95,fract(variation*3.664));
            shine=clamp(shine,.045,.84);
            if(phones){
                // The north-facing panes look across the square to
                // the D658 elevation. Project onto its surveyed plane.
                vec2 axis=vec2(.908136,-.418674);
                vec2 away=vec2(axis.y,-axis.x);
                float forward=-dot(away,reflected.xz);
                float depth=dot(wp.xz-vec2(-.5,6.17),away)/max(.08,forward);
                vec3 hit=wp+depth*reflected;
                float along=dot(hit.xz-vec2(-.5,6.17),axis);
                vec3 street=mix(vec3(.067,.091,.157),vec3(.135,.249,.398),
                    smoothstep(.02,.53,reflected.y));
                float lintel=13.12+max(.0,3.54-.57*abs(along-18.49));
                float roof=step(.02,along)*step(along,37.92)*step(.09,forward);
                float aa=clamp(pixel*depth*.47,.041,.405);
                float column=abs(mod(along-4.59,3.159)-1.5795);
                float y=hit.y-.024*along;
                float dy=min(abs(y-2.08),min(abs(y-6.15),abs(y-10.08)));
                float bay=(1.-smoothstep(.59-aa,.59+aa,column))*
                    (1.-smoothstep(1.03-aa,1.03+aa,dy));
                float rim=min(abs(y-4.33),abs(y-8.19));
                vec3 brick=mix(vec3(.046,.068,.103),vec3(.019,.032,.054),bay);
                brick+=vec3(.045,.054,.062)*(1.-smoothstep(.08,.14+aa,rim));
                brick+=vec3(.267,.109,.029)*bay*on*
                    smoothstep(.3,.72,cos(1.45*floor(along/3.159)+floor(y/4.)));
                street=mix(street,brick,roof*(1.-smoothstep(lintel-aa,lintel+aa,hit.y)));
                street=mix(street,vec3(.081,.115,.172),1.-smoothstep(-.8,.22,hit.y));
                float angle=1.-clamp(dot(face,eye),0.,1.);
                shine=.144+.536*pow(angle,1.92)+.047*(1.-sill);
                outside=(street*(1.-car.a)+1.21*car.rgb)*hood;
                outside+=amber*(2.45*highlight+.086*haze);
            }
            if(bank_entry){
                // Reflect the returning stone jambs and the two existing
                // bronze pulls. Keep the opposing tram in the square atlas.
                vec2 axis=vec2(.923077,-.384615);
                vec2 depth=vec2(.384615,.923077);
                vec2 rel=wp.xz-vec2(25.142,-30.016);
                float x=dot(rel,axis)-4.981;
                float z=dot(rel,depth);
                vec2 slope=vec2(dot(reflected.xz,axis),reflected.y)/max(.04,dot(reflected.xz,depth));
                vec2 pull=vec2(x,wp.y)+slope*(-.123-z);
                float border=max(abs(abs(pull.x)-.079)-.019,abs(pull.y-3.162)-.228);
                float jamb=smoothstep(.486,.56,abs(x+slope.x*(.148-z)));
                // Targowa 1 is in the reflected half-space between
                // the two jambs. Use the same five shop bays as the tram.
                vec2 frontage=vec2(.903669,-.428232);
                vec2 inward=vec2(-frontage.y,frontage.x);
                vec2 base=wp.xz-vec2(34.,-9.76);
                float shop_distance=-dot(base,inward)/max(.063,dot(reflected.xz,inward));
                vec2 bank_image=vec2(dot(base+shop_distance*reflected.xz,frontage),wp.y+shop_distance*reflected.y);
                vec2 bay=bank_image.x<3.4?vec2(1.935,1.155):(bank_image.x<7.23?vec2(5.345,1.545):
                    (bank_image.x<9.91?vec2(8.58,1.03):(bank_image.x<13.36?vec2(11.57,1.42):vec2(15.30,1.58))));
                bool upper=bank_image.y>6.12;
                if(upper)bay=vec2(bank_image.x<3.2?1.811:(bank_image.x<6.?4.537:
                    (bank_image.x<8.86?7.35:(bank_image.x<11.71?10.322:(bank_image.x<14.56?13.153:15.808)))),.83);
                vec2 half_pane=vec2(bay.y,upper?1.61:1.94);
                vec2 pane_uv=bank_image-vec2(bay.x,upper?(bank_image.y<11.36?8.7:13.8):3.155);
                vec2 pane_edge=abs(pane_uv)-half_pane;
                float blur=clamp(.065+1.236*shop_distance*pixel,.077,.32);
                float rim=max(pane_edge.x,pane_edge.y);
                float opening=1.-smoothstep(-blur,blur,rim);
                float bars=smoothstep(.016,.052+blur,min(abs(pane_uv.x),abs(pane_uv.y-.84)));
                float trim=1.-smoothstep(.069,.129+blur,abs(rim-.095));
                vec2 lamp_offset=pane_uv-vec2(.32,.435);
                float bulb_image=exp(-dot(lamp_offset,lamp_offset)*7.);
                float lit=upper?.221+.123*cos(bay.x):.649+.205*cos(bay.x);
                vec3 facade=vec3(.057,.084,.144)*(.83+.736*trim);
                vec3 pane=vec3(.014,.028,.052)+vec3(.935,.536,.234)*bars*lit*
                    (.105+1.98*bulb_image+.319*exp(-dot(pane_uv,pane_uv)*.75));
                vec2 gate=min(bank_image-vec2(.0,.7),vec2(17.39,16.74)-bank_image);
                outside=mix(outside,mix(facade,pane,opening)*hood,smoothstep(-.21,.23,min(gate.x,gate.y))*(1.-car.a));
                outside=mix(outside,vec3(.029,.049,.084),.95*jamb);
                outside=mix(outside,vec3(.308,.128,.045),.67*(1.-smoothstep(-.003,.013+pixel,border)));
                float margin=1.-smoothstep(.036,.103,.553-abs(x));
                shine=clamp(.238+.43*pow(1.-clamp(dot(face,eye),0.,1.),1.8)+.066*(1.-sill)+.131*margin,.0,.68);
                reveal*=1.-.203*margin;
            }
            if(efes){
                vec3 street=mix(vec3(.048,.073,.124),vec3(.225,.312,.519),
                    smoothstep(-.025,.527,reflected.y));
                outside=efes_return(wp,reflected,pixel,street)*hood;
                float angle=1.-clamp(dot(face,eye),0.,1.);
                float border=min(gap.x,gap.y);
                float bevel=1.-smoothstep(.016,.038+pixel,border);
                float shade=1.-smoothstep(.015,.08+pixel,border);
                shine=.216+.661*pow(angle,1.43)+.039*(1.-sill)+.122*bevel;
                if(address.x==197){
                    // The stone arch clips the reflected street at the
                    // opening. The grip projects 20 cm in front of this pane.
                    vec2 local=vec2(.909492,-.415722);
                    vec2 along=vec2(local.y,-local.x);
                    float u=dot(wp.xz-vec2(59.455,-32.258),local)-3.202;
                    float dist=max(.03,dot(reflected.xz,along));
                    vec2 slope=vec2(dot(reflected.xz,local),reflected.y)/dist;
                    vec2 target=vec2(u,wp.y)+1.10*slope;
                    float aperture=length(vec2(target.x,max(.0,target.y-5.26)));
                    float gate=1.-smoothstep(.514,.571,aperture);
                    float gate_light=exp(-1.4*abs(target.y-4.064));
                    outside=mix(vec3(.031,.024,.021)+vec3(.132,.073,.032)*gate_light,outside,gate);
                    vec2 grip=abs(vec2(u+.131,wp.y-3.682)+.179*slope);
                    float metal=1.-smoothstep(-.007,.014+pixel,max(grip.x-.021,grip.y-.175));
                    outside=mix(outside,vec3(.468,.244,.065),.844*metal);
                    shine*=.733;
                }
                // Dim the gasket but retain a narrow reflected edge.
                reveal*=1.-.33*shade;
                outside+=vec3(.092,.123,.164)*bevel;
                shine=min(shine,.79);
            }
            if(district){
                // Tint and angular return on the seven office panes.
                // Keep the trolley and roofline in the same reflected
                // frame as the other openings in this elevation.
                float facing=clamp(dot(face,eye),0.,1.);
                float edge_angle=1.-facing;
                float shininess=.129+.674*pow(edge_angle,1.62)+.082*(1.-on);
                float reflected_street=clamp(row.a+car.a,0.,1.);
                // Keep masonry cooler than the room. Windows interrupt
                // the street reflection with a darker, narrower return.
                float pane=1.-smoothstep(.019,.046,row.r);
                vec3 tint_glass=vec3(1.37,1.61,1.86)-vec3(.527)*pane*(1.-car.a);
                vec3 street=outside*mix(vec3(1.),tint_glass,reflected_street);
                float beam=max(.00058,pixel*facing/max(1.,length(CAMERA_POSITION_WORLD-wp)));
                vec3 view=palace_frontage(wp,reflected,beam,street);
                // The old atlas has all cafe windows glowing like open
                // lamps. Re-establish the darker timber and red paint
                // ahead of the distant frontage, independently of the sky.
                vec3 trolley=car.rgb*vec3(.312,.393,.493);
                view=view*(1.-car.a)+trolley*hood;
                // Square lamp in front of the main entrance. Its pole
                // and two opals stand in front of both atlas layers.
                vec2 to_post=vec2(23.4,-7.50)-wp.xz;
                float run=dot(to_post,reflected.xz)/max(.001,dot(reflected.xz,reflected.xz));
                float separation=length(run*reflected.xz-to_post);
                float y_post=wp.y+run*reflected.y;
                float blur=clamp(.015+.5*pixel,.02,.112);
                float pole=(1.-smoothstep(.056-blur,.056+blur,separation))*step(.0,run)
                    *smoothstep(.53,.69,y_post)*(1.-smoothstep(4.44,4.52,y_post));
                view=mix(view,vec3(.014,.019,.027),.88*pole);
                // Project the brass ribs and top rim of the two lamps.
                // The opal tapers from .096 to .161 over a .301 m rise.
                vec3 head=(dot(first,reflected)>dot(second,reflected)
                    ?vec3(23.95,4.384,-7.50):vec3(22.85,3.764,-7.50))-wp;
                float reach=dot(head,reflected);
                vec3 miss=reach*reflected-head;
                float across=dot(miss.xz,normalize(vec2(-reflected.z,reflected.x)+vec2(.00001)));
                float half_width=.1285+.216*miss.y;
                float boundary=max(abs(across)-half_width,abs(miss.y)-.1505);
                float soft=.017+beam*max(.001,reach);
                float frost=(1.-smoothstep(-soft,soft,boundary))*step(.0,reach);
                float rib=1.-smoothstep(.006,.009+soft,abs(abs(across)-.48*half_width));
                float cap=1.-smoothstep(.011,.026+soft,max(abs(across)-.171,abs(miss.y-.165)));
                float heel=1.-smoothstep(.006,.019+soft,max(abs(across)-.115,abs(miss.y+.166)));
                view*=1.-.52*max(cap,heel)*step(.0,reach);
                view+=amber*hood*(frost*(4.32-2.27*rib)+.68*highlight+.219*haze);
                // The opal pendants reflect in the coach windows, each
                // at its measured position beyond the near bodywork.
                vec2 tram=wp.xz-vec2(27.983,-18.802);
                vec2 down=vec2(.89801,-.43996);
                vec2 lateral=vec2(.43996,.89801);
                float travel=dot(tram,lateral)/max(.045,-dot(reflected.xz,lateral));
                float station=dot(tram+travel*reflected.xz,down);
                float pendant=1.66*clamp(floor(station/1.66)+.5,-1.5,1.5);
                vec2 cone=vec2(station-pendant,wp.y+travel*reflected.y-3.385);
                float radius2=dot(cone,cone);
                float room_light=(exp(-radius2*57.)+exp(-radius2*8.5)*.24)*car.a;
                view+=vec3(1.,.559,.197)*room_light*2.13;
                // The lower pane sees the dark reveal and the return
                // below the sill. The skylight remains in the upper sash.
                float foot=smoothstep(.014,.32,UV.y);
                shine=clamp(shininess+.044*(1.-sill)+.074*pole,.098,.71);
                shine*=.392+.608*foot;
                float margin=smoothstep(.017,.073,min(gap.x,gap.y));
                reveal*=.313+.687*margin;
                shine*=.49+.51*margin;
                outside=view;
            }
            interior*=mix(vec3(.67,.70,.70),vec3(1.48,1.08,.72),on);
            if(display_room && !gallery && !batorego && !phones && !dc_shop && !district && !efes && !bank_entry)interior+=on*lamp*(.038+.055*sill)*form;
            interior+=on*visible*lamp*exp(-r2*65.)*.26;
            if(upper_dc){
                // The original desk in 119, reading chair in 107,
                // shelving in 113 and two side tables in 105 survive.
                // Add a small pool of tungsten light near the sill,
                // using the same fitted coordinate frame as the furniture.
                bool reading=layout==107;
                bool desk=layout==119;
                bool coffee_table=layout==105;
                bool library=layout==113;
                bool tall=library && variation<.71;
                vec3 task=desk?vec3(.302,.572,.338):(coffee_table?vec3(.727,.362,.588):
                    (reading?vec3(.614,.286,.161):(tall?vec3(.687,.263,.173):vec3(.246,.219,.146))));
                bool practical=desk || coffee_table || reading || library;
                vec3 diff=task-surface;
                vec3 metric=diff*vec3(1.,aspect,1.);
                float distance_sq=dot(metric,metric);
                float lamp_wash=.158+.842*max(.0,dot(n,normalize(metric)));
                vec3 amber_light=vec3(1.,.51,.179);
                vec3 sill_bounce=vec3(.0);
                if(practical){
                    sill_bounce=(.008+fabric)*amber_light*lamp_wash*(.121/(.034+distance_sq));
                    if(coffee_table && object_id==19){
                        float roundness=clamp(dot(n,-rd),.0,1.);
                        sill_bounce+=vec3(1.,.577,.241)*(.629+.853*roundness);
                    }
                }
                // A fabric shade, brass stem and weighted foot at a single
                // physical depth. The existing desk top supports one lamp.
                // Occlude the beam behind the original furniture and drapes.
                vec2 shade_q=(UV+rd.xy*task.z/rd.z-task.xy)*vec2(1.,aspect);
                float aa=clamp(pixel*.59,.001,.076);
                float plane=hit*rd.z;
                float light_cover=step(task.z-(coffee_table?.145:.014),plane)*(drape?.0:1.);
                float reach=(desk?.144:task.y-.016)*aspect;
                float shade_width=(tall?.068:(library?.089:.079))-(tall?.066:.287)*shade_q.y;
                float shade=1.-smoothstep(-aa,aa,max(abs(shade_q.x)-shade_width,abs(shade_q.y)-.078));
                float line=1.-smoothstep(.0,.009+aa,abs(shade_q.x));
                float post=line*(1.-smoothstep(.46*reach,.50*reach+aa,abs(shade_q.y+.5*reach)))*min(1.,.011/aa);
                float foot=1.-smoothstep(-aa,aa,max(abs(shade_q.x)-.070,abs(shade_q.y+reach)-.015));
                float shine_tip=1.-smoothstep(.002,.016+aa,abs(shade_q.y+.069));
                float r=dot(shade_q,shade_q);
                // Bias warm transmission towards the bottom lights.
                // Preserve both the slats and the existing ceiling lamps.
                float pane=smoothstep(.70-.45*pixel,.736+.45*pixel,UV.y);
                float band=1.-smoothstep(.018,.069+pixel,abs(UV.y-.724));
                float slide=UV.x+.109*rd.x/rd.z;
                float gather=fract(variation*8.351);
                float u=mix(slide,1.-slide,step(.52,gather));
                float hem=mix(.035,.249,fract(variation*4.92));
                float curtain_edge=1.-smoothstep(hem-pixel,hem+pixel,u);
                float folds=.5+.5*cos(u*102.)*(1.-smoothstep(.014,.053,pixel));
                float edge_light=exp(-19.*abs(u-hem))*.042;
                vec3 linen=vec3(.016,.022,.028)+lamp*on*(.048+.073*folds+edge_light);
                interior=mix(interior,linen,.81*curtain_edge*(1.-pane));
                interior*=mix(.418,.129,pane)*(1.-.49*band);
                // Retain warm highlights in the shades. The rear wall and
                // the undersides of the bookcase receive only indirect light.
                if(desk || library){
                    float occlusion=library && (object_id==10 || object_id==11)?.364:1.;
                    float veil=smoothstep(.04,.39,interior.r);
                    interior*=mix(.747,tall?.386:.489,veil)*occlusion*vec3(1.,.839,.771);
                    sill_bounce*=.721;
                }
                interior*=.73+.27*form;
                interior+=on*(sill_bounce+.59*visible*lamp*disc);
                if(practical){
                    if(coffee_table){
                        // Amber scatter across the lace and the face of the globe.
                        float veil=exp(-19.*r)*step(task.z-.28,plane);
                        interior+=on*amber_light*.294*veil;
                    }else{
                        vec3 brass=vec3(.015,.009,.006)+on*amber_light*(.074+.277*line);
                        interior=mix(interior,brass,max(post,foot)*light_cover);
                        float pleat=cos(shade_q.x*226.)*(1.-smoothstep(.007,.03,pixel));
                        float curved=exp(-53.*shade_q.x*shade_q.x);
                        vec3 lampcloth=vec3(.045,.037,.029)+on*vec3(1.,.492,.145)*
                            (.85+.51*shine_tip+.67*exp(-r*193.)+.151*pleat)*(.521+.61*curved);
                        if(tall)lampcloth*=mix(vec3(.311,.132,.066),vec3(1.,.631,.414),curved);
                        interior=mix(interior,lampcloth,shade*light_cover);
                    }
                    interior+=on*light_cover*amber_light*(.31*exp(-r*57.)+.095*exp(-r*10.));
                }
                // A cool reflection grows in the top light behind the
                // lintel. Retain the opposite roof and shop silhouette.
                float sky=smoothstep(.012,.662,reflected.y);
                float facing2=clamp(dot(face,eye),.0,1.);
                vec3 blue=mix(vec3(.062,.113,.191),vec3(.132,.223,.412),sky);
                outside=mix(outside,blue,.59*(1.-.64*row.a));
                outside*=mix(.58,.93,gather)+.074*pane;
                // Reflected blue-hour belt, with the strongest return
                // along the low western sky between the opposing roofs.
                float horizon_angle=reflected.y+.103*reflected.x;
                float gleam=exp(-92.*pow(abs(horizon_angle-.294),2.));
                outside+=vec3(.031,.058,.103)*gleam*(1.-row.a);
                if(desk || library)outside*=.754;
                shine=clamp(.17+.16*pane+.061*sky+.49*pow(1.-facing2,2.),.07,.75);
                reveal*=1.-.42*smoothstep(.825,.99,UV.y);
            }
        }
        glass=mix(glass,mix(interior*reveal,outside,shine),blue_hour);
    }
    if(photographic && winter_glass && blue_hour>.0){
        if(!detailed){
            vec3 cool=vec3(.032,.058,.094)*(.7+.43*UV.y);
            float used=.29+.21*fract(17.27*variation);
            glass=mix(glass,cool*.55+glass*vec3(1.,.75,.53)*used/(1.+glass*.86),blue_hour);
        }
        // Compatibility outputs in display space, Forward+ takes linear RGB.
        if(OUTPUT_IS_SRGB)glass=mix(glass,pow(max(glass,vec3(.00001)),vec3(.49)),blue_hour);
    }
    ALBEDO=glass*mix(vec3(1.),COLOR.rgb,step(.5,UV2.y));
}
