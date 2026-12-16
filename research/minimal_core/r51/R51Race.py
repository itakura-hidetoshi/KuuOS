"""Controlled unlink between fstat and readlink. No attribution to a historical path."""
import tempfile,os
from pathlib import Path
with tempfile.TemporaryDirectory() as d:
    for name in ['example','literal (deleted)']:
        p=Path(d)/name
        p.write_bytes(b'X')
        fd=os.open(p,os.O_RDONLY)
        pre=os.fstat(fd)
        os.unlink(p)
        link=os.readlink('/proc/self/fd/'+str(fd))
        post=os.fstat(fd)
        if not (pre.st_nlink==1 and post.st_nlink==0 and link!=str(p) and link[:-10]==str(p)
                and pre.st_ino==post.st_ino and os.pread(fd,1,0)==b'X'):
            raise ValueError('unlink transition')
        os.close(fd)
        print('reproduced and resolved in controlled unlink',name)
