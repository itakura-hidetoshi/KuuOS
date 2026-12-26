import KUOS.Architecture.QiC60PhaseCapacityV7_134

/-! Exact error budgets, orbit comparison and physical clocks. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7135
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






section Packing
local notation "Q₀" => SelectedV7132State

def SelectedV7135Bucket (v : Q₀ → H₆) (a : H₆) :=
  ∑ x : Q₀, if v x = a then 1 else (0 : ℕ)

theorem selectedV7135Pairs (v : Q₀ → H₆) :
    29 ≤ ∑ x : Q₀, ∑ y : Q₀, if v x = v y then 1 else (0 : ℕ) := by
  let b := SelectedV7135Bucket v
  have total : ∑ a, b a = 13 := by
    unfold b SelectedV7135Bucket
    rw [Finset.sum_comm]
    simp [selectedV7132Size.1]
  have pairs : (∑ x : Q₀, ∑ y : Q₀, if v x = v y then 1 else (0 : ℕ)) =
      ∑ a, b a * b a := by
    have one (a : H₆) : b a * b a = ∑ x : Q₀, if v x = a then b a else 0 := by
      conv => lhs; lhs; unfold b SelectedV7135Bucket
      simp only [Finset.sum_mul,ite_mul,one_mul,zero_mul]
    simp_rw [one]
    rw [Finset.sum_comm (s := (Finset.univ : Finset H₆))]
    apply Finset.sum_congr rfl
    intro x _
    rw [Finset.sum_ite_eq (Finset.univ : Finset H₆) (v x) b,if_pos (Finset.mem_univ _)]
    apply Finset.sum_congr rfl
    intro y _
    by_cases E : v x = v y
    · rw [E]
    · rw [if_neg E,if_neg (Ne.symm E)]
  rw [pairs]
  have bound (m : ℕ) : 5*m ≤ m*m+6 := by
    by_cases h : m ≤ 4
    · interval_cases m <;> decide
    · exact (Nat.mul_le_mul_right m (by omega : 5 ≤ m)).trans (Nat.le_add_right _ _)
  have h := Finset.sum_le_sum (s := Finset.univ) (fun a _ => bound (b a))
  rw [← Finset.mul_sum,total,Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,
    show Fintype.card H₆ = 6 by decide] at h
  simp only [smul_eq_mul] at h
  omega

theorem selectedV7135Plotkin {n f : ℕ} (c : Q₀ → Fin n → H₆)
    (safe : SelectedV7134Safe f c) : 156*(2*f+1) ≤ 140*n := by
  let a := fun (x y : Q₀) (i : Fin n) => if c x i = c y i then 1 else (0 : ℕ)
  let d := 2*f+1
  have bound (x y : Q₀) : (∑ i, a x y i) + d ≤ n + (if x = y then d else 0) := by
    by_cases h : x = y
    · subst y
      simp [a]
    rw [if_neg h,add_zero]
    let S := Finset.univ.filter (fun i => c x i ≠ c y i)
    have hs : 2*f < S.card := by
      by_contra k
      apply h
      apply (selectedV7134Distance c).mp safe S (by omega) x y
      intro i hi
      simpa [S] using hi
    have e : (∑ i, a x y i) + S.card = n := by
      have count : (∑ i : Fin n, if c x i ≠ c y i then 1 else (0 : ℕ)) = S.card := by
        rw [Finset.sum_boole,Nat.cast_id]
      rw [← count,← Finset.sum_add_distrib]
      unfold a
      calc
        _ = ∑ _i : Fin n, (1 : ℕ) := Finset.sum_congr rfl (fun i _ => by
          by_cases h' : c x i = c y i <;> simp [h'])
        _ = n := by simp
    unfold d
    omega
  have each (x : Q₀) : (∑ y, ∑ i, a x y i) + 13*d ≤ 13*n + d := by
    have t := Finset.sum_le_sum (s := Finset.univ) (fun y _ => bound x y)
    simpa only [Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,
      selectedV7132Size.1,smul_eq_mul,Finset.sum_ite_eq,Finset.mem_univ,↓reduceIte] using t
  have h := Finset.sum_le_sum (s := Finset.univ) (fun x _ => each x)
  simp only [Finset.sum_add_distrib,Finset.sum_const,Finset.card_univ,
    selectedV7132Size.1,smul_eq_mul] at h
  have t : n*29 ≤ ∑ x, ∑ y, ∑ i, a x y i := by
    have l := Finset.sum_le_sum (s := Finset.univ) (fun (i : Fin n) _ =>
      selectedV7135Pairs (fun x => c x i))
    rw [Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul,Finset.sum_comm] at l
    exact l.trans_eq (Finset.sum_congr rfl (fun _ _ => Finset.sum_comm))
  unfold d at h
  omega

-- Decimal digits are hexagon symbols. Use the last n columns of a certified array.
def SelectedV7135Row (short : Bool) (x : Fin 13) : ℕ :=
  match x.val with
  | 0 => if short then 1151130 else 341111442404010525
  | 1 => if short then 50250414 else 5150043312510213410
  | 2 => if short then 40544203 else 1433201131440324012
  | 3 => if short then 12331543 else 2415420554501541005
  | 4 => if short then 3004442 else 4003233255303400454
  | 5 => if short then 45205151 else 1500452523254003143
  | 6 => if short then 21310002 else 3312030105115055131
  | 7 => if short then 10022055 else 5024305300221340533
  | 8 => if short then 4425304 else 4250555040045552024
  | 9 => if short then 35013310 else 544544001350431201
  | 10 => if short then 54533031 else 3205102410133134300
  | 11 => if short then 32100225 else 32310224032222240
  | _ => if short then 23442520 else 2121024033022105352

def SelectedV7135Digit (short : Bool) (x : Fin 13) (i : ℕ) : H₆ :=
  ↑((SelectedV7135Row short x / 10^i)%10)

def SelectedV7135Eq (short : Bool) (x y : Fin 13) : ℕ → ℕ
  | 0 => 0
  | n+1 => SelectedV7135Eq short x y n +
      if SelectedV7135Digit short x n = SelectedV7135Digit short y n then 1 else 0

theorem selectedV7135Check :
    ∀ x y : Fin 13, x ≠ y → SelectedV7135Eq true x y 8 ≤ 1 ∧
      SelectedV7135Eq false x y 19 ≤ 2 := by decide +kernel

theorem selectedV7135Sum (b : Bool) (x y : Fin 13) (n : ℕ) :
    SelectedV7135Eq b x y n =
      ∑ i : Fin n, if SelectedV7135Digit b x i.val = SelectedV7135Digit b y i.val
        then 1 else (0 : ℕ) := by
  induction n with
  | zero => simp [SelectedV7135Eq]
  | succ n ih =>
    rw [SelectedV7135Eq,ih,Fin.sum_univ_castSucc]
    rfl

def SelectedV7135Length (f : ℕ) := 2*f + if f ≤ 3 then 2 else 3

theorem selectedV7135Exact (f : ℕ) (lo : 3 ≤ f) (hi : f ≤ 8) :
    (∃ c : Q₀ → Fin (SelectedV7135Length f) → H₆, SelectedV7134Safe f c) ∧
    ∀ n, (∃ c : Q₀ → Fin n → H₆, SelectedV7134Safe f c) → SelectedV7135Length f ≤ n := by
  constructor
  · let n := SelectedV7135Length f
    let b := decide (f = 3)
    let e : Q₀ ≃ Fin 13 := Fintype.equivFinOfCardEq selectedV7132Size.1
    let c := fun x : Q₀ => fun i : Fin n => SelectedV7135Digit b (e x) i.val
    refine ⟨c,(selectedV7134Distance c).mpr ?_⟩
    intro S small x y agree
    by_contra bad
    have h := selectedV7135Check _ _ (e.injective.ne bad)
    have mono : Monotone (SelectedV7135Eq b (e x) (e y)) :=
      monotone_nat_of_le_succ (fun i => by rw [SelectedV7135Eq]; exact Nat.le_add_right _ _)
    have u : SelectedV7135Eq b (e x) (e y) n + 2*f < n := by
      by_cases t : f = 3
      · subst f
        change SelectedV7135Eq true (e x) (e y) 8 + 6 < 8
        omega
      · have z : n = 2*f+3 := by simp [n,SelectedV7135Length,show ¬ f ≤ 3 by omega]
        have a := mono (show n ≤ 19 by omega)
        have k : b = false := by simp [b,t]
        rw [k] at a ⊢
        omega
    rw [selectedV7135Sum,Finset.sum_boole,Nat.cast_id] at u
    have sub : Finset.univ \ S ⊆ Finset.univ.filter
        (fun i : Fin n => SelectedV7135Digit b (e x) i.val = SelectedV7135Digit b (e y) i.val) :=
      fun i m => Finset.mem_filter.mpr ⟨Finset.mem_univ _,agree i (Finset.mem_sdiff.mp m).2⟩
    have l := Finset.card_le_card sub
    have a := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ S)
    rw [Finset.card_univ,Fintype.card_fin] at a
    omega
  · rintro n ⟨c,h⟩
    have a := selectedV7134Lower c h
    have b := selectedV7135Plotkin c h
    unfold SelectedV7135Length
    split <;> omega

