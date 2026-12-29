#include "../native/duel.h"
#include <cassert>
#include <cstdio>
using namespace duel;
Match arena(double distance=1.3){
 Match m;m.next=1000;m.f[0].z=m.f[1].z+distance;return m;
}
int main(){
 auto m=arena();
 m.f[1].enter(Guard);m.plan=Block;
 m.step(Wrestle);
 for(int i=0;i<8;++i)m.step(0);
 assert(m.f[1].action==Held);
 for(int i=0;i<17;++i)m.step(0);
 assert(m.f[1].action==Toss&&m.f[1].hp==158);
 for(int i=0;i<60;++i)m.step(0);
 assert(m.distance()>2&&m.f[1].grounded());
 m=arena(4);m.step(Spear);
 for(int i=0;i<10;++i)m.step(0);
 assert(m.spear.active&&m.f[0].ammo==2);
 for(int i=0;i<25;++i)m.step(0);
 assert(!m.spear.active&&m.f[1].hp==156);
 m=arena(4);m.step(Spear);
 for(int i=0;i<11;++i)m.step(0);
 m.f[1].x=1;
 for(int i=0;i<30;++i)m.step(0);
 assert(!m.spear.active&&m.f[1].hp==180);
 m=arena();m.step(Boot);
 for(int i=0;i<9;++i)m.step(0);
 assert(m.f[1].hp==166&&m.signal==9);
 m=arena();m.step(Jump|Right);
 for(int i=0;i<10;++i)m.step(0);
 assert(m.f[0].y<1.5);
 m.step(Jump|Left);
 assert(m.f[0].jumps==2&&m.f[0].vx<0);
 for(int i=0;i<9;++i)m.step(0);
 m.step(Jump);assert(m.f[0].air>5);
 m=arena();
 for(int i=0;i<90&&m.f[0].chain<5;i++)m.step(Cut);
 assert(m.f[0].chain==5);
 puts("PASS held, toss, spear hit and miss, kick, redirected jump and five-hit route");
}
