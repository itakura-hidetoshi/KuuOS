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
struct Node{string q;int a=-1,b=-1;};
vector<Node> tr;
int readTree(istream& f){
 string s;if(!getline(f,s))abort();int i=tr.size();tr.push_back({s.substr(2)});
 if(s[0]=='?'){int a=readTree(f),b=readTree(f);tr[i].a=a;tr[i].b=b;}return i;
}
struct Row{H h;S x,base;};
ofstream bins[parts];
int shard(int n){return ((uint32_t(n)*2654435761U)>>8)%parts;}
void spread(S x,H h,int d){
 if(d){bool g=x.on();spread(x.step(0,g),h*2,d-1);if(g)spread(x.step(1,g),h*2+1,d-1);return;}
 int i=0;
 for(int j=0;j<cut&&tr[i].a>=0;j++)i=x.run(tr[i].q).on()?tr[i].b:tr[i].a;
 bins[shard(i)].write((char*)&h,sizeof h);
}
vector<Row> rows;
int part;
long leaves=0;
string pre[32];
using It=vector<Row>::iterator;
void build(It a,It b,int n,int phase,int depth){
 if(a==b){cout<<"-\n";return;}
 while(tr[n].a>=0&& (depth<cut||b-a>1)){
   auto& t=tr[n];const string& q=t.q;
   auto k=partition(a,b,[&](const Row& r){return !r.x.run(q).on();});
   if(depth>=cut&&k==a){n=t.b;continue;}
   if(depth>=cut&&k==b){n=t.a;continue;}
   cout<<"? "<<pre[phase]<<q<<'\n';
   build(a,k,t.a,phase,depth+1);build(k,b,t.b,phase,depth+1);return;
 }
 if(b-a>1&&phase<30){
   int next=phase+1;
   // Removing inactive 1s gives a lexicographically earlier equivalent prefix.
   for(;next<=30;next++){
     bool useful=false;
     for(auto it=a;it!=b;++it){
       S x=it->base;bool canonical=true;
       for(char bit:pre[next]){
         bool g=x.on();
         if(!g&&bit=='1'){canonical=false;break;}
         x=x.step(bit-48,g);
       }
       if(canonical){useful=true;break;}
     }
     if(useful)break;
   }
   if(next>30){cout<<"= "<<bitset<37>(a->h)<<'\n';leaves++;return;}
   // Prefix the DC queries by all inputs through length 4.
   for(auto it=a;it!=b;++it){
    it->x=it->base.run(pre[next]);
   }
   build(a,b,0,next,max(cut,depth));return;
 }
 cout<<"= "<<bitset<37>(a->h)<<'\n';leaves++;
}
int main(int argc,char**argv){
 ios::sync_with_stdio(false);
 for(int i=0;i<=65536;i++){
  double p=.25+i/131072.,h=.8112781244591328;
  lut[i]=(p-p*log2(p)-(1-p)*log2(1-p)-.6-h)/(1-h);
 }
 for(int i=1;i<=30;i++)pre[i]=pre[(i-1)/2]+char(48+(i-1)%2);
 ifstream f("tree.txt");readTree(f);
 if(argc==1){
  for(int i=0;i<parts;i++)bins[i].open("bin"+to_string(i),ios::binary);
  spread({},0,37);return 0;
 }
 part=stoi(argv[1]);ifstream in("bin"+to_string(part),ios::binary);if(!in)abort();
 H h;rows.reserve(filesystem::file_size("bin"+to_string(part))/8);while(in.read((char*)&h,sizeof h)){auto x=S{}.run(bitset<37>(h).to_string());rows.push_back({h,x,x});}
 cerr<<"rows "<<rows.size()<<endl;
 build(rows.begin(),rows.end(),0,0,0);cerr<<"leaves "<<leaves<<endl;
}