theorem selectedV7135Ceiling {n f : ℕ} (hn : n ≤ 20) (hf : 9 ≤ f)
    (c : Q₀ → Fin n → H₆) : ¬ SelectedV7134Safe f c := by
  intro h
  have a := selectedV7135Plotkin c h
  omega
end Packing

section Movement
local notation "D₆₀" => Fin 60
local notation "Clock₀" => SelectedV7134Optimal

def SelectedV7135Index : Dart → ℕ
  | .first (.northSpoke i) => match i.val with
    | 0 => 0 | 1 => 1 | 2 => 2 | 3 => 3 | _ => 4
  | .first (.southSpoke i) => match i.val with
    | 0 => 55 | 1 => 56 | 2 => 57 | 3 => 58 | _ => 59
  | .first (.upperRing i) => match i.val with
    | 0 => 6 | 1 => 11 | 2 => 16 | 3 => 21 | _ => 26
  | .first (.lowerRing i) => match i.val with
    | 0 => 31 | 1 => 36 | 2 => 41 | 3 => 46 | _ => 51
  | .first (.crossAligned i) => match i.val with
    | 0 => 7 | 1 => 12 | 2 => 17 | 3 => 22 | _ => 27
  | .first (.crossShifted i) => match i.val with
    | 0 => 13 | 1 => 18 | 2 => 23 | 3 => 28 | _ => 8
  | .second (.northSpoke i) => match i.val with
    | 0 => 5 | 1 => 10 | 2 => 15 | 3 => 20 | _ => 25
  | .second (.southSpoke i) => match i.val with
    | 0 => 30 | 1 => 35 | 2 => 40 | 3 => 45 | _ => 50
  | .second (.upperRing i) => match i.val with
    | 0 => 14 | 1 => 19 | 2 => 24 | 3 => 29 | _ => 9
  | .second (.lowerRing i) => match i.val with
    | 0 => 39 | 1 => 44 | 2 => 49 | 3 => 54 | _ => 34
  | .second (.crossAligned i) => match i.val with
    | 0 => 33 | 1 => 38 | 2 => 43 | 3 => 48 | _ => 53
  | .second (.crossShifted i) => match i.val with
    | 0 => 32 | 1 => 37 | 2 => 42 | 3 => 47 | _ => 52

def SelectedV7135Road (i : D₆₀) : List Edge :=
  match i.val with
  | 0 => [(.around ⟨.north,.s0⟩),(.cross (.northSpoke 0)),(.around ⟨.upper 0,.s0⟩)]
  | 1 => [(.around ⟨.upper 0,.s1⟩),(.cross (.crossAligned 0)),(.around ⟨.lower 0,.s2⟩)]
  | 2 => [(.around ⟨.lower 0,.s1⟩),(.cross (.lowerRing 0)),(.around ⟨.lower 1,.s4⟩)]
  | 3 => [(.around ⟨.lower 1,.s0⟩),(.cross (.lowerRing 1)),(.around ⟨.lower 2,.s3⟩)]
  | 4 => [(.around ⟨.lower 2,.s2⟩),(.around ⟨.lower 2,.s1⟩),(.cross (.lowerRing 2)),(.around ⟨.lower 3,.s4⟩),(.around ⟨.lower 3,.s0⟩)]
  | 5 => [(.cross (.lowerRing 3)),(.around ⟨.lower 4,.s4⟩),(.cross (.southSpoke 4))]
  | 6 => [(.cross (.southSpoke 4))]
  | 7 => [(.around ⟨.lower 4,.s4⟩),(.cross (.lowerRing 3)),(.around ⟨.lower 3,.s1⟩),(.cross (.crossShifted 3)),(.around ⟨.upper 4,.s3⟩)]
  | 8 => [(.cross (.upperRing 3))]
  | 9 => [(.around ⟨.upper 3,.s0⟩),(.cross (.northSpoke 3)),(.around ⟨.north,.s2⟩),(.cross (.northSpoke 2)),(.around ⟨.upper 2,.s4⟩)]
  | 10 => [(.cross (.upperRing 1))]
  | 11 => [(.cross (.upperRing 1)),(.around ⟨.upper 2,.s4⟩),(.cross (.northSpoke 2))]
  | 12 => [(.around ⟨.north,.s1⟩),(.around ⟨.north,.s0⟩),(.cross (.northSpoke 0)),(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩)]
  | 13 => [(.cross (.crossAligned 0))]
  | 14 => [(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩),(.cross (.lowerRing 0)),(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩)]
  | 15 => [(.cross (.lowerRing 1))]
  | 16 => [(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩),(.cross (.lowerRing 2)),(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s2⟩)]
  | 17 => [(.around ⟨.lower 3,.s1⟩),(.cross (.lowerRing 3)),(.around ⟨.lower 4,.s4⟩),(.cross (.southSpoke 4)),(.around ⟨.south,.s4⟩)]
  | 18 => [(.around ⟨.south,.s4⟩),(.cross (.southSpoke 4)),(.around ⟨.lower 4,.s0⟩)]
  | 19 => [(.around ⟨.lower 4,.s1⟩),(.around ⟨.lower 4,.s2⟩),(.cross (.crossAligned 4)),(.around ⟨.upper 4,.s1⟩),(.around ⟨.upper 4,.s0⟩)]
  | 20 => [(.around ⟨.upper 4,.s4⟩),(.cross (.upperRing 3)),(.around ⟨.upper 3,.s1⟩)]
  | 21 => [(.around ⟨.upper 3,.s2⟩),(.cross (.crossShifted 2)),(.around ⟨.lower 2,.s2⟩),(.cross (.crossAligned 2)),(.around ⟨.upper 2,.s2⟩)]
  | 22 => [(.around ⟨.upper 2,.s3⟩),(.cross (.upperRing 1)),(.around ⟨.upper 1,.s1⟩)]
  | 23 => [(.around ⟨.upper 1,.s1⟩),(.cross (.upperRing 1)),(.around ⟨.upper 2,.s4⟩),(.cross (.northSpoke 2)),(.around ⟨.north,.s2⟩)]
  | 24 => [(.around ⟨.north,.s3⟩),(.around ⟨.north,.s4⟩),(.cross (.northSpoke 0)),(.around ⟨.upper 0,.s4⟩),(.around ⟨.upper 0,.s3⟩)]
  | 25 => [(.around ⟨.upper 0,.s2⟩),(.cross (.crossAligned 0)),(.around ⟨.lower 0,.s3⟩)]
  | 26 => [(.around ⟨.lower 0,.s4⟩),(.around ⟨.lower 0,.s0⟩),(.cross (.lowerRing 0)),(.around ⟨.lower 1,.s3⟩),(.around ⟨.lower 1,.s2⟩)]
  | 27 => [(.around ⟨.lower 1,.s1⟩),(.cross (.lowerRing 1)),(.around ⟨.lower 2,.s4⟩)]
  | 28 => [(.around ⟨.lower 2,.s0⟩),(.cross (.lowerRing 2)),(.around ⟨.lower 3,.s3⟩)]
  | 29 => [(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s4⟩),(.cross (.southSpoke 3)),(.around ⟨.south,.s2⟩),(.around ⟨.south,.s1⟩)]
  | 30 => [(.around ⟨.south,.s0⟩),(.around ⟨.south,.s4⟩),(.cross (.southSpoke 4)),(.around ⟨.lower 4,.s0⟩),(.around ⟨.lower 4,.s1⟩)]
  | 31 => [(.around ⟨.lower 4,.s2⟩),(.cross (.crossAligned 4)),(.around ⟨.upper 4,.s1⟩)]
  | 32 => [(.around ⟨.upper 4,.s0⟩),(.around ⟨.upper 4,.s4⟩),(.cross (.upperRing 3)),(.around ⟨.upper 3,.s1⟩),(.around ⟨.upper 3,.s2⟩)]
  | 33 => [(.cross (.crossShifted 2)),(.around ⟨.lower 2,.s2⟩),(.cross (.crossAligned 2))]
  | 34 => [(.around ⟨.upper 2,.s2⟩),(.around ⟨.upper 2,.s3⟩),(.cross (.upperRing 1)),(.around ⟨.upper 1,.s1⟩),(.around ⟨.upper 1,.s2⟩)]
  | 35 => [(.around ⟨.upper 1,.s3⟩),(.around ⟨.upper 1,.s4⟩),(.cross (.northSpoke 1)),(.around ⟨.north,.s0⟩),(.around ⟨.north,.s4⟩)]
  | 36 => [(.around ⟨.north,.s4⟩),(.cross (.northSpoke 0)),(.around ⟨.upper 0,.s4⟩)]
  | 37 => [(.around ⟨.upper 0,.s3⟩),(.around ⟨.upper 0,.s2⟩),(.cross (.crossAligned 0)),(.around ⟨.lower 0,.s3⟩),(.around ⟨.lower 0,.s4⟩)]
  | 38 => [(.around ⟨.lower 0,.s0⟩),(.cross (.lowerRing 0)),(.around ⟨.lower 1,.s3⟩)]
  | 39 => [(.around ⟨.lower 1,.s2⟩),(.around ⟨.lower 1,.s1⟩),(.cross (.lowerRing 1)),(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩)]
  | 40 => [(.cross (.lowerRing 2))]
  | 41 => [(.around ⟨.lower 3,.s4⟩),(.cross (.southSpoke 3)),(.around ⟨.south,.s2⟩)]
  | 42 => [(.around ⟨.south,.s2⟩),(.cross (.southSpoke 3)),(.around ⟨.lower 3,.s0⟩),(.cross (.lowerRing 3)),(.around ⟨.lower 4,.s3⟩)]
  | 43 => [(.cross (.crossAligned 4))]
  | 44 => [(.around ⟨.upper 4,.s2⟩),(.around ⟨.upper 4,.s3⟩),(.cross (.upperRing 3)),(.around ⟨.upper 3,.s0⟩),(.around ⟨.upper 3,.s4⟩)]
  | 45 => [(.cross (.upperRing 2))]
  | 46 => [(.around ⟨.upper 2,.s0⟩),(.around ⟨.upper 2,.s4⟩),(.cross (.upperRing 1)),(.around ⟨.upper 1,.s0⟩),(.around ⟨.upper 1,.s4⟩)]
  | 47 => [(.around ⟨.upper 1,.s4⟩),(.cross (.northSpoke 1)),(.around ⟨.north,.s0⟩)]
  | 48 => [(.cross (.northSpoke 0))]
  | 49 => [(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩),(.cross (.crossAligned 0)),(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩)]
  | 50 => [(.cross (.lowerRing 0))]
  | 51 => [(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩),(.cross (.lowerRing 1)),(.around ⟨.lower 2,.s3⟩),(.around ⟨.lower 2,.s2⟩)]
  | 52 => [(.around ⟨.lower 2,.s1⟩),(.cross (.lowerRing 2)),(.around ⟨.lower 3,.s4⟩)]
  | 53 => [(.cross (.southSpoke 3))]
  | 54 => [(.cross (.southSpoke 3)),(.around ⟨.lower 3,.s0⟩),(.cross (.lowerRing 3))]
  | 55 => [(.cross (.lowerRing 3)),(.around ⟨.lower 3,.s1⟩),(.cross (.crossShifted 3))]
  | 56 => [(.around ⟨.upper 4,.s3⟩),(.cross (.upperRing 3)),(.around ⟨.upper 3,.s0⟩)]
  | 57 => [(.cross (.northSpoke 3)),(.around ⟨.north,.s2⟩),(.cross (.northSpoke 2))]
  | 58 => [(.around ⟨.upper 2,.s4⟩),(.cross (.upperRing 1)),(.around ⟨.upper 1,.s0⟩)]
  | _ => [(.cross (.northSpoke 1))]

