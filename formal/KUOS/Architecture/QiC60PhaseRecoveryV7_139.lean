import KUOS.Architecture.C60StrictPolarReal
import KUOS.Architecture.QiC60PhaseRepairV7_138
import KUOS.Architecture.QiWuxingCyclicGroupPathsV3_1

/-! Arbitrary live subsets, asynchronous validation, phase observables and mixed damage.
Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.QiC60SharedEdgeV7138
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


section Reach
-- A finite automaton over partial return maps. No adjacency of live entries is required.
def SelectedV7139Allowed (b : B₀ → Fin 4) (L : Finset B₀) (j : B₀) : Finset (Fin 4) :=
  if j ∈ L then Finset.univ else {b j}

def SelectedV7139Reach (δ : B₀ → F₅) (b : B₀ → Fin 4) (L : Finset B₀) :
    ℕ → Finset (F₅ → F₅)
  | 0 => {id}
  | n+1 => (SelectedV7139Reach δ b L n).biUnion fun g =>
      (SelectedV7139Allowed b L (Mod₀ n)).image fun u t => M₀ u (g t) + δ (Mod₀ n)

variable (δ : B₀ → F₅) (b : B₀ → Fin 4) (L : Finset B₀)

theorem selectedV7139Prefix (a c : B₀ → Fin 4) (n : ℕ)
    (h : ∀ k < n, a (Mod₀ k) = c (Mod₀ k)) :
    Scan₀ δ a n = Scan₀ δ c n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    funext t
    rw [SelectedV7137Scan,SelectedV7137Scan,h n (by omega),ih (fun k hk => h k (by omega))]

theorem selectedV7139Reach (n : ℕ) (hn : n ≤ 12) (g : F₅ → F₅) :
    g ∈ SelectedV7139Reach δ b L n ↔
    ∃ a : B₀ → Fin 4, (∀ j, j ∉ L → a j = b j) ∧ Scan₀ δ a n = g := by
  induction n generalizing g with
  | zero =>
    rw [SelectedV7139Reach,Finset.mem_singleton]
    constructor
    · rintro rfl
      exact ⟨b,fun _ _ => rfl,rfl⟩
    · rintro ⟨a,_,rfl⟩
      rfl
  | succ n ih =>
    rw [SelectedV7139Reach,Finset.mem_biUnion]
    constructor
    · rintro ⟨q,hq,hu⟩
      obtain ⟨u,t,rfl⟩ := Finset.mem_image.mp hu
      obtain ⟨a,fix,rfl⟩ := (ih (by omega) q).mp hq
      let c := fun j => if j = Mod₀ n then u else a j
      have pre : Scan₀ δ c n = Scan₀ δ a n := by
        apply selectedV7139Prefix
        intro k hk
        have ne : Mod₀ k ≠ Mod₀ n := by
          intro e
          have v := congrArg Fin.val e
          change k%12 = n%12 at v
          omega
        exact if_neg ne
      refine ⟨c,?_,?_⟩
      · intro j out
        by_cases e : j = Mod₀ n
        · subst j
          simpa [SelectedV7139Allowed,out,c] using t
        · exact (if_neg e).trans (fix j out)
      · funext x
        rw [SelectedV7137Scan,pre,show c (Mod₀ n) = u by simp [c]]
    · rintro ⟨a,fix,rfl⟩
      refine ⟨Scan₀ δ a n,(ih (by omega) _).mpr ⟨a,fix,rfl⟩,Finset.mem_image.mpr
        ⟨a (Mod₀ n),?_,?_⟩⟩
      · by_cases e : Mod₀ n ∈ L
        · simp [SelectedV7139Allowed,e]
        · simp [SelectedV7139Allowed,e,fix _ e]
      · funext x
        rw [SelectedV7137Scan]

def SelectedV7139Accept (δ : B₀ → F₅) (b : B₀ → Fin 4) (L : Finset B₀)
    (a : B₀ → Fin 4) :=
  (∀ j, j ∉ L → a j = b j) ∧ SelectedV7137Full (Scan₀ δ a 12)

