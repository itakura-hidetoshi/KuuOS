#include "R51ACDrain.c"
int main(void){
    unsigned expected[17][23][2]={0},order[17][46]={0},usedkeys[17]={0};
    for(unsigned i=0;i<131072;i++){
        unsigned k=(i/5)%17,t=(i/87)%23,d=(i/211)%2;
        if(!expected[k][t][d]++)order[k][usedkeys[k]++]=2*t+d;
        if(count_access(k,t+1,d))return 1;
    }
    for(unsigned k=0;k<17;k++){
        unsigned j=0;
        for(struct pair *p=heads[k];p;p=p->next){
            unsigned t=p->task-1,d=p->deleted;
            if(j>=usedkeys[k] || order[k][j++]!=2*t+d || p->count!=expected[k][t][d])return 2;
        }
        if(j!=usedkeys[k] || j!=46)return 3;
    }
    printf("131072 782 %zu\n",sizeof recent);
}