-- Four-bit potentials per physical vertex. Their Lipschitz bounds certify minimality.
def SelectedV7135Potential (i : D₆₀) (v : Dart) : ℕ :=
  let tab : ℕ := match i.val with
    | 0 => 714070126644873654356546859988471886837786781886279795825952645664949298
    | 1 => 478490749639960625925854744910009826298275031599263416346910490773316933
    | 2 => 352882680577017781899948575336119650181666710962025423391715083691783783
    | 3 => 581157716769266595901003359911510355159630554020855831463486226712384598
    | 4 => 346496094343904073452464951362440569563527649757460226142705964403746678
    | 5 => 7820301188263836481213188085414712408745722599032997694987003362773383
    | 6 => 125609880840807713158026313555400913115226319936472664492815827787479158
    | 7 => 699865493286967420751107199150089796108190344603007825751038937910096963
    | 8 => 699865605619865110682941583468860708586790046168711132115621537253630788
    | 9 => 824041883401339096629004049269477073097960527170863335428601505023013428
    | 10 => 824041771068442241907239242753053961421653749859381649988227102327194403
    | 11 => 1052287937678767178107950053380395537049230940685457852006431278169722898
    | 12 => 596280322326321368580089435329941260577463138258168867816820118464517443
    | 13 => 478490637306949948162758554809655968689705831516200251734729700867925588
    | 14 => 470672484895362923223307582856346416586984571456083240850672943793399143
    | 15 => 463368024345124667550989583971389215205015291185749148512112034114397543
    | 16 => 464285898662349256186897962153061176552784689520253560909820217196303973
    | 17 => 125121456473480686338321548328655303551097609016978155500106525404862583
    | 18 => 243399677703174143101864407294207401732324505515842729324711049955800933
    | 19 => 707225558727206674618001699157952095816583683281549333202530590132347698
    | 20 => 582075815313805901315783625544476962143862556709988396042336592453710933
    | 21 => 706252093095286556682439933627602208092696660005664237794579445482603333
    | 22 => 706251973743391427698509933061848416875478505414105696088337772091626548
    | 23 => 934986782830637476390656801649747504626480282708768903049136080208068898
    | 24 => 478979167041104518824350828651972095841718826886874162928113281927501123
    | 25 => 360700832988390992958972767537447992874676476113710244941040012075890533
    | 26 => 588462288776834730490415291149576654243763873756711946115088133371876438
    | 27 => 345578220026565712449345320562307528242341021793343610279114614400050808
    | 28 => 464286010995246946118732437817078196190849014419035055145674169366431078
    | 29 => 235092876258458826798304311927037963135914424182462414872828299003398008
    | 30 => 361189362722545563518797759369138688026330415244562681303043692903622228
    | 31 => 596768859902219822641689895360685427276590594654448756046565447714354243
    | 32 => 698947296449015037748998208277336524362157665035575586926676622203696213
    | 33 => 698947521087825551206556423152154281927710818855534376581332854534128453
    | 34 => 596280553958519581129241627514681492235273806793938717063732093064139828
    | 35 => 825015363045765629821388399049737837447940508255667700018202907909296673
    | 36 => 596768971359549701648205811435993972255959422047880377438597935401223218
    | 37 => 242911253335847116282159642067461792168195794616975204687448609411008358
    | 38 => 588462281757836456317671978106612596326255362019421733986854035025978693
    | 39 => 463367800144914474532225416145448502309605595898616371195065264266172023
    | 40 => 346496319009705338099010833412681135345098129337973788440484972747708023
    | 41 => 227788415708220571125986313042080761754289944875390400931474419581745033
    | 42 => 361189251265215684608064276075890985823837693645056366141072703091922533
    | 43 => 478979055583660867342497287245624261188115326813951894024054669581698388
    | 44 => 816737093774179624439425592359442754076420383771310322536792156691178308
    | 45 => 816737206107290737363555183082232444478086661311028825830283825682592308
    | 46 => 714070238977984767279879932319101350085864952991248453403329389073285923
    | 47 => 832319935053226635195504627893672999987609510600488399177174655767224848
    | 48 => 714530130734774809195068332486705078635316539603153779642390587702915873
    | 49 => 360701057654406071383803905476543479213926452435790716157736862946391638
    | 50 => 470672477439384211843786669074926138887012313867539222280297938621527638
    | 51 => 581157604463473429729276603872846906712604284692452282260992370249385318
    | 52 => 228706514691360196775651825892454368857047052420020579016302344682235783
    | 53 => 110916934573011434692771730309313394789782478314747818100332934683130008
    | 54 => 243399460959156475240906409138541887182490894041825685967269749889263478
    | 55 => 582075688968408465554055926143253379199403401087000705146766739753878868
    | 56 => 817197090845082505009818944127948410335278729309973076831593174445199923
    | 57 => 934498358026323319752611540146657559654550657199023931288259979569733923
    | 58 => 831401724202988347822511942422470705938725916641309304941134735366894098
    | _ => 949191416188329060899615165498901359379461574722595527398926074670883073
  (tab >>> (4*SelectedV7135Index v))%16

def SelectedV7135Walk : List Edge → Dart → Option Dart
  | [],v => some v
  | e :: l,v =>
    let p := edgeEndpoints e
    if v = p.1 then SelectedV7135Walk l p.2
    else if v = p.2 then SelectedV7135Walk l p.1 else none

