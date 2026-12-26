import KUOS.Architecture.QiC60PhaseUniversalV7_136

/-! Two free matchings suffice to close a sixty-tick optimal schedule.
Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7137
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

-- Four possible matchings across a directed original edge. Offset zero crosses
-- immediately. The other offsets exchange radii one and two.
def SelectedV7137Match (a : Fin 4) (t : F₅) : F₅ :=
  match t.val with
  | 0 => 0
  | 1 => if a.val < 2 then 2 else 3
  | 2 => if a.val % 2 = 0 then 1 else 4
  | 3 => if a.val % 2 = 0 then 4 else 1
  | _ => if a.val < 2 then 3 else 2

local notation "M₀" => SelectedV7137Match

def SelectedV7137Flip : Dart → Dart
  | .first e => .second e
  | .second e => .first e

def SelectedV7137Port (x : Dart) : F₅ :=
  ⟨SelectedV7135Index x % 5,Nat.mod_lt _ (by decide)⟩

def SelectedV7137At (x : Dart) (t : F₅) : Dart :=
  Pnt x.endpoint (↑(SelectedV7137Port x + t).val)

def SelectedV7137Side (x : Dart) (i : F₅) : Edge :=
  .around ⟨x.endpoint,match (SelectedV7137Port x + i).val with
    | 0 => .s0 | 1 => .s1 | 2 => .s2 | 3 => .s3 | _ => .s4⟩

def SelectedV7137In (x : Dart) (t : F₅) : List Edge :=
  let e := SelectedV7137Side x
  match t.val with
  | 0 => []
  | 1 => [e 0]
  | 2 => [e 1,e 0]
  | 3 => [e 3,e 4]
  | _ => [e 4]

def SelectedV7137Route (x : Dart) (a : Fin 4) (t : F₅) : List Edge :=
  let edge := match x with
    | .first e | .second e => Edge.cross e
  SelectedV7137In x t ++ edge :: (SelectedV7137In (SelectedV7137Flip x) (M₀ a t)).reverse

local notation "At₀" => SelectedV7137At
local notation "Rev₀" => SelectedV7137Flip
local notation "Port₀" => SelectedV7137Port
local notation "Route₀" => SelectedV7137Route

set_option maxHeartbeats 400000000 in
theorem selectedV7137Roads :
    (∀ x t, (At₀ x t).endpoint = x.endpoint) ∧
    (∀ x t u, At₀ x t = At₀ x u → t = u) ∧
    (∀ x y : Dart, x.endpoint = y.endpoint → Port₀ x = Port₀ y → x = y) ∧
    (∀ x, Rev₀ (Rev₀ x) = x) ∧
    (∀ a t u, M₀ a t = M₀ a u → t = u) ∧
    ∀ x a t, SelectedV7135Walk (Route₀ x a t) (At₀ x t) = some (At₀ (Rev₀ x) (M₀ a t)) ∧
      (Route₀ x a t).length = (if t = 0 then 1 else 4) := by
  refine ⟨by decide +kernel,by decide +kernel,by decide +kernel,by decide +kernel,
    by decide +kernel,by decide +kernel⟩

theorem selectedV7137Turn (x y : Dart) (h : (Rev₀ x).endpoint = y.endpoint)
    (z : F₅) : At₀ (Rev₀ x) z = At₀ y (z + (Port₀ (Rev₀ x) - Port₀ y)) := by
  unfold SelectedV7137At
  rw [h,show Port₀ y + (z + (Port₀ (Rev₀ x) - Port₀ y)) = Port₀ (Rev₀ x) + z by abel]

-- The orbit is computed in local coordinates at the first outgoing port.
def SelectedV7137Orbit (g : F₅ → F₅) (i : F₅) : F₅ :=
  match i.val with
  | 0 => 0
  | 1 => g 0
  | 2 => g (g 0)
  | 3 => g (g (g 0))
  | _ => g (g (g (g 0)))

local notation "O₀" => SelectedV7137Orbit

