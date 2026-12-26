import KUOS.Architecture.QiC60PhaseFrontierV7_137
import KUOS.Architecture.DependentOriginationEtaV155

/-! Repair of the return permutation and tourwise cyclic budgets. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7138
open KUOS.Architecture.QiC60SharedEdgeV7137
open KUOS.Architecture.QiC60SharedEdgeV7136
open KUOS.Architecture.QiC60SharedEdgeV7135
open KUOS.Architecture.QiC60SharedEdgeV7134
open KUOS.Architecture.QiC60SharedEdgeV7133
open KUOS.Architecture.QiC60SharedEdgeV7132
open KUOS.Architecture.QiC60SharedEdgeV7131
open KUOS.Architecture.QiC60SharedEdgeV7130
open KUOS.Architecture.QiC60SharedEdgeV7129
open KUOS.Architecture.QiC60SharedEdgeV7128
open KUOS.Architecture.QiC60SharedEdgeV7127
open KUOS.Architecture.QiC60SharedEdgeV7126
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.QiC60SharedEdgeV7125
open KUOS.Architecture.QiC60SharedEdgeV7124
open KUOS.Architecture.QiC60SharedEdgeV7123
open KUOS.Architecture.QiC60SharedEdgeV7118
open KUOS.Architecture.C60PoleExchange
open KUOS.Architecture.C60PolarDoubleCover
open KUOS.Architecture.C60PolarSemidirect
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.QiC60SharedEdgeV7117
open KUOS.Architecture.QiC60SharedEdgeV7116
open KUOS.Architecture.QiC60SharedEdgeV7115
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV7114
open KUOS.Architecture.QiC60SharedEdgeV7113
open KUOS.Architecture.QiC60SharedEdgeV7112
open KUOS.Architecture.QiC60SharedEdgeV7110
open KUOS.Architecture.QiC60SharedEdgeV7109
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV676
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV666
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV672
open KUOS.Architecture.QiC60SharedEdgeV673
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV675
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 16000000
noncomputable section

local notation "P₅" => ZMod 5
local notation "H₆" => ZMod 6

local notation "M₈" => Option P₅







local notation "D₆₀" => Fin 60
local notation "B₁₂" => SelectedV7132BranchIndex
local notation "W₀" => SelectedV7134Optimal
local notation "Pnt" => selectedV7123Pent


local notation "F₅" => Fin 5
local notation "B₀" => Fin 12


local notation "M₀" => SelectedV7137Match
local notation "At₀" => SelectedV7137At
local notation "Rev₀" => SelectedV7137Flip
local notation "Port₀" => SelectedV7137Port
local notation "Lap₀" => SelectedV7137Lap
local notation "Mod₀" => SelectedV7137Mod
local notation "Scan₀" => SelectedV7137Scan

-- Three possible invariant blocks in a one-site repair.
def SelectedV7138Block (f : F₅ → F₅) :=
  f 0 = 0 ∨ ((f 2 = 1 ∨ f 2 = 4) ∧ (f 3 = 1 ∨ f 3 = 4)) ∨
    ((f 1 = 2 ∨ f 1 = 3) ∧ (f 4 = 2 ∨ f 4 = 3))

set_option synthInstance.maxSize 2048 in
set_option maxHeartbeats 800000000 in
theorem selectedV7138One (f : F₅ → F₅) (inj : Function.Injective f) :
    (∃ u, SelectedV7137Full (fun t => f (M₀ u t))) ↔ ¬ SelectedV7138Block f := by
  have check : ∀ a b c d e : F₅,
      (a ≠ b ∧ a ≠ c ∧ a ≠ d ∧ a ≠ e ∧ b ≠ c ∧ b ≠ d ∧ b ≠ e ∧
      c ≠ d ∧ c ≠ e ∧ d ≠ e) →
      ((∃ u, SelectedV7137Full (fun t => SelectedV7137Table a b c d e (M₀ u t))) ↔
        ¬ SelectedV7138Block (SelectedV7137Table a b c d e)) := by
    unfold SelectedV7137Full SelectedV7138Block
    intro a
    fin_cases a <;> decide +kernel
  have h : f = SelectedV7137Table (f 0) (f 1) (f 2) (f 3) (f 4) := by
    funext i
    fin_cases i <;> rfl
  rw [h]
  exact check (f 0) (f 1) (f 2) (f 3) (f 4) ⟨(inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),
    (inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),
    (inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide))⟩


