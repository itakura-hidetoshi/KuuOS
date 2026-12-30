import DHScale
import DHGrow
open R85DA R85DB R85DC R85DD R85DE R85DF R85DG R85DH
namespace R85DI
variable {X : Type} (f : X → Bool → X) (g : X → Bool) (o : X)

theorem escape :
    live f g o [] ↔ ∀ d : Nat, ∃ x y, Here f o x ∧ Here f o y ∧
      (∀ v : Query, v.length ≤ d → obs f g x v = obs f g y v) ∧
      ∃ w : Query, obs f g x w ≠ obs f g y w := by
  constructor
  · intro h d
    obtain ⟨u,v,w,len,k⟩ := (liveRoot f g o).mp h (d+1)
    obtain ⟨s,t⟩ := (safeIff f g _ _ w).mp k
    exact ⟨_,_,⟨u,rfl⟩,⟨v,rfl⟩,fun a b => s a (by omega),w,t⟩
  · intro h
    apply (nonfinite f g o).mpr
    intro finite
    have fw : ∀ x b, Here f o x → Here f o (f x b) := fun x b p => reachStep f o x p b
    obtain ⟨d,a⟩ := (finiteCriterion f g _ fw).mp finite
    obtain ⟨x,y,p,q,e,w,z⟩ := h d
    exact z (R85CZ.closedTest f g _ fw d a x y p q e w)

open DHScale
variable (out : State → Bool)
def margin (x : State) :=
  ∃ n : Nat, ∀ i ≥ n, ∀ y, close i x y → out x = out y

theorem localWord (w : Query) (x : State)
    (a : ∀ v : Query, margin out (v.foldl (step out) x)) :
    ∃ n : Nat, ∀ i ≥ n, ∀ y, close i x y →
      obs (step out) out x w = obs (step out) out y w := by
  induction w generalizing x with
  | nil => exact a []
  | cons b w ih =>
    obtain ⟨n,p⟩ := a []
    obtain ⟨m,q⟩ := ih (step out x b) (fun v => a (b::v))
    refine ⟨n+m,?_⟩
    intro i k y r
    exact q i (by omega) _ (DHScale.stable out i x y r (p i (by omega) y r) b)

theorem localWindow (d : Nat) (x : State)
    (a : ∀ v : Query, margin out (v.foldl (step out) x)) :
    ∃ n : Nat, ∀ i ≥ n, ∀ y, close i x y →
      ∀ w : Query, w.length ≤ d → obs (step out) out x w = obs (step out) out y w := by
  let P := fun (w : Query) (n : Nat) => ∀ i ≥ n, ∀ y, close i x y →
    obs (step out) out x w = obs (step out) out y w
  obtain ⟨n,k⟩ := uniformList P (fun _ _ _ le h i hi => h i (Nat.le_trans le hi))
    (fun w => localWord out w x a) (probes d)
  exact ⟨n,fun i hi y r w l => k w (includes d w l) i hi y r⟩

def accum (x : State) :=
  ∀ n : Nat, ∃ i ≥ n, ∃ y z, Here (step out) root y ∧ Here (step out) root z ∧
    close i x y ∧ close i x z ∧ ∃ w : Query,
      obs (step out) out y w ≠ obs (step out) out z w

theorem fromAccum (x : State) (a : ∀ v : Query, margin out (v.foldl (step out) x))
    (h : accum out x) : live (step out) out root [] := by
  apply (escape _ _ _).mpr
  intro d
  obtain ⟨n,p⟩ := localWindow out d x a
  obtain ⟨i,l,y,z,r,s,u,v,w,t⟩ := h n
  exact ⟨y,z,r,s,fun q k => (p i l y u q k).symm.trans (p i l z v q k),w,t⟩

theorem allBits (x : State) (a : ∀ v : Query, margin out (v.foldl (step out) x))
    (h : accum out x) (bits : Nat) :
    ∃ t : Tree State, Certified (obs (step out) out) (Here (step out) root) t ∧
      leaves t = 2^bits + 1 :=
  buildTree _ _ _ ((nonfinite _ _ _).mp (fromAccum out x a h)) _

-- Countermodel. The side is fixed by the latest input. The distance
-- to the missing limit decays along both orbits.
abbrev Toy := Nat × Bool
def nextT (x : Toy) (b : Bool) : Toy := (x.1+1,b)
def sign (x : Toy) := x.2
def origin : Toy := (0,false)
def embed (x : Toy) : State := ⟨x.1+1+(if x.2 then 1 else 0),x.1+1,x.1+1,0⟩

theorem visit (n : Nat) (b : Bool) : Here nextT origin (n+1,b) := by
  induction n with
  | zero => exact ⟨[b],rfl⟩
  | succ n ih => exact reachStep nextT origin _ ih b

theorem arbitraryCross (n : Nat) :
    ∃ x y, Here nextT origin x ∧ Here nextT origin y ∧
      close n (embed x) (embed y) ∧ sign x ≠ sign y := by
  refine ⟨_,_,visit n false,visit n true,⟨rfl,1,1,by decide,by decide,?_,?_⟩,Bool.false_ne_true⟩ <;>
    simp [below,embed,Nat.add_mul,Nat.mul_add] <;> omega

theorem toyEqual (w : Query) (x y : Toy) (e : sign x = sign y) :
    obs nextT sign x w = obs nextT sign y w := by
  induction w generalizing x y with
  | nil => exact e
  | cons b w ih => exact ih (nextT x b) (nextT y b) rfl

theorem notLive : ¬ live nextT sign origin [] := by
  intro h
  obtain ⟨x,y,_,_,e,w,z⟩ := (escape _ _ _).mp h 0
  exact z (toyEqual w x y (e [] (by decide)))
end R85DI

#print axioms R85DI.escape
#print axioms R85DI.localWord
#print axioms R85DI.localWindow
#print axioms R85DI.fromAccum
#print axioms R85DI.allBits
#print axioms R85DI.visit
#print axioms R85DI.arbitraryCross
#print axioms R85DI.toyEqual
#print axioms R85DI.notLive
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.escape, ``R85DI.localWord, ``R85DI.localWindow, ``R85DI.fromAccum, ``R85DI.allBits, ``R85DI.visit, ``R85DI.arbitraryCross, ``R85DI.toyEqual, ``R85DI.notLive]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"