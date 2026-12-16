// Same inode via an alias below /tmp, including a stable non-first access.
#define main fixture_main
#include "R51QTest.c"
#undef main
int main(int argc,char **argv){
    if(argc!=3)return 1;
    int a=atoi(argv[1]),b=atoi(argv[2]);
    struct stat s;
    if(fstat(a,&s))return 2;
    out=stdout;
    struct fanotify_event_metadata e={.fd=a,.pid=getpid(),.mask=FAN_ACCESS};
    if(handle(&e,s.st_dev)||handle(&e,s.st_dev))return 3;
    e.fd=b;
#ifdef OLD
    if(handle(&e,s.st_dev))return 4;
#else
    if(handle(&e,s.st_dev)>=0)return 5;
#endif
    return 0;
}
