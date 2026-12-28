#include "../native/duel.h"
#include <cassert>
#include <cstdio>
using namespace duel;
int main(){
 Match m;
 m.next=1000;
 m.step(Jump|Right);
 double peak=0;
 for(int i=0;i<38;++i){
  m.step(i==10?Jump:0);
  if(m.f[0].y>peak)peak=m.f[0].y;
 }
 assert(peak>1.2&&peak<1.4);
 assert(m.f[0].grounded()&&m.f[0].y==.68);
 printf("Apex %.3f m, landed on ledge at %.2f m\n",peak,m.f[0].y);
 m=Match{};m.next=1000;
 for(int i=0;i<10;++i)m.step(Forward);
 assert(m.f[0].z<1.03);
 m.step(Rush);
 for(int i=0;i<5;++i)m.step(0);
 m.step(Cut);
 assert(m.f[0].action==Light);
 for(int i=0;i<12;++i)m.step(0);
 m.step(Cut);
 for(int i=0;i<6;++i)m.step(0);
 assert(m.f[0].chain==2);
 puts("PASS drive, charge to strike, chained light");
}
