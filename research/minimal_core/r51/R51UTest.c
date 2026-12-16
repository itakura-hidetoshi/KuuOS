// Compile once with each collector. Same open descriptor in each child.
// Synthetic handle only in this fixture. The live build never includes it.
#define _GNU_SOURCE
#include <fcntl.h>
#include <sys/wait.h>
#include <sys/mman.h>
static int fixture_handle(int fd,const char *p,struct file_handle *f,int *mid,int flags){
    (void)fd;(void)p;(void)flags;*mid=1;f->handle_bytes=1;f->handle_type=1;f->f_handle[0]=42;return 0;
}
#define name_to_handle_at fixture_handle
#ifdef OLD
#include "R51SDrain.c"
#else
#include "R51UDrain.c"
#endif
int main(int argc,char **argv){
    if(argc!=3)return 1;
    int fd=atoi(argv[1]),deny=atoi(argv[2]);
    struct stat st;
    if(fstat(fd,&st))return 2;
    out=stdout;
    struct fanotify_event_metadata e={.fd=fd,.pid=77,.mask=FAN_CLOSE_WRITE};
    if(deny)e.pid=getpid();
    int ret=handle(&e,st.st_dev);
#ifdef NEW
    if(deny && ret<0){notifications++;terminal(&e,ret,0);}
#endif
    if(deny)return ret<0?0:3;
    if(ret)return 4;
    e.mask=FAN_ACCESS;
    for(int i=0;i<32;i++)if(handle(&e,st.st_dev))return 5;
    if(emit())return 6;
    printf("pairs %u\n",heads[st.st_ino%LIMIT]->count);
    return 0;
}
