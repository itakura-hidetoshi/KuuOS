import KUOS.Architecture.QiC60PlacementV7_142

/-! Oriented clock optimization, pole symmetries and time-varying descent.
Copyright Hidetoshi Itakura. Exhaustive orbit classification is external to Lean. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7143
open KUOS.Architecture.QiC60SharedEdgeV7142
open KUOS.Architecture.QiC60SharedEdgeV7141
open KUOS.Architecture.QiC60SharedEdgeV7140
open KUOS.Architecture.DependentOriginationEtaV137 (spread)
open KUOS.Architecture.QiC60SharedEdgeV7139
open KUOS.Architecture.DependentOriginationEtaV155
open KUOS.Architecture.C60StrictPolarReal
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
set_option maxHeartbeats 180000000
noncomputable section



local notation "L₆" => Fin 6 → Bool
local notation "P₂" => Polygon × Bool
local notation "B₅" => Bool × Bool × Bool × Bool × Bool


local notation "Ex₂" => SelectedV7141Exchange
local notation "Bk₂" => SelectedV7141Back
local notation "Ch₂" => SelectedV7140Change
local notation "Op₂" => SelectedV7140Opp
local notation "W₂" => SelectedV7134Optimal


local notation "Y₆" => (Bool × Bool × Bool) × (Bool × Bool × Bool)
local notation "Port₃" => Fin 3 × Bool
local notation "Tick₃" => Fin 60
local notation "One₃" => SelectedV7142One
local notation "Score₃" => SelectedV7142Score
local notation "Ext₃" => SelectedV7142Extend
local notation "Wire₃" => SelectedV7142Wire

def SelectedV7143Parity (x : L₆) : Bool :=
  (((((x 0 != x 1) != x 2) != x 3) != x 4) != x 5)

local notation "Par₃" => SelectedV7143Parity

theorem selectedV7143Parity (x : L₆) (j : Fin 6) :
    Par₃ (Op₂ x) = Par₃ x ∧ Par₃ (Ch₂ j x) = !(Par₃ x) := by
  obtain ⟨y,rfl⟩ := SelectedV7140Lines.surjective x
  exact (show ∀ (z : Y₆) (i : Fin 6), Par₃ (Op₂ (SelectedV7140Lines z)) =
    Par₃ (SelectedV7140Lines z) ∧ Par₃ (Ch₂ i (SelectedV7140Lines z)) =
    !(Par₃ (SelectedV7140Lines z)) by decide +kernel) y j

theorem selectedV7143Balanced (q : Polygon → (L₆)) (h : Function.Bijective (Ext₃ q)) :
    (∑ f, (Par₃ (q f)).toNat) = 16 := by
  let g := fun z : L₆ => (Par₃ z).toNat
  have t : (∑ z : L₆, g z) = 32 := by
    rw [← Equiv.sum_comp SelectedV7140Lines g]
    unfold g
    decide +kernel
  rw [← Equiv.sum_comp (Equiv.ofBijective _ h) g,Fintype.sum_prod_type] at t
  have u (f : Polygon) : (∑ b : Bool, g (Ext₃ q (f,b))) = 2 * (Par₃ (q f)).toNat := by
    have e (b : Bool) : g (Ext₃ q (f,b)) = (Par₃ (q f)).toNat := by
      cases b
      · rfl
      · exact congrArg Bool.toNat (selectedV7143Parity _ 0).1
    simp [e]
  change (∑ f, ∑ b : Bool, g (Ext₃ q (f,b))) = 32 at t
  simp_rw [u] at t
  rw [← Finset.mul_sum] at t
  omega

def SelectedV7143Cut (c : Polygon → Bool) (e : Edge) : ℕ :=
  (c (faceAt e false) != c (faceAt e true)).toNat

def SelectedV7143Mono (c : Polygon → Bool) (a : AroundEdge) : ℕ :=
  if c (faceAt (Wire₃ (a,0)).1 false) = c (faceAt (Wire₃ (a,0)).1 true) ∧
     c (faceAt (Wire₃ (a,0)).1 false) = c (faceAt (Wire₃ (a,1)).1 true) then 1 else 0