def SelectedV7138Dart (i : B₀) : Dart :=
  let e := SelectedV7132Spine i
  if (endpoints e).1 = SelectedV7132Branch i then .first e else .second e

def SelectedV7138Turn (x : B₀ → Dart) (i : B₀) :=
  Port₀ (Rev₀ (x i)) - Port₀ (x (i+1))

def SelectedV7138Fixed (j : B₀) : Fin 4 :=
  match j.val with
  | 0 | 2 => 3
  | 1 | 3 | 7 | 8 => 1
  | 4 | 6 | 10 | 11 => 2
  | _ => 0

local notation "δ₀" => SelectedV7138Turn SelectedV7138Dart

set_option maxHeartbeats 400000000 in
theorem selectedV7138Minimum :
    (∀ i, (SelectedV7138Dart i).endpoint = SelectedV7132Branch i ∧
      (Rev₀ (SelectedV7138Dart i)).endpoint = SelectedV7132Branch (i+1)) ∧
    (∀ t, Scan₀ δ₀ SelectedV7138Fixed 12 t = t) ∧
    (∀ j : B₀, ∀ u : Fin 4,
      ¬ SelectedV7137Full (Scan₀ δ₀ (fun i => if i = j then u else SelectedV7138Fixed i) 12)) ∧
    ∃ a : B₀ → Fin 4, (∀ j, j ≠ 0 → j ≠ 1 → a j = SelectedV7138Fixed j) ∧
      SelectedV7137Full (Scan₀ δ₀ a 12) := by
  refine ⟨by decide +kernel,by decide +kernel,?_,
    selectedV7137Complete δ₀ (by decide +kernel) SelectedV7138Fixed⟩
  unfold SelectedV7137Full
  decide +kernel

theorem selectedV7138Nonzero (p : B₀ ↪ Vertex) (x : B₀ → Dart)
    (src : ∀ i, (x i).endpoint = p i) (dst : ∀ i, (Rev₀ (x i)).endpoint = p (i+1))
    (j : B₀) : SelectedV7138Turn x j ≠ 0 := by
  intro bad
  have link := (dst j).trans (src (j+1)).symm
  have h := selectedV7137Roads.2.2.1 _ _ link (sub_eq_zero.mp bad)
  have e := congrArg (fun y => (Rev₀ y).endpoint) h
  change (Rev₀ (Rev₀ (x j))).endpoint = (Rev₀ (x (j+1))).endpoint at e
  rw [selectedV7137Roads.2.2.2.1,src,dst] at e
  exact (show ∀ i : B₀, i ≠ i+1+1 by decide) j (p.injective e)

-- Rebase at any live adjacent pair. All other entries agree in the original indexing.
theorem selectedV7138Repair (δ : B₀ → F₅) (nz : ∀ i, δ i ≠ 0)
    (b : B₀ → Fin 4) (live : B₀ → Prop) (pair : ∃ j, live j ∧ live (j+1)) :
    ∃ (j : B₀) (a : B₀ → Fin 4), live j ∧ live (j+1) ∧
      (∀ i, i ≠ j → i ≠ j+1 → a i = b i) ∧
      (∀ i, ¬ live i → a i = b i) ∧
      ∃ t : D₆₀ → F₅, Function.Bijective (fun i => (B₁₂ i,t i)) ∧
        ∀ i, t (i+1) = M₀ (a (j+B₁₂ i)) (t i) + δ (j+B₁₂ i) := by
  obtain ⟨j,h,k⟩ := pair
  obtain ⟨c,keep,full⟩ := selectedV7137Complete (fun i => δ (j+i))
    (nz _) (fun i => b (j+i))
  let a := fun i => c (i-j)
  have fix (i : B₀) (u : i ≠ j) (v : i ≠ j+1) : a i = b i := by
    have q : i-j ≠ 1 := fun e => v (by rw [← e]; abel)
    unfold a
    rw [keep _ (sub_ne_zero.mpr u) q,show j+(i-j) = i by abel]
  refine ⟨j,a,h,k,fix,fun i no => fix i (fun e => no (e.symm ▸ h)) (fun e => no (e.symm ▸ k)),?_⟩
  obtain ⟨t,bij,step⟩ := selectedV7137Schedule _ _ full
  refine ⟨t,bij,fun i => ?_⟩
  unfold a
  rw [add_sub_cancel_left]
  exact step i