def SelectedV7137Full (g : F₅ → F₅) :=
  (∀ i j, O₀ g i = O₀ g j → i = j) ∧ ∀ i, g (O₀ g i) = O₀ g (i+1)

def SelectedV7137Table (a b c d e : F₅) (i : F₅) : F₅ :=
  match i.val with
  | 0 => a | 1 => b | 2 => c | 3 => d | _ => e

def SelectedV7137Close (f : F₅ → F₅) (k : F₅) (u v : Fin 4) (t : F₅) :=
  f (M₀ v (M₀ u t + k))

set_option synthInstance.maxSize 2048 in
set_option maxHeartbeats 800000000 in
theorem selectedV7137Two (f : F₅ → F₅) (inj : Function.Injective f)
    (k : F₅) (nz : k ≠ 0) :
    ∃ u v, SelectedV7137Full (SelectedV7137Close f k u v) := by
  have check : ∀ a b c d e : F₅,
      (a ≠ b ∧ a ≠ c ∧ a ≠ d ∧ a ≠ e ∧ b ≠ c ∧ b ≠ d ∧ b ≠ e ∧
      c ≠ d ∧ c ≠ e ∧ d ≠ e) → ∀ j : F₅, j ≠ 0 →
      ∃ u v, SelectedV7137Full (SelectedV7137Close (SelectedV7137Table a b c d e) j u v) := by
    unfold SelectedV7137Full
    intro a
    fin_cases a <;> decide +kernel
  have h : f = SelectedV7137Table (f 0) (f 1) (f 2) (f 3) (f 4) := by
    funext i
    fin_cases i <;> rfl
  rw [h]
  exact check (f 0) (f 1) (f 2) (f 3) (f 4) ⟨(inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),
    (inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide)),
    (inj.ne (by decide)),(inj.ne (by decide)),(inj.ne (by decide))⟩ k nz

def SelectedV7137Mod (n : ℕ) : B₀ := ⟨n%12,Nat.mod_lt _ (by decide)⟩
local notation "Mod₀" => SelectedV7137Mod

def SelectedV7137Scan (δ : B₀ → F₅) (a : B₀ → Fin 4) : ℕ → F₅ → F₅
  | 0,t => t
  | n+1,t => M₀ (a (Mod₀ n)) (SelectedV7137Scan δ a n t) + δ (Mod₀ n)

local notation "Scan₀" => SelectedV7137Scan

theorem selectedV7137Inject (δ : B₀ → F₅) (a : B₀ → Fin 4) (n : ℕ) :
    Function.Injective (Scan₀ δ a n) := by
  induction n with
  | zero => exact fun _ _ h => h
  | succ n ih =>
    intro x y h
    rw [SelectedV7137Scan,SelectedV7137Scan] at h
    exact ih (selectedV7137Roads.2.2.2.2.1 _ _ _ (add_right_cancel h))

theorem selectedV7137Complete (δ : B₀ → F₅) (nz : δ 0 ≠ 0) (b : B₀ → Fin 4) :
    ∃ a : B₀ → Fin 4, (∀ j, j ≠ 0 → j ≠ 1 → a j = b j) ∧
      SelectedV7137Full (Scan₀ δ a 12) := by
  let τ := fun j : B₀ => j+2
  let tail := Scan₀ (δ ∘ τ) (b ∘ τ)
  let f := fun x => tail 10 (x + δ 1)
  have inj : Function.Injective f :=
    fun _ _ h => add_right_cancel (selectedV7137Inject (δ ∘ τ) (b ∘ τ) 10 h)
  obtain ⟨u,v,ok⟩ := selectedV7137Two f inj _ nz
  let a := fun j : B₀ => if j = 0 then u else if j = 1 then v else b j
  have keep (j : B₀) (p : j ≠ 0) (q : j ≠ 1) : a j = b j := by simp [a,p,q]
  refine ⟨a,keep,?_⟩
  have step (n : ℕ) (hn : n ≤ 10) (x : F₅) :
      Scan₀ δ a (n+2) x = tail n (M₀ v (M₀ u x + δ 0) + δ 1) := by
    induction n with
    | zero => rfl
    | succ n ih =>
      have h : Mod₀ (n+2) = τ (Mod₀ n) := by
        have q : ∀ i : Fin 10, Mod₀ (i.val+2) = Mod₀ i.val + 2 := by decide
        exact q ⟨n,by omega⟩
      have ne : Mod₀ (n+2) ≠ 0 ∧ Mod₀ (n+2) ≠ 1 := by
        have q : ∀ i : Fin 10, Mod₀ (i.val+2) ≠ 0 ∧ Mod₀ (i.val+2) ≠ 1 := by decide
        exact q ⟨n,by omega⟩
      rw [show n.succ+2 = (n+2)+1 by omega,SelectedV7137Scan,ih (by omega),keep _ ne.1 ne.2,h]
      rfl
  have e : Scan₀ δ a 12 = SelectedV7137Close f (δ 0) u v := funext (step 10 le_rfl)
  rw [e]
  exact ok