theorem selectedV7143Count (c : Polygon → Bool) :
    (∑ e, SelectedV7143Cut c e) + (∑ a, SelectedV7143Mono c a) = 60 := by
  let s := SelectedV7143Cut c
  have u (a : AroundEdge) :
      (∑ j : Fin 3, s (Wire₃ (a,j)).1) + 2 * SelectedV7143Mono c a = 2 := by
    rw [Fin.sum_univ_three]
    unfold s SelectedV7143Cut SelectedV7143Mono
    obtain ⟨p,h⟩ := selectedV7142Corners a
    rw [← p]
    have t : ∀ x y z : Bool, (x != y).toNat + (x != z).toNat + (y != z).toNat +
        2 * (if x = y ∧ x = z then 1 else 0) = 2 := by decide
    rcases h with ⟨a,b⟩|⟨a,b⟩
    · rw [a,b]
      exact t _ _ _
    · rw [a,b]
      exact (show ∀ x y z : Bool, (x != y).toNat + (x != z).toNat + (z != y).toNat +
        2 * (if x = y ∧ x = z then 1 else 0) = 2 by decide) _ _ _
  have k : (∑ z : Link, s z.1) + 2 * (∑ a, SelectedV7143Mono c a) = 120 := by
    rw [← Equiv.sum_comp SelectedV7142Wires (fun z : Link => s z.1),Fintype.sum_prod_type,
      Finset.mul_sum,← Finset.sum_add_distrib]
    change (∑ a, ((∑ j : Fin 3, s (Wire₃ (a,j)).1) + 2 * SelectedV7143Mono c a)) = 120
    simp_rw [u]
    rw [Finset.sum_const,Finset.card_univ,show Fintype.card AroundEdge = 60 by decide]
    rfl
  rw [Fintype.sum_prod_type] at k
  simp only [Finset.sum_const,Finset.card_univ,Fintype.card_bool,smul_eq_mul,
    ← Finset.mul_sum] at k
  change (∑ e, s e) + _ = 60
  omega

theorem selectedV7143Reduction (q : Polygon → (L₆)) (bij : Function.Bijective (Ext₃ q))
    (high : 57 ≤ Score₃ q) :
    (∑ f, (Par₃ (q f)).toNat) = 16 ∧
    (∑ a, SelectedV7143Mono (Par₃ ∘ q) a) ≤ 3 ∧
    ∃ S : Finset Edge, S.card = 57 ∧ ∀ e ∈ S, SelectedV7143Cut (Par₃ ∘ q) e = 1 ∧
      ∃ j, Ch₂ j (q (faceAt e false)) = q (faceAt e true) := by
  let A := fun e : Edge => ∃ i : Fin 6, ∀ j, Ch₂ i (q (faceAt e false)) j = q (faceAt e true) j
  have r (e : Edge) (a : A e) : SelectedV7143Cut (Par₃ ∘ q) e = 1 := by
    obtain ⟨i,v⟩ := a
    simp only [SelectedV7143Cut,Function.comp_apply,← funext v,(selectedV7143Parity _ i).2]
    cases Par₃ (q (faceAt e false)) <;> rfl
  have le : Score₃ q ≤ ∑ e, SelectedV7143Cut (Par₃ ∘ q) e := by
    apply Finset.sum_le_sum
    intro e _
    unfold SelectedV7142One
    split
    · rename_i a
      exact (r e a).symm.le
    · exact Nat.zero_le _
  have t := selectedV7143Count (Par₃ ∘ q)
  refine ⟨selectedV7143Balanced q bij,by omega,?_⟩
  unfold SelectedV7142Score SelectedV7142One at high
  rw [Finset.sum_boole,Nat.cast_id] at high
  obtain ⟨S,sub,k⟩ := Finset.exists_subset_card_eq high
  refine ⟨S,k,?_⟩
  intro e he
  have a := (Finset.mem_filter.mp (sub he)).2
  exact ⟨r e a,a.imp (fun _ => funext)⟩


def SelectedV7143Key : Polygon → ℕ
  | .pentagon .north => 0
  | .pentagon .south => 1
  | .pentagon (.upper i) => 2+i.val
  | .pentagon (.lower i) => 7+i.val
  | .hexagon (.top i) => 12+i.val
  | .hexagon (.bottom i) => 17+i.val
  | .hexagon (.beltUpper i) => 22+i.val
  | .hexagon (.beltLower i) => 27+i.val

def SelectedV7143Word (n : ℕ) (f : Polygon) : L₆ :=
  fun i => n.testBit (6*SelectedV7143Key f + i.val)

