#include "../native/duel.h"
#include <cstdio>
#include <cassert>
using namespace duel;
int main(){
 for(int level=0;level<4;level++){
  int wins=0,remaining=0;
  for(int r=0;r<4;r++){
   for(unsigned trial=0;trial<100;trial++){
    Match m;
    m.rival=r;m.level=level;m.seed=trial+1;
    m.f[0].arena=m.f[1].arena=trial%5;
    for(int t=0;t<5000&&m.f[0].hp&&m.f[1].hp;t++){
     int keys=m.distance()>1.6?Forward:0;
     if(t%12==0)keys|=m.distance()>3?Rush:Cut;
     m.step(keys);
     for(auto &p:m.f)assert(p.hp>=0&&p.stamina>=0&&p.y>=0&&p.x*p.x+p.z*p.z<144.0001);
    }
    assert(!m.f[0].hp||!m.f[1].hp);
    wins+=!m.f[0].hp;remaining+=m.f[1].hp;
   }
  }
  printf("Tier %d: AI wins %d/400, mean AI HP %.1f vs repeating rush/light\n",level,wins,remaining/400.);
 }
}
