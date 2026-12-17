#include "R51ACDrain.c"
// Expected set of readiness states, computed without dispatch's iteration.
int main(void){
    unsigned count=0,good=0;
    for(int n=1;n<=2;n++)
    for(unsigned i=0;i<128;i++)
    for(unsigned j=0;j<(n==1?1u:128u);j++){
        struct epoll_event e[2]={{.events=i%32,.data.u32=i/32},{.events=j%32,.data.u32=j/32}};
        int a=i==32+EPOLLIN,b=j==32+EPOLLIN;
        int c=i==64+EPOLLIN || i==64+(EPOLLIN|EPOLLHUP);
        int d=j==64+EPOLLIN || j==64+(EPOLLIN|EPOLLHUP);
        int ok=n==1?(a||c):((a&&d)||(b&&c));
        int r,t;
        if((dispatch(e,n,&r,&t)==0)!=ok)return 1;
        if(ok && (r!=(a||b) || t!=(c||d)))return 2;
        count++;good+=ok;
    }
    printf("%u %u\n",count,good);
    return count!=16512 || good!=7;
}