def SelectedV7143Best := SelectedV7143Word 5542750704795116717262223591592308658113989304469777124224
def SelectedV7143Strict := SelectedV7143Word 3251780462035496530533729581653239327264485171845524509713
def SelectedV7143Mask : L₆ := fun i => (46 : ℕ).testBit i.val

local notation "Best₃" => SelectedV7143Best
local notation "Strict₃" => SelectedV7143Strict
local notation "Sig₃" => SelectedV7142Signed
local notation "Pole₃" => SelectedV7141Pole

theorem selectedV7143Best :
    Function.Bijective (Ext₃ Best₃) ∧ Score₃ Best₃ = 56 ∧
    ∀ f, Best₃ (Pole₃ f) = Sig₃ (Equiv.swap 2 3) SelectedV7143Mask (Best₃ f) := by
  have h : ∀ x y : P₂, (∀ i, Ext₃ Best₃ x i = Ext₃ Best₃ y i) → x = y := by decide +kernel
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun x y e => h x y (congrFun e),
    selectedV7141Count.1.trans (selectedV7140SixtyFour.1.symm.trans
      (Fintype.card_congr SelectedV7140Lines))⟩,by decide +kernel,?_⟩
  have t : ∀ f i, Best₃ (Pole₃ f) i = Sig₃ (Equiv.swap 2 3) SelectedV7143Mask (Best₃ f) i := by decide +kernel
  exact fun f => funext (t f)

theorem selectedV7143Strict :
    Function.Bijective (Ext₃ Strict₃) ∧ Score₃ Strict₃ = 50 ∧
    ∀ f, Strict₃ (Pole₃ f) = Ch₂ 0 (Strict₃ f) := by
  have h : ∀ x y : P₂, (∀ i, Ext₃ Strict₃ x i = Ext₃ Strict₃ y i) → x = y := by decide +kernel
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun x y e => h x y (congrFun e),
    selectedV7141Count.1.trans (selectedV7140SixtyFour.1.symm.trans
      (Fintype.card_congr SelectedV7140Lines))⟩,by decide +kernel,?_⟩
  have t : ∀ f i, Strict₃ (Pole₃ f) i = Ch₂ 0 (Strict₃ f) i := by decide +kernel
  exact fun f => funext (t f)

local notation "Old₃" => SelectedV7141Chart SelectedV7142Layout

theorem selectedV7143Distinct :
    Score₃ (fun f => Old₃ (f,false)) = Score₃ Best₃ ∧
    (fun f => Old₃ (f,false)) ≠ Best₃ := by
  refine ⟨(selectedV7142Witness false).trans selectedV7143Best.2.1.symm,?_⟩
  intro e
  apply selectedV7142Broken
  exact ⟨Equiv.swap 2 3,SelectedV7143Mask,fun f =>
    (congrFun e (Pole₃ f)).trans ((selectedV7143Best.2.2 f).trans
      (congrArg (Sig₃ (Equiv.swap 2 3) SelectedV7143Mask) (congrFun e f).symm))⟩

theorem selectedV7143Faithful (q : Polygon → (L₆)) (h : Function.Bijective (Ext₃ q))
    (g : Equiv.Perm Polygon) (σ τ : Equiv.Perm (Fin 6)) (a b : L₆)
    (s : ∀ f, q (g f) = Sig₃ σ a (q f)) (t : ∀ f, q (g f) = Sig₃ τ b (q f)) :
    σ = τ ∧ a = b := by
  have e (z : L₆) (i : Fin 6) : (a i != z (σ i)) = (b i != z (τ i)) := by
    obtain ⟨⟨f,u⟩,rfl⟩ := h.2 z
    have k := congrFun ((s f).symm.trans (t f)) i
    cases u
    · exact k
    · exact (show ∀ w x y v : Bool, (w != x) = (y != v) →
        (w != !x) = (y != !v) by decide) _ _ _ _ k
  have m : a = b := by funext i; simpa using e (fun _ => false) i
  subst b
  refine ⟨Equiv.ext fun i => ?_,rfl⟩
  by_contra bad
  have k := e (fun j => decide (σ i = j)) i
  cases u : a i <;> simp [u,bad] at k

def SelectedV7143Line : (Port₃) ≃ Fin 6 where
  toFun p := ⟨if p.2 then 5-p.1.val else p.1.val,by split <;> omega⟩
  invFun i := (⟨if i.val < 3 then i.val else 5-i.val,by split <;> omega⟩,decide (3 ≤ i.val))
  left_inv := by decide
  right_inv := by decide

