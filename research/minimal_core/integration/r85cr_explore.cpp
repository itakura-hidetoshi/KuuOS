#include <cmath>
#include <iostream>
#include <string>
using namespace std;
struct S {double a=1,b=1,c=1; int k=0;
bool gate()const{
 if(k)return k==3;
 double m=a+b+c,p=(a+2*b+3*c)/(4*m);
 return p-p*log2(p)-(1-p)*log2(1-p)-((a+c)*0.8112781244591328+b)/m>=.6;
}
S step(int i,bool g)const{
 double x=a*(g?(i?1:3):1),y=b*(g?2:1),z=c*(g?(i?3:1):1),m=x+y+z;
 return {21*x+m,21*y+m,21*z+m,g?0:k+1};
}};
S reach(string h){S s;for(char c:h)s=s.step(c-'0',s.gate());return s;}
int cut;
string best;
void dfs(S x,S y,string &w,int d){
 if(d>=cut)return;
 bool a=x.gate();
 if(a!=y.gate()){cut=d;best=w;return;}
 for(int i=0;i<=a;i++){w+=char('0'+i);dfs(x.step(i,a),y.step(i,a),w,d+1);w.pop_back();}
}
int main(){
 string p;
 for(int j=0;j<=24;j++){
 string w;
 cut=32;best="";
 dfs(reach(p+"1011110000000"),reach(p+"1011101110000000"),w,0);
 cout<<j<<" "<<cut<<" "<<best<<endl;
 p+="110";
 }
}