#include "../native/duel.h"
#include <cassert>
#include <cstdio>
using namespace duel;
int main(){
 Match m;
 m.f[0].z=-.6;
 m.f[1].enter(Heavy);m.f[1].frame=28;
 m.step(Dodge);
 assert(m.f[0].hp==180&&m.f[0].instinct==2&&m.f[0].punish==20);
 m=Match{};m.f[0].z=-.6;m.f[0].guard=20;
 m.f[0].enter(Guard);m.f[0].frame=12;
 m.f[1].enter(Heavy);m.f[1].frame=28;
 m.step(Block);
 assert(m.signal==5&&m.f[0].guard==0&&m.f[0].action==Broken);
 m=Match{};m.f[0].z=-.6;
 m.f[0].fury=100;m.f[1].enter(Broken);
 m.step(Boot);for(int i=0;i<52;++i)m.step(0);
 assert(m.f[1].action!=Dead&&m.f[1].hp==166);
 m=Match{};m.step(Chop);m.step(Dodge);
 assert(m.f[0].action==Step);
 puts("PASS perfect dodge, shield break, no execution and heavy feint");
}