local notation "Line₃" => SelectedV7143Line
local notation "Read₃" => SelectedV7142Port

theorem selectedV7143Line (t : Tick₃) (z : P₂) :
    (∀ p : Port₃, Line₃ (p.1,!p.2) = Fin.rev (Line₃ p)) ∧
    (dartOnFace (W₂ t) z.1 ↔ ∃! j, Read₃ t (SelectedV7143Line.symm j) = Old₃ z) := by
  refine ⟨by decide +kernel,?_⟩
  rw [(selectedV7142Incidence t).2]
  constructor
  · rintro ⟨p,h⟩
    refine ⟨Line₃ p,(congrArg (Read₃ t) (SelectedV7143Line.symm_apply_apply p)).trans h,fun j e => ?_⟩
    exact SelectedV7143Line.symm_apply_eq.mp ((selectedV7142Incidence t).1 (e.trans h.symm))
  · rintro ⟨j,h,_⟩
    exact ⟨_,h⟩

theorem selectedV7143NoFixed (f : (Port₃) ≃ Fin 6) :
    ¬ ∀ p : Port₃, f (Equiv.swap 1 2 p.1,p.2) = f p := by
  intro h
  exact (by decide : (Equiv.swap 1 2 (1 : Fin 3),false) ≠ (1,false)) (f.injective (h (1,false)))

local notation "Plan₃" => Fin 60 → (Port₃)

def SelectedV7143Plan (t : Tick₃) : Port₃ :=
  (⟨((437159763011825124029430955460927630769451068361654544 : ℕ) >>> (3*t.val+1)) % 4 % 3,by omega⟩,
    (437159763011825124029430955460927630769451068361654544 : ℕ).testBit (3*t.val))

def SelectedV7143Potential (t : Tick₃) (p : Port₃) : ℕ :=
  ((1454757403014510972678056827026503934228229011145806174650697951151901091235619993766586620116131333473565148951346844892021777502259671040500760373754285249725987488365072685999429297304243608189235378951194034478982834941255299191279894541335533567457629831026335491198351567312294215181885670066643523868692309922565196130743727504444243014144514085218379010109076297514118241764406058522086658336364927577799236226314990125214334139863011387753120033937908440300214240614449334736535996800486479139977433793311558762087829802510543863956182944059228972587963313533010203611081291575849185935402103597733281473130430572461602872143319904748955858767869350430661581190478529423926539301856059103278486662235822010425523487771748881284454139090586812620792723739011247708951241326134358290426842471641730310426809963871685694374665614630588799090562366649346121985053637868608106291108820349779777453925375914390822693957762472731672654929144862818973528854182153461039214808 : ℕ) >>> (9*(6*t.val+2*p.1.val+p.2.toNat))) % 512

def SelectedV7143Cost (t : Tick₃) (p q : Port₃) : ℕ :=
  ∑ i : Fin 6, (Read₃ t p i != Read₃ (t+1) q i).toNat

def SelectedV7143Total (p : Plan₃) : ℕ :=
  ∑ t, SelectedV7143Cost t (p t) (p (t+1))

local notation "D₃" => SelectedV7143Potential
local notation "Cost₃" => SelectedV7143Cost
local notation "Total₃" => SelectedV7143Total

set_option maxHeartbeats 600000000 in
theorem selectedV7143Bellman : ∀ (t : Tick₃) (p q : Port₃),
    D₃ (t+1) q + 66 ≤ D₃ t p + 60 * Cost₃ t p q := by decide +kernel

theorem selectedV7143Minimum : IsLeast (Set.range Total₃) 66 := by
  refine ⟨⟨SelectedV7143Plan,by decide +kernel⟩,?_⟩
  rintro _ ⟨p,rfl⟩
  let shift : Equiv.Perm (Fin 60) := {
    toFun := fun i => i+1
    invFun := fun i => i-1
    left_inv := fun i => add_sub_cancel_right i 1
    right_inv := fun i => sub_add_cancel i 1 }
  have k := Finset.sum_le_sum (s := Finset.univ)
    (fun t _ => selectedV7143Bellman t (p t) (p (t+1)))
  have sh : (∑ t : Tick₃, D₃ (t+1) (p (t+1))) = ∑ t : Tick₃, D₃ t (p t) :=
    Equiv.sum_comp shift (fun t => D₃ t (p t))
  rw [Finset.sum_add_distrib,Finset.sum_add_distrib,sh,← Finset.mul_sum,
    Finset.sum_const,Finset.card_univ,Fintype.card_fin,smul_eq_mul] at k
  unfold SelectedV7143Total
  omega