set_option maxHeartbeats 400000000 in
theorem selectedV7135Roads : ∀ i, SelectedV7135Walk (SelectedV7135Road i) (Clock₀ i) =
    some (Clock₀ (i+1)) ∧ SelectedV7135Potential i (Clock₀ (i+1)) = 0 ∧
    SelectedV7135Potential i (Clock₀ i) = (SelectedV7135Road i).length := by decide +kernel

set_option maxHeartbeats 400000000 in
theorem selectedV7135Potential : ∀ i e,
    let p := edgeEndpoints e
    SelectedV7135Potential i p.1 ≤ SelectedV7135Potential i p.2 + 1 ∧
    SelectedV7135Potential i p.2 ≤ SelectedV7135Potential i p.1 + 1 := by decide +kernel

theorem selectedV7135Lower (i : D₆₀) (l : List Edge) (u v : Dart)
    (run : SelectedV7135Walk l u = some v) :
    SelectedV7135Potential i u ≤ SelectedV7135Potential i v + l.length := by
  induction l generalizing u with
  | nil =>
    change some u = some v at run
    rw [Option.some.inj run]
    exact Nat.le_add_right _ _
  | cons e l ih =>
    obtain ⟨a,b⟩ := selectedV7135Potential i e
    rw [List.length_cons]
    simp only [SelectedV7135Walk] at run
    split at run
    · rename_i h
      rw [h]
      have z := ih _ run
      omega
    · split at run
      · rename_i h
        rw [h]
        have z := ih _ run
        omega
      · cases run

theorem selectedV7135Shortest (i : D₆₀) :
    IsLeast {n : ℕ | ∃ l, SelectedV7135Walk l (Clock₀ i) = some (Clock₀ (i+1)) ∧
      l.length = n} (SelectedV7135Road i).length := by
  obtain ⟨a,b,c⟩ := selectedV7135Roads i
  refine ⟨⟨_,a,rfl⟩,?_⟩
  rintro _ ⟨l,h,rfl⟩
  have k := selectedV7135Lower i l _ _ h
  rw [b,c,zero_add] at k
  exact k

theorem selectedV7135Total :
    (∑ i, (SelectedV7135Road i).length) = 204 ∧
    ∀ r : D₆₀ → List Edge, (∀ i, SelectedV7135Walk (r i) (Clock₀ i) = some (Clock₀ (i+1))) →
      204 ≤ ∑ i, (r i).length := by
  have e : (∑ i, (SelectedV7135Road i).length) = 204 := by decide +kernel
  refine ⟨e,?_⟩
  intro r h
  rw [← e]
  exact Finset.sum_le_sum fun i _ => (selectedV7135Shortest i).2 ⟨r i,h i,rfl⟩

def SelectedV7135Time (n : ℕ) :=
  (n / 60)*204 + ((List.range (n%60)).map
    (fun i => (SelectedV7135Road ⟨i%60,Nat.mod_lt _ (by decide)⟩).length)).sum

theorem selectedV7135Resync (n : ℕ) :
    (n%10 = 0 ∧ n%12 = 0) ↔
      ∃ k, n = 60*k ∧ SelectedV7135Time n = 204*k := by
  constructor
  · intro h
    have a : n%60 = 0 := by omega
    refine ⟨n/60,by omega,?_⟩
    unfold SelectedV7135Time
    rw [a,Nat.mul_comm (n/60)]
    rfl
  · rintro ⟨k,h,_⟩
    omega

set_option maxHeartbeats 400000000 in
theorem selectedV7135Dual : ∀ i j : D₆₀,
    SelectedV7132BranchIndex i = SelectedV7132BranchIndex j →
    (SelectedV7135Road i).length + (SelectedV7135Road j).length ≤
      2 * SelectedV7135Potential j (Clock₀ i) := by decide +kernel

-- The two lists of charges are each a permutation of the original lengths.
theorem selectedV7135Frames (σ : Equiv.Perm D₆₀)
    (branch : ∀ i, SelectedV7132BranchIndex (σ i) = SelectedV7132BranchIndex i)
    (r : D₆₀ → List Edge)
    (run : ∀ i, SelectedV7135Walk (r i) (Clock₀ (σ i)) = some (Clock₀ (σ (i+1)))) :
    204 ≤ ∑ i, (r i).length := by
  let shift : Equiv.Perm D₆₀ := {
    toFun := fun i => i+1
    invFun := fun i => i-1
    left_inv := fun i => add_sub_cancel_right i 1
    right_inv := fun i => sub_add_cancel i 1 }
  let τ := shift.trans (σ.trans shift.symm)
  have next (i : D₆₀) : τ i + 1 = σ (i+1) := sub_add_cancel (σ (i+1)) (1 : D₆₀)
  have pred : ∀ a b : D₆₀, SelectedV7132BranchIndex (a+1) = SelectedV7132BranchIndex (b+1) →
      SelectedV7132BranchIndex a = SelectedV7132BranchIndex b := by decide +kernel
  have step (i : D₆₀) : (SelectedV7135Road (σ i)).length +
      (SelectedV7135Road (τ i)).length ≤ 2 * (r i).length := by
    have same : SelectedV7132BranchIndex (σ i) = SelectedV7132BranchIndex (τ i) := by
      rw [branch]
      apply pred
      rw [next,branch]
    have a := selectedV7135Dual _ _ same
    have b := selectedV7135Lower (τ i) _ _ _ (run i)
    rw [← next i,(selectedV7135Roads (τ i)).2.1,zero_add] at b
    exact a.trans (Nat.mul_le_mul_left 2 b)
  have t := Finset.sum_le_sum (s := Finset.univ) (fun i _ => step i)
  rw [Finset.sum_add_distrib,← Finset.mul_sum,
    Equiv.sum_comp σ (fun i => (SelectedV7135Road i).length),
    Equiv.sum_comp τ (fun i => (SelectedV7135Road i).length),selectedV7135Total.1] at t
  omega

theorem selectedV7135Tick (n : ℕ) :
    SelectedV7135Time (n+1) = SelectedV7135Time n +
      (SelectedV7135Road ⟨n%60,Nat.mod_lt _ (by decide)⟩).length := by
  let d := fun i : ℕ => (SelectedV7135Road ⟨i%60,Nat.mod_lt _ (by decide)⟩).length
  have val : d (n%60) = (SelectedV7135Road ⟨n%60,Nat.mod_lt _ (by decide)⟩).length := by
    unfold d
    simp
  rw [← val]
  change (n+1)/60*204 + ((List.range ((n+1)%60)).map d).sum =
    n/60*204 + ((List.range (n%60)).map d).sum + d (n%60)
  by_cases h : n%60 = 59
  · have z : ((List.range 59).map d).sum + d 59 = 204 := by unfold d; decide +kernel
    rw [h,show (n+1)%60 = 0 by omega,show (n+1)/60 = n/60+1 by omega,
      add_assoc,z,Nat.add_mul]
    rfl
  · rw [show (n+1)%60 = n%60+1 by omega,show (n+1)/60 = n/60 by omega,
      List.range_succ,List.map_append,List.sum_append,add_assoc]
    simp


-- A second schedule minimizes peak latency while retaining the total optimum.
def SelectedV7135Balance (i : D₆₀) : D₆₀ :=
  ⟨((430116117547483726944701427817614718601981266420387442165671404924639704335186293229276211487661918712177520 : ℕ) >>> (6*i.val)) % 64 % 60,Nat.mod_lt _ (by decide)⟩