theorem selectedV7139Criterion :
    (∃ g ∈ SelectedV7139Reach δ b L 12, SelectedV7137Full g) ↔
    ∃ a, SelectedV7139Accept δ b L a := by
  constructor
  · rintro ⟨g,h,f⟩
    obtain ⟨a,p,rfl⟩ := (selectedV7139Reach δ b L 12 le_rfl g).mp h
    exact ⟨a,p,f⟩
  · rintro ⟨a,p,f⟩
    exact ⟨_,(selectedV7139Reach δ b L 12 le_rfl _).mpr ⟨a,p,rfl⟩,f⟩

theorem selectedV7139Plan (h : ∃ g ∈ SelectedV7139Reach δ b L 12, SelectedV7137Full g) :
    ∃ a : B₀ → Fin 4, (∀ j, j ∉ L → a j = b j) ∧
      ∃ t : D₆₀ → F₅, Function.Bijective (fun i => (B₁₂ i,t i)) ∧
        ∀ i, t (i+1) = M₀ (a (B₁₂ i)) (t i) + δ (B₁₂ i) := by
  obtain ⟨a,p,f⟩ := (selectedV7139Criterion δ b L).mp h
  exact ⟨a,p,selectedV7137Schedule _ _ f⟩
end Reach

-- At commit time the entire proposal is rechecked against the current live set.
-- A failed proposal leaves the current plan untouched.
section Async
variable (δ : B₀ → F₅) (L : ℕ → Finset B₀) (s q : ℕ → B₀ → Fin 4)
  (run : ∀ m, (SelectedV7139Accept δ (s m) (L m) (q m) ∧ s (m+1) = q m) ∨
    (¬ SelectedV7139Accept δ (s m) (L m) (q m) ∧ s (m+1) = s m))

include run in
theorem selectedV7139Safe (m : ℕ) :
    (∀ j, j ∉ L m → s (m+1) j = s m j) ∧
    (SelectedV7137Full (Scan₀ δ (s (m+1)) 12) ↔
      SelectedV7137Full (Scan₀ δ (s m) 12) ∨ SelectedV7139Accept δ (s m) (L m) (q m)) := by
  rcases run m with ⟨h,e⟩|⟨h,e⟩
  · rw [e]
    exact ⟨h.1,iff_of_true h.2 (Or.inr h)⟩
  · rw [e]
    exact ⟨fun _ _ => rfl,⟨Or.inl,fun u => u.resolve_right h⟩⟩

include run in
theorem selectedV7139Eventually :
    (∃ N, ∀ m ≥ N, SelectedV7137Full (Scan₀ δ (s m) 12)) ↔
    SelectedV7137Full (Scan₀ δ (s 0) 12) ∨ ∃ m, SelectedV7139Accept δ (s m) (L m) (q m) := by
  have step := fun m => (selectedV7139Safe δ L s q run m).2
  constructor
  · rintro ⟨N,h⟩
    have f := h N le_rfl
    clear h
    induction N with
    | zero => exact Or.inl f
    | succ n ih =>
      rcases (step n).mp f with v|v
      · exact ih v
      · exact Or.inr ⟨n,v⟩
  · intro h
    obtain ⟨N,hN⟩ : ∃ n, SelectedV7137Full (Scan₀ δ (s n) 12) := by
      rcases h with a|⟨m,a⟩
      · exact ⟨0,a⟩
      · exact ⟨m+1,(step m).mpr (Or.inr a)⟩
    refine ⟨N,?_⟩
    intro m hm
    induction m, hm using Nat.le_induction with
    | base => exact hN
    | succ n _ ih => exact (step n).mpr (Or.inl ih)

