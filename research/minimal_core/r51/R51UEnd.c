#define main base_fixture
#include "R51UTest.c"
#undef main
// Both descriptors ready at entry. Drive the real final drain through
// three datagram reads without a second wake.
#include <sys/socket.h>
int main(void){
    int input[2],stop[2];
    REQUIRE(!socketpair(AF_UNIX,SOCK_DGRAM|SOCK_NONBLOCK,0,input));
    REQUIRE(!pipe(stop));
    char name[]="/tmp/r51s-XXXXXX";
    int f=mkstemp(name);
    REQUIRE(f>=0 && !unlink(name));
    struct stat st;
    REQUIRE(fstat(f,&st)==0);
    out=stdout;
    for(int i=0;i<3;i++){
        struct fanotify_event_metadata e={.event_len=sizeof e,.metadata_len=sizeof e,
            .vers=FANOTIFY_METADATA_VERSION,.fd=dup(f),.pid=getpid(),.mask=FAN_ACCESS};
        REQUIRE(e.fd>=0 && write(input[0],&e,sizeof e)==sizeof e);
    }
    REQUIRE(write(stop[1],"x",1)==1);
    REQUIRE(!observe_until_exit(input[1],st.st_dev,stop[0]));
    REQUIRE(notifications==3 && reads==3 && wakes==1 && heads[st.st_ino%LIMIT]->count==3);
#ifndef OLD
    REQUIRE(dual==1 && finals==1);
#endif
    puts("dual=1 drained=3");
    return 0;
}