theorem selectedV7143Clock (order : (Y₆) ≃ Fin 64) (x : Tick₃ × (Y₆)) (a : Fin 24) (n : ℕ) :
    (SelectedV7142Season ⟨(a.val+n)%24,by omega⟩ = SelectedV7142Season a ∧
      SelectedV7140Clock order x n = x) ↔ 960 ∣ n := by
  rw [selectedV7142Period,selectedV7140Period]
  exact ⟨And.right,fun h => ⟨dvd_trans (by decide : 24 ∣ 960) h,h⟩⟩

def SelectedV7143Choose (p q : Plan₃) : Plan₃ :=
  if Total₃ q < Total₃ p then q else p

theorem selectedV7143Converge (x proposal : ℕ → (Plan₃))
    (step : ∀ n, x (n+1) = SelectedV7143Choose (x n) (proposal n))
    (fair : ∃ n, Total₃ (proposal n) = 66) :
    ∃ N, Total₃ (x N) = 66 ∧ ∀ n ≥ N, x n = x N := by
  obtain ⟨k,h⟩ := fair
  have low (p : Plan₃) : 66 ≤ Total₃ p := selectedV7143Minimum.2 ⟨p,rfl⟩
  have e : Total₃ (x (k+1)) = 66 := by
    rw [step,SelectedV7143Choose]
    split
    · exact h
    · have := low (x k)
      omega
  refine ⟨k+1,e,?_⟩
  intro n hn
  induction n,hn using Nat.le_induction with
  | base => rfl
  | succ n _ ih =>
    rw [step,ih,SelectedV7143Choose,if_neg (by rw [e]; exact Nat.not_lt.mpr (low _))]

theorem selectedV7143Action (p : Plan₃) (i : Tick₃) :
    SelectedV7135Walk (SelectedV7135Road i) (W₂ i) = some (W₂ (i+1)) ∧
    ∀ j, SelectedV7142Step i (p i) (p (i+1)) j ↔
      Ch₂ j (Read₃ i (p i)) = Read₃ (i+1) (p (i+1)) := by
  have h := (selectedV7135Roads i).1
  exact ⟨h,fun _ => ⟨And.right,fun a => ⟨h,a⟩⟩⟩

local notation "Hist₃" => ℕ → Polygon → Bool
local notation "Ga₃" => SelectedV7141Gauge
local notation "Eta₃" => SelectedV7140Eta

theorem selectedV7143Gauge {I : Type} (U : ℕ → I → Set Polygon)
    (cover : ∀ t f, ∃ i, f ∈ U t i) (p x q y : Hist₃) :
    (∀ t i, Eta₃ (U t i) (Ga₃ (p t) (x t)) = Eta₃ (U t i) (Ga₃ (q t) (y t))) ↔
    ∃! d : Hist₃, ∀ t, q t = Ga₃ (d t) (p t) ∧ y t = Ga₃ (d t) (x t) := by
  constructor
  · intro h
    refine ⟨fun t => Ga₃ (p t) (q t),?_,?_⟩
    · intro t
      have k := (selectedV7140Cover (U t)).mpr (cover t) _ _ (h t)
      exact ⟨funext fun f => (show ∀ a b : Bool, b = ((a != b) != a) by decide) _ _,
        funext fun f => (show ∀ a b c d : Bool, (a != b) = (c != d) →
          d = ((a != c) != b) by decide) _ _ _ _ (congrFun k f)⟩
    · intro d hd
      funext t f
      exact (show ∀ a b c : Bool, c = (a != b) → a = (b != c) by decide)
        _ _ _ (congrFun (hd t).1 f)
  · rintro ⟨d,h,_⟩ t i
    rw [(h t).1,(h t).2]
    apply congrArg (Eta₃ (U t i))
    funext f
    exact (show ∀ a b c : Bool, (a != b) = ((c != a) != (c != b)) by decide)
      (p t f) (x t f) (d t f)