include run in
theorem selectedV7139Retry (N : ℕ)
    (persistent : ∃ a, SelectedV7137Full (Scan₀ δ a 12) ∧
      ∀ m ≥ N, ∀ j, j ∉ L m → a j = s N j)
    (fair : ∀ a, ∃ m ≥ N, q m = a) :
    ∃ K, ∀ m ≥ K, SelectedV7137Full (Scan₀ δ (s m) 12) := by
  apply (selectedV7139Eventually δ L s q run).mpr
  obtain ⟨a,h,p⟩ := persistent
  obtain ⟨m,hm,e⟩ := fair a
  by_cases ok : ∃ k, SelectedV7139Accept δ (s k) (L k) (q k)
  · exact Or.inr ok
  have fixed (k : ℕ) (hk : N ≤ k) : s k = s N := by
    induction k, hk using Nat.le_induction with
    | base => rfl
    | succ j _ ih =>
      rcases run j with ⟨r,_⟩|⟨_,r⟩
      · exact False.elim (ok ⟨j,r⟩)
      · exact r.trans ih
  exact Or.inr ⟨m,by rw [e,fixed m hm]; exact ⟨p m hm,h⟩⟩

include run in
theorem selectedV7139Stop
    (freeze : ∀ m, SelectedV7137Full (Scan₀ δ (s m) 12) → s (m+1) = s m) :
    (∃ N, SelectedV7137Full (Scan₀ δ (s N) 12) ∧ ∀ m ≥ N, s m = s N) ↔
    SelectedV7137Full (Scan₀ δ (s 0) 12) ∨ ∃ m, SelectedV7139Accept δ (s m) (L m) (q m) := by
  rw [← selectedV7139Eventually δ L s q run]
  constructor
  · rintro ⟨N,h,u⟩
    exact ⟨N,fun m hm => by rw [u m hm]; exact h⟩
  · rintro ⟨N,h⟩
    refine ⟨N,h N le_rfl,?_⟩
    intro m hm
    induction m, hm using Nat.le_induction with
    | base => rfl
    | succ j hj ih => exact (freeze j (h j hj)).trans ih
end Async

section Mixed
local notation "Q₀" => SelectedV7132State
-- Known erasures are replaced by one common symbol before decoding.
def SelectedV7139Masked {n : ℕ} (c : Q₀ → Fin n → H₆) (E : Finset (Fin n))
    (x : Q₀) (i : Fin n) := if i ∈ E then 0 else c x i

def SelectedV7139Mixed {n : ℕ} (e f : ℕ) (c : Q₀ → Fin n → H₆) :=
  ∀ E : Finset (Fin n), E.card ≤ e → SelectedV7134Safe f (SelectedV7139Masked c E)

def SelectedV7139Sep {n : ℕ} (k : ℕ) (c : Q₀ → Fin n → H₆) :=
  ∀ S : Finset (Fin n), S.card ≤ k → ∀ x y, (∀ i, i ∉ S → c x i = c y i) → x = y

theorem selectedV7139Distance {n e f : ℕ} (c : Q₀ → Fin n → H₆) :
    SelectedV7139Mixed e f c ↔ SelectedV7139Sep (e+2*f) c := by
  constructor
  · intro h S hs x y eq
    obtain ⟨E,sub,card⟩ := Finset.exists_subset_card_eq (show min e S.card ≤ S.card from min_le_right _ _)
    apply (selectedV7134Distance _).mp (h E (card.trans_le (min_le_left _ _))) (S \ E) _ x y
    · intro i hi
      by_cases m : i ∈ E
      · simp [SelectedV7139Masked,m]
      · have outside : i ∉ S := fun v => hi (Finset.mem_sdiff.mpr ⟨v,m⟩)
        simp [SelectedV7139Masked,m,eq i outside]
    · have t := Finset.card_sdiff_add_card_eq_card sub
      omega
  · intro h E he
    apply (selectedV7134Distance _).mpr
    intro S hs x y eq
    apply h (E ∪ S) ((Finset.card_union_le _ _).trans (by omega)) x y
    intro i hi
    have m : i ∉ E := fun v => hi (Finset.mem_union_left _ v)
    simpa only [SelectedV7139Masked,if_neg m] using eq i (fun v => hi (Finset.mem_union_right _ v))

