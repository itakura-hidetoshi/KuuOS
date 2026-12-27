from pathlib import Path
import sys,subprocess
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
left,right,w=Path(__file__).with_name('r85de_seed.txt').read_text().split()
assert left[-1]==right[-1]=='0' and len(w)==43
left,right=left[:-1],right[:-1]
w='0'+w
assert left[-1]==right[-1]=='1'
left,right=left[:-1],right[:-1]
w='1'+w
assert left[-1]==right[-1]=='1'
left,right=left[:-1],right[:-1]
w='1'+w
assert left[-1]==right[-1]=='1'
left,right=left[:-1],right[:-1]
w='1'+w
assert left[-1]==right[-1]=='0'
left,right=left[:-1],right[:-1]
parents=reach(left),reach(right)
assert all(slow(x) for x in parents)
assert tuple(move(x,'0',True) for x in parents)==(reach(left+'0'),reach(right+'0'))
x,y=[move(x,'1',True) for x in parents]
def split(p):
    a,b=x,y
    for i in p:
        g=slow(a)
        check(g==slow(b))
        a,b=move(a,i,g),move(b,i,g)
    return slow(a),slow(b)

rev=int(sys.argv[1]=='reference')
M=32768 if rev else 16384
def grid(i):
    l,h=ent(i,M)
    t=(l<<40)//(M*LN[1])
    check((h<<40)<=M*LN[0]*(t+2))
    return t
def scaled(x):
    return [a*(1<<52)//sum(x[:3]) for a in x[:3]]+[x[3]]
p=subprocess.Popen(['./branch'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
print(int(sys.argv[2]),len(w),rev,M,*[grid(min(i,3*M//4)) for i in range(M//4,3*M//4+2)],*scaled(x),*scaled(y),file=p.stdin,flush=True)
queries=0
for line in p.stdout:
    if line.startswith('!'):
        data=list(map(int,line[2:].split()))
        break
    check(line.startswith('? '))
    a,b=split(line[2:].strip())
    if a!=b:
        print('GAP',line.strip())
        p.kill();p.wait();sys.exit(0)
    print(int(a),file=p.stdin,flush=True)
    queries+=1
check(p.wait()==0)
check(data[0]==queries and len(data)==1+len(w))
print('boundary',queries)
print(json.dumps(dict(side=1,branch=len(w),left=left,right=right,word=w,levels=data[1:],checked=sum(data[1:])),sort_keys=True))
