// Copyright Hidetoshi Itakura. Only for the fresh private tmpfs marked by R51Access.
// Record hashes of observations, never file contents. Samples are not a write log.
#define _GNU_SOURCE
#include <sys/fanotify.h>
#include <sys/stat.h>
#include <poll.h>
#include <fcntl.h>
#include <time.h>
#include <errno.h>
#include <limits.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <openssl/sha.h>
#define LIMIT 4096
#define REQUIRE(x) do {if (!(x)) return -__LINE__;} while(0)
struct record {
    ino_t ino;
    char path[65];
    struct timespec mt,ct;
    off_t size;
    int stable,access;
};
static struct record slots[LIMIT];
struct pair {int task,deleted; unsigned count; struct pair *next;};
static struct pair *heads[LIMIT];
static unsigned samples;
static FILE *out;
static void digest(const void *p,size_t n,char hex[65]){
    static const char abc[]="0123456789abcdef";
    unsigned char d[32];
    SHA256(p,n,d);
    for(int i=0;i<32;i++){hex[2*i]=abc[d[i]>>4];hex[2*i+1]=abc[d[i]&15];}
    hex[64]=0;
}
static int same(struct timespec a,struct timespec b){
    return a.tv_sec==b.tv_sec && a.tv_nsec==b.tv_nsec;
}
// R51D. Copy snapshots synchronously. Defer only hashing and formatting.
// All work runs on the collector thread and is charged to process CPU.
struct sample {
    struct record *r;
    unsigned char *data;
    size_t n;
    int pid, linked;
    uint64_t mask;
};
static struct sample batch[128];
static size_t used,bytes;
static uint64_t digest_ns,flushes;
static uint64_t cpu(void){
    struct timespec t;
    if(clock_gettime(CLOCK_THREAD_CPUTIME_ID,&t))abort();
    return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;
}
static int emit(void){
    if(!used)return 0;
    uint64_t start=cpu();
    for(size_t j=0;j<used;j++){
        struct sample *s=&batch[j];
        char hex[65]="-";
        if(s->data)digest(s->data,s->n,hex);
        free(s->data);
        REQUIRE(fprintf(out,"S %s %llu %d %llu %zu %s %d\n",s->r->path,
            (unsigned long long)s->r->ino,s->pid,(unsigned long long)s->mask,
            s->n,hex,s->linked)>0);
    }
    digest_ns+=cpu()-start;
    flushes++;
    used=bytes=0;
    return 0;
}
static int queue(struct record *r,struct fanotify_event_metadata *e,
                 size_t n,unsigned char *data,int linked){
    if(used==128 || bytes+n>16777216)REQUIRE(emit()==0);
    batch[used++]=(struct sample){r,data,n,e->pid,linked,e->mask};
    bytes+=n;
    return 0;
}
// Bind opaque target handles on one private tmpfs. No integer decoding.
static unsigned long long reads,notifications,wakes;
static int bind_object(int fd,ino_t ino){
    union {struct file_handle f; unsigned char buf[sizeof(struct file_handle)+128];} u={0};
    int mount_id;
    u.f.handle_bytes=128;
    REQUIRE(name_to_handle_at(fd,"",&u.f,&mount_id,AT_EMPTY_PATH)==0);
    REQUIRE(u.f.handle_bytes>0 && u.f.handle_bytes<=128);
    char key[65];
    digest(u.buf,sizeof(struct file_handle)+u.f.handle_bytes,key);
    REQUIRE(fprintf(out,"I %llu %s\n",(unsigned long long)ino,key)>0);
    return 0;
}
// Diagnostic data never permits admission after a failed path check.
static uint64_t poll_ns,batch_ns,measured,content_ns,content_calls;
static int valid_path(const char *buf,ssize_t n) {
    return n>5 && n<PATH_MAX && !memcmp(buf,"/tmp/",5);
}
static int reject_path(int fd,const char *link,const char *buf,ssize_t n,
                       const struct stat *before,uint64_t mask,int phase){
    int err=n<0 ? errno : 0;
    struct stat after;
    struct statx tmp,held;
    int have=fstat(fd,&after)==0;
    int same=have ? after.st_dev==before->st_dev && after.st_ino==before->st_ino : -1;
    int mounts=-1;
    if (!statx(fd,"",AT_EMPTY_PATH,STATX_MNT_ID,&held) &&
        !statx(AT_FDCWD,"/tmp",AT_SYMLINK_NOFOLLOW,STATX_MNT_ID,&tmp) &&
        (held.stx_mask & tmp.stx_mask & STATX_MNT_ID))
        mounts=held.stx_mnt_id==tmp.stx_mnt_id;
    char again[PATH_MAX];
    ssize_t m=readlink(link,again,sizeof again);
    int equal=(n>=0 && n<PATH_MAX && m>=0 && m<PATH_MAX) ?
        n==m && memcmp(buf,again,(size_t)n)==0 : -1;
    fprintf(stderr,"R51P_PATH %d %zd %d %d %d %d %d %zd %d %d %llu\n",
        phase,n,err,(int)before->st_nlink,have?(int)after.st_nlink:-1,same,
        mounts,m,valid_path(again,m),equal,(unsigned long long)mask);
    return -__LINE__;
}
static ssize_t snapshot_read(int fd,void *data,size_t n) {
    uint64_t t=cpu();
    ssize_t r=pread(fd,data,n,0);
    content_ns+=cpu()-t;
    content_calls++;
    return r;
}
#include <sys/sysmacros.h>
// statx replaces the initial fstat, retaining its required fields and adding
// mount identity. Keep the independent post-read and path-race restats.
static unsigned long long root_mid,self_ns,checked,read_ns,read_samples;
static int sampling;
static unsigned long long zevents,zhandle,zclose;
static unsigned long long ns_of(int tid){
    char p[64];struct stat s;
    snprintf(p,sizeof p,"/proc/%d/ns/mnt",tid);
    return stat(p,&s)?0:s.st_ino;
}
static unsigned long long birth_tick(int tid){
    char p[64],buf[4096];
    snprintf(p,sizeof p,"/proc/%d/stat",tid);
    FILE *f=fopen(p,"r");
    if(!f)return 0;
    size_t n=fread(buf,1,sizeof buf-1,f);fclose(f);buf[n]=0;
    char *q=strrchr(buf,')');
    if(!q)return 0;
    char *save=NULL,*tok=strtok_r(q+1," ",&save);
    for(int i=3;i<22 && tok;i++)tok=strtok_r(NULL," ",&save);
    return tok?strtoull(tok,NULL,10):0;
}
// Separate local mount identities share one filesystem-level event stream.
// Keep a reference to the inner mount so its numeric ID cannot be recycled.
static char registration[PATH_MAX];
static int pin=-1;
static unsigned long long inner_mid,inner_ns,outer_count,inner_count;
static unsigned long long routes[LIMIT];
int configure(const char *path){
    REQUIRE(path && *path=='/' && strlen(path)<sizeof registration && !registration[0]);
    strcpy(registration,path);
    return 0;
}
static int register_inner(int tid,dev_t dev){
    REQUIRE(registration[0] && !inner_mid);
    int f=open(registration,O_RDONLY|O_NOFOLLOW|O_CLOEXEC|O_NONBLOCK);
    REQUIRE(f>=0);
    struct stat st;
    REQUIRE(!fstat(f,&st) && S_ISREG(st.st_mode) && st.st_uid==0 && st.st_nlink==1 && (st.st_mode&0777)==0600);
    FILE *in=fdopen(f,"r");
    REQUIRE(in);
    unsigned long long pid,parent,tick,ns,mount,device,ino,ts;
    char extra;
    int n=fscanf(in,"%llu %llu %llu %llu %llu %llu %llu %llu %c",&pid,&parent,&tick,&ns,&mount,&device,&ino,&ts,&extra);
    REQUIRE(!fclose(in) && n==8 && pid==(unsigned)tid && parent>0 && tick && ns && mount && device==dev);
    REQUIRE(ns!=self_ns && mount!=root_mid && birth_tick(tid)==tick && ns_of(tid)==ns);
    char path[80];
    snprintf(path,sizeof path,"/proc/%d/root/tmp",tid);
    int held=open(path,O_CLOEXEC|O_NOFOLLOW|O_DIRECTORY|O_PATH);
    REQUIRE(held>=0);
    struct statx x;
    struct stat base;
    REQUIRE(!stat("/tmp",&base) && base.st_dev==dev && base.st_ino==ino);
    REQUIRE(!statx(held,"",AT_EMPTY_PATH,STATX_MNT_ID|STATX_INO,&x));
    REQUIRE((x.stx_mask&(STATX_MNT_ID|STATX_INO))==(STATX_MNT_ID|STATX_INO));
    REQUIRE(x.stx_mnt_id==mount && x.stx_ino==ino && makedev(x.stx_dev_major,x.stx_dev_minor)==dev);
    REQUIRE(birth_tick(tid)==tick && ns_of(tid)==ns);
    struct timespec now;
    REQUIRE(!clock_gettime(CLOCK_MONOTONIC,&now));
    unsigned long long at=now.tv_sec*1000000000ULL+now.tv_nsec;
    REQUIRE(ts && ts<=at);
    pin=held;inner_mid=mount;inner_ns=ns;
    REQUIRE(fprintf(stderr,"R51R_PIN %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",pid,parent,tick,ns,mount,device,ino,ts,at)>0);
    return 0;
}
static int route(int tid,dev_t dev,ino_t ino,unsigned long long mid){
    if(mid!=root_mid && !inner_mid && registration[0]){
        int rc=register_inner(tid,dev);
        if(rc){fprintf(stderr,"R51R_DENY %d %llu %d\n",tid,mid,-rc);return 1;}
    }
    if(mid!=root_mid && (!inner_mid || mid!=inner_mid))return 1;
    unsigned k=ino%LIMIT;
    if(routes[k] && routes[k]!=mid)return 1;
    routes[k]=mid;
    if(mid==root_mid)outer_count++;else inner_count++;
    return 0;
}
static int origin(struct fanotify_event_metadata *e,dev_t dev,struct stat *s){
    struct statx x;
    unsigned mask=STATX_TYPE|STATX_INO|STATX_NLINK|STATX_SIZE|STATX_MTIME|STATX_CTIME|STATX_MNT_ID;
    REQUIRE(!statx(e->fd,"",AT_EMPTY_PATH,mask,&x) && (x.stx_mask&mask)==mask);
    if(!root_mid){
        struct statx t;
        REQUIRE(!statx(AT_FDCWD,"/tmp",AT_SYMLINK_NOFOLLOW,STATX_MNT_ID,&t));
        REQUIRE((t.stx_mask&STATX_MNT_ID) && t.stx_mnt_id);
        root_mid=t.stx_mnt_id;self_ns=ns_of(getpid());REQUIRE(self_ns);
    }
    *s=(struct stat){.st_dev=makedev(x.stx_dev_major,x.stx_dev_minor),.st_mode=x.stx_mode,
        .st_ino=x.stx_ino,.st_nlink=x.stx_nlink,.st_size=x.stx_size,
        .st_mtim={x.stx_mtime.tv_sec,x.stx_mtime.tv_nsec},.st_ctim={x.stx_ctime.tv_sec,x.stx_ctime.tv_nsec}};
    REQUIRE(S_ISREG(s->st_mode) && s->st_dev==dev && s->st_nlink<=1);
    checked++;
    int mismatch=route(e->pid,dev,s->st_ino,x.stx_mnt_id);
    if(mismatch || !slots[s->st_ino%LIMIT].ino){
        unsigned long long a=birth_tick(e->pid),ns=ns_of(e->pid),b=birth_tick(e->pid);
        struct timespec t;REQUIRE(!clock_gettime(CLOCK_MONOTONIC,&t));
        // A stable pair brackets the namespace lookup only. Not an event-time PID proof.
        REQUIRE(fprintf(stderr,"R51Q_ORIGIN %llu %llu %llu %llu %d %llu %llu %llu %llu %llu %llu %llu\n",
            checked,(unsigned long long)s->st_ino,root_mid,(unsigned long long)x.stx_mnt_id,
            e->pid,a,ns,b,self_ns,(unsigned long long)e->mask,
            (unsigned long long)t.tv_sec,t.tv_nsec+0ULL)>0);
    }
    return mismatch;
}
// Slots are never recycled. Called only after the full live origin, inode,
// mount, metadata and (when required) path checks. Preserve first-seen order.
static struct pair *recent[LIMIT];
static inline int count_access(unsigned k,int task,int deleted){
    struct pair *q=recent[k];
    if(!q || q->task!=task || q->deleted!=deleted){
        struct pair **p=&heads[k];
        while(*p && ((*p)->task!=task || (*p)->deleted!=deleted))p=&(*p)->next;
        if(!*p){
            *p=calloc(1,sizeof **p);
            REQUIRE(*p);
            (*p)->task=task;(*p)->deleted=deleted;
        }
        recent[k]=q=*p;
    }
    q->count++;
    return 0;
}
static int handle(struct fanotify_event_metadata *e,dev_t dev){
    struct stat st,end;
    int fd=e->fd;
    REQUIRE(e->pid>0 && e->mask && !(e->mask & ~(uint64_t)(FAN_ACCESS|FAN_CLOSE_WRITE)));
    int foreign=origin(e,dev,&st);
    REQUIRE(foreign>=0);
    unsigned k=st.st_ino%LIMIT;
    REQUIRE(st.st_ino && (!slots[k].ino || slots[k].ino==st.st_ino));
    struct record *r=&slots[k];
    if(!r->ino)REQUIRE(bind_object(fd,st.st_ino)==0);
    if(foreign){
        char link[64],buf[PATH_MAX];
        snprintf(link,sizeof link,"/proc/self/fd/%d",fd);
        ssize_t len=readlink(link,buf,sizeof buf);
        return reject_path(fd,link,buf,len,&st,e->mask,1);
    }
    int changed=!r->stable || st.st_size!=r->size || !same(st.st_mtim,r->mt) || !same(st.st_ctim,r->ct);
    if(!r->ino || changed || (e->mask & FAN_CLOSE_WRITE)){
        char link[64],buf[PATH_MAX+1],key[65];
        snprintf(link,sizeof link,"/proc/self/fd/%d",fd);
        ssize_t len=readlink(link,buf,PATH_MAX);
        if (!valid_path(buf,len))return reject_path(fd,link,buf,len,&st,e->mask,1);
        // R51B. If unlink raced the first fstat, read the name again on the
        // same open file description after confirming it is unlinked.
        struct stat now;
        REQUIRE(fstat(fd,&now)==0 && now.st_dev==st.st_dev && now.st_ino==st.st_ino);
        if(now.st_nlink!=st.st_nlink){
            REQUIRE(st.st_nlink==1 && now.st_nlink==0);
            len=readlink(link,buf,PATH_MAX);
            if (!valid_path(buf,len))return reject_path(fd,link,buf,len,&st,e->mask,2);
        }
        st=now;
        if(!st.st_nlink){
            REQUIRE(len>10 && !memcmp(buf+len-10," (deleted)",10));
            len-=10;
        }
        digest(buf,(size_t)len,key);
        REQUIRE(!r->ino || !strcmp(r->path,key));
        r->ino=st.st_ino;
        memcpy(r->path,key,65);
    }
    int first=(e->mask & FAN_ACCESS) && !r->access;
    if(e->mask & FAN_ACCESS){
        REQUIRE(count_access(k,e->pid,!st.st_nlink)==0);
        r->access=1;
    }
    if(changed || first || (e->mask & FAN_CLOSE_WRITE)){
        REQUIRE(++samples<=200000 && st.st_size>=0 && st.st_size<=16777216);
        size_t n=(size_t)st.st_size;
        unsigned char *data=malloc(n+1);
        REQUIRE(data);
        ssize_t got=snapshot_read(fd,data,n);
        REQUIRE(got>=0 && fstat(fd,&end)==0);
        r->stable=got==st.st_size && end.st_size==st.st_size &&
           same(end.st_mtim,st.st_mtim) && same(end.st_ctim,st.st_ctim);
        // Retain an unstable observation as missing. A fresh bounded sample
        // on the same fd may still be stable even if the pathname has gone.
        for(int j=0;!r->stable && j<2;j++){
            REQUIRE(queue(r,e,n,NULL,0)==0);
            st=end;
            REQUIRE(st.st_size>=0 && st.st_size<=16777216);
            n=(size_t)st.st_size;
            unsigned char *next=realloc(data,n+1);
            REQUIRE(next);
            data=next;
            got=snapshot_read(fd,data,n);
            REQUIRE(got>=0 && fstat(fd,&end)==0);
            r->stable=got==st.st_size && end.st_size==st.st_size &&
               same(end.st_mtim,st.st_mtim) && same(end.st_ctim,st.st_ctim);
        }
        if(!r->stable){free(data);data=NULL;}
        REQUIRE(queue(r,e,n,data,r->stable && st.st_nlink==1 && end.st_nlink==1)==0);
        r->size=st.st_size;r->mt=st.st_mtim;r->ct=st.st_ctim;
    }
    return 0;
}
int begin_log(int fd){
    out=fdopen(dup(fd),"w");
    REQUIRE(out);
    return 0;
}
// Diagnostic only, after a failed handle and before close. Zero denotes
// unavailable procfs data. A PID lookup is not event-time identity.
static int observed_exit_fd=-1;
static void terminal(struct fanotify_event_metadata *e,int ret,int final){
    int saved=errno;
    struct timespec t={0},u={0};
    struct statx x={0};
    struct pollfd p={.fd=observed_exit_fd,.events=POLLIN};
    clock_gettime(CLOCK_MONOTONIC,&t);
    int ready=observed_exit_fd<0?-1:poll(&p,1,0);
    unsigned long long a=birth_tick(e->pid),ns=ns_of(e->pid),b=birth_tick(e->pid);
    unsigned mask=STATX_MNT_ID|STATX_INO|STATX_NLINK;
    int ok=!statx(e->fd,"",AT_EMPTY_PATH,mask,&x) && (x.stx_mask&mask)==mask;
    clock_gettime(CLOCK_MONOTONIC,&u);
    fprintf(stderr,"R51U_END %d %llu %llu %d %llu %llu %llu %llu %d %llu %llu %u %d %d %d %llu %llu\n",
        ret,notifications,checked,e->pid,a,ns,b,(unsigned long long)e->mask,ok,
        ok?(unsigned long long)x.stx_ino:0ULL,ok?(unsigned long long)x.stx_mnt_id:0ULL,
        ok?x.stx_nlink:0U,final,ready,(int)p.revents,
        t.tv_sec*1000000000ULL+t.tv_nsec,u.tv_sec*1000000000ULL+u.tv_nsec);
    errno=saved;
}
static int drain_batch(int fd,unsigned long long dev,int final){
    char buf[65536] __attribute__((aligned(8)));
    for(;;){
        uint64_t a=sampling?cpu():0;
        ssize_t n=read(fd,buf,sizeof buf);
        int err=errno;
        if(sampling){read_ns+=cpu()-a;read_samples++;}
        errno=err;
        if(n<0 && errno==EINTR)continue;
        if(n<0 && errno==EAGAIN)return 0;
        REQUIRE(n>0);
        reads++;
        struct fanotify_event_metadata *e=(void*)buf;
        while(FAN_EVENT_OK(e,n)){
            REQUIRE(e->vers==FANOTIFY_METADATA_VERSION && e->fd>=0 && !(e->mask & FAN_Q_OVERFLOW));
            notifications++;
            uint64_t za=sampling?cpu():0;
            int ret=handle(e,(dev_t)dev);
            uint64_t zb=sampling?cpu():0;
            if(ret)terminal(e,ret,final);
            REQUIRE(close(e->fd)==0);
            if(sampling){zclose+=cpu()-zb;zhandle+=zb-za;zevents++;}
            if(ret)return ret;
            e=FAN_EVENT_NEXT(e,n);
        }
        REQUIRE(n==0);
        /* Level-triggered poll retains queued events. At exit drain through EAGAIN. */
        if(!final)return 0;
    }
}
// One level-triggered registration per input. No timer, no event deferral.
// Keep the final EAGAIN drain even if only the exit descriptor was ready.
#include <sys/epoll.h>
static unsigned long long dual,finals;
// Level-triggered, no queue deferral. The common single notification
// validates both tag and mask. Never skip a simultaneous exit.
static inline int dispatch(const struct epoll_event *events,int n,int *ready,int *done){
    if(n==1 && events[0].data.u32==1 && events[0].events==EPOLLIN){
        *ready=1;*done=0;return 0;
    }
    REQUIRE(n==1 || n==2);
    *ready=0;*done=0;
    for(int i=0;i<n;i++){
        unsigned bits=events[i].events;
        if(events[i].data.u32==1){
            REQUIRE(!*ready && bits==EPOLLIN);
            *ready=1;
        }else{
            REQUIRE(events[i].data.u32==2 && !*done && (bits&EPOLLIN) && !(bits&~(EPOLLIN|EPOLLHUP)));
            *done=1;
        }
    }
    return 0;
}
static int loop_ep(int ep,int fd,unsigned long long dev){
    for(;;){
        struct epoll_event events[2];
        int take=(wakes%128)==0;
        uint64_t start=take?cpu():0;
        int n=epoll_wait(ep,events,2,-1);
        if(n<0 && errno==EINTR)continue;
        REQUIRE(n>0 && n<=2);
        int ready,done;
        REQUIRE(dispatch(events,n,&ready,&done)==0);
        dual+=ready && done;finals+=done;
        uint64_t split=take?cpu():0;
        wakes++;sampling=take;
        int ret=drain_batch(fd,dev,done);
        if(take){measured++;poll_ns+=split-start;batch_ns+=cpu()-split;}
        if(ret || done)return ret;
    }
}
int observe_until_exit(int fd,unsigned long long dev,int pidfd){
    observed_exit_fd=pidfd;
    int ep=epoll_create1(EPOLL_CLOEXEC);
    REQUIRE(ep>=0);
    struct epoll_event input={.events=EPOLLIN,.data.u32=1};
    struct epoll_event stop={.events=EPOLLIN,.data.u32=2};
    int rc=-__LINE__;
    if(!epoll_ctl(ep,EPOLL_CTL_ADD,fd,&input) && !epoll_ctl(ep,EPOLL_CTL_ADD,pidfd,&stop))
        rc=loop_ep(ep,fd,dev);
    REQUIRE(close(ep)==0);
    REQUIRE(rc || finals==1);
    return rc;
}
void report_cost(int status){
    fprintf(stderr,"R51S_EPOLL %llu %llu\n",dual,finals);
    fprintf(stderr,"R51R_ROUTES %llu %llu %llu %llu %llu %llu\n",root_mid,self_ns,outer_count,inner_mid,inner_ns,inner_count);
    if(pin>=0){close(pin);pin=-1;}
    fprintf(stderr,"R51Z_COST %llu %llu %llu\n",zevents,zhandle,zclose);
    fprintf(stderr,"R51Q_READ %llu %llu %llu\n",checked,read_samples,read_ns);
    fprintf(stderr,"R51P_COST %d %llu %llu %llu %llu %llu %llu %llu %llu %llu\n",
        status,wakes,reads,notifications,(unsigned long long)measured,
        (unsigned long long)poll_ns,(unsigned long long)batch_ns,
        (unsigned long long)content_calls,(unsigned long long)content_ns,
        (unsigned long long)digest_ns);
}
int finish_log(void){
    REQUIRE(emit()==0);
    REQUIRE(fprintf(out,"P %llu %llu %llu\n",wakes,reads,notifications)>0);
    REQUIRE(fprintf(out,"T %llu %llu\n",(unsigned long long)digest_ns,(unsigned long long)flushes)>0);

    for(unsigned i=0;i<LIMIT;i++)for(struct pair *p=heads[i];p;p=p->next){
        REQUIRE(fprintf(out,"A %s %d %llu %d %u\n",slots[i].path,p->task,
            (unsigned long long)slots[i].ino,p->deleted,p->count)>0);
    }
    REQUIRE(fclose(out)==0);
    return 0;
}
