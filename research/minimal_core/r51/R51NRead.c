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
static PyMethodDef methods[]={
    {"proc",proc,METH_O,NULL},{"group",group,METH_VARARGS,NULL},{NULL,NULL,0,NULL}
};
static struct PyModuleDef module={
    PyModuleDef_HEAD_INIT,"_kuu_r51n",NULL,-1,methods,NULL,NULL,NULL,NULL
};
PyMODINIT_FUNC PyInit__kuu_r51n(void) { return PyModule_Create(&module); }