def SelectedV7137Lap (i : D₆₀) : F₅ := ⟨i.val / 12,by omega⟩

local notation "Lap₀" => SelectedV7137Lap

theorem selectedV7137Schedule (δ : B₀ → F₅) (a : B₀ → Fin 4)
    (full : SelectedV7137Full (Scan₀ δ a 12)) :
    ∃ t : D₆₀ → F₅, Function.Bijective (fun i => (B₁₂ i,t i)) ∧
      ∀ i, t (i+1) = M₀ (a (B₁₂ i)) (t i) + δ (B₁₂ i) := by
  let o := O₀ (Scan₀ δ a 12)
  let t := fun i => Scan₀ δ a (B₁₂ i).val (o (Lap₀ i))
  refine ⟨t,(Fintype.bijective_iff_injective_and_card _).mpr ⟨?_,by decide⟩,?_⟩
  · intro i j h
    have p : B₁₂ i = B₁₂ j := congrArg Prod.fst h
    have q : t i = t j := congrArg Prod.snd h
    unfold t at q
    rw [p] at q
    have l := full.1 _ _ (selectedV7137Inject δ a _ q)
    exact (show ∀ x y, B₁₂ x = B₁₂ y → Lap₀ x = Lap₀ y → x = y by decide) i j p l
  · intro i
    have h : ∀ j, ((B₁₂ (j+1)).val = (B₁₂ j).val+1 ∧ Lap₀ (j+1) = Lap₀ j) ∨
        (B₁₂ (j+1) = 0 ∧ B₁₂ j = 11 ∧ Lap₀ (j+1) = Lap₀ j+1) := by decide
    unfold t
    rcases h i with ⟨b,l⟩|⟨b,c,l⟩
    · rw [b,l,SelectedV7137Scan,show Mod₀ (B₁₂ i).val = B₁₂ i from
        (show ∀ j : B₀, Mod₀ j.val = j by decide) _]
    · rw [b,c,l]
      exact (full.2 (Lap₀ i)).symm

-- The input is any injective tour, with an actual crossing for each transition.
def SelectedV7137Tour (p : B₀ ↪ Vertex) :=
  ∀ j, ∃ x : Dart, x.endpoint = p j ∧ (Rev₀ x).endpoint = p (j+1)

