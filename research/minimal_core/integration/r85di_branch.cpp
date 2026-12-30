#include <bits/stdc++.h>
using namespace std;
using N=int64_t;
using I=__int128;
constexpr N Q=N(1)<<40;
N H[65537],U,levels[60],nearCount;

int L,rev,part,serial;
thread_local string path;
thread_local N tally[60];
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
#include <omp.h>
bool ready=false;
struct Task{S x,y; string p;};vector<Task> todo;
void walk(S x,S y,int j){
 if(j==15 && path.size()==15 && !omp_in_parallel() && !ready){if((serial++ % 8)==part)todo.push_back({x,y,path});return;}
 if(j>=15||part==0)++tally[j];
 int a=x.gate(),b=y.gate();
 if(a<0||b<0){
   #pragma omp critical(exchange)
   {
   ++nearCount;cout<<"? "<<path<<endl;
   int g;if(!(cin>>g))abort();
   if((a>=0&&a!=g)||(b>=0&&b!=g))abort();
   a=b=g;
   }
 }
 if(a!=b){cerr<<"side gap "<<path<<endl;exit(2);}
 if(j+1==L)return;
 for(int i=0;i<=a;++i){
   int bit=rev?a-i:i;
   path.push_back(char(48+bit));walk(x.next(bit,a),y.next(bit,a),j+1);path.pop_back();
 }
}
int main(){
 S x,y;cin>>part>>L>>rev>>U;
 for(int i=U/4;i<=3*U/4+1;i++)cin>>H[i];
 cin>>x.a>>x.b>>x.c>>x.k>>y.a>>y.b>>y.c>>y.k;
 if(!cin)return 1;
 walk(x,y,0);
 ready=true;
 for(int i=0;i<L;i++){levels[i]=tally[i];tally[i]=0;}
 #pragma omp parallel
 {
  #pragma omp for schedule(dynamic)
  for(int i=0;i<int(todo.size());i++){
   path=todo[i].p;
   walk(todo[i].x,todo[i].y,15);
  }
  #pragma omp critical
  for(int j=15;j<L;j++)levels[j]+=tally[j];
 }
 cerr<<"trees "<<serial<<endl;cout<<"! "<<nearCount;
 for(int i=0;i<L;i++)cout<<" "<<levels[i];
 cout<<endl;
}
