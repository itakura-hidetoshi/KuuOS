import KUOS.Architecture.DependentOriginationEtaV139

/-! Local comparison, conservative reachability and descent. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV140
open KUOS.Architecture.DependentOriginationEtaV139
open KUOS.Architecture.DependentOriginationEtaV138
open KUOS.Architecture.DependentOriginationEtaV137
open KUOS.Architecture.DependentOriginationEtaV136
open KUOS.Architecture.DependentOriginationEtaV135
open KUOS.Architecture.DependentOriginationEtaV134
open KUOS.Architecture.DependentOriginationEtaV133
open KUOS.Architecture.DependentOriginationEtaV132
open Kuu.F112.Physical
open KUOS.Architecture.WuxingCyclicPaths
open KUOS.Architecture.DependentOriginationEtaV128
open KUOS.Architecture.DependentOriginationEtaV129
open KUOS.Architecture.DependentOriginationEtaV130
open KUOS.Architecture.DependentOriginationEtaV131
open KUOS.Architecture.C60PoleExchange
set_option autoImplicit false
set_option backward.isDefEq.respectTransparency false
set_option warningAsError true
set_option maxHeartbeats 3000000
set_option maxRecDepth 16384







def vote140 (a : Bool) (neighbours : List Bool) := a && neighbours.all id
def test140 := vote140 true [true,true] && !(vote140 true [true,false])

noncomputable section

/-- One Boolean per face. A round receives only neighbouring Boolean values. -/
def flood (a : Polygon → Bool) : ℕ → Polygon → Prop
  | 0, f => a f = true
  | n+1, f => flood a n f ∧ ∀ c, tailFace c = f → flood a n (headFace c)

theorem earlier (a : Polygon → Bool) (f : Polygon) {n m : ℕ} (h : n ≤ m) :
    flood a m f → flood a n f := by
  induction m, h using Nat.le_induction with
  | base => exact id
  | succ m _ ih => exact fun k => ih k.1

theorem finiteWave : ∃ N, ∀ (a : Polygon → Bool) f,
    flood a N f ↔ ∀ g, a g = true := by
  classical
  have each (a : Polygon → Bool) (f : Polygon) :
      ∃ n, flood a n f → ∀ g, a g = true := by
    by_contra h
    have k : ∀ n, flood a n f := by
      intro n
      by_contra b
      exact h ⟨n,fun t => False.elim (b t)⟩
    have u := spread (fun g => ∀ n, flood a n g) f k
      (fun c p n => (p (n+1)).2 c rfl)
    exact h ⟨0,fun _ g => u g 0⟩
  choose b hb using each
  let t := fun p : (Polygon → Bool) × Polygon => b p.1 p.2
  refine ⟨Finset.univ.sup t,?_⟩
  intro a f
  constructor
  · exact fun h => hb a f (earlier a f (Finset.le_sup (f := t) (Finset.mem_univ (a,f))) h)
  · intro k
    suffices ∀ n g, flood a n g from this _ f
    intro n
    induction n with
    | zero => exact k
    | succ n ih => exact fun g => ⟨ih g,fun c _ => ih _⟩

def rounds := Classical.choose finiteWave
def sameBit (x : ℕ → Network) (m n : ℕ) (f : Polygon) := decide (x m f = x n f)

def privateCount (x : ℕ → Network) (f : Polygon) (n : ℕ) : ℕ → ℕ
  | 0 => 0
  | m+1 => by
    classical
    exact if flood (sameBit x m n) rounds f then privateCount x f n m + 1 else privateCount x f n m

theorem localCount (x : ℕ → Network) (f : Polygon) (n m : ℕ) :
    privateCount x f n m = counter x (x n) m := by
  classical
  induction m with
  | zero => rfl
  | succ m ih =>
    have e : flood (sameBit x m n) rounds f ↔ x m = x n := by
      rw [Classical.choose_spec finiteWave (sameBit x m n) f]
      simp only [sameBit,decide_eq_true_eq,funext_iff]
    rw [privateCount,counter,ih]
    by_cases h : x m = x n
    · rw [if_pos (e.mpr h),if_pos h]
    · rw [if_neg (mt e.mp h),if_neg h]

def localOrder (x : ℕ → Network) (f : Polygon) (n : ℕ) :=
  weakOrder (privateCount x f n n)

