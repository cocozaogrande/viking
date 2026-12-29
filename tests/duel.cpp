#include <initializer_list>
#include "../native/duel.h"
#include <cassert>
#include <cstdio>
using namespace duel;
int main(){
 Match m;
 m.f[0].z=-.6;
 m.step(Cut);
 for(int n=0;n<7;n++)m.step(0);
 assert(m.f[1].hp==180);
 m.step(0);
 assert(m.f[1].hp==167&&m.stop==4);
 for(int n=0;n<15;n++)m.step(0);
 assert(m.f[1].hp==167);
 m=Match{};m.f[0].z=-.6;
 m.f[1].enter(Heavy);m.f[1].frame=28;
 m.step(Block);assert(m.signal==3&&m.f[1].posture==30);
 m=Match{};m.step(Rush);m.step(Block);assert(m.f[0].action==Guard);
 for(int fps:{30,60,240}){
  Match replay;
  for(int frame=0;frame<fps*30;++frame)
   for(int t=frame*60/fps;t<(frame+1)*60/fps;++t)
    replay.step(t%36==0?Cut:Forward);
  printf("%d fps: %d %d %d\n",fps,replay.tick,replay.f[0].hp,replay.f[1].hp);
  assert(!replay.f[0].hp||!replay.f[1].hp);
 }
}
