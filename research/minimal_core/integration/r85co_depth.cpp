// Local bounded diagnostic. Use -DEXTENDED for the second calculation.
#include <cmath>
#include <iostream>
#include <unordered_map>
#include <set>
#include <vector>
#include <cstdint>
#ifdef EXTENDED
using Real=long double;
#else
using Real=double;
#endif
using namespace std;
struct State {Real a,b,c;int k;};
Real margin=1;
Real H(Real p){return -p*log2(p)-(1-p)*log2(1-p);}
bool on(State s){
 if(s.k)return s.k==3;
 Real n=s.a+s.b+s.c,p=(s.a+2*s.b+3*s.c)/(4*n);
 Real v=p+H(p)-((s.a+s.c)/n*H(Real(.25))+s.b/n)-Real(3)/5;
 margin=min(margin,abs(v));return v>=0;
}
State nextS(State s,bool active,bool y){
 Real a=s.a*(active?(y?1:3):1),b=s.b*(active?2:1),c=s.c*(active?(y?3:1):1),n=a+b+c;
 return {21*a+n,21*b+n,21*c+n,active?0:s.k+1};
}
vector<State> sample;
void history(State s,int d){
 sample.push_back(s);
 if(!d)return;
 bool active=on(s);
 history(nextS(s,active,false),d-1);
 if(active)history(nextS(s,true,true),d-1);
}
unordered_map<uint64_t,uint32_t> nodes[26];
set<uint32_t> seen[26];
uint32_t visit(State s,int d,bool root){
 bool a=on(s);
 uint32_t id=a;
 if(d){
  uint32_t x=visit(nextS(s,a,false),d-1,false);
  uint32_t y=a?visit(nextS(s,true,true),d-1,false):x;
  uint64_t code=(uint64_t(a)<<63)|(uint64_t(x)<<32)|y;
  id=nodes[d].emplace(code,nodes[d].size()).first->second;
 }
 if(root)seen[d].insert(id);
 return id;
}
int main(){
 history({1,1,1,0},14);
 cout<<sample.size()<<" histories\n";
 for(int d=0;d<=17;d++){
  for(auto s:sample)visit(s,d,true);
  cout<<d<<" "<<seen[d].size()<<endl;
 }
 cerr<<"minimum absolute decision margin "<<margin<<endl;
 return margin<1e-12;
}