def SelectedV7135Fast (i : D₆₀) : List Edge :=
  match i.val with
  | 0 => [(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩)]
  | 1 => [(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩)]
  | 2 => [(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩)]
  | 3 => [(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s3⟩),(.around ⟨.lower 2,.s2⟩)]
  | 4 => [(.around ⟨.lower 2,.s1⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s2⟩)]
  | 5 => [(.around ⟨.lower 3,.s1⟩),(.around ⟨.lower 3,.s0⟩),(.cross (SelectedV7132Spine 5))]
  | 6 => [(.around ⟨.south,.s3⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s0⟩)]
  | 7 => [(.around ⟨.lower 4,.s1⟩),(.around ⟨.lower 4,.s2⟩),(.cross (SelectedV7132Spine 7))]
  | 8 => [(.around ⟨.upper 4,.s2⟩),(.around ⟨.upper 4,.s3⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s1⟩)]
  | 9 => [(.around ⟨.upper 3,.s2⟩),(.around ⟨.upper 3,.s3⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s1⟩)]
  | 10 => [(.around ⟨.upper 2,.s2⟩),(.around ⟨.upper 2,.s3⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s1⟩)]
  | 11 => [(.around ⟨.upper 1,.s1⟩),(.around ⟨.upper 1,.s0⟩),(.cross (SelectedV7132Spine 11))]
  | 12 => [(.around ⟨.north,.s0⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s4⟩),(.around ⟨.upper 0,.s3⟩)]
  | 13 => [(.around ⟨.upper 0,.s2⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s2⟩)]
  | 14 => [(.around ⟨.lower 0,.s1⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s3⟩),(.around ⟨.lower 1,.s2⟩)]
  | 15 => [(.around ⟨.lower 1,.s1⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s3⟩)]
  | 16 => [(.around ⟨.lower 2,.s2⟩),(.around ⟨.lower 2,.s1⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s3⟩)]
  | 17 => [(.around ⟨.lower 3,.s3⟩),(.around ⟨.lower 3,.s4⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s3⟩)]
  | 18 => [(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s0⟩),(.around ⟨.lower 4,.s1⟩)]
  | 19 => [(.around ⟨.lower 4,.s2⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s2⟩)]
  | 20 => [(.around ⟨.upper 4,.s3⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s1⟩),(.around ⟨.upper 3,.s2⟩)]
  | 21 => [(.around ⟨.upper 3,.s3⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s1⟩),(.around ⟨.upper 2,.s2⟩)]
  | 22 => [(.around ⟨.upper 2,.s3⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s1⟩),(.around ⟨.upper 1,.s2⟩)]
  | 23 => [(.around ⟨.upper 1,.s3⟩),(.around ⟨.upper 1,.s4⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s1⟩)]
  | 24 => [(.around ⟨.north,.s1⟩),(.around ⟨.north,.s0⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s4⟩)]
  | 25 => [(.around ⟨.upper 0,.s3⟩),(.around ⟨.upper 0,.s2⟩),(.cross (SelectedV7132Spine 1))]
  | 26 => [(.around ⟨.lower 0,.s2⟩),(.around ⟨.lower 0,.s1⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s3⟩)]
  | 27 => [(.around ⟨.lower 1,.s2⟩),(.around ⟨.lower 1,.s1⟩),(.cross (SelectedV7132Spine 3))]
  | 28 => [(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩),(.cross (SelectedV7132Spine 4))]
  | 29 => [(.around ⟨.lower 3,.s4⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s3⟩),(.around ⟨.south,.s4⟩)]
  | 30 => [(.around ⟨.south,.s4⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s4⟩),(.around ⟨.lower 4,.s3⟩)]
  | 31 => [(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s2⟩),(.around ⟨.upper 4,.s3⟩)]
  | 32 => [(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s0⟩),(.around ⟨.upper 3,.s4⟩)]
  | 33 => [(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s0⟩),(.around ⟨.upper 2,.s4⟩)]
  | 34 => [(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s0⟩),(.around ⟨.upper 1,.s4⟩)]
  | 35 => [(.around ⟨.upper 1,.s4⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s1⟩),(.around ⟨.north,.s2⟩)]
  | 36 => [(.around ⟨.north,.s3⟩),(.around ⟨.north,.s4⟩),(.cross (SelectedV7132Spine 0))]
  | 37 => [(.around ⟨.upper 0,.s0⟩),(.around ⟨.upper 0,.s1⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s3⟩)]
  | 38 => [(.around ⟨.lower 0,.s4⟩),(.around ⟨.lower 0,.s0⟩),(.cross (SelectedV7132Spine 2))]
  | 39 => [(.around ⟨.lower 1,.s4⟩),(.around ⟨.lower 1,.s0⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s4⟩)]
  | 40 => [(.around ⟨.lower 2,.s0⟩),(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s4⟩)]
  | 41 => [(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s2⟩),(.around ⟨.south,.s1⟩)]
  | 42 => [(.around ⟨.south,.s0⟩),(.around ⟨.south,.s4⟩),(.cross (SelectedV7132Spine 6)),(.around ⟨.lower 4,.s4⟩)]
  | 43 => [(.around ⟨.lower 4,.s3⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s1⟩),(.around ⟨.upper 4,.s0⟩)]
  | 44 => [(.around ⟨.upper 4,.s4⟩),(.cross (SelectedV7132Spine 8)),(.around ⟨.upper 3,.s0⟩)]
  | 45 => [(.around ⟨.upper 3,.s4⟩),(.cross (SelectedV7132Spine 9)),(.around ⟨.upper 2,.s0⟩)]
  | 46 => [(.around ⟨.upper 2,.s4⟩),(.cross (SelectedV7132Spine 10)),(.around ⟨.upper 1,.s0⟩)]
  | 47 => [(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s0⟩),(.around ⟨.north,.s4⟩)]
  | 48 => [(.around ⟨.north,.s4⟩),(.cross (SelectedV7132Spine 0)),(.around ⟨.upper 0,.s0⟩)]
  | 49 => [(.around ⟨.upper 0,.s1⟩),(.cross (SelectedV7132Spine 1)),(.around ⟨.lower 0,.s3⟩),(.around ⟨.lower 0,.s4⟩)]
  | 50 => [(.around ⟨.lower 0,.s0⟩),(.cross (SelectedV7132Spine 2)),(.around ⟨.lower 1,.s4⟩)]
  | 51 => [(.around ⟨.lower 1,.s0⟩),(.cross (SelectedV7132Spine 3)),(.around ⟨.lower 2,.s4⟩),(.around ⟨.lower 2,.s0⟩)]
  | 52 => [(.cross (SelectedV7132Spine 4)),(.around ⟨.lower 3,.s4⟩),(.around ⟨.lower 3,.s0⟩)]
  | 53 => [(.around ⟨.lower 3,.s0⟩),(.cross (SelectedV7132Spine 5)),(.around ⟨.south,.s2⟩)]
  | 54 => [(.around ⟨.south,.s2⟩),(.around ⟨.south,.s3⟩),(.cross (SelectedV7132Spine 6))]
  | 55 => [(.around ⟨.lower 4,.s4⟩),(.around ⟨.lower 4,.s3⟩),(.cross (SelectedV7132Spine 7)),(.around ⟨.upper 4,.s1⟩)]
  | 56 => [(.around ⟨.upper 4,.s0⟩),(.around ⟨.upper 4,.s4⟩),(.cross (SelectedV7132Spine 8))]
  | 57 => [(.around ⟨.upper 3,.s0⟩),(.around ⟨.upper 3,.s4⟩),(.cross (SelectedV7132Spine 9))]
  | 58 => [(.around ⟨.upper 2,.s0⟩),(.around ⟨.upper 2,.s4⟩),(.cross (SelectedV7132Spine 10))]
  | _ => [(.around ⟨.upper 1,.s0⟩),(.cross (SelectedV7132Spine 11)),(.around ⟨.north,.s0⟩)]

set_option maxHeartbeats 400000000 in
theorem selectedV7135Latency :
    (∃ σ : Equiv.Perm D₆₀,
      (∀ i, SelectedV7132BranchIndex (σ i) = SelectedV7132BranchIndex i) ∧
      (∀ i, SelectedV7135Walk (SelectedV7135Fast i) (Clock₀ (σ i)) = some (Clock₀ (σ (i+1)))) ∧
      (∀ i, (SelectedV7135Fast i).length = 3 ∨ (SelectedV7135Fast i).length = 4) ∧
      (∑ i, (SelectedV7135Fast i).length) = 204) ∧
    ∀ (σ : Equiv.Perm D₆₀), (∀ i, SelectedV7132BranchIndex (σ i) = SelectedV7132BranchIndex i) →
      ∀ r : D₆₀ → List Edge, (∀ i, SelectedV7135Walk (r i) (Clock₀ (σ i)) = some (Clock₀ (σ (i+1)))) →
      ∃ i, 4 ≤ (r i).length := by
  constructor
  · have h : ∀ i j, SelectedV7135Balance i = SelectedV7135Balance j → i = j := by decide +kernel
    refine ⟨Equiv.ofBijective SelectedV7135Balance
      ((Fintype.bijective_iff_injective_and_card _).mpr ⟨fun i j => h i j,rfl⟩),?_,?_,?_,?_⟩
    · change ∀ i, SelectedV7132BranchIndex (SelectedV7135Balance i) = SelectedV7132BranchIndex i
      decide +kernel
    · change ∀ i, SelectedV7135Walk (SelectedV7135Fast i) (Clock₀ (SelectedV7135Balance i)) =
        some (Clock₀ (SelectedV7135Balance (i+1)))
      decide +kernel
    · decide +kernel
    · decide +kernel
  · intro σ branch r run
    by_contra! bad
    have h := selectedV7135Frames σ branch r run
    have t := Finset.sum_le_sum (s := Finset.univ)
      (fun i => fun _ => (show (r i).length ≤ 3 from Nat.le_of_lt_succ (bad i)))
    rw [Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at t
    omega

end Movement


section Probes
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G)

def SelectedV7135First : List Bool → Fin 4
  | [] => 0
  | false :: _ => 1
  | true :: _ => 2

