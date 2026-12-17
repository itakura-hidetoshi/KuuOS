// R51N scoped Linux procfs and cgroupfs readers. Hidetoshi Itakura.
#define PY_SSIZE_T_CLEAN
#include <Python.h>
#include <unistd.h>
#include <sys/stat.h>
#include <errno.h>

static PyObject *failure(void) {
    return PyErr_SetFromErrno(PyExc_OSError);
}
// Keep each field independent. Always issue the EOF probe, even after
// a short read. Do not release the GIL or retain pointers across calls.
static PyObject *collect(int fd, int positional) {
    char buf[8192];
    PyObject *out = NULL;
    Py_ssize_t pos = 0;
    for (;;) {
        ssize_t n = positional ? pread(fd,buf,sizeof buf,pos) : read(fd,buf,sizeof buf);
        if (n < 0) {
            if (errno == EINTR) {
                if (!PyErr_CheckSignals()) continue;
            } else failure();
            Py_XDECREF(out);
            return NULL;
        }
        if (!n && (!positional || out)) return out ? out : PyBytes_FromStringAndSize("",0);
        if (pos > PY_SSIZE_T_MAX-n) {
            Py_XDECREF(out);
            return PyErr_NoMemory();
        }
        PyObject *chunk = PyBytes_FromStringAndSize(buf,n);
        if (!chunk) { Py_XDECREF(out); return NULL; }
        if (!out) out = chunk;
        else PyBytes_ConcatAndDel(&out,chunk);
        if (!out) return NULL;
        pos += n;
    }
}
static PyObject *proc(PyObject *self, PyObject *arg) {
    (void)self;
    int fd=PyObject_AsFileDescriptor(arg);
    return fd<0 ? NULL : collect(fd,1);
}
static PyObject *group(PyObject *self, PyObject *args) {
    (void)self;
    int fd;
    const char *path;
    struct stat held,live;
    if (!PyArg_ParseTuple(args,"iy",&fd,&path)) return NULL;
    if (fstat(fd,&held) || stat(path,&live)) return failure();
    if (held.st_dev!=live.st_dev || held.st_ino!=live.st_ino) {
        PyErr_SetString(PyExc_ValueError,"cgroup identity");
        return NULL;
    }
    if (lseek(fd,0,SEEK_SET)!=0) return failure();
    return collect(fd,0);
}
// Hot path limited to canonical kernel fields. All other byte sequences
// go through the previous parser on the very same immutable bytes.
static int number(const char *p,const char *end,unsigned long long *v){
    if(p==end || end-p>18)return 0;
    *v=0;
    while(p<end){
        unsigned c=(unsigned char)*p++-'0';
        if(c>9)return 0;
        *v=*v*10+c;
    }
    return 1;
}
static PyObject *stat_fields(PyObject *self,PyObject *raw){
    (void)self;
    if(!PyBytes_CheckExact(raw))Py_RETURN_NONE;
    const char *s=PyBytes_AS_STRING(raw),*end=s+PyBytes_GET_SIZE(raw),*p=end;
    while(p>s && p[-1]!=')')p--;
    if(p==s)Py_RETURN_NONE;
    unsigned long long a[4]={0};
    for(int i=0;i<=19;i++){
        if(p==end || *p++!=' ')Py_RETURN_NONE;
        const char *q=p;
        while(p<end && *p!=' '){
            if((unsigned char)*p<=32 || (unsigned char)*p>=127)Py_RETURN_NONE;
            p++;
        }
        if(q==p)Py_RETURN_NONE;
        int k=i==1?0:i==11?1:i==12?2:i==19?3:-1;
        if(k>=0 && !number(q,p,&a[k]))Py_RETURN_NONE;
    }
    PyObject *out=PyTuple_New(4);
    if(!out)return NULL;
    for(int j=0;j<4;j++){
        PyObject *v=PyLong_FromUnsignedLongLong(a[j]);
        if(!v){Py_DECREF(out);return NULL;}
        PyTuple_SET_ITEM(out,j,v);
    }
    return out;
}
static PyObject *read_stat(PyObject *self,PyObject *fd){
    PyObject *raw=proc(self,fd);
    if(!raw)return NULL;
    PyObject *fields=stat_fields(self,raw);
    if(fields==Py_None){Py_DECREF(fields);return raw;}
    Py_DECREF(raw);return fields;
}
static PyObject *counters(PyObject *self,PyObject *raw){
    (void)self;
    if(!PyBytes_CheckExact(raw))Py_RETURN_NONE;
    const char *p=PyBytes_AS_STRING(raw),*end=p+PyBytes_GET_SIZE(raw);
    PyObject *d=PyDict_New();
    if(!d)return NULL;
    while(p<end){
        const char *name=p;
        while(p<end && ((*p>='a' && *p<='z') || *p=='_'))p++;
        if(p==end || name==p || *p!=' ')goto other;
        Py_ssize_t len=p-name;
        const char *start=++p;
        while(p<end && *p!='\n')p++;
        unsigned long long n;
        if(p==end || !number(start,p,&n))goto other;
        p++;
        PyObject *key=PyUnicode_FromStringAndSize(name,len);
        if(!key)goto error;
        int found=PyDict_Contains(d,key);
        if(found){Py_DECREF(key);if(found<0)goto error;goto other;}
        PyObject *val=PyLong_FromUnsignedLongLong(n);
        int rc=val?PyDict_SetItem(d,key,val):-1;
        Py_DECREF(key);Py_XDECREF(val);
        if(rc<0)goto error;
    }
    return d;
other:
    Py_DECREF(d);Py_RETURN_NONE;
error:
    Py_DECREF(d);return NULL;
}
#include <dirent.h>
#include <string.h>
#define GROUP_DIR "R51V.cgroup"
static void release_dir(PyObject *cap){
    DIR *d=PyCapsule_GetPointer(cap,GROUP_DIR);
    if(d)closedir(d);
}
static PyObject *open_dir(PyObject *self,PyObject *path){
    (void)self;
    const char *p;
    if(!PyArg_Parse(path,"y",&p))return NULL;
    DIR *d=opendir(p);
    if(!d)return failure();
    PyObject *cap=PyCapsule_New(d,GROUP_DIR,release_dir);
    if(!cap)closedir(d);
    return cap;
}
static int match_dir(DIR *d,const char *path){
    struct stat a,b;
    if(fstat(dirfd(d),&a)||stat(path,&b)){failure();return 0;}
    if(a.st_dev==b.st_dev && a.st_ino==b.st_ino)return 1;
    PyErr_SetString(PyExc_ValueError,"replaced directory");
    return 0;
}
static PyObject *directories(PyObject *self,PyObject *args){
    (void)self;
    PyObject *cap;
    const char *p;
    if(!PyArg_ParseTuple(args,"Oy",&cap,&p))return NULL;
    DIR *d=PyCapsule_GetPointer(cap,GROUP_DIR);
    if(!d||!match_dir(d,p))return NULL;
    PyObject *rows=PyList_New(0);
    if(!rows)return NULL;
    errno=0;
    rewinddir(d);
    if(errno){failure();goto err;}
    for(;;){
        errno=0;
        struct dirent *e=readdir(d);
        if(!e){
            if(errno){failure();goto err;}
            break;
        }
        if(!strcmp(e->d_name,".")||!strcmp(e->d_name,".."))continue;
        if(e->d_type==DT_UNKNOWN||e->d_type==DT_LNK){
            Py_DECREF(rows);
            Py_RETURN_NONE;
        }
        if(e->d_type!=DT_DIR)continue;
        PyObject *s=PyUnicode_DecodeFSDefault(e->d_name);
        if(!s)goto err;
        int rc=PyList_Append(rows,s);
        Py_DECREF(s);
        if(rc<0)goto err;
    }
    if(!match_dir(d,p)||PyList_Sort(rows))goto err;
    return rows;
err:
    Py_DECREF(rows);
    return NULL;
}