theorem selectedV7137All (p : B₀ ↪ Vertex) (tour : SelectedV7137Tour p) :
    ∃ (d : D₆₀ → Dart) (r : D₆₀ → List Edge), Function.Bijective d ∧
      (∀ i, (d i).endpoint = p (B₁₂ i)) ∧
      (∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1))) ∧
      (∀ i, (r i).length = 1 ∨ (r i).length = 4) ∧
      (∑ i, (r i).length) = 204 ∧ (SelectedV7134Hits d).card = 12 := by
  choose x src dst using tour
  let δ := fun j => Port₀ (Rev₀ (x j)) - Port₀ (x (j+1))
  have link (j : B₀) : (Rev₀ (x j)).endpoint = (x (j+1)).endpoint :=
    (dst j).trans (src _).symm
  have nz : δ 0 ≠ 0 := by
    intro bad
    have h := selectedV7137Roads.2.2.1 _ _ (link 0) (sub_eq_zero.mp bad)
    have e := congrArg (fun y => (Rev₀ y).endpoint) h
    change (Rev₀ (Rev₀ (x 0))).endpoint = (Rev₀ (x (0+1))).endpoint at e
    rw [selectedV7137Roads.2.2.2.1,src,dst] at e
    exact (show (0 : B₀) ≠ 0+1+1 by decide) (p.injective e)
  obtain ⟨a,_,full⟩ := selectedV7137Complete δ nz (fun _ => 0)
  obtain ⟨t,bij,step⟩ := selectedV7137Schedule δ a full
  let d := fun i => At₀ (x (B₁₂ i)) (t i)
  let r := fun i => Route₀ (x (B₁₂ i)) (a (B₁₂ i)) (t i)
  have loc (i) : (d i).endpoint = p (B₁₂ i) :=
    (selectedV7137Roads.1 _ _).trans (src _)
  have bd : Function.Bijective d := by
    refine (Fintype.bijective_iff_injective_and_card _).mpr ⟨?_,by decide⟩
    intro i j e
    have b := congrArg Dart.endpoint e
    rw [loc,loc] at b
    have h := p.injective b
    unfold d at e
    rw [h] at e
    exact bij.1 (Prod.ext h (selectedV7137Roads.2.1 _ _ _ e))
  have run (i) : SelectedV7135Walk (r i) (d i) = some (d (i+1)) := by
    unfold d r
    rw [(selectedV7137Roads.2.2.2.2.2 _ _ _).1,step,(selectedV7132Tick i).2,
      selectedV7137Turn _ _ (link (B₁₂ i))]
  have len (i) : (r i).length = if t i = 0 then 1 else 4 :=
    (selectedV7137Roads.2.2.2.2.2 _ _ _).2
  have cost : (∑ i, (r i).length) = 204 := by
    simp_rw [len]
    exact (Equiv.sum_comp (Equiv.ofBijective _ bij) (fun y => if y.2 = 0 then 1 else (4 : ℕ))).trans
      (by decide +kernel)
  refine ⟨d,r,bd,loc,run,fun i => by rw [len]; split <;> simp,cost,?_⟩
  have count := selectedV7134Bound d p bd.1 loc
  have cover : Finset.univ ⊆ (SelectedV7134Hits d).image B₁₂ := by
    intro j _
    obtain ⟨i,h⟩ := bij.2 (j,0)
    have b : B₁₂ i = j := congrArg Prod.fst h
    have z : t i = 0 := congrArg Prod.snd h
    refine Finset.mem_image.mpr ⟨i,Finset.mem_filter.mpr ⟨Finset.mem_univ _,?_⟩,b⟩
    have l := len i
    rw [if_pos z] at l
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
  exact le_antisymm count h

-- Budgets are upper bounds for total and peak, and a lower bound for adjacency.
def SelectedV7137Feasible (total peak hits : ℕ) :=
  ∃ (p : B₀ ↪ Vertex) (d : D₆₀ → Dart) (r : D₆₀ → List Edge),
    Function.Bijective d ∧ (∀ i, (d i).endpoint = p (B₁₂ i)) ∧
    SelectedV7136Cyclic d ∧ (∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1))) ∧
    (∑ i, (r i).length) ≤ total ∧ (∀ i, (r i).length ≤ peak) ∧
    hits ≤ (SelectedV7134Hits d).card