-- Four signs suffice to correct any residue mod five.
def SelectedV7138Sign (b : Bool) (t : F₅) := if b then -t else t
local notation "S₀" => SelectedV7138Sign

set_option maxHeartbeats 200000000 in
theorem selectedV7138Four :
    ∀ a b c d : F₅, a ≠ 0 → b ≠ 0 → c ≠ 0 → d ≠ 0 → ∀ t : F₅,
      ∃ i j k l, S₀ i a + S₀ j b + S₀ k c + S₀ l d = t := by decide +kernel

def SelectedV7138Acc (f : B₀ → F₅) : ℕ → F₅
  | 0 => 0
  | n+1 => SelectedV7138Acc f n + f (Mod₀ n)

local notation "Acc₀" => SelectedV7138Acc

theorem selectedV7138Signs (o v : B₀ → F₅) (nz : ∀ i, v i ≠ 0) :
    ∃ s : B₀ → Bool, Acc₀ (fun i => o i + S₀ (s i) (v i)) 12 = 1 := by
  let q := Acc₀ (fun i => o i + v i) 8
  obtain ⟨a,b,c,d,e⟩ := selectedV7138Four _ _ _ _ (nz 8) (nz 9) (nz 10) (nz 11)
    (1 - (q + o 8 + o 9 + o 10 + o 11))
  let s := fun i : B₀ => match i.val with
    | 8 => a | 9 => b | 10 => c | 11 => d | _ => false
  refine ⟨s,?_⟩
  change q + (o 8 + S₀ a (v 8)) + (o 9 + S₀ b (v 9)) +
      (o 10 + S₀ c (v 10)) + (o 11 + S₀ d (v 11)) = 1
  calc
    _ = q + o 8 + o 9 + o 10 + o 11 +
        (S₀ a (v 8) + S₀ b (v 9) + S₀ c (v 10) + S₀ d (v 11)) := by abel
    _ = 1 := by rw [e]; abel

def SelectedV7138Jump (hit : Bool) (b : Bool) (δ : F₅) :=
  (if hit then 0 else δ) + S₀ b (if hit then δ else 2)

def SelectedV7138Coord (hit b : Bool) (t : F₅) := S₀ (hit && b) t

def SelectedV7138Exit (hit b : Bool) (δ t : F₅) :=
  SelectedV7138Coord hit b (t + SelectedV7138Jump hit b δ) - δ

def SelectedV7138Path (x : Dart) (u v : F₅) :=
  let e := match x with
    | .first a | .second a => Edge.cross a
  SelectedV7137In x u ++ e :: (SelectedV7137In (Rev₀ x) v).reverse

local notation "Jump₀" => SelectedV7138Jump
local notation "Coord₀" => SelectedV7138Coord
local notation "Exit₀" => SelectedV7138Exit
local notation "Path₀" => SelectedV7138Path

def SelectedV7138Rad (t : F₅) := min t.val (5-t.val)

def SelectedV7138Cost (hit a b : Bool) (δ t : F₅) :=
  SelectedV7138Rad (Coord₀ hit a t) + 1 + SelectedV7138Rad (Exit₀ hit b δ t)

set_option maxHeartbeats 400000000 in
theorem selectedV7138Local :
    (∀ x u v, SelectedV7135Walk (Path₀ x u v) (At₀ x u) = some (At₀ (Rev₀ x) v) ∧
      (Path₀ x u v).length = SelectedV7138Rad u + 1 + SelectedV7138Rad v) ∧
    (∀ h a b δ, (∑ t, SelectedV7138Cost h a b δ t) = 17) ∧
    (∀ h a b δ t, SelectedV7138Cost h a b δ t ≤ if h then 5 else 4) ∧
    (∀ a b δ, SelectedV7138Cost true a b δ 0 = 1) ∧
    (∀ h a t u, Coord₀ h a t = Coord₀ h a u → t = u) ∧
    ∀ x h a t, let k : P₅ := ↑(Port₀ x + Coord₀ h a t).val
               At₀ x (Coord₀ h a (t+2)) = Pnt x.endpoint (k+2) ∨
               At₀ x (Coord₀ h a (t+2)) = Pnt x.endpoint (k-2) := by
  refine ⟨by decide +kernel,by decide +kernel,by decide +kernel,by decide +kernel,
    by decide +kernel,by decide +kernel⟩