theorem selectedV7143Recover {I : Type} (U : ℕ → I → Set Polygon)
    (cover : ∀ t f, ∃ i, f ∈ U t i) (p x q y : Hist₃)
    (initial : p 0 = q 0)
    (drift : ∀ t, Ga₃ (p t) (p (t+1)) = Ga₃ (q t) (q (t+1)))
    (obs : ∀ t i, Eta₃ (U t i) (Ga₃ (p t) (x t)) = Eta₃ (U t i) (Ga₃ (q t) (y t))) :
    p = q ∧ x = y := by
  have e : p = q := by
    funext t
    induction t with
    | zero => exact initial
    | succ t ih =>
      have k := drift t
      rw [ih] at k
      exact funext fun f => (show ∀ a b c : Bool, (a != b) = (a != c) → b = c by decide)
        _ _ _ (congrFun k f)
  subst q
  refine ⟨rfl,?_⟩
  funext t f
  have k := (selectedV7140Cover (U t)).mpr (cover t) _ _ (obs t)
  exact (show ∀ a b c : Bool, (a != b) = (a != c) → b = c by decide) _ _ _ (congrFun k f)

-- Two cubic rotations, verified on actual shared edges.
def SelectedV7143Turn (u : Bool) (f : Polygon) : Polygon :=
  let row : List Polygon := if u then
    [.pentagon (.upper 0),.pentagon (.lower 2),.pentagon (.upper 4),.pentagon (.lower 4),.pentagon (.lower 0),.pentagon (.upper 1),.pentagon .north,.pentagon (.lower 3),.pentagon .south,.pentagon (.lower 1),.pentagon (.upper 2),.pentagon (.upper 3),.hexagon (.beltUpper 4),.hexagon (.beltLower 4),.hexagon (.beltUpper 0),.hexagon (.top 0),.hexagon (.top 4),.hexagon (.bottom 2),.hexagon (.bottom 1),.hexagon (.beltLower 1),.hexagon (.beltUpper 2),.hexagon (.beltLower 2),.hexagon (.beltLower 3),.hexagon (.bottom 4),.hexagon (.beltLower 0),.hexagon (.top 1),.hexagon (.top 3),.hexagon (.bottom 3),.hexagon (.bottom 0),.hexagon (.beltUpper 1),.hexagon (.top 2),.hexagon (.beltUpper 3)] else
    [.pentagon (.upper 0),.pentagon (.lower 2),.pentagon (.upper 1),.pentagon .north,.pentagon (.upper 4),.pentagon (.lower 4),.pentagon (.lower 0),.pentagon (.upper 2),.pentagon (.upper 3),.pentagon (.lower 3),.pentagon .south,.pentagon (.lower 1),.hexagon (.top 0),.hexagon (.top 4),.hexagon (.beltUpper 4),.hexagon (.beltLower 4),.hexagon (.beltUpper 0),.hexagon (.beltUpper 2),.hexagon (.beltLower 2),.hexagon (.bottom 2),.hexagon (.bottom 1),.hexagon (.beltLower 1),.hexagon (.top 1),.hexagon (.top 3),.hexagon (.beltLower 3),.hexagon (.bottom 4),.hexagon (.beltLower 0),.hexagon (.top 2),.hexagon (.beltUpper 3),.hexagon (.bottom 3),.hexagon (.bottom 0),.hexagon (.beltUpper 1)]
  row.getD (SelectedV7143Key f) f

def SelectedV7143Base : Polygon → Polygon
  | .pentagon _ => .pentagon .north
  | .hexagon _ => .hexagon (.top 0)

def SelectedV7143Path (f : Polygon) : List Bool :=
  let rows : List (List Bool) := [[],[false,true,false,true,false],[false],[false,false],[false,true,false,false],[false,false,true,true],[false,true],[false,true,false],[false,false,true,false],[false,true,false,true,false,false],[false,true,false,true],[false,false,true],[],[true,false,false,true,false],[true,false,false],[true,true],[true,false,false,true,false,false],[true,false,false,true,true,false],[true,false,true,false],[true,false,false,true,true,false,true],[true,false,true],[true,true,false,false,true],[true,false,false,true],[true,true,false,false],[true,false,true,true],[true,true,false,true],[true],[true,false],[true,true,false,false,true,false],[true,false,true,false,false],[true,false,false,true,true],[true,true,false]]
  rows.getD (SelectedV7143Key f) []

local notation "Turn₃" => SelectedV7143Turn
local notation "Base₃" => SelectedV7143Base