def SelectedV7135Second : List Bool → Fin 4
  | [] => 0
  | [_] => 1
  | _ :: false :: _ => 2
  | _ :: true :: _ => 3

theorem selectedV7135Probe (w : List Bool) (n : ℕ) :
    SelectedV7133Test G w (i,n) = (w.drop n).head? :=
  selectedV7131Detect _ _ i.property.2.2 _

theorem selectedV7135Seeds : SelectedV7134Fits i 4 {0} ∧ SelectedV7134Fits i 4 {1} := by
  constructor
  · refine ⟨SelectedV7135First,?_⟩
    intro x y h z n hn
    obtain rfl : n = 0 := hn
    rw [selectedV7135Probe,selectedV7135Probe]
    cases x with
    | nil => cases y with
      | nil => rfl
      | cons b _ => cases b <;> cases h
    | cons b _ =>
      cases y with
      | nil => cases b <;> cases h
      | cons a _ => cases b <;> cases a <;> first | rfl | cases h
  · refine ⟨SelectedV7135Second,?_⟩
    intro x y h z n hn
    obtain rfl : n = 1 := hn
    rw [selectedV7135Probe,selectedV7135Probe]
    match x,y with
    | [],[] => rfl
    | [],[_] => cases h
    | [_],[] => cases h
    | [_],[_] => rfl
    | [],_ :: b :: _ => cases b <;> cases h
    | [_],_ :: b :: _ => cases b <;> cases h
    | _ :: b :: _,[] => cases b <;> cases h
    | _ :: b :: _,[_] => cases b <;> cases h
    | _ :: b :: _,_ :: a :: _ => cases a <;> cases b <;> first | rfl | cases h

def SelectedV7135Sample (n : ℕ) (j : Fin 5) : List Bool :=
  match j.val with
  | 0 => []
  | 1 => [false]
  | 2 => [true]
  | 3 => List.replicate n false ++ [true]
  | _ => List.replicate n false ++ [false]

theorem selectedV7135Immediate (S : Set ℕ) (fit : SelectedV7134Fits i 4 S) (zero : 0 ∈ S) :
    S = {0} := by
  have bd := selectedV7134Budget i fit
  obtain ⟨q,run⟩ := fit
  apply Set.Subset.antisymm _ (Set.singleton_subset_iff.mpr zero)
  intro n hn
  change n = 0
  by_contra ne
  have k : n < 4 := bd hn
  have split : ∀ m : Fin 4, m.val ≠ 0 → ∀ a b,
      (SelectedV7135Sample m.val a).head? = (SelectedV7135Sample m.val b).head? →
      ((SelectedV7135Sample m.val a).drop m.val).head? =
        ((SelectedV7135Sample m.val b).drop m.val).head? → a = b := by decide
  have inj : Function.Injective (fun a => q (SelectedV7135Sample n a)) := by
    intro a b e
    have atPos (m : ℕ) (h : m ∈ S) := run _ _ e [] m h
    have u := atPos 0 zero
    have v := atPos n hn
    simp only [List.append_nil,selectedV7135Probe,List.drop_zero] at u v
    exact split ⟨n,k⟩ ne a b u v
  have t := Fintype.card_le_of_injective _ inj
  rw [Fintype.card_fin,Fintype.card_fin] at t
  omega

theorem selectedV7135Choice :
    Maximal (SelectedV7134Fits i 4) {0} ∧
    (∃ T, Maximal (SelectedV7134Fits i 4) T ∧ 1 ∈ T ∧ 0 ∉ T) ∧
    ∀ S, SelectedV7134Fits i 4 S →
      (0 ∈ S ↔ ∃ n ∈ S, SelectedV7133Test G [false] (i,n) ≠ SelectedV7133Test G [true] (i,n)) := by
  obtain ⟨a,b⟩ := selectedV7135Seeds i
  obtain ⟨T,s,m⟩ := (selectedV7134Maximal i {1}).mp b
  have one : 1 ∈ T := s (Set.mem_singleton _)
  refine ⟨⟨a,fun S h sub => (selectedV7135Immediate i S h (sub (Set.mem_singleton _))).le⟩,
    ⟨T,m,one,?_⟩,?_⟩
  · intro h
    rw [selectedV7135Immediate i T m.1 h] at one
    exact (by decide : (1 : ℕ) ≠ 0) one
  · intro S _
    constructor
    · intro h
      refine ⟨0,h,?_⟩
      rw [selectedV7135Probe,selectedV7135Probe]
      decide
    · rintro ⟨n,h,d⟩
      rw [selectedV7135Probe,selectedV7135Probe] at d
      cases n with
      | zero => exact h
      | succ n => exact False.elim (d (by simp))
end Probes


section Repair
local notation "Q₀" => SelectedV7132State
variable {n : ℕ} (f : ℕ) (c : Q₀ → Fin n → H₆)

def SelectedV7135Decode (r : Fin n → H₆) :=
  Finset.univ.filter fun x : Q₀ => (Finset.univ.filter fun i => c x i ≠ r i).card ≤ f

theorem selectedV7135Decode (safe : SelectedV7134Safe f c)
    (r : Fin n → H₆) (x : Q₀) (h : SelectedV7134Close f (c x) r) :
    SelectedV7135Decode f c r = {x} := by
  ext y
  simp only [SelectedV7135Decode,Finset.mem_filter,Finset.mem_univ,true_and,Finset.mem_singleton]
  constructor
  · intro b
    apply safe r _ _ _ h
    exact ⟨_,b,fun i hi => by simpa using hi⟩
  · rintro rfl
    obtain ⟨S,a,b⟩ := h
    refine le_trans (Finset.card_le_card ?_) a
    intro i hi
    by_contra t
    exact (Finset.mem_filter.mp hi).2 (b i t)

def SelectedV7135Write (r : Fin n → H₆) (i : Fin n) (old : H₆) :=
  match (SelectedV7135Decode f c r).toList with
  | [x] => c x i
  | _ => old

theorem selectedV7135Mobile (safe : SelectedV7134Safe f c)
    (r : ℕ → Fin n → H₆) (x : Q₀) (N : ℕ)
    (fault : ∀ m ≥ N, SelectedV7134Close f (c x) (r m))
    (s : ℕ → Fin n → H₆) (live goal : ℕ → Triangle → Bool)
    (site : Fin n → Triangle) (depth : ℕ)
    (fair : ∀ i, ∃ m ≥ N, ∃ l, SelectedV7133Path (live m) (goal m) depth (site i) l)
    (run : ∀ m ≥ N, ∀ i, s (m+1) i =
      if SelectedV7133Route (live m) (goal m) depth (site i) = none then s m i
      else SelectedV7135Write f c (r m) i (s m i)) :
    ∃ M, ∀ m ≥ M, s m = c x := by
  apply selectedV7134Heal c safe r x N fault s
    (fun m i => SelectedV7133Route (live m) (goal m) depth (site i) ≠ none)
  · intro i
    obtain ⟨m,b,l,p⟩ := fair i
    exact ⟨m,b,fun e => (selectedV7133Route _ _ _ _).2 e l p⟩
  · intro m b i
    constructor
    · intro t
      refine ⟨x,fault m b,?_⟩
      rw [run m b i,if_neg t,SelectedV7135Write,selectedV7135Decode f c safe _ x (fault m b)]
      simp
    · intro t
      rw [run m b i,if_pos (not_not.mp t)]
end Repair

section Orbit
local notation "D₆₀" => Fin 60

def SelectedV7135Turns (b cap : ℕ) : ℕ → ℕ → ℕ → List ℕ
  | 0,_,_ => []
  | n+1,u,v =>
    let rot := fun w => w / b + w % b * (cap / b)
    u :: v :: SelectedV7135Turns b cap n (rot u) (rot v)

def SelectedV7135Reverse (b : ℕ) : ℕ → ℕ → ℕ → ℕ
  | 0,_,r => r
  | n+1,u,r => SelectedV7135Reverse b n (u/b) (r*b+u%b)

variable (d : ℕ)
local notation "b₀" => (d-1)
local notation "n₀" => (60/d)
local notation "c₀" => (b₀^n₀)
local notation "Words₀" => fun t => SelectedV7134Words d t n₀ 0 0 0 0 1

def SelectedV7135Key (p : ℕ × ℕ) := SelectedV7134Key b₀ c₀ n₀ p.1 p.2 c₀
def SelectedV7135Canon (k : ℕ) := (k,SelectedV7135Reverse b₀ n₀ k 0)

def SelectedV7135Reads (p : ℕ × ℕ) :=
  let l := SelectedV7135Turns b₀ c₀ n₀ p.1 p.2
  l ++ l.map (fun x => c₀-1-x)