set_option maxHeartbeats 400000000 in
theorem selectedV7137Frontier (total peak hits : ℕ) :
    SelectedV7137Feasible total peak hits ↔
      204 ≤ total ∧ 4 ≤ peak ∧ hits ≤ 12 ∧ (hits = 0 ∨ 5 ≤ peak) := by
  constructor
  · rintro ⟨p,d,r,bij,loc,cyc,run,s,m,h⟩
    obtain ⟨a,⟨i,b⟩,c⟩ := selectedV7136Universal d p bij loc r run
    refine ⟨a.trans s,b.trans (m i),h.trans c,?_⟩
    by_cases z : hits = 0
    · exact Or.inl z
    obtain ⟨j,u⟩ := Finset.card_pos.mp (lt_of_lt_of_le (Nat.pos_of_ne_zero z) h)
    exact Or.inr ((selectedV7136Trade d p loc cyc r run j u).trans (m _))
  · rintro ⟨a,b,c,h⟩
    let p : B₀ ↪ Vertex := ⟨SelectedV7132Branch,fun i j => selectedV7132Twelve.2.1 i j⟩
    rcases h with z|k
    · let d := fun i => W₀ (SelectedV7135Balance i)
      have inj : ∀ i j, SelectedV7135Balance i = SelectedV7135Balance j → i = j := by decide +kernel
      have bij : Function.Bijective SelectedV7135Balance :=
        (Fintype.bijective_iff_injective_and_card _).mpr ⟨fun i j => inj i j,rfl⟩
      refine ⟨p,d,SelectedV7135Fast,selectedV7134Sharp.1.comp bij,?_,
        selectedV7136Frames.2,?_,?_,?_,by omega⟩
      · change ∀ i, (W₀ (SelectedV7135Balance i)).endpoint = SelectedV7132Branch (B₁₂ i)
        decide +kernel
      · unfold d
        decide +kernel
      · exact (show (∑ i, (SelectedV7135Fast i).length) = 204 by decide +kernel).trans_le a
      · exact fun i => ((show ∀ j, (SelectedV7135Fast j).length ≤ 4 by decide +kernel) i).trans b
    · exact ⟨p,W₀,SelectedV7135Road,selectedV7134Sharp.1,selectedV7134Sharp.2.1,
        selectedV7136Frames.1,fun i => (selectedV7135Roads i).1,selectedV7135Total.1.trans_le a,
        fun i => ((show ∀ j, (SelectedV7135Road j).length ≤ 5 by decide +kernel) i).trans k,
        c.trans_eq selectedV7134Sharp.2.2.symm⟩

-- The same penalty also occurs in the opposite time direction.
theorem selectedV7137Mirror (d : D₆₀ → Dart) (cyc : SelectedV7136Cyclic d) (i : D₆₀) :
    ∃ v k, d i = Pnt v k ∧ (d (i+36) = Pnt v (k+2) ∨ d (i+36) = Pnt v (k-2)) := by
  obtain ⟨v,k,h,e⟩ := cyc (i+36)
  rw [show i+36+24 = i from (show ∀ j : D₆₀, j+36+24 = j by decide) _] at e
  rcases e with a|a
  · exact ⟨v,k+2,a,Or.inr (by rw [add_sub_cancel_right,h])⟩
  · exact ⟨v,k-2,a,Or.inl (by rw [sub_add_cancel,h])⟩

theorem selectedV7137Reverse (d : D₆₀ → Dart) (p : Fin 12 ↪ Vertex)
    (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) (cyc : SelectedV7136Cyclic d)
    (r : D₆₀ → List Edge) (run : ∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1)))
    (i : D₆₀) (hit : i ∈ SelectedV7134Hits d) : 5 ≤ (r (i+36)).length := by
  have ne (j : D₆₀) : (d j).endpoint ≠ (d (j+1)).endpoint := by
    rw [loc,loc,(selectedV7132Tick j).2]
    exact p.injective.ne ((show ∀ a : Fin 12, a ≠ a+1 by decide) _)
  have same (j : D₆₀) : (d (j+36)).endpoint = (d j).endpoint := by
    rw [loc,loc,(show ∀ a : D₆₀, B₁₂ (a+36) = B₁₂ a by decide)]
  have f := (Finset.mem_filter.mp hit).2
  have g : SelectedV7133Adj (d (i+1)) (d i) := by
    obtain ⟨t,h⟩ := f
    exact ⟨t,h.symm⟩
  obtain ⟨v,k,a,z⟩ := selectedV7137Mirror d cyc i
  obtain ⟨w,l,b,t⟩ := selectedV7137Mirror d cyc (i+1)
  have h := selectedV7136Local _ _ (ne (i+36)) _ (run (i+36))
  rw [show i+36+1 = i+1+36 by ac_rfl,same (i+1),same i,
    selectedV7136Opposite _ _ (ne i) f v k a _ z,
    selectedV7136Opposite _ _ (Ne.symm (ne i)) g w l b _ t] at h
  exact h