theorem distributed (x : ℕ → Network) (f : Polygon) :
    localOrder x f = due x ∧ fair x (localOrder x f) := by
  have e : localOrder x f = due x := funext (fun n => by rw [localOrder,localCount,due])
  exact ⟨e,by rw [e]; exact endogenous x⟩

/-- A reserved slot always commits its owner's current sample. -/
def reserve (v : ℕ → Link → ℕ) (n : ℕ) (c : Link) :=
  if weakOrder n = c then v (n+1) c else v n c

def attempt (v : ℕ → Link → ℕ) (q : ℕ → Link → ℕ → Votes) (old : EdgeLog) :
    ℕ → EdgeLog
  | 0 => old
  | n+1 => writeIf (reserve v n) (v (n+1)) (fun c => major (q n c (reserve v n c))) (attempt v q old n)

theorem noStarvation (v : ℕ → Link → ℕ) (q : ℕ → Link → ℕ → Votes) (old goal : EdgeLog)
    (h : ∀ c, ∃ N, ∀ n ≥ N, (dissent (q n c (reserve v n c)) (goal c)).card ≤ 2) :
    ∃ N, ∀ n ≥ N, attempt v q old n = goal := by
  have each (c : Link) : ∃ n, ∀ m ≥ n, attempt v q old m c = goal c := by
    obtain ⟨N,k⟩ := h c
    obtain ⟨n,l,e⟩ := visits c N
    refine ⟨n+1,?_⟩
    intro m t
    induction m, t using Nat.le_induction with
    | base => simp only [attempt,writeIf,settle,majorLaw _ _ (k n l)]
              simp [reserve,e]
    | succ i g ih =>
      simp only [attempt,writeIf,settle,majorLaw _ _ (k i (by omega)),ih,ite_self]
  choose b hb using each
  refine ⟨Finset.univ.sup b,?_⟩
  intro m h
  funext c
  exact hb c m (le_trans (Finset.le_sup (f := b) (Finset.mem_univ c)) h)

abbrev Samples := ℕ → Polygon → Votes
def estimate (q : Samples) (n : ℕ) : Rate := fun f => major (q n f)
def sampleBoard (q : Samples) (n : ℕ) : Network := fun f => (estimate q n f,1)
def tracking (q : Samples) (n : ℕ) : Rate :=
  fun f => (pathOf imitate (sampleBoard q 0) n f).1 - estimate q n f

theorem dynamicLock (w : ℕ → Rate) (q : Samples) (time : ℕ → Polygon → Fin 5 → ℕ)
    (clean : ∀ n f, ∃ bad : Finset (Fin 5), bad.card ≤ 2 ∧ ∀ i ∉ bad,
      time n f i ≤ n ∧ q n f i = w (time n f i) f ∧ w (time n f i) f = w n f) :
    ∃ N r, ∀ n ≥ N, ∀ f, w n f + tracking q n f = r := by
  have readAt (n : ℕ) (f : Polygon) : estimate q n f = w n f := by
    obtain ⟨B,k,p⟩ := clean n f
    apply majorLaw
    refine le_trans (Finset.card_le_card ?_) k
    intro i hi
    by_contra b
    exact (Finset.mem_filter.mp hi).2 ((p i b).2.1.trans (p i b).2.2)
  let z := pathOf imitate (sampleBoard q 0)
  obtain ⟨N,s,h⟩ := fairLock z (due z) (engineLaw _ _) (endogenous z)
  refine ⟨N,(z N (.pentagon .north)).1,?_⟩
  intro n k f
  change w n f + ((z n f).1 - estimate q n f) = _
  rw [readAt,h n k,s f (.pentagon .north)]
  abel


def dotAt (a f : Polygon) : ℕ := if f = a then 1 else 0
def moved (X Y : Network) (a b : Polygon) :=
  ∀ f, stock (Y f) + dotAt a f = stock (X f) + dotAt b f

theorem oneHop (X : Network) (c : Link) (h : 0 < stock (X (tailFace c)))
    (k : stock (X (headFace c)) < 2) :
    moved X (transport c X) (tailFace c) (headFace c) := by
  have t := signal _ _ ⟨h,k⟩
  intro f
  by_cases u : f = tailFace c
  · subst f
    rw [(ends c X).1]
    simpa [dotAt,different c] using t.2.2.2.1
  by_cases v : f = headFace c
  · subst f
    rw [(ends c X).2]
    simpa [dotAt,(different c).symm] using t.2.2.2.2
  simp [transport,u,v,dotAt]