-- A rooted reading retains its physical flag. The choice of direction
-- of traversal is independent of the sign of the flag transport.
def SelectedV7135Orbit (p : ℕ × ℕ) : Set (D₆₀ × ℕ) :=
  {q | ∃ (s : Bool) (g : D₆₀ → D₆₀), SelectedV7134Law (decide (d = 3)) s g ∧
    Function.Bijective g ∧ g 0 = q.1 ∧
    ∃ z ∈ SelectedV7135Turns b₀ c₀ n₀ p.1 p.2, (if s then c₀-1-z else z) = q.2}

theorem selectedV7135Root (p : ℕ × ℕ) (q : D₆₀ × ℕ) :
    q ∈ SelectedV7135Orbit d p ↔ q.2 ∈ SelectedV7135Reads d p := by
  unfold SelectedV7135Reads
  simp only [List.mem_append,List.mem_map]
  constructor
  · rintro ⟨s,_,_,_,_,z,h,e⟩
    cases s
    · change z = q.2 at e
      exact Or.inl (e ▸ h)
    · exact Or.inr ⟨z,h,e⟩
  · rintro (h|⟨z,h,e⟩)
    · obtain ⟨g,⟨a,b,c⟩,_⟩ := selectedV7134Flags (decide (d = 3)) false q.1
      exact ⟨false,g,b,c,a,q.2,h,rfl⟩
    · obtain ⟨g,⟨a,b,c⟩,_⟩ := selectedV7134Flags (decide (d = 3)) true q.1
      exact ⟨true,g,b,c,a,z,h,e⟩

def SelectedV7135Check (p : ℕ × ℕ) : Bool :=
  let k := SelectedV7135Key d p
  let a := SelectedV7135Reads d p
  let b := SelectedV7135Reads d (SelectedV7135Canon d k)
  ((a.all (fun x => b.contains x)) && (b.all (fun x => a.contains x))) &&
    (b.contains k && b.all (fun x => decide (k ≤ x)))

theorem selectedV7135Compare (t : ℕ) (ok : ((Words₀) t).all (SelectedV7135Check d) = true) :
    Nonempty (↥(SelectedV7134Orbits d t) ≃
      ↥(Set.image (SelectedV7135Orbit d) {p | p ∈ (Words₀) t})) := by
  let O := fun k => SelectedV7135Orbit d (SelectedV7135Canon d k)
  have h (p) (hp : p ∈ (Words₀) t) :
      O (SelectedV7135Key d p) = SelectedV7135Orbit d p ∧
      IsLeast {x | ((0 : D₆₀),x) ∈ O (SelectedV7135Key d p)} (SelectedV7135Key d p) := by
    have v := List.all_eq_true.mp ok p hp
    simp only [SelectedV7135Check,Bool.and_eq_true,List.all_eq_true,List.contains_iff_mem,
      decide_eq_true_eq] at v
    refine ⟨?_,(selectedV7135Root d _ _).2 v.2.1,?_⟩
    · ext q
      unfold O
      rw [selectedV7135Root,selectedV7135Root]
      exact ⟨v.1.2 _,v.1.1 _⟩
    · intro x hx
      exact v.2.2 x ((selectedV7135Root d _ _).1 hx)
  let f : ↥(SelectedV7134Orbits d t) →
      ↥(Set.image (SelectedV7135Orbit d) {p | p ∈ (Words₀) t}) := fun k =>
    ⟨O k.val,by
      obtain ⟨p,hp,e⟩ := (selectedV7134Class d t _).mp k.property
      exact ⟨p,hp,by rw [← e]; exact (h p hp).1.symm⟩⟩
  have least (k : ↥(SelectedV7134Orbits d t)) :
      IsLeast {x | ((0 : D₆₀),x) ∈ (f k).val} k.val := by
    change IsLeast {x | ((0 : D₆₀),x) ∈ O k.val} k.val
    obtain ⟨p,hp,e⟩ := (selectedV7134Class d t _).mp k.property
    rw [← e]
    exact (h p hp).2
  refine ⟨Equiv.ofBijective f ⟨?_,?_⟩⟩
  · intro a b e
    have ha := least a
    rw [e] at ha
    exact Subtype.ext (ha.unique (least b))
  · rintro ⟨_,p,hp,rfl⟩
    exact ⟨⟨SelectedV7135Key d p,(selectedV7134Class d t _).mpr ⟨p,hp,rfl⟩⟩,Subtype.ext (h p hp).1⟩


-- Partition the DFS before kernel reduction so each proof holds only a small subtree.
theorem selectedV7135Step (n i seen w r p : ℕ)
    (children : ∀ k : Fin 4,
      let j := SelectedV7134Flip SelectedV7134Ico i
      (SelectedV7134Words 5 SelectedV7134Ico n
        (j/5*5 + (j%5+1+k.val)%5) (seen ||| (1 <<< (i/5)))
        (w*4+k.val) (r+p*k.val) (p*4)).all (SelectedV7135Check 5) = true) :
    (SelectedV7134Words 5 SelectedV7134Ico (n+1) i seen w r p).all (SelectedV7135Check 5) = true := by
  rw [SelectedV7134Words]
  split
  · simp only [↓reduceIte,List.all_append,Bool.and_eq_true]
    first
    | exact ⟨children 0,children 1,children 2,children 3⟩
    | exact ⟨⟨children 0,children 1⟩,children 2,children 3⟩
  · rfl
set_option maxHeartbeats 800000000 in
theorem selectedV7135Audit :
    ((SelectedV7134Words 5 SelectedV7134Ico 12 0 0 0 0 1).all (SelectedV7135Check 5) = true) ∧
    ((SelectedV7134Words 3 SelectedV7134Dual 20 0 0 0 0 1).all (SelectedV7135Check 3) = true) := by
  constructor
  · apply selectedV7135Step
    intro a
    fin_cases a <;> apply selectedV7135Step <;> intro b <;> fin_cases b <;>
      apply selectedV7135Step <;> intro c <;> fin_cases c <;> decide +kernel
  · decide +kernel

theorem selectedV7135PhysicalOrbits :
    Nonempty (↥(SelectedV7134Orbits 5 SelectedV7134Ico) ≃
      ↥(Set.image (SelectedV7135Orbit 5)
        {p | p ∈ SelectedV7134Words 5 SelectedV7134Ico 12 0 0 0 0 1})) ∧
    Nonempty (↥(SelectedV7134Orbits 3 SelectedV7134Dual) ≃
      ↥(Set.image (SelectedV7135Orbit 3)
        {p | p ∈ SelectedV7134Words 3 SelectedV7134Dual 20 0 0 0 0 1})) :=
  ⟨selectedV7135Compare 5 _ selectedV7135Audit.1,selectedV7135Compare 3 _ selectedV7135Audit.2⟩

end Orbit

section Descent
universe u₁ u₂ u₃ u₄
variable {U : Type u₁}

def SelectedV7135Glue (r : Dart → U) :=
  ∀ e : Edge, r (edgeEndpoints e).1 = r (edgeEndpoints e).2

theorem selectedV7135Along {r : Dart → U} (h : SelectedV7135Glue r)
    (l : List Edge) (a b : Dart) (p : SelectedV7135Walk l a = some b) : r a = r b := by
  induction l generalizing a with
  | nil =>
    change some a = some b at p
    exact congrArg r (Option.some.inj p)
  | cons e l ih =>
    simp only [SelectedV7135Walk] at p
    split at p
    · rename_i w
      exact (congrArg r w).trans ((h e).trans (ih _ p))
    · split at p
      · rename_i w
        exact (congrArg r w).trans ((h e).symm.trans (ih _ p))
      · cases p

theorem selectedV7135Global {r : Dart → U} (h : SelectedV7135Glue r) (a b : Dart) :
    r a = r b := by
  have t (j : Fin 60) : r (SelectedV7134Optimal 0) = r (SelectedV7134Optimal j) := by
    induction j using Fin.induction with
    | zero => rfl
    | succ i ih =>
      have e : i.castSucc + 1 = i.succ := by
        apply Fin.ext
        rw [Fin.val_add,Fin.val_castSucc,Fin.val_succ]
        change (i.val + 1) % 60 = i.val + 1
        omega
      have q := selectedV7135Along h _ _ _ (selectedV7135Roads i.castSucc).1
      rw [e] at q
      exact ih.trans q
  obtain ⟨i,rfl⟩ := selectedV7134Sharp.1.2 a
  obtain ⟨j,rfl⟩ := selectedV7134Sharp.1.2 b
  exact (t i).symm.trans (t j)

theorem selectedV7135History {C : Type} [Category.{0} C] {X : C}
    {G : (X ⟶ X) → Prop} (i : SelectedV7133Fork G) {T : Type}
    (q : List Bool → T) (r : T → Dart → List Bool) (glue : ∀ y, SelectedV7135Glue (r y))
    (seen : ∀ w j, ∃ a, SelectedV7133Test G (r (q w) a) j = SelectedV7133Test G w j)
    (b : Dart) : Function.LeftInverse (fun y => r y b) q := by
  intro w
  apply selectedV7133Lossless G i
  funext j
  obtain ⟨a,h⟩ := seen w j
  change SelectedV7133Test G (r (q w) b) j = _
  rwa [selectedV7135Global (glue (q w)) b a]


