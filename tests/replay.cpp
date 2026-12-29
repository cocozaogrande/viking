#include "../native/duel.h"
#include <cassert>
#include <cstdio>
#include <initializer_list>
#include <cstdint>
#include <cstring>
using namespace duel;
static uint64_t digest(const Match &m,uint64_t h){
 auto add=[&](auto v){
  unsigned char bytes[sizeof(v)];
  std::memcpy(bytes,&v,sizeof(v));
  for(unsigned char byte:bytes)h=(h^byte)*1099511628211ULL;
 };
 for(auto &p:m.f){
  add(p.x);add(p.y);add(p.z);add(p.vx);add(p.vy);add(p.vz);
  add(p.hp);add(p.stamina);add(p.posture);add(p.fury);add(p.guard);
  add(p.frame);add(p.action);add(p.air);add(p.chain);add(p.lastGuard);
  add(p.instinct);add(p.recharge);add(p.punish);add(p.rest);add(p.side);
  add(p.pushX);add(p.pushZ);add(p.ammo);add(p.jumps);add(p.redirect);add(p.spent);add(p.parry);
 }
 add(m.invulnerable);add(m.tick);add(m.stop);add(m.signal);add(m.buffer);add(m.life);
 add(m.plan);add(m.next);add(m.source);add(m.seed);
 add(m.spear.active);add(m.spear.x);add(m.spear.y);add(m.spear.z);add(m.spear.vx);add(m.spear.vy);add(m.spear.vz);
 return h;
}
int main(){
 uint64_t expected=0;
 for(int rate:{30,60,240}){
  Match m; uint64_t hash=14695981039346656037ULL;
  unsigned seed=25;int rounds=0;
  for(int frame=0;frame<1800*rate;++frame)
   for(int t=frame*60/rate;t<(frame+1)*60/rate;++t){
    if(!m.f[0].hp||!m.f[1].hp){m=Match{};m.seed=seed;++rounds;}
    seed=seed*1664525+1013904223;
    int action[]={Cut,Chop,Dodge,Jump,Rush,Block,Wrestle,Spear};
    int keys=t%11==0?action[seed>>29]:0;
    m.step(keys|(m.distance()>1.7?Forward:(t%48<24?Left:Right)));
    hash=digest(m,hash);
   }
  printf("%d fps, 108000 simulation frames, %d rounds, %llx\n",rate,rounds,(unsigned long long)hash);
  if(expected)assert(expected==hash);
  expected=hash;
 }
}
