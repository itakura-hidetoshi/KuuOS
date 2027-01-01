"""Search tactic words by direct kernel checks with no preloaded solution."""
from itertools import permutations
from pathlib import Path
from tempfile import TemporaryDirectory
from subprocess import run
import json,sys

ACTIONS=['induction xs','simp_all [scan]','omega','simp_all [scan,Nat.max_eq_zero_iff]']
# Bounded tactic vocabulary. Each trial is a fresh Lean process.
def program(domain,order):
    spec={'train':('Nat','x','max (cost x) (scan xs)'),
          'charges':('Nat × Nat','x.1 + x.2','cost x + scan xs'),
          'withdraw':('Option Nat','x.getD 1','max (scan xs) (cost x)')}
    ty,cost,op=spec[domain]
    body=' <;> '.join(ACTIONS[k] for k in order)
    return f"""import Std
namespace Transfer8{domain}
abbrev Input := {ty}
def cost (x : Input) : Nat := {cost}
def scan : List Input → Nat
  | [] => 0
  | x :: xs => {op}

theorem invariant (xs : List Input) : scan xs = 0 ↔ ∀ x ∈ xs, cost x = 0 := by
  {body}
#print axioms invariant
end Transfer8{domain}
"""

def trial(folder,domain,order):
    src=program(domain,order)
    file=folder/'Probe.lean'
    file.write_text(src)
    p=run(['lean','-DwarningAsError=true',file.name],cwd=folder,
          capture_output=True,text=True,timeout=30)
    raw=p.stdout+p.stderr
    ok=p.returncode==0 and 'sorryAx' not in raw and 'invariant\' ' in raw
    if not ok and 'unsolved goals' in raw and '∧' in raw and '↔' in raw:
        if 'rw [and_comm]' not in ACTIONS:
            ACTIONS.append('rw [and_comm]')
            print('EXTEND conjunction symmetry',flush=True)
    print(json.dumps(dict(domain=domain,word=order,ok=ok,
        feedback=raw[:310])),flush=True)
    return ok


def execute(path):
    words=[x for k in range(1,4) for x in permutations(range(len(ACTIONS)),k)]
    result={}
    with TemporaryDirectory() as d:
        folder=Path(d)
        def first(domain,choices):
            choices=list(choices)
            for idx,word in enumerate(choices,1):
                if trial(folder,domain,word):
                    return idx,word
                if len(ACTIONS)>4 and len(word)<3 and word+(4,) not in choices:
                    choices.insert(idx,word+(4,))
            raise ValueError('HOLD: no method for '+domain)
        idx,learned=first('train',words)
        result['train']=(idx,learned)
        for name in ('charges','withdraw'):
            del ACTIONS[4:]
            before=first(name,words)
            del ACTIONS[4:]
            after=first(name,[learned]+[w for w in words if w!=learned])
            result[name]=dict(before=before,after=after)
        if len(ACTIONS)>4:
            result['retry']=first('withdraw',[result['withdraw']['after'][1]])
        for name in ('train','charges','withdraw'):
            word=learned if name=='train' else result[name]['after'][1]
            (path/(name+'.lean')).write_text(program(name,word))
    print('RESULT '+json.dumps(result,sort_keys=True))


if __name__=='__main__':
    execute(Path(sys.argv[1]))
