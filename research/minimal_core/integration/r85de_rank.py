import sys
rows={}
for line in sys.stdin:
    a,b,e,h,w=line.split()
    rows[h]=(float(a),float(b),float(e),h,w)
p=sorted(v for v in rows.values() if v[2]<0)
q=sorted(v for v in rows.values() if v[2]>0)
print(len(p),len(q),file=sys.stderr)
best=[]
for a,b,e,h,w in p:
    for c,d,f,k,v in q:
        if abs(c-a)>3e-8 or w!=v:continue
        best.append((abs(a-c)+abs(b-d),h,k,w,e,f))
for r in sorted(best)[:12]:print(*r)