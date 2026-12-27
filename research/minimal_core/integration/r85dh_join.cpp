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

map<int,string> blocks;
long long leaves=0;
void parse(int part){
 ifstream f("part"+to_string(part));assert(f);
 string prev;
 while(f.peek()!=EOF){
  vector<string> prefix;string line;
  while(true){
    assert(getline(f,line));
    if(line[0]=='=')break;
    assert(line[0]=='?');prefix.push_back(line);
  }
  S x=S{}.run(line.substr(2));string path;
  int i=0;
  vector<string> queries;
  while(path.size()<cut&&tr[i].a>=0){
    queries.push_back("? "+tr[i].q);
    int b=x.run(tr[i].q).on();path+=char(48+b);
    i=b?tr[i].b:tr[i].a;
  }
  assert(shard(i)%parts==part&&!blocks.count(i));
  size_t start=0;
  if(!prev.empty()){
    assert(prev<path);
    while(start<prev.size()&&prev[start]==path[start])++start;
    ++start;
  }
  prev=path;
  assert(start<=queries.size());
  size_t skip=queries.size()-start;assert(skip<=prefix.size());
  for(size_t k=0;k<skip;k++)assert(prefix[k]==queries[start+k]);
  string &buf=blocks[i];
  for(size_t k=skip;k<prefix.size();k++)buf+=prefix[k]+"\n";
  buf+=line+"\n";++leaves;
  long open=prefix.size()-skip;
  while(open){
    assert(getline(f,line));
    if(line[0]=='?')++open;
    else {assert(line[0]=='=');--open;++leaves;}
    buf+=line+"\n";
  }
 }
}
bool mark(int i,int d){
 if(d==cut||tr[i].a<0)return blocks.count(i);
 if(!mark(tr[i].a,d+1))tr[i].a=-1;
 if(!mark(tr[i].b,d+1))tr[i].b=-1;
 return tr[i].a>=0||tr[i].b>=0;
}
void emit(int i){
 if(blocks.count(i)){cout<<blocks.at(i);blocks.erase(i);return;}
 assert(tr[i].a>=0||tr[i].b>=0);
 if(tr[i].a>=0&&tr[i].b>=0)cout<<"? "<<tr[i].q<<'\n';
 if(tr[i].a>=0)emit(tr[i].a);
 if(tr[i].b>=0)emit(tr[i].b);
}
int main(){
 ios::sync_with_stdio(false);
 for(int i=0;i<=65536;i++){
  double p=.25+i/131072.,h=.8112781244591328;
  lut[i]=(p-p*log2(p)-(1-p)*log2(1-p)-.6-h)/(1-h);
 }
 ifstream f("tree.txt");readTree(f);

 for(int i=0;i<parts;i++)parse(i);
 assert(mark(0,0));emit(0);assert(blocks.empty()&&cout);
 cerr<<"leaves "<<leaves<<endl;
}