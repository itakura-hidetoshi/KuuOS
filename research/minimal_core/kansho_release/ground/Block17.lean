import Lean

/-! Kernel arithmetic for the original all-active blocks.
No floating point or evaluation of the entropy sign here.
Copyright Hidetoshi Itakura. -/
namespace Block17
set_option autoImplicit false
set_option maxHeartbeats 3000000
set_option maxRecDepth 8000
abbrev Point := Nat × Nat × Nat
abbrev Letter := Nat × Nat
def R (z : Point) : Point :=
  let (a,b,c) := z
  (22*a+2*b+3*c,a+44*b+3*c,a+2*b+66*c)
def L (z : Point) : Point :=
  let (a,b,c) := z
  (66*a+2*b+c,3*a+44*b+c,3*a+2*b+22*c)
def run : Nat → Point → Point
  | 0, z => z
  | n+1, z => R (run n z)
def block (i : Nat) (z : Point) := L (run i z)
def f (i : Letter) (z : Point) := block i.2 (block i.1 z)
def inside (z : Point) : Bool :=
  let (a,b,c) := z
  decide (0 < b ∧ 42*b ≤ 100*a ∧ 100*a ≤ 85*b ∧ 99*b ≤ 100*c ∧ 100*c ≤ 310*b ∧
    22*b + 15*c ≤ 100*a ∧ 100*a ≤ 45*b + 15*c)
def lt (z w : Point) : Bool :=
  let (a,b,c) := z
  let (d,e,g) := w
  decide (0 < b ∧ 0 < e ∧ c*e < g*b ∧ 10*c*e+3*d*b < 10*g*b+3*a*e)
def l : Point := (13,20,29)
def u : Point := (13,20,56)
def origin : Point := (1,1,1)
def first : List Letter := [(3,2),(2,3),(2,4),(2,5),(2,6),(2,7),(4,7)]
def second : List Letter := [(2,2),(4,2),(3,3),(5,3),(4,4),(3,5),(3,6),(3,7),(5,7)]
def chain : List Letter → Point → Bool
  | [], p => lt u p
  | i::is, p => lt (f i l) p && chain is (f i u)
def box : List Point := [(42,100,99),(42,100,310),(85,100,99),(85,100,310)]
def indices : List Nat := [2,3,4,5,6,7]
def far (z : Point) : Bool :=
  let (a,b,c) := z
  decide (100*a < 22*b + 15*c)
-- Test both endpoint values of x for y=0.99,3.10 in the enlarged trapezoid.
def trap : List Point := [(42,100,99),(42,100,310),(5985,10000,9900),(915,1000,3100)]
def W (z : Point) := L (block 2 (block 2 (block 3 z)))

theorem firstChain : chain first l = true := by decide +kernel
theorem secondChain : chain second l = true := by decide +kernel
theorem distinct : (first ++ second).Nodup := by decide +kernel
theorem indexCheck : (first ++ second).all (fun i =>
    indices.contains i.1 && indices.contains i.2) = true := by decide +kernel
theorem vertices : indices.all (fun j => box.all (fun z => inside (block j z))) = true := by
  decide +kernel
theorem outside : [1,2,3,4,5].all (fun j => trap.all (fun z => far (run j z))) = true := by
  decide +kernel
theorem witnesses : inside l && inside u && inside (block 3 origin) &&
    inside (block 10 origin) && lt (block 3 origin) l && lt u (block 10 origin) := by
  decide +kernel
theorem columns :
    W (1,0,0) = (131381970382708830,128974004010423027,67288656258536679) ∧
    W (0,1,0) = (712202689186541478,1456332609134366532,377811235860030198) ∧
    W (0,0,1) = (1838690268332270517,1789221302633046033,1622319984879562818) := by
  decide +kernel