theorem selectedV7137Long (d : D₆₀ → Dart) (p : B₀ ↪ Vertex) (bij : Function.Bijective d)
    (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) (cyc : SelectedV7136Cyclic d)
    (r : D₆₀ → List Edge) (run : ∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1))) :
    2 * (SelectedV7134Hits d).card ≤
      (Finset.univ.filter (fun i => 5 ≤ (r i).length)).card := by
  let s := SelectedV7134Hits d
  let f := fun z : D₆₀ × Bool => if z.2 then z.1+24 else z.1+36
  let t := s ×ˢ (Finset.univ : Finset Bool)
  have inj : Set.InjOn f (↑t : Set (D₆₀ × Bool)) := by
    rintro ⟨i,a⟩ hi ⟨j,b⟩ hj e
    have h : B₁₂ i = B₁₂ j := by
      have q : ∀ z : D₆₀ × Bool, B₁₂ (f z) = B₁₂ z.1 := by unfold f; decide
      exact (q (i,a)).symm.trans ((congrArg B₁₂ e).trans (q (j,b)))
    have tip (u) (hu : u ∈ s) : SelectedV7134Other (d u) = p (B₁₂ u+1) := by
      have ne : (d u).endpoint ≠ (d (u+1)).endpoint := by
        rw [loc,loc,(selectedV7132Tick u).2]
        exact p.injective.ne ((show ∀ z : B₀, z ≠ z+1 by decide) _)
      rw [((selectedV7134Cross _ _ ne).mp (Finset.mem_filter.mp hu).2).1,loc,(selectedV7132Tick u).2]
    have eq : d i = d j := by
      apply (show ∀ x y : Dart, x.endpoint = y.endpoint →
        SelectedV7134Other x = SelectedV7134Other y → x = y by decide)
      · rw [loc,loc,h]
      · rw [tip i (Finset.mem_product.mp hi).1,tip j (Finset.mem_product.mp hj).1,h]
    obtain rfl := bij.1 eq
    exact Prod.ext rfl ((show ∀ u a b, f (u,a) = f (u,b) → a = b by unfold f; decide) i a b e)
  have sub : t.image f ⊆ Finset.univ.filter (fun i => 5 ≤ (r i).length) := by
    intro u h
    obtain ⟨⟨i,a⟩,m,rfl⟩ := Finset.mem_image.mp h
    have k := (Finset.mem_product.mp m).1
    refine Finset.mem_filter.mpr ⟨Finset.mem_univ _,?_⟩
    cases a
    · exact selectedV7137Reverse d p loc cyc r run i k
    · exact selectedV7136Trade d p loc cyc r run i k
  have h := Finset.card_le_card sub
  rw [Finset.card_image_iff.mpr inj] at h
  change (s ×ˢ (Finset.univ : Finset Bool)).card ≤ _ at h
  rw [Finset.card_product,Finset.card_univ,Fintype.card_bool,Nat.mul_comm] at h
  exact h

section Clocks
local notation "Q₀" => SelectedV7132State
variable {n f : ℕ} (c : Q₀ → Fin n → H₆)

