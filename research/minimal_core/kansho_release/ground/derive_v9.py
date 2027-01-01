"""Infer routing patterns from actual Lean proof states, then check transfer."""
import json,re,sys
from pathlib import Path
from subprocess import run
from tempfile import TemporaryDirectory
from itertools import product


def kernel(d,src):
    (d/'Test.lean').write_text('import Std\n'+src+'\n')
    p=run(['lean','-DwarningAsError=true','Test.lean'],cwd=d,capture_output=True,text=True,timeout=35)
    return p.returncode,p.stdout+p.stderr


def conj(xs):
    return ' ∧ '.join(xs)


def compose(names,output,label):
    return f"theorem {label} ({' '.join(sorted(set(names+output)))} : Prop) (h : {conj(names)}) : {conj(output)} := by\n"


def learn(d,left,right):
    # Failed assumption supplies the type and context. No expression is executed
    # from the diagnostic. Parse only flat lists of named propositions.
    code,raw=kernel(d,compose(left,right,'probe')+'  assumption')
    assert code!=0
    print('STATE',raw[:320],flush=True)
    lines=[line.strip() for line in raw.splitlines()]
    def side(start):
        t=next(x[len(start):] for x in lines if x.startswith(start))
        xs=t.split(' ∧ ')
        assert all(re.fullmatch('[A-Z][0-9]+',x) for x in xs)
        return xs
    a,b=side('h : '),side('⊢ ')
    if not set(b)<=set(a):
        return None
    # Enumerate arithmetic maps from output slot to input slot, allowing
    # either direction, rotation and repetition. Fit only on observed data.
    n=len(a)
    return {(k,c) for k,c in product(range(-2,3),repeat=2)
            if all(a[(k*i+c)%n]==x for i,x in enumerate(b))}


def recipe(n,law):
    k,c=law
    def term(i):
        j=(k*i+c)%n
        return 'h'+'.2'*j+('.1' if j<n-1 else '')
    return '  exact ⟨'+', '.join(term(i) for i in range(n))+'⟩\n'


def run_all(out):
    with TemporaryDirectory() as tmp:
        d=Path(tmp)
        pooled=None
        for n in [3,4]:
            xs=['P'+str(i) for i in range(n)]
            learnt=learn(d,xs,xs[1:]+xs[:1])
            pooled=learnt if pooled is None else pooled&learnt
        assert len(pooled)==1
        law=next(iter(pooled))
        assert learn(d,['P1','P2'],['P2','P3']) is None
        # Independent refutation of the missing-premise example.
        assert any(x and y and not (y and z) for x,y,z in product((False,True),repeat=3))
        print('HOLD missing premise')
        lines=[]
        for n in (5,6,7,8):
            xs=['Q'+str(i) for i in range(n)]
            outnames=xs[1:]+xs[:1]
            name='held'+str(n)
            stmt=compose(xs,outnames,name)
            attempts=0
            for trial in product(range(-2,3),repeat=2):
                attempts+=1
                if kernel(d,stmt+recipe(n,trial))[0]==0:
                    break
            else:
                raise ValueError('unresolved')
            answer=stmt+recipe(n,law)+'#print axioms '+name+'\n'
            code,raw=kernel(d,answer)
            assert code==0 and 'sorryAx' not in raw,raw
            print('TRANSFER',n,attempts,1,law,flush=True)
            lines.append(answer)
        code,raw=kernel(d,'\n'.join(lines))
        assert code==0 and 'sorryAx' not in raw,raw
        print('LAW',law,raw,flush=True)
        (out/'Generated9.lean').write_text('import Std\n'+'\n'.join(lines))


if __name__=='__main__':
    run_all(Path(sys.argv[1]))
