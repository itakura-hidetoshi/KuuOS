import KUOS.Architecture.QiC60PhaseOrbitV7_133

/-! Finite probes, incidence enumeration, robust memory and split detection. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7134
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





-- A directed edge is degree * vertex + cyclic port. Six bits per reverse port.
def SelectedV7134Flip (table i : ℕ) := (table >>> (6*i)) % 64
def SelectedV7134Ico : ℕ := 1307704431574875137070263886029457933019925995812223032478353880178870087299710554966509183586082238026019461
def SelectedV7134Dual : ℕ := 1606520875521227204088682638452630276282350445100761616944444991581660137788897505596272337489027456424240197
def SelectedV7134V (i : ℕ) : Vertex :=
  match i with
  | 0 => .north
  | 1 => .upper 0
  | 2 => .upper 1
  | 3 => .upper 2
  | 4 => .upper 3
  | 5 => .upper 4
  | 6 => .lower 0
  | 7 => .lower 1
  | 8 => .lower 2
  | 9 => .lower 3
  | 10 => .lower 4
  | _ => .south
def SelectedV7134T (i : ℕ) : Triangle :=
  match i with
  | 0 => .top 0
  | 1 => .top 4
  | 2 => .top 1
  | 3 => .top 2
  | 4 => .top 3
  | 5 => .beltUpper 0
  | 6 => .beltUpper 4
  | 7 => .beltLower 4
  | 8 => .beltUpper 1
  | 9 => .beltLower 0
  | 10 => .beltUpper 2
  | 11 => .beltLower 1
  | 12 => .beltUpper 3
  | 13 => .beltLower 2
  | 14 => .beltLower 3
  | 15 => .bottom 0
  | 16 => .bottom 4
  | 17 => .bottom 1
  | 18 => .bottom 2
  | _ => .bottom 3

theorem selectedV7134Tables :
    (∀ i : Fin 60, let j := SelectedV7134Flip SelectedV7134Ico i.val
                   j < 60 ∧ SelectedV7134Flip SelectedV7134Ico j = i.val ∧
                   ∃ e : OrigEdge, let x := SelectedV7134V (i.val/5)
                                   let y := SelectedV7134V (j/5)
                                   endpoints e = (x,y) ∨ endpoints e = (y,x)) ∧
    (∀ i : Fin 60, let j := SelectedV7134Flip SelectedV7134Dual i.val
                   j < 60 ∧ SelectedV7134Flip SelectedV7134Dual j = i.val ∧
                   ∃ k, SelectedV7132Peer (SelectedV7134T (i.val/3)) k = SelectedV7134T (j/3)) := by
  decide

-- Compare every rotation, its mirror, the reversed word and its mirror.
def SelectedV7134Min (b cap key : ℕ) : ℕ → ℕ → Bool
  | 0,_ => true
  | n+1,w => decide (key ≤ w) && decide (key ≤ cap-1-w) &&
      SelectedV7134Min b cap key n (w / b + w % b * (cap / b))

-- Depth-first enumeration, rooted at directed edge 0. Turn digits exclude backtracking.
-- Low 16 bits count rooted words. High bits count dihedral and mirror minima.
def SelectedV7134DFS (d table cap : ℕ) : ℕ → ℕ → ℕ → ℕ → ℕ → ℕ → ℕ
  | 0,i,_,w,r,_ =>
    if i = 0 then
      if SelectedV7134Min (d-1) cap w (60/d) w && SelectedV7134Min (d-1) cap w (60/d) r
      then 65537 else 1
    else 0
  | n+1,i,seen,w,r,p =>
    let mask := 1 <<< (i/d)
    if seen &&& mask = 0 then
      let j := SelectedV7134Flip table i
      let go := fun k => SelectedV7134DFS d table cap n
        (j/d*d + (j%d+1+k)%d) (seen ||| mask) (w*(d-1)+k) (r+p*k) (p*(d-1))
      go 0 + go 1 + (if d = 5 then go 2 + go 3 else 0)
    else 0

set_option maxHeartbeats 800000000 in
theorem selectedV7134Seventeen :
    SelectedV7134DFS 5 SelectedV7134Ico (4^12) 12 0 0 0 0 1 = 17*65536+512 := by
  decide +kernel

set_option maxHeartbeats 800000000 in
theorem selectedV7134One :
    SelectedV7134DFS 3 SelectedV7134Dual (2^20) 20 0 0 0 0 1 = 65536+20 := by
  decide +kernel


section Clock
local notation "B₁₂" => SelectedV7132BranchIndex
local notation "Adj₀" => SelectedV7133Adj

def SelectedV7134Other : Dart → Vertex
  | .first e => (endpoints e).2
  | .second e => (endpoints e).1