def SelectedV7135Eta {A : Type} (U : Set A) (w : List Bool) :=
  (SelectedV7130Eta U).map (SelectedV7131Family (U := U) (fun _ => w))

theorem selectedV7135Eta {A : Type} (U : Set A) :
    (∃ r, Function.LeftInverse r (SelectedV7135Eta U)) ↔ U.Nonempty := by
  constructor
  · rintro ⟨r,h⟩
    by_contra bad
    have eq : (fun _ : U => ([] : List Bool)) = (fun _ : U => [true]) :=
      funext fun x => (bad ⟨x.val,x.property⟩).elim
    have t : ([] : List Bool) = [true] := h.injective ((selectedV7131Eta _ _).mpr eq)
    cases t
  · rintro ⟨a,ha⟩
    have inj : Function.Injective (SelectedV7135Eta U) := by
      intro l r e
      exact congrFun ((selectedV7131Eta (U := U) (fun _ => l) (fun _ => r)).mp e) ⟨a,ha⟩
    exact ⟨_,Function.leftInverse_invFun inj⟩

theorem selectedV7135Incidence {C : Type} [Category.{0} C] {X : C}
    {G : (X ⟶ X) → Prop} (i : SelectedV7133Fork G) {A : Type} (U : Set A) :
    U.Nonempty ↔ ∃ r : ((SelectedV7130Eta U).obj (SelectedV7130Star U) ⟶
      (SelectedV7130Eta U).obj (SelectedV7130Star U)) → Dart → List Bool,
      (∀ y, SelectedV7135Glue (r y)) ∧
      ∀ w j, ∃ a, SelectedV7133Test G (r (SelectedV7135Eta U w) a) j = SelectedV7133Test G w j := by
  rw [← selectedV7135Eta U]
  constructor
  · rintro ⟨s,h⟩
    refine ⟨fun y _ => s y,fun _ _ => rfl,fun w j => ⟨SelectedV7134Optimal 0,?_⟩⟩
    exact congrArg (fun l => SelectedV7133Test G l j) (h w)
  · rintro ⟨r,g,h⟩
    exact ⟨_,selectedV7135History i _ r g h (SelectedV7134Optimal 0)⟩

variable {A : Type u₁} [Category.{u₂} A] {B : Type u₃} [Category.{u₄} B] (F : A ⥤ B)

def SelectedV7135Local :=
  ∃ (o : B → A) (r : ∀ {Y Z : B}, (Y ⟶ Z) → Dart → (o Y ⟶ o Z))
    (e : ∀ X, X ≅ o (F.obj X)),
    (∀ {Y Z} (f : Y ⟶ Z), SelectedV7135Glue (r f)) ∧
    (∀ Y, ∃ a, r (𝟙 Y) a = 𝟙 (o Y)) ∧
    (∀ {Y Z W} (f : Y ⟶ Z) (g : Z ⟶ W), ∃ a, r (f ≫ g) a = r f a ≫ r g a) ∧
    (∀ {X Y} (f : X ⟶ Y), ∃ a, f ≫ (e Y).hom = (e X).hom ≫ r (F.map f) a)

theorem selectedV7135Retract : SelectedV7135Local F ↔
    ∃ L : B ⥤ A, Nonempty (𝟭 A ≅ F ⋙ L) := by
  constructor
  · rintro ⟨o,r,e,h,idLaw,compLaw,natLaw⟩
    let b := SelectedV7134Optimal 0
    let L : B ⥤ A := {
      obj := o
      map := fun f => r f b
      map_id := by
        intro Y
        obtain ⟨a,t⟩ := idLaw Y
        exact (selectedV7135Global (h (𝟙 Y)) b a).trans t
      map_comp := by
        intro Y Z W f g
        obtain ⟨a,t⟩ := compLaw f g
        rw [selectedV7135Global (h (f ≫ g)) b a,selectedV7135Global (h f) b a,
          selectedV7135Global (h g) b a,t] }
    refine ⟨L,⟨NatIso.ofComponents e ?_⟩⟩
    intro X Y f
    obtain ⟨a,t⟩ := natLaw f
    change f ≫ (e Y).hom = (e X).hom ≫ r (F.map f) b
    rwa [selectedV7135Global (h (F.map f)) b a]
  · rintro ⟨L,⟨e⟩⟩
    let b := SelectedV7134Optimal 0
    exact ⟨L.obj,fun f _ => L.map f,e.app,fun _ _ => rfl,
      fun Y => ⟨b,L.map_id Y⟩,fun f g => ⟨b,L.map_comp f g⟩,
      fun f => ⟨b,e.hom.naturality f⟩⟩
end Descent

section Stack



open CategoryTheory.Bicategory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV22 (LocalAndEssential)
open KUOS.Architecture.DependentOriginationEtaV49 (NativeCocont)
open KUOS.Architecture.DependentOriginationEtaV116 (StackObjects)
open KUOS.Architecture.DependentOriginationEtaV118 (stackGen stackDReverse directedObject)
open KUOS.Architecture.DependentOriginationEtaV125 (constructed arbitrarySite)
set_option backward.isDefEq.respectTransparency false
universe w
variable {C : Type} [Category.{0} C] {X : C} (u v : X ⟶ X)
local notation "Tr₀" => SelectedV7129Trace u v
local notation "J₀" => SelectedV7129Site Tr₀
variable (E : Type w) [Bicategory.{0,0} E]


local notation "T₀" => SelectedV7130Stack Tr₀


theorem selectedV7135Extension (R : Pseudofunctor (StackObjects J₀) E) (h : NativeCocont R)
    (loc : SelectedV7135Local (R.mapFunctor T₀ T₀)) :
    (directedObject J₀ (constructed J₀) E ⟨R,h⟩).val.obj (SelectedV7130System Tr₀) =
      R.obj T₀ ∧ ∀ (X' : T₀ ⟶ T₀) (p q : X' ⟶ X'),
        SelectedV7133Keep (R.mapFunctor T₀ T₀) p q := by
  obtain ⟨L,⟨e⟩⟩ := (selectedV7135Retract _).mp loc
  exact selectedV7134Extension u v E R h L e
end Stack

#print axioms SelectedV7135Bucket
#print axioms selectedV7135Pairs
#print axioms selectedV7135Plotkin
#print axioms SelectedV7135Row
#print axioms SelectedV7135Digit
#print axioms SelectedV7135Eq
#print axioms selectedV7135Check
#print axioms selectedV7135Sum
#print axioms SelectedV7135Length
#print axioms selectedV7135Exact
#print axioms selectedV7135Ceiling
#print axioms SelectedV7135Index
#print axioms SelectedV7135Road
#print axioms SelectedV7135Potential
#print axioms SelectedV7135Walk
#print axioms selectedV7135Roads
#print axioms selectedV7135Potential
#print axioms selectedV7135Lower
#print axioms selectedV7135Shortest
#print axioms selectedV7135Total
#print axioms SelectedV7135Time
#print axioms selectedV7135Resync
#print axioms selectedV7135Dual
#print axioms selectedV7135Frames
#print axioms SelectedV7135Balance
#print axioms SelectedV7135Fast
#print axioms selectedV7135Latency
#print axioms selectedV7135Tick
#print axioms SelectedV7135First
#print axioms SelectedV7135Second
#print axioms selectedV7135Probe
#print axioms selectedV7135Seeds
#print axioms SelectedV7135Sample
#print axioms selectedV7135Immediate
#print axioms selectedV7135Choice
#print axioms SelectedV7135Decode
#print axioms selectedV7135Decode
#print axioms SelectedV7135Write
#print axioms selectedV7135Mobile
#print axioms SelectedV7135Turns
#print axioms SelectedV7135Reverse
#print axioms SelectedV7135Key
#print axioms SelectedV7135Canon
#print axioms SelectedV7135Reads
#print axioms SelectedV7135Orbit
#print axioms selectedV7135Root
#print axioms SelectedV7135Check
#print axioms selectedV7135Compare
#print axioms selectedV7135Step
#print axioms selectedV7135Audit
#print axioms selectedV7135PhysicalOrbits
#print axioms SelectedV7135Glue
#print axioms selectedV7135Along
#print axioms selectedV7135Global
#print axioms selectedV7135History
#print axioms SelectedV7135Eta
#print axioms selectedV7135Eta
#print axioms selectedV7135Incidence
#print axioms SelectedV7135Local
#print axioms selectedV7135Retract
#print axioms selectedV7135Extension

end
end KUOS.Architecture.QiC60SharedEdgeV7135