def SelectedV7143Preserves (g : Polygon → Polygon) : Prop :=
  ∀ e : Edge, ∃ d : Edge, ∃ b : Bool,
    g (faceAt e false) = faceAt d b ∧ g (faceAt e true) = faceAt d (!b)

theorem selectedV7143Rotations :
    (∀ u, SelectedV7143Preserves (Turn₃ u)) ∧
    (∀ u f, Turn₃ u (Turn₃ u (Turn₃ u f)) = f) ∧
    ∀ f, (SelectedV7143Path f).foldl (fun z u => Turn₃ u z) (Base₃ f) = f := by
  unfold SelectedV7143Preserves
  decide +kernel

theorem selectedV7143Sign (σ : Equiv.Perm (Fin 6)) (b x : L₆) :
    Par₃ (Sig₃ σ b x) = (Par₃ b != Par₃ x) := by
  have weight (z : L₆) : (Par₃ z).toNat = (∑ i, (z i).toNat) % 2 := by
    obtain ⟨y,rfl⟩ := SelectedV7140Lines.surjective z
    exact (show ∀ a : Y₆, (Par₃ (SelectedV7140Lines a)).toNat =
      (∑ i, (SelectedV7140Lines a i).toNat) % 2 by decide +kernel) y
  have e : Par₃ (x ∘ σ) = Par₃ x := by
    apply (show ∀ a b : Bool, a.toNat = b.toNat → a = b by decide)
    rw [weight,weight]
    exact congrArg (fun n : ℕ => n % 2) (Equiv.sum_comp σ (fun i => (x i).toNat))
  rw [← e]
  have k : ∀ a c : Y₆, Par₃ (fun i => SelectedV7140Lines a i != SelectedV7140Lines c i) =
      (Par₃ (SelectedV7140Lines a) != Par₃ (SelectedV7140Lines c)) := by decide +kernel
  change Par₃ (fun i => b i != (x ∘ σ) i) = _
  generalize (x ∘ σ) = y
  obtain ⟨a,rfl⟩ := SelectedV7140Lines.surjective b
  obtain ⟨c,rfl⟩ := SelectedV7140Lines.surjective y
  exact k a c

theorem selectedV7143Obstruction (q : Polygon → (L₆)) (bij : Function.Bijective (Ext₃ q)) :
    ¬ ∀ g : Polygon → Polygon, Function.Bijective g → SelectedV7143Preserves g →
      ∃ (σ : Equiv.Perm (Fin 6)) (b : L₆), ∀ f, q (g f) = Sig₃ σ b (q f) := by
  intro h
  have inv (u : Bool) (f : Polygon) : Par₃ (q (Turn₃ u f)) = Par₃ (q f) := by
    have k := selectedV7143Rotations.2.1 u
    have left : Function.LeftInverse (Turn₃ u ∘ Turn₃ u) (Turn₃ u) := k
    have right : Function.RightInverse (Turn₃ u ∘ Turn₃ u) (Turn₃ u) := k
    obtain ⟨σ,b,t⟩ := h _ ⟨left.injective,right.surjective⟩ (selectedV7143Rotations.1 u)
    have s (z : Polygon) : Par₃ (q (Turn₃ u z)) = (Par₃ b != Par₃ (q z)) := by
      rw [t,selectedV7143Sign]
    have e := congrArg (fun z => Par₃ (q z)) (k f)
    change Par₃ (q (Turn₃ u (Turn₃ u (Turn₃ u f)))) = Par₃ (q f) at e
    rw [s,s,s] at e
    rw [s]
    exact (show ∀ a c : Bool, (a != (a != (a != c))) = c → (a != c) = c by decide) _ _ e
  have path (l : List Bool) (z : Polygon) :
      Par₃ (q (l.foldl (fun w u => Turn₃ u w) z)) = Par₃ (q z) := by
    induction l generalizing z with
    | nil => rfl
    | cons u l ih => exact (ih (Turn₃ u z)).trans (inv u z)
  have eq (f : Polygon) : Par₃ (q f) = Par₃ (q (Base₃ f)) := by
    have k := path (SelectedV7143Path f) (Base₃ f)
    rw [selectedV7143Rotations.2.2 f] at k
    exact k
  have t := selectedV7143Balanced q bij
  have r : (∑ f, (Par₃ (q (Base₃ f))).toNat) = 16 :=
    (Finset.sum_congr rfl (fun f _ => congrArg Bool.toNat (eq f).symm)).trans t
  have no : ∀ a b : Bool, (∑ f : Polygon,
      (if Base₃ f = .pentagon .north then a else b).toNat) ≠ 16 := by decide +kernel
  apply no (Par₃ (q (.pentagon .north))) (Par₃ (q (.hexagon (.top 0))))
  refine Eq.trans (Finset.sum_congr rfl ?_) r
  intro f _
  cases f <;> simp [SelectedV7143Base]

