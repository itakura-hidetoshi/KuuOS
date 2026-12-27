#include <bits/stdc++.h>
using namespace std;
struct S {long double a=1,b=1,c=1; int k=0;
long double diff()const{long double m=a+b+c,p=(a+2*b+3*c)/(4*m);return p-p*log2l(p)-(1-p)*log2l(1-p)-((a+c)*.811278124459132863909695792039L+b)/m-.6L;}
bool on()const{return k?k==3:diff()>=0;}
S step(int i,bool g)const{auto x=a*(g?(i?1:3):1),y=b*(g?2:1),z=c*(g?(i?3:1):1),m=x+y+z;return {21*x+m,21*y+m,21*z+m,g?0:k+1};}};
S reach(string p){S x;for(char i:p)x=x.step(i-'0',x.on());return x;}
string base="10010010000010011101101101101101101011101110000000",w="0001101101011011101110111000000111100";
long double pos=1,neg=-1;string a,b;long long counts[100]={};
void scan(S x,string h,int n,string&tail,vector<bool>&g){
 if(n){auto r=x.on();for(int i=0;i<=r;i++)scan(x.step(i,r),h+char(48+i),n-1,tail,g);return;}
 for(int j=0;j<tail.size();j++){if(x.on()!=g[j])return;x=x.step(tail[j]-48,g[j]);}
 auto t=x.diff();if(t<0&&t>neg){a=h;neg=t;}if(t>0&&t<pos){b=h;pos=t;}
}
int best;string bestword;
void check(S x,S y,string& path){
 if(path.size()>=best)return;
 counts[path.size()]++;
 bool g=x.on();if(g!=y.on()){best=path.size();bestword=path;cerr<<"gap "<<best<<" "<<path<<endl;return;}
 for(int i=0;i<=g;i++){path+=char(48+i);check(x.step(i,g),y.step(i,g),path);path.pop_back();}
}
int main(int argc,char**argv){
 int l=atoi(argv[1]),n=atoi(argv[2]),r=atoi(argv[3]);
 string t=base.substr(l)+w;vector<bool>gs;S x=reach(base.substr(0,l));for(char c:t){gs.push_back(x.on());x=x.step(c-48,x.on());}
 scan(S{},"",n,t,gs);
 cerr<<a<<" "<<b<<" "<<neg<<" "<<pos<<endl;
 if(a.empty()||b.empty())return 0;
 string left=a+base.substr(l,50-l-r),right=b+base.substr(l,50-l-r);
 cerr<<left<<" "<<right<<" "<<base.substr(50-r)+w<<endl;
 best=37+r;string p;check(reach(left),reach(right),p);
 cerr<<best<<" "<<accumulate(counts,counts+best,0LL)<<endl;
}