theorem selectedV7138Phase (f : B₀ → F₅) (close : Acc₀ f 12 = 1) :
    ∃ t : D₆₀ → F₅, Function.Bijective (fun i => (B₁₂ i,t i)) ∧
      (∀ i, t (i+1) = t i + f (B₁₂ i)) ∧ ∀ i, t (i+24) = t i + 2 := by
  let t := fun i => Acc₀ f (B₁₂ i).val + Lap₀ i
  refine ⟨t,(Fintype.bijective_iff_injective_and_card _).mpr ⟨?_,by decide⟩,?_,?_⟩
  · intro i j h
    have p : B₁₂ i = B₁₂ j := congrArg Prod.fst h
    have q : t i = t j := congrArg Prod.snd h
    unfold t at q
    rw [p] at q
    exact (show ∀ x y, B₁₂ x = B₁₂ y → Lap₀ x = Lap₀ y → x = y by decide) i j p
      (add_left_cancel q)
  · intro i
    have h : ∀ j, ((B₁₂ (j+1)).val = (B₁₂ j).val+1 ∧ Lap₀ (j+1) = Lap₀ j) ∨
        (B₁₂ (j+1) = 0 ∧ B₁₂ j = 11 ∧ Lap₀ (j+1) = Lap₀ j+1) := by decide
    unfold t
    rcases h i with ⟨b,l⟩|⟨b,c,l⟩
    · rw [b,l,SelectedV7138Acc,show Mod₀ (B₁₂ i).val = B₁₂ i from
        (show ∀ j : B₀, Mod₀ j.val = j by decide) _]
      abel
    · rw [b,c,l]
      change 0 + (Lap₀ i + 1) = Acc₀ f 11 + Lap₀ i + f 11
      change Acc₀ f 11 + f 11 = 1 at close
      rw [← close]
      abel
  · intro i
    have h : ∀ j : D₆₀, B₁₂ (j+24) = B₁₂ j ∧ Lap₀ (j+24) = Lap₀ j+2 := by decide
    unfold t
    rw [(h i).1,(h i).2,add_assoc]

def SelectedV7138Budget (p : B₀ ↪ Vertex) (total peak hits : ℕ) :=
  ∃ (d : D₆₀ → Dart) (r : D₆₀ → List Edge),
    Function.Bijective d ∧ (∀ i, (d i).endpoint = p (B₁₂ i)) ∧
    SelectedV7136Cyclic d ∧ (∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1))) ∧
    (∑ i, (r i).length) ≤ total ∧ (∀ i, (r i).length ≤ peak) ∧
    hits ≤ (SelectedV7134Hits d).card

