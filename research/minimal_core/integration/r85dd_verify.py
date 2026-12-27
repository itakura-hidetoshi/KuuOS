from pathlib import Path
import sys,subprocess
exec(Path(__file__).with_name("r85cx_37.py").read_text().split("left=")[0])
rev=int(sys.argv[1]=='reference')
M=32768 if rev else 16384
def grid(i):
    l,h=ent(i,M)
    t=(l<<40)//(M*LN[1])
    check((h<<40)<=M*LN[0]*(t+2))
    return t
p=subprocess.Popen(['./verify'],stdin=subprocess.PIPE,stdout=subprocess.PIPE,text=True)
part=int(sys.argv[2])
print(part,rev,M,*[grid(min(i,3*M//4)) for i in range(M//4,3*M//4+2)],file=p.stdin,flush=True)
queries=0
for line in p.stdout:
    if line.startswith('!'):
        n,count,bound,depth=map(int,line[2:].split())
        break
    check(line.startswith('? '))
    s=(1,1,1,0)
    for bit in line[2:].strip():s=move(s,bit,slow(s))
    print(int(slow(s)),file=p.stdin,flush=True)
    queries+=1
check(p.wait()==0 and n==2256526 and count==len(range(part,n,4)) and bound==queries)
print(json.dumps(dict(branch=part,leaves=n,checked=count,boundary=bound,depth=depth),sort_keys=True))