theorem deliver (a b : Polygon) (X : Network) (h : 0 < stock (X a)) (k : stock (X b) < 2) :
    ∃ l, moved X (finishRun X l) a b := by
  let P := fun f => ∀ Y : Network, 0 < stock (Y a) → stock (Y f) < 2 →
    ∃ l, moved Y (finishRun Y l) a f
  have base : P a := fun _ _ _ => ⟨[],fun _ => rfl⟩
  have adv (c : Link) (ih : P (tailFace c)) : P (headFace c) := by
    intro Y pos room
    by_cases e : a = headFace c
    · rw [← e]
      exact ⟨[],fun _ => rfl⟩
    by_cases t : a = tailFace c
    · rw [t] at pos ⊢
      exact ⟨[c],oneHop Y c pos room⟩
    by_cases j : 0 < stock (Y (tailFace c))
    · have u := oneHop Y c j room
      have p := u a
      have r := u (tailFace c)
      simp [dotAt,t,e] at p
      simp [dotAt,different c] at r
      have cap : stock (Y (tailFace c)) < 3 := (Y (tailFace c)).2.isLt
      obtain ⟨l,v⟩ := ih (transport c Y) (by omega) (by omega)
      refine ⟨c::l,?_⟩
      intro f
      rw [finishRun]
      have i := u f
      have o := v f
      omega
    · obtain ⟨l,u⟩ := ih Y pos (by omega)
      have p := u (tailFace c)
      have r := u (headFace c)
      simp [dotAt,Ne.symm t] at p
      simp [dotAt,Ne.symm e,(different c).symm] at r
      have v := oneHop (finishRun Y l) c (by omega) (by omega)
      refine ⟨l ++ [c],?_⟩
      intro f
      rw [concatenate,finishRun,finishRun]
      have i := u f
      have o := v f
      omega
  exact spread P a base adv b X h k

def gapTo (X Y : Network) : ℕ := ∑ f, (stock (X f) - stock (Y f))

theorem improveGap (X Y Z : Network) (a b : Polygon) (p : stock (Y a) < stock (X a))
    (q : stock (X b) < stock (Y b)) (h : moved X Z a b) :
    gapTo Z Y < gapTo X Y := by
  have ne : a ≠ b := by intro e; subst b; omega
  have law (f : Polygon) :
      stock (Z f) - stock (Y f) + dotAt a f = stock (X f) - stock (Y f) := by
    have k := h f
    by_cases t : f = a
    · subst f
      simp [dotAt,ne] at k ⊢
      omega
    by_cases u : f = b
    · subst f
      simp [dotAt,Ne.symm ne] at k ⊢
      omega
    simp [dotAt,t,u] at k ⊢
    omega
  have v := Finset.sum_congr (rfl : (Finset.univ : Finset Polygon) = Finset.univ) (fun f _ => law f)
  have e : gapTo Z Y + 1 = gapTo X Y := by
    simpa [gapTo,Finset.sum_add_distrib,dotAt] using v
  omega

theorem surplus (X Y : Network) (h : total stock X = total stock Y)
    (ne : ¬ ∀ f, stock (X f) = stock (Y f)) : ∃ a, stock (Y a) < stock (X a) := by
  by_contra bad
  push Not at bad
  obtain ⟨a,t⟩ := not_forall.mp ne
  have lt : total stock X < total stock Y := by
    apply Finset.sum_lt_sum
    · exact fun f _ => bad f
    · exact ⟨a,Finset.mem_univ _,lt_of_le_of_ne (bad a) t⟩
  exact (ne_of_lt lt) h

theorem reachStock (X Y : Network) (h : total stock X = total stock Y) :
    ∃ l, ∀ f, stock (finishRun X l f) = stock (Y f) := by
  by_cases eq : ∀ f, stock (X f) = stock (Y f)
  · exact ⟨[],eq⟩
  obtain ⟨a,p⟩ := surplus X Y h eq
  obtain ⟨b,q⟩ := surplus Y X h.symm (fun z => eq (fun f => (z f).symm))
  have cap : stock (Y b) < 3 := (Y b).2.isLt
  obtain ⟨l,v⟩ := deliver a b X (by omega) (by omega)
  have smaller := improveGap X Y _ a b p q v
  obtain ⟨r,k⟩ := reachStock (finishRun X l) Y ((batchStock X l).trans h)
  exact ⟨l ++ r,by rw [concatenate]; exact k⟩