theorem selectedV7138Build (p : B₀ ↪ Vertex) (tour : SelectedV7137Tour p) (hit : Bool) :
    SelectedV7138Budget p 204 (if hit then 5 else 4) (if hit then 12 else 0) := by
  choose x src dst using tour
  let δ := SelectedV7138Turn x
  let o := fun i => if hit then (0 : F₅) else δ i
  let v := fun i => if hit then δ i else (2 : F₅)
  have nz (i) : v i ≠ 0 := by
    unfold v
    split
    · exact selectedV7138Nonzero p x src dst i
    · decide
  obtain ⟨s,h⟩ := selectedV7138Signs o v nz
  obtain ⟨t,bij,step,twice⟩ := selectedV7138Phase (fun j => Jump₀ hit (s j) (δ j)) h
  let a := fun j : B₀ => s (j-1)
  let d := fun i => At₀ (x (B₁₂ i)) (Coord₀ hit (a (B₁₂ i)) (t i))
  let r := fun i => Path₀ (x (B₁₂ i)) (Coord₀ hit (a (B₁₂ i)) (t i))
    (Exit₀ hit (s (B₁₂ i)) (δ (B₁₂ i)) (t i))
  have loc (i) : (d i).endpoint = p (B₁₂ i) :=
    (selectedV7137Roads.1 _ _).trans (src _)
  have bd : Function.Bijective d := by
    refine (Fintype.bijective_iff_injective_and_card _).mpr ⟨?_,by decide⟩
    intro i j e
    have b := congrArg Dart.endpoint e
    rw [loc,loc] at b
    have q := p.injective b
    unfold d at e
    rw [q] at e
    exact bij.1 (Prod.ext q (selectedV7138Local.2.2.2.2.1 _ _ _ _
      (selectedV7137Roads.2.1 _ _ _ e)))
  have cyc : SelectedV7136Cyclic d := by
    intro i
    unfold d
    rw [twice,(show ∀ j : D₆₀, B₁₂ (j+24) = B₁₂ j by decide)]
    exact ⟨(x (B₁₂ i)).endpoint,↑(Port₀ (x (B₁₂ i)) + Coord₀ hit (a (B₁₂ i)) (t i)).val,
      rfl,selectedV7138Local.2.2.2.2.2 _ _ _ _⟩
  have run (i) : SelectedV7135Walk (r i) (d i) = some (d (i+1)) := by
    have link := (dst (B₁₂ i)).trans (src (B₁₂ i+1)).symm
    have q (j : B₀) : a (j+1) = s j := by unfold a; rw [add_sub_cancel_right]
    unfold d r
    rw [(selectedV7138Local.1 _ _ _).1,step,(selectedV7132Tick i).2,q,
      selectedV7137Turn _ _ link]
    change some (At₀ (x (B₁₂ i+1)) (Exit₀ hit (s (B₁₂ i)) (δ (B₁₂ i)) (t i) + δ (B₁₂ i))) = _
    rw [SelectedV7138Exit,sub_add_cancel]
  let cost := fun z : B₀ × F₅ => SelectedV7138Cost hit (a z.1) (s z.1) (δ z.1) z.2
  have len (i) : (r i).length = cost (B₁₂ i,t i) := (selectedV7138Local.1 _ _ _).2
  have total : (∑ i, (r i).length) = 204 := by
    simp_rw [len]
    refine (Equiv.sum_comp (Equiv.ofBijective _ bij) cost).trans ?_
    rw [Fintype.sum_prod_type]
    have row (j : B₀) : (∑ z, cost (j,z)) = 17 := selectedV7138Local.2.1 _ _ _ _
    simp_rw [row]
    simp
  refine ⟨d,r,bd,loc,cyc,run,total.le,fun i => (len i).trans_le
    (selectedV7138Local.2.2.1 _ _ _ _ _),?_⟩
  by_cases yes : hit = true
  · rw [if_pos yes]
    have cover : Finset.univ ⊆ (SelectedV7134Hits d).image B₁₂ := by
      intro j _
      obtain ⟨i,h⟩ := bij.2 (j,0)
      have b : B₁₂ i = j := congrArg Prod.fst h
      have z : t i = 0 := congrArg Prod.snd h
      refine Finset.mem_image.mpr ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,?_⟩,b⟩
      have l := len i
      rw [z] at l
      have one : cost (B₁₂ i,0) = 1 := by
        change SelectedV7138Cost hit (a (B₁₂ i)) (s (B₁₂ i)) (δ (B₁₂ i)) 0 = 1
        rw [yes]
        exact selectedV7138Local.2.2.2.1 _ _ _
      rw [one] at l
      have w := run i
      obtain ⟨e,he⟩ := List.length_eq_one_iff.mp l
      rw [he] at w
      refine ⟨e,?_⟩
      simp only [SelectedV7135Walk] at w
      split at w
      · rename_i a
        exact Or.inl (Prod.ext a.symm (Option.some.inj w))
      · split at w
        · rename_i a
          exact Or.inr (Prod.ext (Option.some.inj w) a.symm)
        · cases w
    have h := (Finset.card_le_card cover).trans Finset.card_image_le
    rw [Finset.card_univ,Fintype.card_fin] at h
    exact h
  · rw [if_neg yes]
    exact Nat.zero_le _