theorem selectedV7134Cross (a b : Dart) (e : a.endpoint ≠ b.endpoint) :
    Adj₀ a b ↔ SelectedV7134Other a = b.endpoint ∧ SelectedV7134Other b = a.endpoint := by
  have same : ∀ t : AroundEdge, (edgeEndpoints (.around t)).1.endpoint =
      (edgeEndpoints (.around t)).2.endpoint := by decide
  have unique : ∀ x y : Dart, x.endpoint = y.endpoint →
      SelectedV7134Other x = SelectedV7134Other y → x = y := by decide
  constructor
  · rintro ⟨f,h|h⟩
    · have u := congrArg Prod.fst h
      have v := congrArg Prod.snd h
      change (edgeEndpoints f).1 = a at u
      change (edgeEndpoints f).2 = b at v
      subst a b
      cases f with
      | cross _ => exact ⟨rfl,rfl⟩
      | around t => exact False.elim (e (same t))
    · have u := congrArg Prod.fst h
      have v := congrArg Prod.snd h
      change (edgeEndpoints f).1 = b at u
      change (edgeEndpoints f).2 = a at v
      subst a b
      cases f with
      | cross _ => exact ⟨rfl,rfl⟩
      | around t => exact False.elim (e (same t).symm)
  · rintro ⟨h,k⟩
    cases a with
    | first f =>
      have z : Dart.second f = b := unique _ _ h k.symm
      exact ⟨.cross f,Or.inl (by rw [← z]; rfl)⟩
    | second f =>
      have z : Dart.first f = b := unique _ _ h k.symm
      exact ⟨.cross f,Or.inr (by rw [← z]; rfl)⟩

def SelectedV7134Hits (d : Fin 60 → Dart) :=
  Finset.univ.filter (fun i => Adj₀ (d i) (d (i+1)))

theorem selectedV7134Bound (d : Fin 60 → Dart) (p : Fin 12 ↪ Vertex)
    (inj : Function.Injective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) :
    (SelectedV7134Hits d).card ≤ 12 := by
  have next (i : Fin 60) : (d (i+1)).endpoint = p (B₁₂ i + 1) := by
    rw [loc,(selectedV7132Tick i).2]
  have tip (i : Fin 60) (hi : i ∈ SelectedV7134Hits d) :
      SelectedV7134Other (d i) = p (B₁₂ i + 1) := by
    have h : (d i).endpoint ≠ (d (i+1)).endpoint := by
      rw [loc,next]
      exact p.injective.ne ((show ∀ a : Fin 12, a ≠ a+1 by decide) _)
    exact ((selectedV7134Cross _ _ h).mp (Finset.mem_filter.mp hi).2).1.trans (next i)
  have unique : ∀ x y : Dart, x.endpoint = y.endpoint →
      SelectedV7134Other x = SelectedV7134Other y → x = y := by decide
  have h : Set.InjOn B₁₂ (↑(SelectedV7134Hits d) : Set (Fin 60)) := by
    intro i hi j hj eq
    apply inj
    apply unique
    · rw [loc,loc,eq]
    · rw [tip i hi,tip j hj,eq]
  rw [← Finset.card_image_iff.mpr h]
  exact (Finset.card_le_univ _).trans (by rw [Fintype.card_fin])

theorem selectedV7134NoGo (d : Fin 60 → Dart) (p : Fin 12 ↪ Vertex)
    (inj : Function.Injective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i)) :
    ¬ ∀ i, Adj₀ (d i) (d (i+1)) := by
  intro all
  have h := selectedV7134Bound d p inj loc
  have e : SelectedV7134Hits d = Finset.univ := by
    ext i
    simp only [SelectedV7134Hits,Finset.mem_filter,all,and_true]
  rw [e,Finset.card_univ,Fintype.card_fin] at h
  omega

def SelectedV7134Optimal (i : Fin 60) : Dart :=
  let j := B₁₂ i
  let shift : P₅ := match j.val with
    | 0 | 1 | 2 | 4 | 6 | 11 => 1
    | 3 | 5 | 10 => 4
    | 7 | 9 => 2
    | _ => 0
  let x := (SelectedV7132Ten i).1
  selectedV7123Pent (SelectedV7132Branch j) (shift + if j = 10 then -x else x)

theorem selectedV7134Sharp :
    Function.Bijective SelectedV7134Optimal ∧
    (∀ i, (SelectedV7134Optimal i).endpoint = SelectedV7132Branch (B₁₂ i)) ∧
    (SelectedV7134Hits SelectedV7134Optimal).card = 12 := by
  have h : ∀ i j, SelectedV7134Optimal i = SelectedV7134Optimal j → i = j := by decide
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr
    ⟨fun i j => h i j,by decide⟩,by decide,?_⟩
  let s : Finset (Fin 60) := {6,8,10,13,15,40,43,45,48,50,53,59}
  have k : ∀ i, Adj₀ (SelectedV7134Optimal i) (SelectedV7134Optimal (i+1)) ↔ i ∈ s := by
    unfold s
    decide
  have e : SelectedV7134Hits SelectedV7134Optimal = s := by
    ext i
    simp only [SelectedV7134Hits,Finset.mem_filter,Finset.mem_univ,true_and,k]
  rw [e]
  unfold s
  decide
end Clock

#print axioms SelectedV7134Flip
#print axioms SelectedV7134Ico
#print axioms SelectedV7134Dual
#print axioms SelectedV7134V
#print axioms SelectedV7134T
#print axioms selectedV7134Tables
#print axioms SelectedV7134Min
#print axioms SelectedV7134DFS
#print axioms selectedV7134Seventeen
#print axioms selectedV7134One
#print axioms SelectedV7134Other
#print axioms selectedV7134Cross
#print axioms SelectedV7134Hits
#print axioms selectedV7134Bound
#print axioms selectedV7134NoGo
#print axioms SelectedV7134Optimal
#print axioms selectedV7134Sharp

end
end KUOS.Architecture.QiC60SharedEdgeV7134
