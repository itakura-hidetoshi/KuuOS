"""Emit a candidate from the selected signed columns. Lean must check it."""
import sys,json
forms=json.load(open(sys.argv[1]))['linear']['forms']
if len(forms)!=1:
    raise ValueError('HOLD: ambiguous learned laws')
terms={4:'newTime',5:'oldTime',7:'displacement'}
expr='0'
for i,sign in forms[0]:
    if sign not in (-1,1) or i not in terms:
        raise ValueError('HOLD: unsupported expression')
    expr+=(' + ' if sign==1 else ' - ')+f'total {terms[i]} xs'
print('''import Std
namespace KanshoCriterionV7
set_option autoImplicit false
abbrev Row := Int × Int
def newTime (p : Row) := p.1
def oldTime (p : Row) := p.2
def displacement (p : Row) : Int :=
  if p.1 ≤ p.2 then p.2 - p.1 else p.1 - p.2

def total (f : Row → Int) : List Row → Int
  | [] => 0
  | p :: xs => f p + total f xs

def score (xs : List Row) : Int := '''+expr+'''

theorem decomposition (p : Row) (xs : List Row) :
    score (p :: xs) = score xs + (if p.1 ≤ p.2 then 0 else 2*(p.1-p.2)) := by
  simp only [score,total,newTime,oldTime,displacement]
  split <;> omega

theorem nonnegative (xs : List Row) : 0 ≤ score xs := by
  induction xs with
  | nil => decide
  | cons p xs ih =>
    rw [decomposition]
    split <;> omega

theorem criterion (xs : List Row) :
    score xs ≤ 0 ↔ ∀ p ∈ xs, p.1 ≤ p.2 := by
  induction xs with
  | nil => simp [score,total]
  | cons p xs ih =>
    rw [decomposition,List.forall_mem_cons,← ih]
    have h := nonnegative xs
    split <;> omega

#print axioms decomposition
#print axioms nonnegative
#print axioms criterion
end KanshoCriterionV7''')