termination_by gapTo X Y
decreasing_by exact smaller

theorem emptyPhaseBlock (l : List Link) : finishRun vacuumStock l = vacuumStock := by
  induction l with
  | nil => rfl
  | cons c l ih =>
    have t : transport c vacuumStock = vacuumStock := by
      funext f
      simp [transport,vacuumStock,fastPush]
    rw [finishRun,t,ih]

theorem phaseCounterexample :
    ∃ X Y, total stock X = total stock Y ∧ ∀ l, finishRun X l ≠ Y := by
  refine ⟨vacuumStock,rotateAll 1 vacuumStock,rfl,?_⟩
  intro l e
  rw [emptyPhaseBlock] at e
  exact (by decide : vacuumStock (.pentagon .north) ≠ rotateAll 1 vacuumStock (.pentagon .north))
    (congrFun e _)


def profile (q : Polygon → Fin 3) : Network := fun f => (0,q f)
abbrev Fibre (m : ℕ) := {q : Polygon → Fin 3 // total stock (profile q) = m}

theorem realizeProposal {m : ℕ} (x y : Fibre m) :
    ∃ l, ∀ f, (finishRun (profile x.val) l f).2 = y.val f := by
  obtain ⟨l,k⟩ := reachStock (profile x.val) (profile y.val) (x.property.trans y.property.symm)
  exact ⟨l,fun f => Fin.ext (k f)⟩

section Thermal
open Filter Topology
open scoped Classical
variable {I : Type} [Fintype I] [Nonempty I]

def uniform (I : Type) [Fintype I] : ℝ := (Fintype.card I : ℝ)⁻¹

theorem unitMass (I : Type) [Fintype I] [Nonempty I] :
    0 < uniform I ∧ ∑ _i : I, uniform I = 1 := by
  have a : 0 < (Fintype.card I : ℝ) := by exact_mod_cast Fintype.card_pos
  exact ⟨inv_pos.mpr a,by simp [uniform,a.ne']⟩

def acceptMass (w : I → ℝ) (x y : I) : ℝ := uniform I * (min (w x) (w y) / w x)
def transition (w : I → ℝ) (x y : I) :=
  acceptMass w x y + if x = y then 1 - ∑ z, acceptMass w x z else 0

theorem kernel (w : I → ℝ) (h : ∀ x, 0 < w x) (x : I) :
    (∀ y, 0 ≤ transition w x y) ∧ ∑ y, transition w x y = 1 := by
  have k := unitMass I
  have s : ∑ y, acceptMass w x y ≤ 1 := by
    apply le_trans _ k.2.le
    apply Finset.sum_le_sum
    intro y _
    exact mul_le_of_le_one_right k.1.le ((div_le_one (h x)).mpr (min_le_left _ _))
  constructor
  · intro y
    apply add_nonneg
    · exact mul_nonneg k.1.le (div_nonneg (le_min (h x).le (h y).le) (h x).le)
    · split <;> linarith
  · simp [transition,Finset.sum_add_distrib]

def equilibrium (w : I → ℝ) (x : I) := w x / ∑ y, w y

theorem normalized (w : I → ℝ) (h : ∀ x, 0 < w x) :
    (∀ x, 0 ≤ equilibrium w x) ∧ ∑ x, equilibrium w x = 1 := by
  have t : 0 < ∑ x, w x := Finset.sum_pos (fun x _ => h x) Finset.univ_nonempty
  exact ⟨fun x => div_nonneg (h x).le t.le,by unfold equilibrium; rw [← Finset.sum_div,div_self t.ne']⟩

theorem detailed (w : I → ℝ) (h : ∀ x, 0 < w x) (x y : I) :
    equilibrium w x * transition w x y = equilibrium w y * transition w y x := by
  by_cases k : x = y
  · subst y; rfl
  simp only [equilibrium,transition,if_neg k,if_neg (Ne.symm k),add_zero,acceptMass,
    min_comm (w y) (w x)]
  have hx := (h x).ne'
  have hy := (h y).ne'
  have z : (∑ i, w i) ≠ 0 :=
    (Finset.sum_pos (fun i _ => h i) Finset.univ_nonempty).ne'
  field_simp

theorem stationary (w : I → ℝ) (h : ∀ x, 0 < w x) (y : I) :
    ∑ x, equilibrium w x * transition w x y = equilibrium w y := by
  simp only [fun x => detailed w h x y,← Finset.mul_sum,(kernel w h y).2,mul_one]

def cool (d : I → ℕ) (r : ℝ) (n : ℕ) (x : I) := (r ^ d x) ^ n

theorem anneal (d : I → ℕ) (z : I) (hz : d z = 0) (r : ℝ) (hr : 0 < r) (lt : r < 1)
    (x : I) (bad : 0 < d x) :
    Tendsto (fun n => equilibrium (cool d r n) x) atTop (𝓝 0) := by
  have k (n : ℕ) : ∀ y, 0 < cool d r n y := fun y =>
    pow_pos (pow_pos hr _) _
  apply squeeze_zero (fun n => (normalized _ (k n)).1 x) _
    (tendsto_pow_atTop_nhds_zero_of_lt_one (pow_pos hr (d x)).le (pow_lt_one₀ hr.le lt bad.ne'))
  intro n
  have a : cool d r n z ≤ ∑ i, cool d r n i :=
    Finset.single_le_sum (f := cool d r n) (fun i _ => (k n i).le) (Finset.mem_univ z)
  have b : 1 ≤ ∑ i, cool d r n i := by simpa [cool,hz] using a
  exact div_le_self (k n x).le b

end Thermal


section Effective
open CategoryTheory
variable {I : Type} (U : I → Patch) (V : Patch)
    (sub : ∀ i, U i ⊆ V) (cover : ∀ c ∈ V, ∃ i, c ∈ U i)

include sub cover in
theorem glueWindows (X : ∀ i, Window (U i))
    (d : ∀ i j c (p : c ∈ U i) (q : c ∈ U j), (X i).atLink c p ≅ (X j).atLink c q)
    (cocycle : ∀ i j k c p q r, d i j c p q ≪≫ d j k c q r = d i k c p r) :
    ∃ (Y : Window V) (e : ∀ i c (p : c ∈ U i), Y.atLink c (sub i p) ≅ (X i).atLink c p),
      ∀ i j c p q, e i c p ≪≫ d i j c p q = e j c q := by
  classical
  choose w hw using cover
  let Y : Window V := ⟨fun c h => (X (w c h)).atLink c (hw c h)⟩
  refine ⟨Y,fun i c p => d (w c (sub i p)) i c (hw c (sub i p)) p,?_⟩
  intro i j c p q
  exact cocycle _ _ _ _ _ _ _

include sub cover in
theorem glueArrows (X Y : Window V)
    (a : ∀ i, (narrow (sub i)).obj X ⟶ (narrow (sub i)).obj Y)
    (agree : ∀ i j c (p : c ∈ U i) (q : c ∈ U j), a i c p = a j c q) :
    ∃! b : X ⟶ Y, ∀ i, (narrow (sub i)).map b = a i := by
  classical
  choose w hw using cover
  refine ⟨fun c h => a (w c h) c (hw c h),?_,?_⟩
  · intro i
    funext c h
    exact agree _ _ _ _ _
  · intro b k
    funext c h
    exact congrFun (congrFun (k (w c h)) c) (hw c h)

theorem restrictedStars (V : Patch) (c : Link) (h : c ∈ V) :
    ∃ i, c ∈ V ∩ starAt i := ⟨tailFace c,h,(starUnion c).1⟩

end Effective

section Detect
open CategoryTheory Opposite
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV126 (observe observedKernel localAgreement)

variable (F : Pseudofunctor (LocallyDiscrete Patchᵒᵖ) Cat.{0,0}) (U : Patch)
    {X Y Z : F.obj ⟨op U⟩}

def disappeared (a : X ⟶ Y) (b : X ⟶ Z) :=
  ∃ (T : F.obj ⟨op U⟩) (i : (observe starSite F U).obj Y ⟶ (observe starSite F U).obj T)
    (j : (observe starSite F U).obj Z ⟶ (observe starSite F U).obj T),
    (observe starSite F U).map a ≫ i = (observe starSite F U).map b ≫ j

theorem lossCriterion [(observe starSite F U).Full] (a : X ⟶ Y) (b : X ⟶ Z) :
    disappeared F U a b ↔ ∃ (T : F.obj ⟨op U⟩) (i : Y ⟶ T) (j : Z ⟶ T),
      localAgreement starSite F U (a ≫ i) (b ≫ j) := by
  let G := observe starSite F U
  constructor
  · rintro ⟨T,i,j,e⟩
    refine ⟨T,G.preimage i,G.preimage j,?_⟩
    apply (observedKernel starSite F U _ _).mp
    change G.map _ = G.map _
    rw [Functor.map_comp,Functor.map_comp,Functor.map_preimage,Functor.map_preimage]
    exact e
  · rintro ⟨T,i,j,e⟩
    refine ⟨T,G.map i,G.map j,?_⟩
    have k := (observedKernel starSite F U _ _).mpr e
    rw [Functor.map_comp,Functor.map_comp] at k
    exact k

theorem keepCriterion [(observe starSite F U).Full] (a : X ⟶ Y) (b : X ⟶ Z) :
    ¬ disappeared F U a b ↔ ∀ (T : F.obj ⟨op U⟩) (i : Y ⟶ T) (j : Z ⟶ T),
      ¬ localAgreement starSite F U (a ≫ i) (b ≫ j) := by
  rw [lossCriterion]
  simp only [not_exists]

end Detect

section Native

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



variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "S" => SelectedV675Space

open scoped Classical




def onPort {r s : Rte} (f : Tri r s) {X : S f f} (u v : X ⟶ X) (c : Link) :=
  if tailFace c = p then u else v

set_option maxHeartbeats 24000000 in
theorem facePort : ∀ g : Polygon, ∃ c : Link, tailFace c = g := by decide

theorem intrinsicConflict {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X),
      selectedV763Genuine f f u ∧ selectedV763Genuine f f v ∧
      (∀ c : Link, tailFace c = p →
        let j := assemblePanels (panelsOf (onPort f u v)) c
        let k := assemblePanels (panelsOf (onPort f u v)) (oppositeLink c)
        j = u ∧ k = v ∧ j ≫ k ≠ k ≫ j ∧
          ¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f j k w) := by
  obtain ⟨X,u,v,gu,gv,bad,ne,_,_⟩ := selectedV7123Native f
  refine ⟨X,u,v,gu,gv,?_⟩
  intro c h
  have t : tailFace (oppositeLink c) ≠ p := by
    change headFace c ≠ p
    rw [← h]
    exact (different c).symm
  simp only [assemblePanels,panelsOf,onPort,if_pos h,if_neg t]
  exact ⟨trivial,trivial,ne,bad⟩

end Native
end
#print axioms vote140
#print axioms test140
#print axioms flood
#print axioms earlier
#print axioms finiteWave
#print axioms rounds
#print axioms sameBit
#print axioms privateCount
#print axioms localCount
#print axioms localOrder
#print axioms distributed
#print axioms reserve
#print axioms attempt
#print axioms noStarvation
#print axioms Samples
#print axioms estimate
#print axioms sampleBoard
#print axioms tracking
#print axioms dynamicLock
#print axioms dotAt
#print axioms moved
#print axioms oneHop
#print axioms deliver
#print axioms gapTo
#print axioms improveGap
#print axioms surplus
#print axioms reachStock
#print axioms emptyPhaseBlock
#print axioms phaseCounterexample
#print axioms profile
#print axioms Fibre
#print axioms realizeProposal
#print axioms uniform
#print axioms unitMass
#print axioms acceptMass
#print axioms transition
#print axioms kernel
#print axioms equilibrium
#print axioms normalized
#print axioms detailed
#print axioms stationary
#print axioms cool
#print axioms anneal
#print axioms glueWindows
#print axioms glueArrows
#print axioms restrictedStars
#print axioms disappeared
#print axioms lossCriterion
#print axioms keepCriterion
#print axioms onPort
#print axioms facePort
#print axioms intrinsicConflict
end KUOS.Architecture.DependentOriginationEtaV140