theorem selectedV7143Auto (x : ℕ → (Plan₃))
    (step : ∀ n, x (n+1) = SelectedV7143Choose (x n) SelectedV7143Plan) :
    Total₃ (x 1) = 66 ∧ ∀ n ≥ 1, x n = x 1 := by
  have k : Total₃ SelectedV7143Plan = 66 := by decide +kernel
  have e : Total₃ (x 1) = 66 := by
    rw [show x 1 = SelectedV7143Choose (x 0) SelectedV7143Plan from step 0,SelectedV7143Choose]
    split
    · exact k
    · have h : 66 ≤ Total₃ (x 0) := selectedV7143Minimum.2 ⟨x 0,rfl⟩
      omega
  refine ⟨e,?_⟩
  intro n hn
  induction n,hn using Nat.le_induction with
  | base => rfl
  | succ n _ ih =>
    rw [step,ih,SelectedV7143Choose,if_neg (by rw [k,e]; exact lt_irrefl _)]

theorem selectedV7143Joint (i : Tick₃) (hi : i = 6) :
    let x := SelectedV7143Plan i
    let y := SelectedV7143Plan (i+1)
    let j : Fin 6 := 4
    Ch₂ j (SelectedV7142Port (i+1) y) = SelectedV7142Port i x ∧
    5 ≤ (SelectedV7135Road (i+24)).length ∧ 5 ≤ (SelectedV7135Road (i+36)).length ∧
    ∃ v k, W₂ i = selectedV7123Pent v k ∧
      ((W₂ (i+24) = selectedV7123Pent v (controlPhase k) ∧ W₂ (i+36) = selectedV7123Pent v (k-2)) ∨
       (W₂ (i+36) = selectedV7123Pent v (controlPhase k) ∧ W₂ (i+24) = selectedV7123Pent v (k-2))) ∧
      rotation 2 k = rotation 1 (rotation 1 k) ∧
      directControlPath k ≠ twoGenerationPath k ∧
      pathShift (directControlPath k) ≠ pathShift (twoGenerationPath k) := by
  subst i
  have k : SelectedV7142Step 6 (SelectedV7143Plan 6) (SelectedV7143Plan (6+1)) 4 := by
    refine ⟨(selectedV7135Roads _).1,?_⟩
    funext j
    fin_cases j <;> decide +kernel
  exact selectedV7142Joint _ _ _ _ k selectedV7142Active.1

#print axioms SelectedV7143Parity
#print axioms selectedV7143Parity
#print axioms selectedV7143Balanced
#print axioms SelectedV7143Cut
#print axioms SelectedV7143Mono
#print axioms selectedV7143Count
#print axioms selectedV7143Reduction
#print axioms SelectedV7143Key
#print axioms SelectedV7143Word
#print axioms SelectedV7143Best
#print axioms SelectedV7143Strict
#print axioms SelectedV7143Mask
#print axioms selectedV7143Best
#print axioms selectedV7143Strict
#print axioms selectedV7143Distinct
#print axioms selectedV7143Faithful
#print axioms SelectedV7143Line
#print axioms selectedV7143Line
#print axioms selectedV7143NoFixed
#print axioms SelectedV7143Plan
#print axioms SelectedV7143Potential
#print axioms SelectedV7143Cost
#print axioms SelectedV7143Total
#print axioms selectedV7143Bellman
#print axioms selectedV7143Minimum
#print axioms selectedV7143Clock
#print axioms SelectedV7143Choose
#print axioms selectedV7143Converge
#print axioms selectedV7143Action
#print axioms selectedV7143Gauge
#print axioms selectedV7143Recover
#print axioms SelectedV7143Turn
#print axioms SelectedV7143Base
#print axioms SelectedV7143Path
#print axioms SelectedV7143Preserves
#print axioms selectedV7143Rotations
#print axioms selectedV7143Sign
#print axioms selectedV7143Obstruction
#print axioms selectedV7143Auto
#print axioms selectedV7143Joint

end
end KUOS.Architecture.QiC60SharedEdgeV7143
