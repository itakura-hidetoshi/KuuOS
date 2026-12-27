import sys
from contextlib import ExitStack
n=0
def merge(files,depth=0):
    global n
    pairs=[(f,f.readline()) for f in files]
    live=[(f,line) for f,line in pairs if line!='-\n']
    if not live:return False
    assert len(set(line for f,line in live))==1
    line=live[0][1]
    if line.startswith('= '):
        assert len(live)==1
        n+=1
        sys.stdout.write(line)
        return True
    assert line.startswith('? ')
    if depth>=13:
        sys.stdout.write(line)
        assert len(live)==1
        one=[live[0][0]]
        assert merge(one,depth+1) and merge(one,depth+1)
        return True
    if len(sys.argv)>1:
        sys.stdout.write(line)
        fs=[f for f,_ in live]
        merge(fs,depth+1)
        merge(fs,depth+1)
        return True
    pos=sys.stdout.tell()
    sys.stdout.write(line)
    fs=[f for f,_ in live]
    # Above cut a node can be unary; output a valid pruned preorder.
    a=merge(fs,depth+1)
    b=merge(fs,depth+1)
    if not (a and b):
        end=sys.stdout.tell()
        sys.stdout.flush()
        with open('full.txt','rb') as src:
            src.seek(pos+len(line))
            chunk=src.read(end-pos-len(line))
        sys.stdout.seek(pos)
        sys.stdout.write(chunk.decode())
        sys.stdout.truncate()
    return a or b
with ExitStack() as s:
    files=[s.enter_context(open(('seg' if len(sys.argv)>1 else 'part')+str(i))) for i in range(16 if len(sys.argv)>1 else 14)]
    assert merge(files)
    assert all(not f.read() for f in files)
print('merged',n,file=sys.stderr)
