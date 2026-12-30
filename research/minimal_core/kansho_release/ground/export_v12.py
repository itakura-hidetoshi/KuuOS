"""Compile the separation obligations. Capacity argument specialized from V11."""
from pathlib import Path
import json
s=Path('Capacity11.lean').read_text().split('theorem both')[0]
s=s.replace('Capacity11','Diagnostic12').replace('20-output','binary').replace('20','2')
s+="""
theorem depth : ¬ Counts 6 66 := by
  intro c
  exact (by decide : ¬ 66 ≤ 2^6) (bound _ _ c)
"""
z=json.loads(Path('diagnose12.json').read_text())['augment']
names=['x'+str(i) for i in range(11)]
def clause(t):return '('+' || '.join(names[i] for i in t)+')'
clauses=' && '.join(map(clause,z['clauses']))
cost=' + '.join('('+n+'.toNat)' for n in names)
chosen=' && '.join(names[i] for i,x in enumerate(z['pool']) if x in z['chosen'])
s+='set_option maxHeartbeats 30000000\n'
s+='theorem exactTests : ∀ '+' '.join(n for i,n in enumerate(names) if any(i in t for t in z['clauses']))+' : Bool, ('+clauses+') = true ↔ ('+chosen+') = true := by\n  decide +kernel\n'
s+='theorem lower : ∀ '+' '.join(names)+' : Bool, ('+chosen+') = true → 8 ≤ '+cost+' := by\n  decide +kernel\n'
s+='end Diagnostic12\n'+''.join('#print axioms Diagnostic12.'+n+'\n' for n in ['total','bound','depth','exactTests','lower'])
print(s,end='')
