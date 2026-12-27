#include <bits/stdc++.h>
using namespace std;
using N=int64_t;
using I=__int128;
constexpr N Q=N(1)<<40;
N H[65537],U,levels[60],nearCount;
int L,rev,part,serial;
string path;
struct S {
 N a,b,c;int k;
 S next(int bit,bool g)const{
   N x=a*(g?(bit?1:3):1), y=b*(g?2:1), z=c*(g?(bit?3:1):1),m=x+y+z;
   int r=24*m>=(N(1)<<54)?(rev?6:7):0;
   return {(21*x+m)>>r,(21*y+m)>>r,(21*z+m)>>r,g?0:k+1};
 }
 int gate()const{
   if(k)return k==3;
   N m=a+b+c,n=a+2*b+3*c,d=4*m;
   I u=I(n)*U;
   N i=u/d,r=u-I(i)*d;
   I chord=I(H[i])*(d-r)+I(H[i+1])*r;
   I v=5*(I(n)*Q+chord-4*(I(a+c)*H[U/4]+I(b)*Q))-3*I(d)*Q;
   I pad=I(5)*d*16384;
   return v>pad?1:v< -pad?0:-1;
 }
};

long long leaves=0,tests=0;
string hist;
int gate(S s,const string& q,int n){
 int u=s.gate();if(u>=0)return u;
 ++nearCount;cout<<"? "<<hist+q.substr(0,n)<<endl;
 int r;if(!(cin>>r)||r<0||r>1)abort();return r;
}
S run(S s,const string& q){
 for(int i=0;i<(int)q.size();i++)s=s.next(q[i]-48,gate(s,q,i));return s;
}
ifstream f("dc2.txt");
vector<pair<string,int>> route;
int walkTree(int depth){
 string line;if(!getline(f,line)||line.size()<2||line[1]!=' '||depth>200)abort();
 string q=line.substr(2);if(q.find_first_not_of("01")!=string::npos)abort();
 if(line[0]=='?'){
  if(q.size()>45)abort();
  route.emplace_back(q,0);int a=walkTree(depth+1);route.back().second=1;int b=walkTree(depth+1);route.pop_back();return max(a,b);
 }
 if(line[0]!='='||q.size()!=44)abort();
 if(leaves++%4!=part)return depth;
 ++tests;hist.clear();S x=run({1LL<<50,1LL<<50,1LL<<50,0},q);hist=q;
 for(int k=0;k<depth;k++){
   auto& [w,b]=route[rev?depth-k-1:k];
   if(gate(run(x,w),w,w.size())!=b){cerr<<"disagreement "<<q<<" "<<w<<endl;abort();}
 }
 return depth;
}
int main(){
 cin>>part>>rev>>U;
 for(int i=U/4;i<=3*U/4+1;i++)cin>>H[i];
 if(!cin)abort();
 int dep=walkTree(0);string extra;
 if(getline(f,extra)||leaves!=2256526)abort();
 cout<<"! "<<leaves<<" "<<tests<<" "<<nearCount<<" "<<dep<<endl;
}
