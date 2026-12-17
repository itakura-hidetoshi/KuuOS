"""Post hoc trace localization, not a registered comparison. Run adjacent to R85AZ modules."""
import sys,json
from pathlib import Path
sys.path.insert(0,str(Path(__file__).resolve().parent))
import r85az_candidate as A
import r85az_reference as B
def audit(m):
    read=m.local_table()
    found=[]
    for seed in range(128):
        prefs=[(1,)*4,(1,)*4]
        history=[]
        for t in range(12):
            need=[]
            for i in range(4):
                b=1+2*((seed+17*i+13*(t//3))%128)
                x,y=read(i,m.obs(i,b)[0],b&~(1<<m.shift(i)))
                need.append(x!=y)
            grants=[]
            old=prefs.copy()
            for index in range(2):
                failed=1 if index and 4<=t<=7 else -1
                g,msg=m.assign('L',t,tuple(need),prefs[index],failed)
                grants.append(g)
                prefs[index]=m.revise('L',g,msg,prefs[index])
            history.append([t,need,old,grants])
            if t>=8:
                for i in range(4):
                    if (grants[0][i]==4)!=(grants[1][i]==4):
                        found.append([seed,t,i,grants[1][i]==4,history.copy()])
    return found
a=audit(A)
if a!=audit(B):raise ValueError('trace mismatch')
print(json.dumps(dict(count=len(a),loss=sum(x[3] for x in a),cases=[x[:4] for x in a],example=a[:1]),indent=2))
