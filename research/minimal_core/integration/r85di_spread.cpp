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
#include <omp.h>
const int sub=16;
thread_local ofstream bins[parts];
thread_local ofstream out;
int shard(int n){return ((uint32_t(n)*2654435761U) >>8)%(parts*sub);}
void spread(S x,H h,int d){
 if(d){bool g=x.on();spread(x.step(0,g),h*2,d-1);if(g)spread(x.step(1,g),h*2+1,d-1);return;}
 int i=0;
 for(int j=0;j<cut&&tr[i].a>=0;j++)i=x.run(tr[i].q).on()?tr[i].b:tr[i].a;
 int slot=shard(i);
 unsigned char tag=slot/parts;
 bins[slot%parts].put(char(tag));bins[slot%parts].write((char*)&h,5);
}
thread_local long leaves=0;
string pre[256];
using It=vector<Row>::iterator;
void build(It a,It b,int n,int phase,int depth){
 if(a==b){out<<"-\n";return;}
 while(tr[n].a>=0&& (depth<cut||b-a>1)){
   auto& t=tr[n];const string& q=t.q;
   auto k=partition(a,b,[&](const Row& r){return !r.x.run(q).on();});
   if(depth>=cut&&k==a){n=t.b;continue;}
   if(depth>=cut&&k==b){n=t.a;continue;}
   out<<"? "<<pre[phase]<<q<<'\n';
   build(a,k,t.a,phase,depth+1);build(k,b,t.b,phase,depth+1);return;
 }
 if(b-a>1&&phase<254){
   int next=phase+1;
   // For late refinements propose a split on four extrema. Skipping a
   // proposal can only weaken the bound. Recheck all routes separately.
   if(phase==30 && b-a>4){
     for(int k=0;k<4;k++){
       auto coord=[&](const Row& r){auto x=r.base;return (k%2?-1.:1.)*(k<2?x.a:x.c)/(x.a+x.b+x.c);};
       iter_swap(a+k,min_element(a+k,b,[&](auto& x,auto& y){return coord(x)<coord(y);}));
     }
   }
   // Removing inactive 1s gives a lexicographically earlier equivalent prefix.
   for(;next<=254;next++){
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
     if(useful && next>30 && b-a>4){
       int first=-1;useful=false;
       for(int k=0;k<4;k++){
         S t=a[k].base.run(pre[next]);int u=0;
         while(tr[u].a>=0)u=t.run(tr[u].q).on()?tr[u].b:tr[u].a;
         if(first>=0&&u!=first){useful=true;break;}
         first=u;
       }
     }
     if(useful)break;
   }
   if(next>254){out<<"= "<<bitset<40>(a->h)<<'\n';leaves++;return;}
   // Prefix the DC queries by all inputs through length 7, skipping unsuccessful extreme-point proposals.
   for(auto it=a;it!=b;++it){
    it->x=it->base.run(pre[next]);
   }
   build(a,b,0,next,max(cut,depth));return;
 }
 out<<"= "<<bitset<40>(a->h)<<'\n';leaves++;
}
int main(int argc,char**argv){
 ios::sync_with_stdio(false);
 for(int i=0;i<=65536;i++){
  double p=.25+i/131072.,h=.8112781244591328;
  lut[i]=(p-p*log2(p)-(1-p)*log2(1-p)-.6-h)/(1-h);
 }
 for(int i=1;i<=254;i++)pre[i]=pre[(i-1)/2]+char(48+(i-1)%2);
 ifstream f("tree.txt");readTree(f);
 if(argc==1){
  vector<pair<S,H>> init;
  function<void(S,H,int)> gen=[&](S x,H h,int d){
    if(!d){init.emplace_back(x,h);return;}
    bool g=x.on();gen(x.step(0,g),h*2,d-1);if(g)gen(x.step(1,g),2*h+1,d-1);
  };
  gen({},0,12);
  #pragma omp parallel
  {
   for(int i=0;i<parts;i++){bins[i].open("bin"+to_string(i)+"/w"+to_string(omp_get_thread_num()),ios::binary);if(!bins[i])abort();}
   #pragma omp for schedule(dynamic)
   for(int j=0;j<(int)init.size();j++)spread(init[j].first,init[j].second,28);
   for(int i=0;i<parts;i++){bins[i].close();if(!bins[i])abort();}
  }
  return 0;
 }
 int part=stoi(argv[1]);
 vector<H> bucket[sub];long total=0;
 for(auto &file:filesystem::directory_iterator("bin"+to_string(part))){
   ifstream in(file.path(),ios::binary);if(!in)abort();
   int j;H h=0;
   while((j=in.get())!=EOF){if(j>=sub||!in.read((char*)&h,5))abort();bucket[j].push_back(h);++total;}
 }
 cerr<<"rows "<<total<<endl;
 vector<int> jobs(sub);iota(jobs.begin(),jobs.end(),0);
 sort(jobs.begin(),jobs.end(),[&](int i,int j){return bucket[i].size()>bucket[j].size();});
 long count=0;
 #pragma omp parallel for schedule(dynamic) reduction(+:count)
 for(int j=0;j<sub;j++){
   int k=jobs[j];vector<Row> rows;rows.reserve(bucket[k].size());
   for(auto h:bucket[k]){S x;for(int l=39;l>=0;l--)x=x.step((h>>l)&1,x.on());rows.push_back({h,x,x});}
   vector<H>().swap(bucket[k]);
   out.open("seg"+to_string(k));leaves=0;
   build(rows.begin(),rows.end(),0,0,0);
   out.close();if(!out)abort();count+=leaves;
 }
 cerr<<"leaves "<<count<<endl;
}