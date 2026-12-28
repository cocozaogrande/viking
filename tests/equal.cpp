#include "../native/duel.h"
#include <cstdio>
#include <cassert>
using namespace duel;
int main(){
 int wins=0,losses=0;
 for(unsigned seed=1;seed<=10000;++seed){
  Match m,mirror;
  m.seed=seed;mirror.seed=10001-seed;
  for(int t=0;t<7200&&m.f[0].hp&&m.f[1].hp;++t){
   mirror.tick=m.tick+1;
   mirror.f[0]=m.f[1];mirror.f[1]=m.f[0];
   int action=mirror.bot(m.distance());
   m.step(action);
  }
  if(!m.f[1].hp)++wins;
  else if(!m.f[0].hp)++losses;
 }
 printf("Mirrored controller Eirik %d Torvald %d\n",wins,losses);
 assert(wins+losses==10000);
}
