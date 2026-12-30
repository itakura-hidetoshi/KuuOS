"""Grow a macro by shortest typed application from a failed goal.
Only atomic Prop hypotheses and right-associated arrows are accepted."""
from pathlib import Path
from derive_v9 import kernel
from tempfile import TemporaryDirectory
import re,sys,json

def infer(d,stmt):
    code,raw=kernel(d,stmt+'  assumption')
    assert code and 'assumption' in raw and '⊢ ' in raw,raw
    print(raw)
    goal=re.search(r'^⊢ ([A-Z])$',raw,re.M)[1]
    choices={}
    for names,tp in re.findall(r'^([a-z ]+) : ([A-Z](?: → [A-Z])*)$',raw,re.M):
        for name in names.split():
            choices.setdefault(tuple(tp.split(' → ')),name)
    while (goal,) not in choices:
        base=list(choices.items())
        for ty,f in base:
            if len(ty)>1 and (ty[0],) in choices:
                choices.setdefault(ty[1:],f'({f} {choices[ty[:1]]})')
        if len(choices)==len(base):return None
    body=choices[goal,]
    assert kernel(d,stmt+'  exact '+body)[0]==0
    return body

def prove(d,out):
    train='theorem train (A B C : Prop) (a : A) (b : A → B) (c : B → C) : C := by\n'
    body=infer(d,train)
    assert body and infer(d,train.replace('(a : A) ','')) is None
    # Register this new composition rule only after checking its open type.
    macro=train.replace('train','compose10')+'  exact '+body+'\n'
    held='theorem held (X Y Z : Prop) (p : X) (r : Y → Z) (s : X → Y) : Z := by\n'
    assert not kernel(d,macro+held+'  exact compose10 X Y Z p s r')[0]
    print('LEARNED',body)
    out.write_text('import Std\n'+macro+'#print axioms compose10\n')

def cover(out):
    z=json.loads(Path('retain10.json').read_text())['cache']
    ns=sorted(set.union(*map(set,z['first'])))
    assert len(ns)==11
    names=['a'+str(i) for i in range(len(ns))]
    clause=lambda s:'('+' || '.join(names[ns.index(x)] for x in s)+')'
    form=' && '.join(map(clause,z['first']))
    cost=' + '.join('('+n+'.toNat)' for n in names)
    src='import Std\n'+''.join('-- '+a+' '+x+'\n' for a,x in zip(names,ns))
    src+='set_option maxHeartbeats 20000000\n'
    src+='theorem lower10 : ∀ '+ ' '.join(names)+' : Bool, ('+form+') = true → 5 ≤ '+cost+' := by\n  decide +kernel\n#print axioms lower10\n'
    out.write_text(src)

if __name__=='__main__':
    with TemporaryDirectory() as t: prove(Path(t),Path('Macro10.lean'))
    cover(Path('Cover10.lean'))
