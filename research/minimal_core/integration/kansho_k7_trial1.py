"""K7 research simulation. No authority or network actions."""
from collections import Counter,defaultdict
from pathlib import Path
import hashlib,json,runpy,sys
k=runpy.run_path(str(Path(__file__).with_name("kansho_k6_trial1.py")))
mix,require=k['mix'],k['require']

# Generate a shared prefix grammar for the current stock. A rule names
# two previously grounded chunks. The audit word licenses their join.
def compile_rules(stock,ref):
    words=sorted({w for n,w in stock})
    if ref:
        prefixes=Counter(w[:i] for w in words for i in range(1,len(w)))
        return {w:next(((w[:i],w[i:]) for i in reversed(range(1,len(w))) if prefixes[w[:i]]>1),(w,'')) for w in words}
    rules={}
    for w in words:
        best=0
        for v in words:
            if v==w:continue
            i=0
            while i+1<min(len(w),len(v)) and w[i]==v[i]:i+=1
            best=max(i,best)
        rules[w]=(w[:best],w[best:]) if best else (w,'')
    return rules

class Bank:
    def __init__(self,ref):
        self.stock={};self.ever=set();self.rules={};self.ref=ref
    def learn(self,q,z,adapt):
        if q in self.stock:
            if adapt:self.stock[q]=min(4,self.stock[q]+1)
            return
        if len(self.stock)>=16:
            old=min(self.stock,key=self.stock.get) if adapt else next(iter(self.stock))
            del self.stock[old];z['lost']+=1
        z['again' if q in self.ever else 'born']+=1
        self.ever.add(q);self.stock[q]=1
        rules=compile_rules(self.stock,self.ref)
        z['rewrites']+=sum(w in self.rules and self.rules[w]!=v for w,v in rules.items())
        require(all(a+b==w for w,(a,b) in rules.items()))
        self.rules=rules
    def check(self,a,b):
        if self.ref:return k['observe'](self.stock,a,b,True)
        for n,w in self.stock:
            u,v=self.rules[w]
            def hit(t):
                p=t[:n]
                return p[:len(u)]==u and p[len(u):]==v
            if hit(a)!=hit(b):return True
        return False

def run(ref):
    g=k['graph'](ref);digest=hashlib.sha256();by=[];stats=defaultdict(Counter)
    for seed in range(8):
        counts=Counter()
        for r in range(32):
            paths=k['k']['circuits'](g,r);tri=paths[:len(paths)//2]
            long=[w+tri[(i+2)%len(tri)][1:] for i,w in enumerate(paths[len(tri):])]
            banks={arm:Bank(ref) for arm in ('frozen','fifo','adaptive','cold','reset')}
            for j in range(-16,256):
                train=j<0;phase=('similar','shift','novel','return')[max(j,0)//64]
                z=stats[phase] if not train else Counter()
                if j==192:banks['reset']=Bank(ref)
                sd=seed if train else 7400+seed
                groups=k['batch'](paths+long if phase=='novel' else paths,r,sd,abs(j),phase in ('shift','novel'),ref)
                for i,pair in enumerate(k['pairs'](groups,sd,abs(j))):
                    if not pair:z['noPair']+=1;continue
                    a,b=pair;z['pairs']+=1;z['distinct']+=a!=b
                    if not train:
                        mask=0
                        for l,(arm,bank) in enumerate(banks.items()):
                            ok=bank.check(a,b);require(not ok or a!=b)
                            mask|=int(ok)<<l;z[arm]+=ok;counts[arm]+=ok
                        digest.update(bytes([mask]))
                    if train or i%8==0:
                        q=k['new_test'](a,b,ref)
                        if q:
                            for arm,bank in banks.items():
                                if (train and arm=='cold') or (not train and arm=='frozen'):continue
                                bank.learn(q,z if arm=='adaptive' else Counter(),arm not in ('fifo','frozen'))
                if j%16==15:
                    for arm in ('adaptive','cold','reset'):
                        bank=banks[arm]
                        for q in bank.stock:bank.stock[q]=max(1,bank.stock[q]-1)
        by.append(counts)
    return dict(stats=stats,paired=by,digest=digest.hexdigest())
if __name__=='__main__':print(json.dumps(run(sys.argv[1]=='reference'),sort_keys=True))
