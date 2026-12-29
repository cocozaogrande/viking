#include "../native/duel.h"
#include <cstdio>
#include <cassert>
using namespace duel;
int main(){
 unsigned win=0,loss=0,timeout=0,errors=0,maxchain=0;
 for(unsigned seed=1;seed<=10000;seed++){
  Match m; m.seed=seed;
  unsigned rng=seed*354733;
  int move=0;
  for(int frame=0;frame<7200&&m.f[0].hp&&m.f[1].hp;++frame){
   rng=rng*1664525+1013904223;
   auto d=m.distance();
   int keys=0;
   if(frame%12==0){
    int r=(rng>>16)%100;
    move=d>1.48?Forward:(r<14?Block:r<21?Left:0);
    if(d>3)keys=r<40?Rush:Jump;
    else keys=r<14?Block:r<19?Dodge:r<24?Jump:r<67?Cut:Chop;
   }
   m.step(keys|move);
   for(auto &p:m.f){
    if(!(p.x*p.x+p.z*p.z<=144.00001&&p.y>=0&&p.y<4.65&&p.hp>=0&&p.stamina>=0&&p.stamina<=6000))++errors;
    if(unsigned(p.chain)>maxchain)maxchain=p.chain;
   }
  }
  if(!m.f[0].hp)loss++;
  else if(!m.f[1].hp)win++;
  else timeout++;
 }
 printf("Eirik wins %u Torvald wins %u timeouts %u invariant errors %u longest string %u\n",win,loss,timeout,errors,maxchain);
 fflush(stdout);
 assert(!timeout&&!errors&&maxchain<=5);
}
