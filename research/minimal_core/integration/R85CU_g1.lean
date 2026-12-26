import Std
namespace R85CU.Guards

-- A cycle of local transition bits acts on an observed Boolean phase.
def around : List Bool → Bool → Bool
  | [], b => b
  | h::t,b => around t (Bool.xor b h)

theorem flipCommutes (l : List Bool) (b : Bool) :
    around l (!b) = !(around l b) := by
  induction l generalizing b with
  | nil => rfl
  | cons h t ih =>
    rw [around,around,show Bool.xor (!b) h = !(Bool.xor b h) by cases b <;> cases h <;> rfl]
    exact ih _

theorem loopIff (l : List Bool) : (∃ b, around l b = b) ↔ around l false = false := by
  constructor
  · rintro ⟨b,h⟩
    cases b with
    | false => exact h
    | true =>
      have eq := flipCommutes l false
      change around l true = !(around l false) at eq
      rw [h] at eq
      cases e : around l false <;> rw [e] at eq <;> first | rfl | contradiction
  · exact fun h => ⟨false,h⟩

theorem triangle : ∀ a b c : Bool,
    (∃ x y z : Bool, Bool.xor x y = a ∧ Bool.xor y z = b ∧ Bool.xor z x = c) ↔
    around [a,b,c] false = false := by decide

theorem anyTwo : ∀ a b : Bool,
    ∃ x y z : Bool, Bool.xor x y = a ∧ Bool.xor y z = b := by decide

theorem repairLast (l : List Bool) (b : Bool) :
    around (l ++ [b]) false = false ↔ b = around l false := by
  have aux (t : List Bool) (x : Bool) :
      around (t ++ [b]) x = Bool.xor (around t x) b := by
    induction t generalizing x with
    | nil => rfl
    | cons c t ih => exact ih (Bool.xor x c)
  rw [aux]
  cases b <;> cases around l false <;> decide

def key (skip issued live : Nat) := (decide (skip = 3),decide (issued = live))

theorem versionGuard (s t i j l k : Nat) (eq : key s i l = key t j k) :
    (s = 3 ↔ t = 3) ∧ (i = l ↔ j = k) := by
  have a : decide (s=3) = decide (t=3) := congrArg Prod.fst eq
  have b : decide (i=l) = decide (j=k) := congrArg Prod.snd eq
  constructor
  · by_cases h : s = 3 <;> simp [h] at a ⊢ <;> exact a
  · by_cases h : i = l <;> simp [h] at b ⊢ <;> exact b

theorem noSingleBit : ¬ ∃ (enc : Bool → Bool → Bool) (dec : Bool → Bool × Bool),
    ∀ x y, dec (enc x y) = (x,y) := by
  rintro ⟨enc,dec,h⟩
  have p := h false false
  have q := h true false
  have r := h true true
  have e : enc false false = enc true false ∨ enc false false = enc true true ∨ enc true false = enc true true := by
    cases enc false false <;> cases enc true false <;> cases enc true true <;> decide
  rcases e with a|a|a
  · rw [a,q] at p
    contradiction
  · rw [a,r] at p
    contradiction
  · rw [a,r] at q
    contradiction

theorem noConstant : ¬ ∃ b : Bool, ∀ s : Fin 3, b = decide (s.val = 2) := by decide

theorem delayedFlip (b : Bool) : (!(!b)) = b := by cases b <;> rfl
#print axioms flipCommutes
#print axioms loopIff
#print axioms triangle
#print axioms anyTwo
#print axioms repairLast
#print axioms versionGuard
#print axioms noSingleBit
#print axioms noConstant
#print axioms delayedFlip
end R85CU.Guards