theorem selectedV7139Lower {n k : ℕ} (c : Q₀ → Fin n → H₆)
    (sep : SelectedV7139Sep k c) : k+2 ≤ n := by
  by_contra bad
  cases n with
  | zero =>
    exact selectedV7133Loss (fun _ => 0) (fun x y _ =>
      sep ∅ (by simp) x y (fun i => Fin.elim0 i))
  | succ m =>
    apply selectedV7133Loss (fun x => c x 0)
    intro x y h
    apply sep (Finset.univ.erase 0) _ x y
    · intro i hi
      have k : i = 0 := by simpa using hi
      rw [k]
      exact h
    · rw [Finset.card_erase_of_mem (Finset.mem_univ _),Finset.card_univ,Fintype.card_fin]
      omega


theorem selectedV7139Plotkin {n k : ℕ} (c : Q₀ → Fin n → H₆)
    (safe : SelectedV7139Sep k c) : 156*(k+1) ≤ 140*n := by
  let a := fun (x y : Q₀) (i : Fin n) => if c x i = c y i then 1 else (0 : ℕ)
  let d := k+1
  have bound (x y : Q₀) : (∑ i, a x y i) + d ≤ n + (if x = y then d else 0) := by
    by_cases h : x = y
    · subst y
      simp [a]
    rw [if_neg h,add_zero]
    let S := Finset.univ.filter (fun i => c x i ≠ c y i)
    have hs : k < S.card := by
      by_contra bad
      apply h
      apply safe S (by omega) x y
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


-- Translate a triple {0,1,3} and a pair {4,8} in Z/9, pairing four remaining
-- residues with the four fixed letters. The four circular differences are distinct.
def SelectedV7139Nine (x : Fin 13) (i : Fin 9) : H₆ :=
  if x.val ≥ 9 then ↑(x.val-7) else
    match (x.val+9-i.val)%9 with
    | 0 | 1 | 3 => 0
    | 4 | 8 => 1
    | 2 => 2
    | 5 => 3
    | 6 => 4
    | _ => 5

theorem selectedV7139Two : ∀ x y i j, i ≠ j →
    SelectedV7139Nine x i = SelectedV7139Nine y i →
    SelectedV7139Nine x j = SelectedV7139Nine y j → x = y := by decide +kernel

def SelectedV7139Length (k : ℕ) := k + if k ≤ 7 then 2 else 3