theorem selectedV7137Clocks (safe : SelectedV7134Safe f c)
    (r : ℕ → Fin n → H₆) (σ : ℕ → Equiv.Perm (Fin n)) (x : Q₀) (N T : ℕ)
    (fault : ∀ m ≥ N, SelectedV7134Close f (c x ∘ (σ m).symm) (r m))
    (s : ℕ → Fin n → H₆) (grant : ℕ → Fin n → Prop) [∀ m i, Decidable (grant m i)]
    (fair : ∀ i, ∃ m, N ≤ m ∧ m < N+T ∧ grant m (σ m i))
    (run : ∀ m ≥ N, ∀ i, s (m+1) (σ (m+1) i) =
      if grant m (σ m i) then SelectedV7135Write f c (r m ∘ σ m) i (s m (σ m i))
      else s m (σ m i)) :
    ∃ k, SelectedV7135Time (60*k) = 204*k ∧ T ≤ 204*k ∧
      (∀ j, T ≤ 204*j → k ≤ j) ∧
      ∀ m ≥ N + SelectedV7135Time (60*k), s m = c x ∘ (σ m).symm := by
  let k := (T+203)/204
  have bound : T ≤ 204*k := by unfold k; omega
  refine ⟨k,(selectedV7136Sync k).1,bound,?_,?_⟩
  · intro j h
    unfold k
    omega
  · intro m hm
    rw [(selectedV7136Sync k).1] at hm
    exact selectedV7136Repair c safe r σ x N T fault s grant fair run m (by omega)
end Clocks

section Demand
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
  (i : SelectedV7133Fork G)

-- A specified policy counts only live observations. Equal scores allow either decision.
def SelectedV7137Score (h : List (Bool × Bool)) (b : Bool) :=
  (h.filter (fun q => q.1 && (q.2 == b))).length

theorem selectedV7137Demand (h : List (Bool × Bool)) :
    ∃ (b : Bool) (S : Set ℕ), Maximal (SelectedV7134Fits i 4) S ∧
      (if b then 1 else 0) ∈ S ∧
      (∀ a, SelectedV7137Score h a ≤ SelectedV7137Score h b) ∧
      ((∃ n ∈ S, SelectedV7133Test G [false] (i,n) ≠ SelectedV7133Test G [true] (i,n)) ↔
        b = false) := by
  obtain ⟨b,hb⟩ : ∃ b : Bool, ∀ a, SelectedV7137Score h a ≤ SelectedV7137Score h b := by
    rcases le_total (SelectedV7137Score h false) (SelectedV7137Score h true) with a|a
    · exact ⟨true,fun x => by cases x; exact a; exact le_rfl⟩
    · exact ⟨false,fun x => by cases x; exact le_rfl; exact a⟩
  obtain ⟨S,m,k,u⟩ := selectedV7136Select i b
  exact ⟨b,S,m,k,hb,((selectedV7135Choice i).2.2 S m.1).symm.trans u⟩
end Demand

#print axioms SelectedV7137Match
#print axioms SelectedV7137Flip
#print axioms SelectedV7137Port
#print axioms SelectedV7137At
#print axioms SelectedV7137Side
#print axioms SelectedV7137In
#print axioms SelectedV7137Route
#print axioms selectedV7137Roads
#print axioms selectedV7137Turn
#print axioms SelectedV7137Orbit
#print axioms SelectedV7137Full
#print axioms SelectedV7137Table
#print axioms SelectedV7137Close
#print axioms selectedV7137Two
#print axioms SelectedV7137Mod
#print axioms SelectedV7137Scan
#print axioms selectedV7137Inject
#print axioms selectedV7137Complete
#print axioms SelectedV7137Lap
#print axioms selectedV7137Schedule
#print axioms SelectedV7137Tour
#print axioms selectedV7137All
#print axioms SelectedV7137Feasible
#print axioms selectedV7137Frontier
#print axioms selectedV7137Mirror
#print axioms selectedV7137Reverse
#print axioms selectedV7137Long
#print axioms selectedV7137Clocks
#print axioms SelectedV7137Score
#print axioms selectedV7137Demand

end
end KUOS.Architecture.QiC60SharedEdgeV7137
