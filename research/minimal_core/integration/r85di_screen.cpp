#include <bits/stdc++.h>
using namespace std;
using H=uint64_t;
const int parts=14,cut=13;
double lut[65538];
struct S {
 double a=1,b=1,c=1;int k=0;
 bool on()const{
  if(k)return k==3;
  double m=a+b+c,t=(c-a)/m*32768+32768;
  int j=int(t);double v=lut[j]+(lut[j+1]-lut[j])*(t-j)-b/m;
  if(abs(v)>1e-8)return v>0;
  long double p=.5L+((long double)c-a)/(4*((long double)a+b+c));
  return p-p*log2l(p)-(1-p)*log2l(1-p)-(((long double)a+c)*.81127812445913286391L+b)/((long double)a+b+c)>=.6L;
 }
 S step(int i,bool g)const{
 double x=a*(g?(i?1:3):1),y=b*(g?2:1),z=c*(g?(i?3:1):1),m=x+y+z;
 return {21*x+m,21*y+m,21*z+m,g?0:k+1};
 }
 S run(const string& q)const{S x=*this;for(char i:q)x=x.step(i-48,x.on());return x;}
};

string l="000011010111100111111100101000010000010011101101101101101101011",r="101111011101010111101011111100101000010000010011101101101101101101011",w="1011100000000001101101011011101110111000000111100";
S x;
double err(S y){
 if(x.k!=y.k)return 1;
 double f=(x.a+x.b+x.c)/(y.a+y.b+y.c);
 auto e=[&](double a,double b){double t=b*f/a;return max(t,1/t)-1;};
 return max({e(x.a,y.a),e(x.b,y.b),e(x.c,y.c)});
}
int main(int argc,char**argv){
 for(int i=0;i<=65536;i++){
  double p=.25+i/131072.,h=.8112781244591328;
  lut[i]=(p-p*log2(p)-(1-p)*log2(1-p)-.6-h)/(1-h);
 }
 x=S{}.run(l);bool side=x.run(w).on();
 int d=atoi(argv[1]);long tested=0;
 vector<string> subs;
 for(int j=1;j<40;++j)subs.push_back(l.substr(j));
 #pragma omp parallel reduction(+:tested)
 {
 double best=err(S{}.run(r));string h;
 function<void(S,int,H)> go=[&](S y,int k,H hist){
 if(k){
 bool g=y.on();go(y.step(0,g),k-1,2*hist);
 if(g)go(y.step(1,g),k-1,2*hist+1);
 return;
 }
 for(auto &s:subs){
  auto z=y.run(s);++tested;
  double e=err(z);
  if(e<best&&z.run(w).on()!=side){
   best=e;h=bitset<64>(hist).to_string().substr(64-d)+s;
  }
 }
 };
 #pragma omp for schedule(dynamic)
 for(int i=0;i<256;i++){
  auto pre=bitset<8>(i).to_string();S y;bool ok=true;
  for(char b:pre){bool g=y.on();if(!g&&b=='1'){ok=false;break;}y=y.step(b-48,g);}
  if(ok)go(y,d-8,i);
 }
 #pragma omp critical
 if(h.size())cout<<setprecision(16)<<best<<" "<<h<<endl;
 }
 cerr<<tested<<endl;
}