theorem along (g : Point → Prop) (mono : ∀ x y, lt x y = true → g x → g y)
    (p : Point) (is : List Letter) (h : chain is p = true) (neg : ¬ g p) (pos : g u) :
    ∃ i ∈ is, ¬ g (f i l) ∧ g (f i u) := by
  induction is generalizing p with
  | nil => exact (neg (mono u p h pos)).elim
  | cons i is ih =>
    rw [chain,Bool.and_eq_true] at h
    by_cases k : g (f i u)
    · exact ⟨i,List.mem_cons_self,fun m => neg (mono _ _ h.1 m),k⟩
    obtain ⟨j,a,b⟩ := ih _ h.2 k
    exact ⟨j,List.mem_cons_of_mem _ a,b⟩

theorem twoChoices (g : Point → Prop) (mono : ∀ x y, lt x y = true → g x → g y)
    (neg : ¬ g l) (pos : g u) :
    ∃ i ∈ first, ∃ j ∈ second, i ≠ j ∧
      (¬ g (f i l) ∧ g (f i u)) ∧ (¬ g (f j l) ∧ g (f j u)) := by
  obtain ⟨i,h,a⟩ := along g mono _ _ firstChain neg pos
  obtain ⟨j,k,b⟩ := along g mono _ _ secondChain neg pos
  have d : ∀ x ∈ first, ∀ y ∈ second, x ≠ y := by decide +kernel
  exact ⟨i,h,j,k,d _ h _ k,a,b⟩
-- With b=100 for the corners, d,A,B,C,E below are multiplied by 100.
def coeff (j : Nat) (z : Point) : Int × Int × Int × Int × Int :=
  let (a,d,c) := block j z
  let (l,m,n) := block j (1,0,0)
  let (r,s,t) := block j (0,0,1)
  (d,Int.ofNat (d*l)-Int.ofNat (a*m),Int.ofNat (d*r)-Int.ofNat (a*s),
    Int.ofNat (d*n)-Int.ofNat (c*m),Int.ofNat (d*t)-Int.ofNat (c*s))

def cone (j : Nat) (z : Point) : Bool :=
  let (_,a,b,c,e) := coeff j z
  decide (0 < e ∧ 0 < -c ∧ -10*c < 3*e ∧
    0 < 10*e-3*b ∧ 0 < 3*a-10*c ∧ 10*(3*a-10*c) < 3*(10*e-3*b) ∧ 0 < a*e-b*c)

def lipschitz (j : Nat) (z w : Point) : Bool :=
  let (_,a,b,c,e) := coeff j z
  let (d,_,g,_,h) := coeff j w
  let m := min (10*h) (10*h-3*g)
  decide (10000*(a.natAbs+b.natAbs) < 94*(d*d).toNat ∧
    10000*(c.natAbs+e.natAbs) < 94*(d*d).toNat ∧
    10000*(a*e-b*c) < 62*m*m)

def rangeW (z : Point) : Bool :=
  let (a,b,c) := W z
  decide (481*4*(a+b+c) < 1000*(a+2*b+3*c) ∧
    1000*(a+2*b+3*c) < 487*4*(a+b+c))

theorem coordinates : box.all rangeW = true := by decide +kernel
theorem coneCorners : indices.all (fun j => box.all (cone j)) = true := by decide +kernel
theorem twoRates : indices.all (fun j => box.all (fun z => box.all (lipschitz j z))) = true := by
  decide +kernel
end Block17
#print axioms Block17.firstChain
#print axioms Block17.secondChain
#print axioms Block17.distinct
#print axioms Block17.indexCheck
#print axioms Block17.vertices
#print axioms Block17.outside
#print axioms Block17.witnesses
#print axioms Block17.columns
#print axioms Block17.along
#print axioms Block17.twoChoices
#print axioms Block17.coordinates
#print axioms Block17.coneCorners
#print axioms Block17.twoRates
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``Block17.firstChain, ``Block17.secondChain, ``Block17.distinct, ``Block17.indexCheck, ``Block17.vertices, ``Block17.outside, ``Block17.witnesses, ``Block17.columns, ``Block17.along, ``Block17.twoChoices, ``Block17.coordinates, ``Block17.coneCorners, ``Block17.twoRates]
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
