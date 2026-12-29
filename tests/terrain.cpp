#include "../native/duel.h"
#include <utility>
#include <initializer_list>
#include <cassert>
#include <cmath>
#include <cstdio>
using namespace duel;
int main(){
 int count=0,blocked=0;
 for(int arena=0;arena<4;++arena)for(int i=-120;i<=120;i++) for(int j=-120;j<=120;j++){
  if(i*i+j*j>14400)continue;
  double x=i*.1,z=j*.1;
  for(auto delta: {std::pair<double,double>{.05,0},{-.05,0},{0,.05},{0,-.05}}){
   Fighter a;a.arena=arena;
   a.x=x;a.z=z;a.y=floor_at(x,z,arena);
   a.move(delta.first,delta.second);
   if(a.x==x && a.z==z && floor_at(x+delta.first,z+delta.second,arena)>a.y){
    ++blocked;
    a.vy=.16;a.air=1;
    for(int k=0;k<10;++k)a.gravity();
    a.move(delta.first,delta.second);
    assert(a.x!=x || a.z!=z);
   }
   for(int k=0;k<60;k++)a.gravity();
   assert(a.grounded() && a.y==floor_at(a.x,a.z,arena) && std::hypot(a.x,a.z)<=12.000001);
   ++count;
  }
 }
 printf("PASS %d floor steps including %d raised edge jumps\n",count,blocked);
}
