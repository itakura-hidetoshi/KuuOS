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
int cut;string w;
void dfs(S x,S y,int d,string &p){
 if(d>=cut)return;
 bool u=x.on(),v=y.on();
 if(u!=v){cut=d;w=p;return;}
 for(int i=0;i<=u;i++){p+=char(48+i);dfs(x.step(i,u),y.step(i,u),d+1,p);p.pop_back();}
}
int main(int argc,char**argv){
 mt19937 rng(79+atoi(argv[1]));
 string A="1011110000000",B="1011101110000000";
 vector<string> test;
 int rec=0;
 for(int j=0;j<14000;j++){
 string a,b;
 for(int i=0;i<16;i++){a+=char(48+rng()%2);b+=char(48+rng()%2);}
 for(int i=0;i<j%10;i++){a+="110";b+="110";}
 a+=rng()%2?A:B;b+=rng()%2?A:B;
 S x=reach(a),y=reach(b);
 if(x.k!=y.k)continue;
 bool reject=false;
 for(auto &t:test){
 S u=x,v=y;
 for(int i=0;i<=(int)t.size();i++){
 bool g=u.on();if(g!=v.on()){reject=true;break;}
 if(i<t.size()){u=u.step(t[i]-48,g);v=v.step(t[i]-48,g);}
 }
 if(reject)break;
 }
 if(reject)continue;
 string p;
 cut=38;w="";
 dfs(x,y,0,p);
 if(cut<36)test.push_back(w);
 if(cut<38&&cut>rec){rec=cut;cout<<j<<" "<<a<<" "<<b<<" "<<cut<<" "<<w<<endl;}
 if(rec>=36)break;
 }
}
