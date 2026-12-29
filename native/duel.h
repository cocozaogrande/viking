#pragma once
namespace duel {
enum Action { Idle, Light, Heavy, Guard, Step, Charge, Hurt, Broken, Kick, Dead, Grab, Held, Toss, Cast };
enum Input { Forward=1, Back=2, Left=4, Right=8, Cut=16, Chop=32, Block=64, Dodge=128, Rush=256, Boot=512, Jump=1024, Wrestle=2048, Spear=4096, Hold=8192 };
struct Strike {int start,active,end,damage,pressure; double reach;};
constexpr Strike moves[5][2]={{{8,4,13,13,12,1.5},{18,5,21,26,28,1.5}},{{14,6,22,23,30,2},{29,6,30,36,55,2}},
 {{12,4,17,14,14,2.62},{21,5,23,27,26,2.86}},
 {{10,4,15,14,14,1.64},{19,5,22,27,33,1.82}},
 {{9,4,14,12,17,1.42},{20,6,23,29,43,1.65}}};
constexpr double ledges[5][4][3]={
 {{-4.8,1.3,.68},{4.8,1.3,.68},{0,-5.9,.86},{0,6,.52}},
 {{-5,0,.45},{5,0,.45},{0,0,0},{0,0,0}},
 {{-4,-3,.57},{4,-3,.74},{0,5,.42},{0,0,0}},
 {{-4.6,3,.61},{4.6,-3,.82},{-2.1,-5.4,.52},{2.1,5.4,.93}},
 {}
};
inline double floor_at(double x,double z,int arena=0) {
 for(auto &p:ledges[arena]){
  if(!p[2])continue;
  double dx=x-p[0],dz=z-p[1];
  if(dx*dx+dz*dz<2.56)return p[2];
 }
 return 0;
}
struct Fighter {
 int arena=0;
 double y=0,vy=0,vx=0,vz=0;
 double pushX=0,pushZ=0;
 int jumps=0,redirect=0,ammo=3,air=0,chain=0,instinct=3,recharge=0,punish=0,guard=100;
 bool grounded()const{return !air;}
 void gravity(){
  double floor=floor_at(x,z,arena);
  if(!air&&floor<y)air=1;
  if(!air)return;
  y+=vy;vy-=vy>0?.012:.0192;
  if(y<=floor&&vy<0){air=0;jumps=redirect=0;y=floor;vy=0;vx=vz=0;}
  else ++air;
 }
 double x=0,z=0;
 int hp=180, stamina=6000, posture=0, fury=0;
 Action action=Idle;
 int frame=0,rest=0,side=0,parry=0,lastGuard=-100;
 bool spent=false;
 void enter(Action a){ action=a; frame=0; spent=false; }
 void pay(int n){stamina-=60*n;if(stamina<0)stamina=0;rest=48;}
 void gain(int n){fury+=n;if(fury>100)fury=100;}
 void move(double dx,double dz){
  if(floor_at(x+dx,z+dz,arena)>y+.025)return;
  x+=dx;z+=dz;
  double r=__builtin_sqrt(x*x+z*z);
  double limit=arena==4?7.5:12.;
  if(r>limit){x*=limit/r;z*=limit/r;}
 }
};
struct Match {
 struct Missile {
  double x=0,y=0,z=0,vx=0,vy=0,vz=0;
  bool active=false;
 } spear;
 void projectile(){
  auto &p=spear;
  if(!p.active)return;
  p.x+=p.vx;p.z+=p.vz;p.y+=p.vy;p.vy-=.006;
  double x=p.x-f[1].x,z=p.z-f[1].z,h=p.y-f[1].y;
  if(p.y<=floor_at(p.x,p.z,f[0].arena)||p.x*p.x+p.z*p.z>175)p.active=false;
  else if(x*x+z*z<.31&&h>=0&&h<1.96){
   p.active=false;
   auto &b=f[1];
   if(b.action==Held||(b.action==Step&&b.frame<12))return;
   source=0;stop=5;
   if(b.action==Guard){signal=2;b.pay(14);return;}
   b.hp=b.hp>24?b.hp-24:0;
   b.enter(b.hp?Hurt:Dead);signal=8;
  }
 }
 int rival=0,level=1;
 Strike strike(int i,bool heavy)const{return moves[i?rival+1:0][heavy];}
 bool invulnerable=false;
 Fighter f[2];
 int tick=0,stop=0,signal=0,buffer=0,life=0,plan=0,next=40,source=0;
 unsigned seed=7351;
 Match(){f[0].z=2;f[1].z=-2;}
 double distance()const {
  double x=f[0].x-f[1].x,z=f[0].z-f[1].z;
  return __builtin_sqrt(x*x+z*z);
 }
 int bot(double d){
  if(tick<next)return plan;
  seed=seed*1664525u+1013904223u;
  int roll=(seed>>16)%100;
  if(level==1&&rival==0){
   next=tick+14+roll%10;
   if(floor_at(f[1].x,f[1].z,f[1].arena)<f[0].y&&d<3.5&&f[1].grounded())return plan=Forward|Jump;
   if(d>2.0)return plan=Forward|(d>4&&roll<40?Rush:0);
   if(f[1].stamina<960)return plan=Back;
   return plan=roll<16?Block:roll<26?Right:roll<60?Cut:Chop;
  }
  const int wait[]={29,17,12,9};
  next=tick+wait[level]+roll%6;
  auto &me=f[1],&p=f[0];
  const double reach=strike(1,false).reach;
  if(floor_at(me.x,me.z,me.arena)<p.y&&d<3.5&&me.grounded())return plan=Forward|Jump;
  if(level>=2&&me.stamina>=960){
   if(spear.active&&roll<level*28)return plan=Dodge|Left;
   if(p.action==Guard&&d<1.75)return plan=Boot;
   if((p.action==Light||p.action==Heavy||p.action==Grab)&&d<2.36){
    if(p.frame>=13)return plan=Forward|Cut;
    if(roll<level*19)return plan=p.action==Grab?Dodge:Block;
   }
   if(p.action==Hurt||p.action==Broken)return plan=d>reach+.4?Rush:Cut;
  }
  if(me.stamina<480)return plan=Back;
  if(d>reach+.12){
   if(d>3.2&&roll<18+level*24&&me.stamina>=1200)return plan=Rush|Forward;
   return plan=Forward;
  }
  if(level==0&&roll<40)return plan=Right;
  if(rival==1&&d<1.78&&roll<45)return plan=Back;
  if(rival==2&&roll<31&&p.action!=Guard)return plan=Block;
  if(rival==3&&p.action==Guard)return plan=Chop;
  if(level>=2&&p.action==Idle&&roll<18)return plan=Cut;
  return plan=roll<11?Block:roll<17?Right:roll<(rival==0?54:74)?Cut:Chop;
 }
 void update(int i,int keys){
  Fighter &a=f[i],&b=f[1-i];
  ++a.frame;
  a.gravity();
  if(a.pushX||a.pushZ){
   a.move(a.pushX,a.pushZ);a.pushX*=.79;a.pushZ*=.79;
   if(a.pushX*a.pushX+a.pushZ*a.pushZ<.000035)a.pushX=a.pushZ=0.;
  }
  if(a.instinct<3&&++a.recharge>=600){++a.instinct;a.recharge=0;}
  if(a.punish)--a.punish;
  if(a.action==Step&&a.punish&&(keys&(Cut|Chop)))a.enter(Idle);
  if(a.rest>0)--a.rest;
  else if(a.stamina<6000){a.stamina+=22;if(a.stamina>6000)a.stamina=6000;}
  if(a.posture>0&&a.action!=Broken&&tick%5==0)--a.posture;
  if(a.action==Dead||a.action==Held)return;
  if(a.action==Toss){
   a.move(a.vx,a.vz);
   if(a.grounded())a.enter(Hurt);
   return;
  }
  if(a.action==Grab||a.action==Kick||a.action==Cast){
   double d=distance()+1e-8,x=(b.x-a.x)/d,z=(b.z-a.z)/d;
   if(a.action==Cast){
    if(a.frame==10){
     double flight=d/.37;
     spear={a.x,a.y+1.47,a.z,x*.37,(b.y-a.y-.37)/flight+.003*(flight-1),z*.37,true};
     --a.ammo;
    }
    if(a.frame>=26)a.enter(Idle);
   }else if(a.action==Kick){
    if(a.frame<=6&&d>1.24)a.move(x*.078,z*.078);
    if(a.frame==9&&d<1.84&&b.y-a.y<1.15&&b.action!=Step){
     bool shield=b.action==Guard;
     if(!i||!invulnerable){b.hp=b.hp>14?b.hp-14:0;}
     b.enter(!b.hp?Dead:shield?Broken:Hurt);
     b.pushX=x*.164;b.pushZ=z*.164;signal=9;source=i;stop=5;
    }
    if(a.frame>=24)a.enter(Idle);
   }else{
    if(a.frame<=6&&d>1.04)a.move(x*.079,z*.079);
    if(a.frame==7&&d<1.52&&b.grounded()&&b.action!=Step){
     b.enter(Held);a.spent=true;
    }
    if(a.spent&&b.action==Held){
     if(d>.82)b.move(-x*.12,-z*.12);
     if(a.frame==19){
      b.hp=b.hp>22?b.hp-22:0;
      b.enter(b.hp?Toss:Dead);b.vx=x*.148;b.vz=z*.148;
      if(b.hp){b.air=1;b.vy=.151;}
      signal=6;source=i;stop=5;
     }
    }
    if(a.frame>=33)a.enter(Idle);
   }
   return;
  }
  if(a.action==Light||a.action==Heavy){
   auto m=strike(i,a.action==Heavy);
   if((!i||level>=1)&&a.spent&&a.frame>=m.start+m.active){
    if(a.action==Light&&a.chain<(i?(level<2?2:level):5)&&(keys&(Cut|Chop))&&a.stamina>=((keys&Chop)?1080:480)){
     a.enter(keys&Chop?Heavy:Light);a.pay(keys&Chop?18:8);++a.chain;if(!i)buffer=0;
    }else if(a.frame>=m.start+m.active+m.end*3/5&&(keys&(Jump|Dodge)))a.enter(Idle);
   }
   if(a.frame>=m.start+m.active+m.end)a.enter(Idle);
   if(!i&&a.action==Heavy&&a.frame<14&&(keys&Dodge)&&a.stamina>=960)a.enter(Idle);
  }
  if((a.action==Step&&a.frame>=18)||(a.action==Charge&&a.frame>=19)||
     (a.action==Hurt&&a.frame>=13)||(a.action==Broken&&a.frame>=90)||
     (a.action==Guard&&!(keys&Block)))a.enter(Idle);
  double d=distance()+1e-8,dx=(b.x-a.x)/d,dz=(b.z-a.z)/d;
  int side=!!(keys&Right)-!!(keys&Left);
  int dir=!!(keys&Forward)-!!(keys&Back);
  if((keys&Jump)&&(a.grounded()||(!i&&((a.jumps==1&&a.air>=5)||(!a.jumps&&a.air<=6))))&&(a.action==Idle||a.action==Charge||a.action==Guard)){
   double speed=(side&&dir)?.115:.163;
   ++a.jumps;
   a.vx=(dx*dir-dz*side)*speed;a.vz=(dz*dir+dx*side)*speed;
   a.vy=a.jumps==2?.165:.239;a.air=1;a.enter(Idle);if(!i)buffer=0;
  }
  if(!i&&a.air){
   if(a.jumps==1&&a.air==5&&!(keys&Hold))a.vy*=.53;
   if((keys&Dodge)&&!a.redirect&&a.action==Idle&&a.stamina>=960){
    a.redirect=1;a.pay(16);buffer=0;
    if(!dir&&!side)dir=-1;
    double v=(dir&&side)?.159:.225;
    a.vx=v*(dx*dir-dz*side);a.vz=v*(dz*dir+dx*side);
   }
  }
  if(a.action==Charge&&a.frame>=4&&((keys&(Cut|Chop))||d<1.25))a.enter(Idle);
  if(a.action==Idle||a.action==Guard||a.action==Charge){
   Action before=a.action;
   if(a.grounded()&&(keys&Dodge)&&a.stamina>=960&&before!=Charge){
    a.enter(Step);a.pay(16);a.side=side;
   }else if((keys&Block)&&a.grounded()&&a.guard>0){
    if(before!=Guard){a.enter(Guard);a.parry=tick-a.lastGuard<30?4:i?8:10;a.lastGuard=tick;}
   }else if(before==Idle){
    if(a.grounded()&&(keys&Boot)&&a.stamina>=600){a.enter(Kick);a.pay(10);}
    else if(!i&&a.grounded()&&(keys&Wrestle)&&a.stamina>=960){a.enter(Grab);a.pay(16);}
    else if(!i&&(keys&Spear)&&a.ammo&&!spear.active){a.enter(Cast);}
    else if((keys&Rush)&&a.stamina>=1200){a.enter(Charge);a.pay(20);}
    else if((keys&(Chop|Cut))&&a.stamina>=((keys&Chop)?1080:480)){
     a.chain=1;a.enter(keys&Chop?Heavy:Light);a.pay(keys&Chop?18:8);
    }
   }
   if(!i&&a.action!=before)buffer=0;
  }
  double advance=0,strafe=0;
  if(a.action==Idle||a.action==Guard){
   double v=a.action==Guard?.038:i?.049+.012*level:.133;
   if(dir&&side)v*=.7071;
   advance=v*dir;strafe=v*side;
  }
  if(a.action==Charge)advance=5./19;
  if(a.action==Step&&a.frame<12){if(a.side)strafe=.215*a.side;else advance=-.19;}
  if((a.action==Light||a.action==Heavy)&&a.frame<7)advance=.076;
  if(a.air){
   advance=dx*a.vx+dz*a.vz;
   strafe=-dz*a.vx+dx*a.vz;
   if(a.air>3){advance+=dir*.028;strafe+=side*.028;}
   if(a.action==Charge){advance=.27;strafe=0.;}
  }
  if(advance>d-1.16)advance=d-1.16;
  double px=a.x,pz=a.z;
  a.move(dx*advance-dz*strafe,dz*advance+dx*strafe);
  if(i&&advance>0&&px==a.x&&pz==a.z&&a.grounded()){
   a.air=1;a.vy=.16;a.vx=dx*.09;a.vz=dz*.09;
  }
 }
 bool contact(int i){
  auto &a=f[i];
  if((a.action!=Light&&a.action!=Heavy)||a.spent)return false;
  auto m=strike(i,a.action==Heavy);
  if(f[1-i].y-a.y>1.04||a.y-f[1-i].y>1.4)return false;
  if(a.frame<m.start||a.frame>=m.start+m.active||distance()>m.reach+.18)return false;
  a.spent=true;
  return true;
 }
 void hit(int i,bool heavy){
  auto &a=f[i],&b=f[1-i];auto m=strike(i,heavy);
  source=i;
  if(b.action==Step&&b.frame<12){
   a.spent=false;
   if(b.frame<=6&&b.instinct){
    --b.instinct;b.punish=20;b.stamina+=960;if(b.stamina>6000)b.stamina=6000;
    signal=7;stop=3;a.enter(Hurt);
   }
   return;
  }
  if(b.action==Guard&&b.frame<b.parry){
   a.posture+=30;a.enter(Hurt);b.gain(35);signal=3;stop=10;
  }else if(b.action==Guard&&b.stamina>0){
   b.pay(heavy?18:8);b.posture+=m.pressure;signal=2;stop=4;
   if(i){b.guard-=heavy?27:9;if(b.guard<=0){b.guard=0;b.posture=100;}}
  }else{
   int damage=m.damage*(110-10*(a.chain?a.chain:1))/100;
   if(a.air&&a.vy<0)damage+=4;
   if(a.chain==5||heavy){
    double force=(a.chain==5?.249:.105)/(distance()+1e-8);
    b.pushX=(b.x-a.x)*force;b.pushZ=(b.z-a.z)*force;
   }
   if(i&&level==0)damage=damage*3/4;
   if(!i||!invulnerable){b.hp-=damage;}
   b.posture+=m.pressure/2;a.gain(heavy?30:20);b.gain(10);
   if(b.hp<=0){b.hp=0;b.enter(Dead);}
   else if(b.action!=Broken&&!(i==0&&rival==0&&!heavy&&b.action==Heavy&&b.frame>=24&&b.frame<29))b.enter(Hurt);
   signal=heavy?4:1;stop=heavy?7:4;
  }
  for(auto &p:f)if(p.hp&&p.posture>=100){
   p.enter(Broken);p.posture=0;stop=12;signal=5;
  }
 }
 void step(int keys){
  signal=0;
  if(!f[0].hp||!f[1].hp)return;
  if(int press=keys&8176){if(press!=Block||stop){buffer=press;life=8;}}
  if(stop){--stop;return;}
  ++tick;
  int ai=bot(distance());
  update(0,keys|buffer);
  if(!f[0].hp||!f[1].hp)return;
  update(1,ai);
  if(life&&!--life)buffer=0;
  bool first=contact(0),second=contact(1),heavy=f[1].action==Heavy;
  if(first)hit(0,f[0].action==Heavy);
  if(second)hit(1,heavy);
  if(f[1].hp)projectile();
 }
};
}
