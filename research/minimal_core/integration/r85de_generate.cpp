#include <bits/stdc++.h>
using namespace std;
struct S {long double a=1,b=1,c=1; int k=0;
long double diff()const{long double m=a+b+c,p=(a+2*b+3*c)/(4*m);return p-p*log2l(p)-(1-p)*log2l(1-p)-((a+c)*.811278124459132863909695792039L+b)/m-.6L;}
bool on()const{return k?k==3:diff()>=0;}
S step(int i,bool g)const{auto x=a*(g?(i?1:3):1),y=b*(g?2:1),z=c*(g?(i?3:1):1),m=x+y+z;return {21*x+m,21*y+m,21*z+m,g?0:k+1};}};
S reach(string p){S x;for(char i:p)x=x.step(i-'0',x.on());return x;}
string base="10010010000010011101101101101101101011101110000000",w="0001101101011011101110111000000111100";

struct Bank{
 string tail,hist[2]; vector<bool> g; S col[3],states[2]; double r[3];
 long double best[2]={1,1};
 void init(int l){
   tail=base.substr(l)+w;S x=reach(base.substr(0,l));
   for(char c:tail){g.push_back(x.on());x=x.step(c-48,g.back());}
   for(int i=0;i<3;i++){
     S y={(long double)(i==0),(long double)(i==1),(long double)(i==2),0};
     for(int j=0;j<(int)tail.size();j++)y=y.step(tail[j]-48,g[j]);
     col[i]=y;
     long double p=.5L+(x.c-x.a)/(4*(x.a+x.b+x.c));
     long double m=y.a+y.b+y.c;
     r[i]=(double)((x.diff()+(1+log2l((1-p)/p))*(.5L+(y.c-y.a)/(4*m)-p)
       -.18872187554086713609L*(y.b/m-x.b/(x.a+x.b+x.c)))*m);
     
   }
 }
 void test(S x,uint64_t h,int n){
   if(x.k!=0 && (x.k==3)!=g[0])return;
   double proj=(double)x.a*r[0]+(double)x.b*r[1]+(double)x.c*r[2];
   double den=(double)x.a*double(col[0].a+col[0].b+col[0].c)+(double)x.b*double(col[1].a+col[1].b+col[1].c)+(double)x.c*double(col[2].a+col[2].b+col[2].c);
   if(abs(proj)>den*(double(max(best[0],best[1]))+1e-12))return;
   S y={x.a*col[0].a+x.b*col[1].a+x.c*col[2].a,x.a*col[0].b+x.b*col[1].b+x.c*col[2].b,x.a*col[0].c+x.b*col[1].c+x.c*col[2].c,0};
   long double e=y.diff();int i=e>0;
   if(abs(e)>1e-11)return;
   S z=x,m;
   for(int j=0;j<(int)tail.size();j++){
     if(z.on()!=g[j])return;
     if(j==(int)tail.size()-43)m=z;
     z=z.step(tail[j]-48,g[j]);
   }
   if((z.diff()>0)!=i||z.k)return;
   long double t=m.a+m.b+m.c;
   cout<<setprecision(19)<<m.a/t<<" "<<m.b/t<<" "<<z.diff()<<" "<<bitset<64>(h).to_string().substr(64-n)+tail.substr(0,tail.size()-43)<<" "<<tail.substr(tail.size()-43)<<"\n";
   best[i]=1e-11;states[i]=m;
   hist[i]=bitset<64>(h).to_string().substr(64-n)+tail.substr(0,tail.size()-43);
 }
 void print(){
  if(hist[0].empty()||hist[1].empty())return;
  auto f=[](S x){return x.a/(x.a+x.b+x.c);};
  auto h=[](S x){return x.b/(x.a+x.b+x.c);};
  cout<<scientific<<abs(f(states[0])-f(states[1]))+abs(h(states[0])-h(states[1]))<<" "<<hist[0]<<" "<<hist[1]<<" "<<tail.substr(tail.size()-43)<<" "<<best[0]<<" "<<best[1]<<endl;
 }
};
Bank bank[5];
void explore(S x,uint64_t h,int n,int lim){
 bool b=x.on();
 if(n>=21)for(auto& p:bank)p.test(x,h,n);if(n==lim)return;
 for(int i=0;i<=b;i++)explore(x.step(i,b),2*h+i,n+1,lim);
}
int main(int argc,char**argv){for(int i=0;i<5;i++)bank[i].init(7+i);explore({},0,0,atoi(argv[1]));}
