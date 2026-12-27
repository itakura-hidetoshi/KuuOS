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


#include <fstream>
#include <numeric>
#include <array>
struct Node {string q; int a=-1,b=-1;};
vector<Node> tree;
int readTree(istream& f){
 string s;if(!getline(f,s))abort();
 int i=tree.size();tree.push_back({s.substr(2)});
 if(s[0]=='?'){int a=readTree(f),b=readTree(f);tree[i].a=a;tree[i].b=b;}
 return i;
}
bool ask(S x,const string& q){
 for(char c:q)x=x.step(c-'0',x.on());
 return x.on();
}
struct Sample {string h; S s;};
vector<Sample> dataSet;
vector<int> perm;
vector<Node> fresh;
int leaves;
int build(int lo,int hi,int node,int phase){
 if(lo==hi)return -1;
 while(node>=0 && tree[node].a>=0 && hi-lo>1){
   auto& t=tree[node];
   string q=(phase==0?string():string(1,char('0'+phase-1)))+t.q;
   int mid=partition(perm.begin()+lo,perm.begin()+hi,[&](int i){return !ask(dataSet[i].s,q);})-perm.begin();
   if(mid==hi){node=t.a;continue;}
   if(mid==lo){node=t.b;continue;}
   int a=build(lo,mid,t.a,phase),b=build(mid,hi,t.b,phase);
   fresh.push_back({q,a,b});return fresh.size()-1;
 }
 if(hi-lo>1 && phase<2)return build(lo,hi,0,phase+1);
 ++leaves; fresh.push_back({dataSet[perm[lo]].h});return fresh.size()-1;
}
void emit(ostream& o,int i){
 auto& u=fresh[i];if(u.a<0)o<<"= "<<u.q<<"\n";
 else{o<<"? "<<u.q<<"\n";emit(o,u.a);emit(o,u.b);}
}
int main(int argc,char**argv){
 ifstream f("joint.txt");readTree(f);
 int N=stoi(argv[1]);mt19937 gen(8526);
 for(int i=0;i<N;i++){
 string h;for(int j=0;j<38;j++)h+=char(48+gen()%2);
 dataSet.push_back({h,reach(h)});perm.push_back(i);
 }
 for(int r=1;r<=stoi(argv[2]);r++){
  leaves=0;fresh.clear();
  int root=build(0,N,0,0);
  cerr<<r<<" "<<leaves<<endl;
  string name="cz"+to_string(r)+".txt";ofstream o(name);emit(o,root);o.close();
  tree.clear();ifstream in(name);readTree(in);
 }
}
