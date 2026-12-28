#pragma once
namespace duel {
enum Action { Idle, Light, Heavy, Guard, Step, Charge, Hurt, Broken, Finish, Dead };
enum Input { Forward=1, Back=2, Left=4, Right=8, Cut=16, Chop=32, Block=64, Dodge=128, Rush=256, Execute=512, Jump=1024 };
struct Strike {int start,active,end,damage,pressure; double reach;};
constexpr Strike moves[2][2]={{{8,4,13,10,12,1.5},{18,5,21,22,28,1.5}},{{17,6,22,20,30,2},{29,6,30,36,55,2}}};
constexpr double ledges[][3]={{-4.8,1.3,.68},{4.8,1.3,.68},{0,-5.9,.86},{0,6,.52}};
inline double floor_at(double x,double z) {
 for(auto &p:ledges){
  double dx=x-p[0],dz=z-p[1];
  if(dx*dx+dz*dz<2.56)return p[2];
 }
 return 0;
}
struct Fighter {
 double y=0,vy=0,vx=0,vz=0;
 int air=0,chain=0,instinct=3,recharge=0,punish=0,guard=100;
 bool grounded()const{return !air;}
 void gravity(){
  double floor=floor_at(x,z);
  if(!air&&floor<y)air=1;
  if(!air)return;
  y+=vy;vy-=.008;
  if(y<=floor&&vy<0){air=0;y=floor;vy=0;vx=vz=0;}
  else ++air;
 }
 double x=0,z=0;
 int hp=100, stamina=6000, posture=0, fury=0;
 Action action=Idle;
 int frame=0,rest=0,side=0,parry=0,lastGuard=-100;
 bool spent=false;
 void enter(Action a){ action=a; frame=0; spent=false; }
 void pay(int n){stamina-=60*n;if(stamina<0)stamina=0;rest=48;}
 void gain(int n){fury+=n;if(fury>100)fury=100;}
 void move(double dx,double dz){
  if(floor_at(x+dx,z+dz)>y+.025)return;
  x+=dx;z+=dz;
  double r=__builtin_sqrt(x*x+z*z);
  if(r>8){x*=8/r;z*=8/r;}
 }
};
struct Match {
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
  next=tick+14+roll%10;
  if(f[1].fury>=100&&(f[0].hp<25||f[0].action==Broken))return plan=Execute;
  if(floor_at(f[1].x,f[1].z)<f[0].y&&d<3.5&&f[1].grounded())return plan=Forward|Jump;
  if(d>1.89)return plan=Forward|(d>4&&roll<40?Rush:0);
  if(f[1].stamina<960)return plan=Back;
  return plan=roll<16?Block:roll<26?Right:roll<60?Cut:Chop;
 }
 void update(int i,int keys){
  Fighter &a=f[i],&b=f[1-i];
  ++a.frame;
  a.gravity();
  if(a.instinct<3&&++a.recharge>=600){++a.instinct;a.recharge=0;}
  if(a.punish)--a.punish;
  if(a.action==Step&&a.punish&&(keys&(Cut|Chop)))a.enter(Idle);
  if(a.rest>0)--a.rest;
  else if(a.stamina<6000){a.stamina+=22;if(a.stamina>6000)a.stamina=6000;}
  if(a.posture>0&&a.action!=Broken&&tick%5==0)--a.posture;
  if(a.action==Finish){
   if(a.frame>=52&&i&&invulnerable){a.enter(Idle);b.enter(Idle);return;}
   if(a.frame>=52){source=i;b.hp=0;b.enter(Dead);signal=6;stop=10;}
   return;
  }
  if(b.action==Finish||a.action==Dead)return;
  if(a.action==Light||a.action==Heavy){
   auto m=moves[i][a.action==Heavy];
   if(!i&&a.spent&&a.frame>=m.start+m.active){
    if(a.action==Light&&a.chain<3&&(keys&(Cut|Chop))&&a.stamina>=((keys&Chop)?1080:480)){
     a.enter(keys&Chop?Heavy:Light);a.pay(keys&Chop?18:8);++a.chain;buffer=0;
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
  if((keys&Jump)&&a.grounded()&&(a.action==Idle||a.action==Charge||a.action==Guard)){
   double speed=(side&&dir)?.093:.132;
   a.vx=(dx*dir-dz*side)*speed;a.vz=(dz*dir+dx*side)*speed;
   a.vy=.14;a.air=1;a.enter(Idle);buffer=0;
  }
  if(a.action==Charge&&a.frame>=4&&((keys&(Cut|Chop))||d<1.25))a.enter(Idle);
  if(a.action==Idle||a.action==Guard||a.action==Charge){
   Action before=a.action;
   if(a.grounded()&&(keys&Dodge)&&a.stamina>=960&&before!=Charge){
    a.enter(Step);a.pay(16);a.side=side;
   }else if((keys&Block)&&a.grounded()&&a.guard>0){
    if(before!=Guard){a.enter(Guard);a.parry=tick-a.lastGuard<30?4:i?8:10;a.lastGuard=tick;}
   }else if(before==Idle){
    if((keys&Execute)&&a.fury>=100&&d<=2.3&&(b.hp<25||b.action==Broken)){
     a.enter(Finish);a.fury=0;b.enter(Broken);
    }else if(a.grounded()&&(keys&Rush)&&a.stamina>=1200){a.enter(Charge);a.pay(20);}
    else if((keys&(Chop|Cut))&&a.stamina>=((keys&Chop)?1080:480)){
     a.chain=1;a.enter(keys&Chop?Heavy:Light);a.pay(keys&Chop?18:8);
    }
   }
   if(!i&&a.action!=before)buffer=0;
  }
  double advance=0,strafe=0;
  if(a.action==Idle||a.action==Guard){
   double v=a.action==Guard?.038:i?.061:.098;
   if(dir&&side)v*=.7071;
   advance=v*dir;strafe=v*side;
  }
  if(a.action==Charge)advance=5./19;
  if(a.action==Step&&a.frame<12){if(a.side)strafe=.215*a.side;else advance=-.19;}
  if((a.action==Light||a.action==Heavy)&&a.frame<7)advance=.076;
  if(a.air){
   advance=dx*a.vx+dz*a.vz;
   strafe=-dz*a.vx+dx*a.vz;
   if(a.air>3){advance+=dir*.02;strafe+=side*.02;}
  }
  if(advance>d-1.16)advance=d-1.16;
  double px=a.x,pz=a.z;
  a.move(dx*advance-dz*strafe,dz*advance+dx*strafe);
  if(i&&advance>0&&px==a.x&&pz==a.z&&a.grounded()){
   a.air=1;a.vy=.14;a.vx=dx*.09;a.vz=dz*.09;
  }
 }
 bool contact(int i){
  auto &a=f[i];
  if((a.action!=Light&&a.action!=Heavy)||a.spent)return false;
  auto m=moves[i][a.action==Heavy];
  if(f[1-i].y-a.y>1.04||a.y-f[1-i].y>1.4)return false;
  if(a.frame<m.start||a.frame>=m.start+m.active||distance()>m.reach+.18)return false;
  a.spent=true;
  return true;
 }
 void hit(int i,bool heavy){
  auto &a=f[i],&b=f[1-i];auto m=moves[i][heavy];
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
   if(!i||!invulnerable){b.hp-=damage;}
   b.posture+=m.pressure/2;a.gain(heavy?30:20);b.gain(10);
   if(b.hp<=0){b.hp=0;b.enter(Dead);}
   else if(b.action!=Broken&&!(i==0&&!heavy&&b.action==Heavy&&b.frame<29))b.enter(Hurt);
   signal=heavy?4:1;stop=heavy?6:3;
  }
  for(auto &p:f)if(p.hp&&p.posture>=100){
   p.enter(Broken);p.posture=0;stop=12;signal=5;
  }
 }
 void step(int keys){
  signal=0;
  if(!f[0].hp||!f[1].hp)return;
  if(int press=keys&~15){if(press!=Block||stop){buffer=press;life=8;}}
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
 }
};
}