theorem selectedV7138Frontier (p : B₀ ↪ Vertex) (tour : SelectedV7137Tour p)
    (T P H : ℕ) : SelectedV7138Budget p T P H ↔
      204 ≤ T ∧ 4 ≤ P ∧ H ≤ 12 ∧ (H = 0 ∨ 5 ≤ P) := by
  constructor
  · rintro ⟨d,r,h⟩
    exact (selectedV7137Frontier T P H).mp ⟨p,d,r,h⟩
  · rintro ⟨a,b,c,h⟩
    rcases h with z|k
    · obtain ⟨d,r,e,l,f,g,u,v,_⟩ := selectedV7138Build p tour false
      exact ⟨d,r,e,l,f,g,u.trans a,fun i => (v i).trans b,by rw [z]; exact Nat.zero_le _⟩
    · obtain ⟨d,r,e,l,f,g,u,v,w⟩ := selectedV7138Build p tour true
      exact ⟨d,r,e,l,f,g,u.trans a,fun i => (v i).trans k,c.trans w⟩

section Memory
open KUOS.Architecture.DependentOriginationEtaV155
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type} [Fintype I] (live : I → Set ℕ)

def SelectedV7138Support (n : ℕ) : Finset I := by
  classical
  exact Finset.univ.filter (fun j => n ∈ live j)

theorem selectedV7138Loss (f : ℕ) :
    (∀ S : Finset I, S.card ≤ f →
      ∃ dec, Function.LeftInverse dec (jointReads i (fun k : {j // j ∉ S} => live k.val))) ↔
      ∀ n, f < (SelectedV7138Support live n).card := by
  classical
  constructor
  · intro h n
    by_contra bad
    obtain ⟨j,out,m⟩ := (survivingReads i live (fun j => j ∉ SelectedV7138Support live n)).mp
      (h _ (Nat.le_of_not_lt bad)) n
    exact out (Finset.mem_filter.mpr ⟨Finset.mem_univ _,m⟩)
  · intro h S hs
    apply (survivingReads i live (fun j => j ∉ S)).mpr
    intro n
    by_contra bad
    have sub : SelectedV7138Support live n ⊆ S := by
      intro j hj
      by_contra out
      exact bad ⟨j,out,(Finset.mem_filter.mp hj).2⟩
    exact (Nat.not_lt_of_ge ((Finset.card_le_card sub).trans hs)) (h n)

theorem selectedV7138Recover (f : ℕ) (redundant : ∀ n, f < (SelectedV7138Support live n).card)
    (S : Finset I) (hs : S.card ≤ f) {T : Type} (q : List Bool → T) (r : T → Dart → List Bool)
    (glue : ∀ y, SelectedV7135Glue (r y))
    (read : ∀ w j, j ∉ S → ∀ n ∈ live j, ∃ a,
      SelectedV7133Test G (r (q w) a) (i,n) = SelectedV7133Test G w (i,n))
    (b : Dart) : Function.LeftInverse (fun y => r y b) q := by
  obtain ⟨dec,h⟩ := (selectedV7138Loss i live f).mpr redundant S hs
  intro w
  apply h.injective
  funext j n
  obtain ⟨a,e⟩ := read w j.val j.property n.val n.property
  rw [selectedV7135Global (glue (q w)) a b] at e
  exact e
end Memory

#print axioms SelectedV7138Block
#print axioms selectedV7138One
#print axioms SelectedV7138Dart
#print axioms SelectedV7138Turn
#print axioms SelectedV7138Fixed
#print axioms selectedV7138Minimum
#print axioms selectedV7138Nonzero
#print axioms selectedV7138Repair
#print axioms SelectedV7138Sign
#print axioms selectedV7138Four
#print axioms SelectedV7138Acc
#print axioms selectedV7138Signs
#print axioms SelectedV7138Jump
#print axioms SelectedV7138Coord
#print axioms SelectedV7138Exit
#print axioms SelectedV7138Path
#print axioms SelectedV7138Rad
#print axioms SelectedV7138Cost
#print axioms selectedV7138Local
#print axioms selectedV7138Phase
#print axioms SelectedV7138Budget
#print axioms selectedV7138Build
#print axioms selectedV7138Frontier
#print axioms SelectedV7138Support
#print axioms selectedV7138Loss
#print axioms selectedV7138Recover

end
end KUOS.Architecture.QiC60SharedEdgeV7138
