#include <cmath>
#include <iostream>
#include <string>
#include <vector>
#include <algorithm>
#include <random>
using namespace std;
struct S {
 double a=1,b=1,c=1; int k=0;
 bool on() const {
 if(k)return k==3;
 double m=a+b+c,p=(a+2*b+3*c)/(4*m);
 return p-p*log2(p)-(1-p)*log2(1-p)-((a+c)*.8112781244591328+b)/m>=.6;
 }
 S step(int i,bool g)const{
 double x=a*(g?(i?1:3):1),y=b*(g?2:1),z=c*(g?(i?3:1):1),m=x+y+z;
 return {21*x+m,21*y+m,21*z+m,g?0:k+1};
 }
};
S reach(string p){S x;for(char i:p)x=x.step(i-'0',x.on());return x;}

struct Sample { S s; string h; };
int maxq=0,leaves=0;

bool search_word(const vector<S>&v,int n,string &w){
 bool g=v[0].on();
 for(size_t j=1;j<v.size();j++)if(g!=v[j].on())return true;
 if(!n)return false;
 vector<S> z(v.size());
 for(int i=0;i<=g;i++){
   for(size_t j=0;j<v.size();j++)z[j]=v[j].step(i,g);
   w+=char(48+i);
   if(search_word(z,n-1,w))return true;
   w.pop_back();
 }
 return false;
}
void partition(const vector<Sample>&v){
 if(v.size()>1){
  vector<S> vv;
  for(auto &u:v)vv.push_back(u.s);
  string arg;
  bool split=search_word(vv,7,arg)||search_word(vv,12,arg);
  if(!split){
    S z=vv[0],t=z; double dist=0;
    auto pos=[](S x){return (x.c-x.a)/(x.a+x.b+x.c);};
    for(auto u:vv){
      double gap=abs(pos(u)-pos(z));
      if(gap>dist)t=u,dist=gap;
    }
    vector<S> pair={z,t};
    split=search_word(pair,17,arg)||search_word(pair,21,arg)||search_word(pair,23,arg);
  }
  if(split){
   vector<Sample>a,b;
   for(auto &u:v){
    auto z=u.s;
    for(char bit:arg)z=z.step(bit-48,z.on());
    (z.on()?b:a).push_back(u);
   }
   cout<<"? "<<arg<<"\n";maxq=max(maxq,(int)arg.size());
   partition(a);partition(b);return;
  }
 }
 cout<<"= "<<v[0].h<<"\n";leaves++;
}

#include <fstream>
struct Node {
 string query,rep;
 int l=-1,r=-1;
 vector<Sample> arrived;
};
vector<Node> ns;
int readTree(istream& in){
 string line;if(!getline(in,line))abort();
 int i=ns.size();ns.emplace_back();
 if(line[0]=='=')ns[i].rep=line.substr(2);
 else{ns[i].query=line.substr(2);int a=readTree(in),b=readTree(in);ns[i].l=a;ns[i].r=b;}
 return i;
}
int extra=0;
void emit(int i){
 Node& n=ns[i];
 if(n.l<0){
   if(n.arrived.empty()){cout<<"= "<<n.rep<<"\n";leaves++;return;}
   n.arrived.push_back({reach(n.rep),n.rep});
   partition(n.arrived);return;
 }
 cout<<"? "<<n.query<<"\n";emit(n.l);emit(n.r);
}
int main(){
 ifstream a("tree.txt"),b("fast.txt");readTree(a);
 string line;
 while(getline(b,line))if(line[0]=='='){
   auto h=line.substr(2);auto s=reach(h);int i=0;
   while(ns[i].l>=0){
     auto x=s;for(char c:ns[i].query)x=x.step(c-48,x.on());
     i=x.on()?ns[i].r:ns[i].l;
   }
   ns[i].arrived.push_back({s,h});
 }
 for(auto &n:ns)if(n.arrived.size())extra++;
 cerr<<extra<<endl;
 emit(0);cerr<<leaves<<endl;
}