#include <sys/select.h>
/* Private pidfds only. Repeat the zero timeout query on interruption. */
static PyObject *live(PyObject *self,PyObject *arg){
    (void)self;
    long n=PyLong_AsLong(arg);
    if(PyErr_Occurred())return NULL;
    if(n<0 || n>=FD_SETSIZE){
        PyErr_SetString(PyExc_ValueError,"pidfd outside select range");
        return NULL;
    }
    for(;;){
        fd_set s;
        FD_ZERO(&s);
        FD_SET(n,&s);
        struct timeval tv={0,0};
        int rc=select((int)n+1,&s,NULL,NULL,&tv);
        if(rc>=0)return PyBool_FromLong(rc==0);
        if(errno!=EINTR)return failure();
        if(PyErr_CheckSignals()<0)return NULL;
    }
}
/* Private plans from plan_tree only. Copy every container on every access.
   No input bytes, caller objects or Python callbacks are cached here. */
static PyObject *copy_tree(PyObject *plan, unsigned depth) {
    if(depth>32 || !PyTuple_CheckExact(plan) || PyTuple_GET_SIZE(plan)!=2)
        return PyErr_Format(PyExc_ValueError,"invalid plan");
    PyObject *src=PyTuple_GET_ITEM(plan,0), *edges=PyTuple_GET_ITEM(plan,1);
    int dict=PyDict_CheckExact(src);
    if((!dict && !PyList_CheckExact(src)) || !PyTuple_CheckExact(edges))
        return PyErr_Format(PyExc_ValueError,"invalid template");
    PyObject *dst=dict ? PyDict_Copy(src) : PyList_GetSlice(src,0,PyList_GET_SIZE(src));
    if(!dst)return NULL;
    for(Py_ssize_t j=0;j<PyTuple_GET_SIZE(edges);j++){
        PyObject *edge=PyTuple_GET_ITEM(edges,j);
        if(!PyTuple_CheckExact(edge) || PyTuple_GET_SIZE(edge)!=2)goto invalid;
        PyObject *key=PyTuple_GET_ITEM(edge,0);
        if(dict ? !PyUnicode_CheckExact(key) : !PyLong_CheckExact(key))goto invalid;
        PyObject *child=copy_tree(PyTuple_GET_ITEM(edge,1),depth+1);
        if(!child)goto fail;
        int rc=PyObject_SetItem(dst,key,child);
        Py_DECREF(child);
        if(rc<0)goto fail;
    }
    return dst;
invalid:
    PyErr_SetString(PyExc_ValueError,"invalid edge");
fail:
    Py_DECREF(dst);
    return NULL;
}
static PyObject *materialize(PyObject *self,PyObject *plan){
    (void)self;
    return copy_tree(plan,0);
}
// R51AA. No FD ownership transfer. A changed cgroup must be decoded
// before touching cmdline, including the exceptional decode path.
static PyObject *pair(PyObject *self,PyObject *const *args,Py_ssize_t n){
    if(n!=4 || !PyBytes_CheckExact(args[2]) || !PyBytes_CheckExact(args[3])){
        PyErr_SetString(PyExc_TypeError,"expected cgroup fd, cmdline fd and prior bytes");
        return NULL;
    }
    PyObject *cg=proc(self,args[0]);
    if(!cg)return NULL;
    PyObject *cmd;
    if(PyBytes_GET_SIZE(cg)==PyBytes_GET_SIZE(args[2]) &&
       !memcmp(PyBytes_AS_STRING(cg),PyBytes_AS_STRING(args[2]),PyBytes_GET_SIZE(cg))){
        cmd=proc(self,args[1]);
        if(!cmd){Py_DECREF(cg);return NULL;}
        if(PyBytes_GET_SIZE(cmd)==PyBytes_GET_SIZE(args[3]) &&
           !memcmp(PyBytes_AS_STRING(cmd),PyBytes_AS_STRING(args[3]),PyBytes_GET_SIZE(cmd))){
            Py_DECREF(cmd);Py_DECREF(cg);Py_RETURN_NONE;
        }
    }else cmd=Py_NewRef(Py_None);
    PyObject *out=PyTuple_Pack(2,cg,cmd);
    Py_DECREF(cg);Py_DECREF(cmd);
    return out;
}
static PyMethodDef methods[]={
    {"materialize",materialize,METH_O,NULL},
    {"live",live,METH_O,NULL},
    {"open_dir",open_dir,METH_O,NULL},{"directories",directories,METH_VARARGS,NULL},
    {"read_stat",read_stat,METH_O,NULL},
    {"stat_fields",stat_fields,METH_O,NULL},{"counters",counters,METH_O,NULL},
    {"pair",_PyCFunction_CAST(pair),METH_FASTCALL,NULL},
    {"proc",proc,METH_O,NULL},{"group",group,METH_VARARGS,NULL},{NULL,NULL,0,NULL}
};
static struct PyModuleDef module={
    PyModuleDef_HEAD_INIT,"_kuu_r51n",NULL,-1,methods,NULL,NULL,NULL,NULL
};
PyMODINIT_FUNC PyInit__kuu_r51n(void) { return PyModule_Create(&module); }