theorem selectedV7139Code (k : ℕ) (hi : k ≤ 16) :
    ∃ c : Q₀ → Fin (SelectedV7139Length k) → H₆, SelectedV7139Sep k c := by
  let e : Q₀ ≃ Fin 13 := Fintype.equivFinOfCardEq selectedV7132Size.1
  by_cases low : k ≤ 7
  · rw [show SelectedV7139Length k = k+2 by simp [SelectedV7139Length,low]]
    let g : Fin (k+2) → Fin 9 := fun i => ⟨i.val,by omega⟩
    refine ⟨fun x i => SelectedV7139Nine (e x) (g i),?_⟩
    intro S h x y ok
    have size : 1 < (Finset.univ \ S).card := by
      have a := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ S)
      rw [Finset.card_univ,Fintype.card_fin] at a
      omega
    obtain ⟨i,hi',j,hj,ne⟩ := Finset.one_lt_card.mp size
    exact e.injective (selectedV7139Two _ _ (g i) (g j) (fun t => ne (Fin.ext
      (congrArg (fun z : Fin 9 => z.val) t))) (ok i (Finset.mem_sdiff.mp hi').2)
      (ok j (Finset.mem_sdiff.mp hj).2))
  · rw [show SelectedV7139Length k = k+3 by simp [SelectedV7139Length,low]]
    refine ⟨fun x i => SelectedV7135Digit false (e x) i.val,?_⟩
    intro S small x y agree
    by_contra bad
    have h := (selectedV7135Check _ _ (e.injective.ne bad)).2
    have mono : Monotone (SelectedV7135Eq false (e x) (e y)) :=
      monotone_nat_of_le_succ (fun i => by rw [SelectedV7135Eq]; exact Nat.le_add_right _ _)
    have u := (mono (show k+3 ≤ 19 by omega)).trans h
    rw [selectedV7135Sum,Finset.sum_boole,Nat.cast_id] at u
    have sub : Finset.univ \ S ⊆ Finset.univ.filter
        (fun i : Fin (k+3) => SelectedV7135Digit false (e x) i.val = SelectedV7135Digit false (e y) i.val) :=
      fun i m => Finset.mem_filter.mpr ⟨Finset.mem_univ _,agree i (Finset.mem_sdiff.mp m).2⟩
    have l := Finset.card_le_card sub
    have a := Finset.card_sdiff_add_card_eq_card (Finset.subset_univ S)
    rw [Finset.card_univ,Fintype.card_fin] at a
    omega

theorem selectedV7139Minimum (e f : ℕ) (h : e+2*f ≤ 16) :
    IsLeast {n | ∃ c : Q₀ → Fin n → H₆, SelectedV7139Mixed e f c}
      (SelectedV7139Length (e+2*f)) := by
  obtain ⟨c,u⟩ := selectedV7139Code _ h
  refine ⟨⟨c,(selectedV7139Distance c).mpr u⟩,?_⟩
  rintro n ⟨d,g⟩
  have sep := (selectedV7139Distance d).mp g
  have a := selectedV7139Lower d sep
  have b := selectedV7139Plotkin d sep
  unfold SelectedV7139Length
  split <;> omega

theorem selectedV7139Limit {n e f : ℕ} (hn : n ≤ 20) (h : 17 ≤ e+2*f)
    (c : Q₀ → Fin n → H₆) : ¬ SelectedV7139Mixed e f c := by
  intro ok
  have b := selectedV7139Plotkin c ((selectedV7139Distance c).mp ok)
  omega
end Mixed

section Signs
local notation "S₀" => SelectedV7138Sign

-- Universal in the nonzero weights; allowing fewer signs fails for all-ones inputs.
theorem selectedV7139Signs :
    (∀ a b c d : F₅, a ≠ 0 → b ≠ 0 → c ≠ 0 → d ≠ 0 → ∀ t : F₅,
      ∃ i j k l, S₀ i a + S₀ j b + S₀ k c + S₀ l d = t) ∧
    (∀ i j k, S₀ i 1 + S₀ j 1 + S₀ k 1 ≠ 0) ∧
    (∀ i j, S₀ i 1 + S₀ j 1 ≠ 1) ∧ (∀ i, S₀ i 1 ≠ 0) :=
  ⟨selectedV7138Four,by decide,by decide,by decide⟩

-- A two-bit model of four images. Four independent signs form a PAIR of such models.
def SelectedV7139Pair : (Bool × Bool × Bool × Bool) ≃ ((Bool × Bool) × (Bool × Bool)) where
  toFun x := ((x.1,x.2.1),x.2.2)
  invFun x := (x.1.1,x.1.2,x.2)
  left_inv _ := rfl
  right_inv _ := rfl

theorem selectedV7139Images :
    Fintype.card (Bool × Bool) = 4 ∧
    Fintype.card (Bool × Bool × Bool × Bool) = 16 ∧
    (∀ x : Bool × Bool × Bool × Bool,
      SelectedV7139Pair (!x.1,!x.2.1,!x.2.2.1,!x.2.2.2) =
        ((!x.1,!x.2.1),(!x.2.2.1,!x.2.2.2))) ∧
    ¬ ∃ f : Bool × Bool → F₅, Function.Surjective f := by
  refine ⟨by decide,by decide,fun _ => rfl,?_⟩
  rintro ⟨f,h⟩
  have u := Fintype.card_le_of_surjective f h
  simp at u

section RealImages
open KUOS.Architecture.C60StrictPolarReal

def SelectedV7139Flags : (Bool × Bool × Bool × Bool) ≃ (C60FourImage × C60FourImage) :=
  SelectedV7139Pair.trans (Equiv.prodCongr flagsEquiv flagsEquiv)

theorem selectedV7139Physical (e f : Edge) :
    Function.Injective (fun x : Bool × Bool × Bool × Bool =>
      (c60FourImageActualFlag e (SelectedV7139Flags x).1,
       c60FourImageActualFlag f (SelectedV7139Flags x).2)) := by
  intro x y h
  apply SelectedV7139Flags.injective
  exact Prod.ext (c60FourImageActualFlag_injective e (congrArg Prod.fst h))
    (c60FourImageActualFlag_injective f (congrArg Prod.snd h))

theorem selectedV7139Tune (a b c d : F₅) (ha : a ≠ 0) (hb : b ≠ 0)
    (hc : c ≠ 0) (hd : d ≠ 0) (t : F₅) :
    ∃ x y : C60FourImage, S₀ (flagsEquiv.symm x).1 a + S₀ (flagsEquiv.symm x).2 b +
      S₀ (flagsEquiv.symm y).1 c + S₀ (flagsEquiv.symm y).2 d = t := by
  obtain ⟨i,j,k,l,h⟩ := selectedV7138Four a b c d ha hb hc hd t
  exact ⟨flagsEquiv (i,j),flagsEquiv (k,l),by simpa only [Equiv.symm_apply_apply] using h⟩
end RealImages

-- No orientation is selected globally: the plus and minus branches can exchange.
theorem selectedV7139Phase (d : D₆₀ → Dart) (p : B₀ ↪ Vertex)
    (bij : Function.Bijective d) (loc : ∀ i, (d i).endpoint = p (B₁₂ i))
    (cyc : SelectedV7136Cyclic d) (r : D₆₀ → List Edge)
    (run : ∀ i, SelectedV7135Walk (r i) (d i) = some (d (i+1)))
    (i : D₆₀) (hit : i ∈ SelectedV7134Hits d) :
    5 ≤ (r (i+24)).length ∧ 5 ≤ (r (i+36)).length ∧
    ∃ v k, d i = Pnt v k ∧
      ((d (i+24) = Pnt v (controlPhase k) ∧ d (i+36) = Pnt v (k-2)) ∨
       (d (i+36) = Pnt v (controlPhase k) ∧ d (i+24) = Pnt v (k-2))) ∧
      rotation 2 k = rotation 1 (rotation 1 k) ∧
      directControlPath k ≠ twoGenerationPath k ∧
      pathShift (directControlPath k) ≠ pathShift (twoGenerationPath k) := by
  obtain ⟨v,k,a,b⟩ := cyc i
  obtain ⟨w,l,c,e⟩ := selectedV7137Mirror d cyc i
  have eq : Pnt v k = Pnt w l := a.symm.trans c
  have q := congrArg Dart.endpoint eq
  rw [selectedV7136Ports.1,selectedV7136Ports.1] at q
  subst w
  obtain rfl := selectedV7136Ports.2.1 _ _ _ eq
  have ne : d (i+24) ≠ d (i+36) :=
    bij.1.ne ((show ∀ j : D₆₀, j+24 ≠ j+36 by decide) i)
  refine ⟨selectedV7136Trade d p loc cyc r run i hit,selectedV7137Reverse d p loc cyc r run i hit,
    v,k,a,?_,rotation_control_eq_generation_twice k,directControlPath_ne_twoGenerationPath k,
    (direct_control_two_generations_observation k).2⟩
  rcases b with b|b <;> rcases e with e|e
  · exact False.elim (ne (b.trans e.symm))
  · exact Or.inl ⟨b,e⟩
  · exact Or.inr ⟨e,b⟩
  · exact False.elim (ne (b.trans e.symm))
end Signs

-- Signed port digits -3,-1,1,3 and the cyclic autocorrelations at lags 1 and 2.
def SelectedV7139Digit (w j : ℕ) : ℤ :=
  2 * (((w >>> (2*(j%12)))%4 : ℕ) : ℤ) - 3

def SelectedV7139Lag (w d : ℕ) :=
  ∑ j : Fin 12, SelectedV7139Digit w j.val * SelectedV7139Digit w (j.val+d)

def SelectedV7139Signal (w : ℕ) := (SelectedV7139Lag w 1,SelectedV7139Lag w 2)

local notation "Keys₀" => SelectedV7134Orbits 5 SelectedV7134Ico

def SelectedV7139Reps : Finset ℕ := [1487211,1494123,1495851,1496283,1536375,1543287,1544907,1545015,1696158,1782195,1782222,1788702,1789134,1881246,1892814,1951926,1973790].toFinset

set_option maxHeartbeats 800000000 in
theorem selectedV7139Keys : Keys₀ ⊆ SelectedV7139Reps := by
  decide +kernel

set_option maxHeartbeats 800000000 in
theorem selectedV7139Orbits :
    Set.InjOn SelectedV7139Signal (↑Keys₀ : Set ℕ) := by
  have h : (SelectedV7139Reps.image SelectedV7139Signal).card = SelectedV7139Reps.card := by
    decide +kernel
  intro x hx y hy e
  exact (Finset.card_image_iff.mp h) (selectedV7139Keys hx) (selectedV7139Keys hy) e

theorem selectedV7139Identify (x y : ℕ) (hx : x ∈ Keys₀) (hy : y ∈ Keys₀) :
    SelectedV7139Signal x = SelectedV7139Signal y ↔ x = y :=
  ⟨fun h => selectedV7139Orbits hx hy h,fun h => congrArg _ h⟩

section Dynamic
open KUOS.Architecture.DependentOriginationEtaV155
variable {C : Type} [Category.{0} C] {X : C} {G : (X ⟶ X) → Prop}
    (i : SelectedV7133Fork G) {I : Type} (live : ℕ → I → Set ℕ) (keep : ℕ → I → Prop)

-- A word may be covered across time, with different observers surviving each epoch.
theorem selectedV7139Window :
    (∃ dec, Function.LeftInverse dec
      (jointReads i (fun a : {z : ℕ × I // keep z.1 z.2} => live a.val.1 a.val.2))) ↔
        ∀ n, ∃ t j, keep t j ∧ n ∈ live t j := by
  rw [survivingReads i (fun z : ℕ × I => live z.1 z.2) (fun z => keep z.1 z.2)]
  constructor
  · intro h n
    obtain ⟨⟨t,j⟩,a,b⟩ := h n
    exact ⟨t,j,a,b⟩
  · intro h n
    obtain ⟨t,j,a,b⟩ := h n
    exact ⟨(t,j),a,b⟩

-- Reconstruct arrows from locally realized readings. Identity, composition and
-- the comparison are checked only on live observations.
variable {A B : Type} [Category.{0} A] [Category.{0} B] (F : A ⥤ B)
    (o : B → A) (e : ∀ Y, Y ≅ o (F.obj Y))
    (code : ∀ {Y Z : B}, (o Y ⟶ o Z) → List Bool)
    (data : ∀ {Y Z : B}, (Y ⟶ Z) → List Bool)

def SelectedV7139Read (w : List Bool) :=
  jointReads i (fun a : {z : ℕ × I // keep z.1 z.2} => live a.val.1 a.val.2) w

local notation "Read₀" => SelectedV7139Read i live keep

include e in
theorem selectedV7139Functor
    (cover : ∀ n, ∃ t j, keep t j ∧ n ∈ live t j)
    (faith : ∀ Y Z : B, Function.Injective (@code Y Z))
    (realize : ∀ {Y Z : B} (f : Y ⟶ Z), ∃ g : o Y ⟶ o Z,
      Read₀ (@code Y Z g) = Read₀ (data f))
    (unit : ∀ Y : B, Read₀ (@code Y Y (𝟙 (o Y))) = Read₀ (data (𝟙 Y)))
    (comp : ∀ {Y Z W : B} (f : Y ⟶ Z) (g : Z ⟶ W) (a : o Y ⟶ o Z) (b : o Z ⟶ o W),
      Read₀ (@code Y Z a) = Read₀ (data f) → Read₀ (@code Z W b) = Read₀ (data g) →
      Read₀ (@code Y W (a ≫ b)) = Read₀ (data (f ≫ g)))
    (compare : ∀ {Y Z : A} (f : Y ⟶ Z),
      Read₀ (@code (F.obj Y) (F.obj Z) ((e Y).inv ≫ f ≫ (e Z).hom)) = Read₀ (data (F.map f))) :
    ∃ L : B ⥤ A, Nonempty (𝟭 A ≅ F ⋙ L) ∧
      (∀ Y, L.obj Y = o Y) ∧ SelectedV7135Local F := by
  obtain ⟨dec,h⟩ := (selectedV7139Window i live keep).mpr cover
  let r := fun {Y Z : B} (f : Y ⟶ Z) => Classical.choose (realize f)
  have ok {Y Z : B} (f : Y ⟶ Z) : Read₀ (@code Y Z (r f)) = Read₀ (data f) :=
    Classical.choose_spec (realize f)
  have unique {Y Z : B} (f : Y ⟶ Z) (g : o Y ⟶ o Z)
      (hg : Read₀ (@code Y Z g) = Read₀ (data f)) : r f = g :=
    faith Y Z (h.injective ((ok f).trans hg.symm))
  let L : B ⥤ A := {
    obj := o
    map := fun f => r f
    map_id := fun Y => unique _ _ (unit Y)
    map_comp := fun f g => unique _ _ (comp f g _ _ (ok f) (ok g)) }
  have iso : 𝟭 A ≅ F ⋙ L := by
    refine NatIso.ofComponents e ?_
    intro Y Z f
    change f ≫ (e Z).hom = (e Y).hom ≫ r (F.map f)
    rw [unique _ _ (compare f),← Category.assoc,Iso.hom_inv_id,Category.id_comp]
  exact ⟨L,⟨iso⟩,fun _ => rfl,(selectedV7135Retract F).2 ⟨L,⟨iso⟩⟩⟩
end Dynamic

#print axioms SelectedV7139Allowed
#print axioms SelectedV7139Reach
#print axioms selectedV7139Prefix
#print axioms selectedV7139Reach
#print axioms SelectedV7139Accept
#print axioms selectedV7139Criterion
#print axioms selectedV7139Plan
#print axioms selectedV7139Safe
#print axioms selectedV7139Eventually
#print axioms selectedV7139Retry
#print axioms selectedV7139Stop
#print axioms SelectedV7139Masked
#print axioms SelectedV7139Mixed
#print axioms SelectedV7139Sep
#print axioms selectedV7139Distance
#print axioms selectedV7139Lower
#print axioms selectedV7139Plotkin
#print axioms SelectedV7139Nine
#print axioms selectedV7139Two
#print axioms SelectedV7139Length
#print axioms selectedV7139Code
#print axioms selectedV7139Minimum
#print axioms selectedV7139Limit
#print axioms selectedV7139Signs
#print axioms SelectedV7139Pair
#print axioms selectedV7139Images
#print axioms SelectedV7139Flags
#print axioms selectedV7139Physical
#print axioms selectedV7139Tune
#print axioms selectedV7139Phase
#print axioms SelectedV7139Digit
#print axioms SelectedV7139Lag
#print axioms SelectedV7139Signal
#print axioms SelectedV7139Reps
#print axioms selectedV7139Keys
#print axioms selectedV7139Orbits
#print axioms selectedV7139Identify
#print axioms selectedV7139Window
#print axioms SelectedV7139Read
#print axioms selectedV7139Functor

end
end KUOS.Architecture.QiC60SharedEdgeV7139
