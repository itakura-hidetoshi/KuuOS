import Replay4
open KanshoK3 Replay4 Kuu.F112.Physical
namespace K5Replay
set_option autoImplicit false
abbrev Mask := Bool × Bool
def differs (xs : List Reading) (tag : Reading → Bool) :=
  xs.any fun x => xs.any fun y => decide (x.1 = y.1 ∧ tag x ≠ tag y)
def generated (xs : List Reading) : Mask :=
  (differs xs (fun x => x.2.1),differs xs (fun x => x.2.2))
def clip (m p : Mask) : Mask := (m.1 && p.1,m.2 && p.2)
def change (xs : List Reading) (m : Mask) :=
  if fits xs m then clip m (generated xs) else generated xs

theorem survives (xs : List Reading) (tag : Reading → Bool) (use : Bool)
    (x y : Reading) (hx : x ∈ xs) (hy : y ∈ xs) (eq : x.1 = y.1)
    (h : ((use && differs xs tag) && tag x) = ((use && differs xs tag) && tag y)) :
    (use && tag x) = (use && tag y) := by
  by_cases e : tag x = tag y
  · rw [e]
  have t : differs xs tag = true := by
    simp only [differs,List.any_eq_true,decide_eq_true_eq]
    exact ⟨x,hx,y,hy,eq,e⟩
  simpa only [t,Bool.and_true] using h

theorem clipped (xs : List Reading) (m : Mask) (good : fits xs m = true) :
    fits xs (clip m (generated xs)) = true := by
  apply (fitIff _ _).mpr
  intro x hx y hy eq
  have e : x.1 = y.1 := congrArg Prod.fst eq
  apply (fitIff _ _).mp good x hx y hy
  exact Prod.ext e (Prod.ext
    (survives xs (fun a => a.2.1) m.1 x y hx hy e (congrArg (fun a => a.2.1) eq))
    (survives xs (fun a => a.2.2) m.2 x y hx hy e (congrArg (fun a => a.2.2) eq)))

theorem valid (xs : List Reading) (m : Mask) : fits xs (change xs m) = true := by
  unfold change
  split
  · exact clipped _ _ (by assumption)
  · have h : fits xs (true,true) = true := by
      rw [fitIff]
      intro x _ y _ e
      simpa [project] using e
    simpa [clip] using clipped xs _ h

theorem stable (xs : List Reading) (m : Mask) :
    change xs (change xs m) = change xs m := by
  have step : ∀ v, fits xs v = true → change xs v = clip v (generated xs) := by
    intro v h
    unfold change
    rw [if_pos h]
  rw [step _ (valid xs m)]
  unfold change
  cases m with
  | mk l r =>
    cases l <;> cases r <;> split <;> simp [clip]

theorem decoder (xs : List Reading) (m : Mask) :
    ∃ d : Reading → Reading, ∀ x ∈ xs, d (project (change xs m) x) = x :=
  (iffDecoder _ _).mp (valid xs m)

def run : IO Unit := do
  for r in Replay.roots do
    let paths := Replay.routes r
    for t in List.range 16 do
      let s := batch r t
      let mut acc : List Reading := []
      for w in paths do
        for n in [1,2,3,5,8,13,32] do
          let l := (List.replicate n (three w)).flatten
          if up s l then
            let c := mark s l
            acc := c :: acc
      let g := generated acc
      for m in masks do
        let v := change acc m
        IO.println (Replay.line [Replay.code r,t,acc.length,pattern g,pattern m,
          pattern v,pattern (change acc v),(fits acc v).toNat,(repeatCheck acc 12).toNat])
#print axioms survives
#print axioms clipped
#print axioms valid
#print axioms stable
#print axioms decoder
end K5Replay
