import Mathlib.Analysis.SpecificLimits.Basic
import KUOS.Architecture.DependentOriginationEtaV138
import KUOS.Architecture.QiC60FivePhaseV7_123

/-! State-indexed scheduling, exploration and local history descent. Copyright Hidetoshi Itakura. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV139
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






def bump (same : Bool) (n : ℕ) := if same then n+1 else n
def test139 : Bool := decide (bump true 7 = 8 ∧ bump false 7 = 7)

noncomputable section

/-- Each endpoint can replicate this update from an agreed state key. -/
def counter (x : ℕ → Network) (Y : Network) : ℕ → ℕ
  | 0 => 0
  | n+1 => by
    classical
    exact if x n = Y then counter x Y n + 1 else counter x Y n

def due (x : ℕ → Network) (n : ℕ) := weakOrder (counter x (x n) n)

theorem nextVisit (x : ℕ → Network) (Y : Network) (h : recurrent x Y) (n : ℕ) :
    ∃ m ≥ n, x m = Y ∧ counter x Y m = counter x Y n := by
  classical
  let P := fun j => n ≤ j ∧ x j = Y
  have a : ∃ j, P j := h n
  let m := Nat.find a
  have t : P m := Nat.find_spec a
  have k (i : ℕ) (lo : n ≤ i) (hi : i ≤ m) : counter x Y i = counter x Y n := by
    induction i, lo using Nat.le_induction with
    | base => rfl
    | succ i l ih =>
      have ne : x i ≠ Y := fun e => Nat.find_min a (show i < m from hi) ⟨l,e⟩
      rw [counter,if_neg ne,ih (by omega)]
  exact ⟨m,t.1,t.2,k m t.1 le_rfl⟩

theorem visitNumber (x : ℕ → Network) (Y : Network) (h : recurrent x Y) (n k : ℕ)
    (a : counter x Y n ≤ k) : ∃ m ≥ n, x m = Y ∧ counter x Y m = k := by
  induction k, a using Nat.le_induction with
  | base => exact nextVisit x Y h n
  | succ i _ ih =>
    obtain ⟨j,l,e,v⟩ := ih
    obtain ⟨m,r,t,z⟩ := nextVisit x Y h (j+1)
    exact ⟨m,by omega,t,by rw [z,counter,if_pos e,v]⟩

theorem endogenous (x : ℕ → Network) : fair x (due x) := by
  intro Y h c n
  obtain ⟨k,a,b⟩ := visits c (counter x Y n)
  obtain ⟨m,r,e,v⟩ := visitNumber x Y h n k a
  exact ⟨m,r,e,by rw [due,e,v,b]⟩

abbrev Table := Network → ℕ
def tickTable (Y : Network) (t : Table) : Table := by
  classical
  exact fun Z => if Y = Z then t Z + 1 else t Z

def engine (step : Link → Network → Network) (X : Network) : ℕ → Network × Table
  | 0 => (X,fun _ => 0)
  | n+1 =>
    let z := engine step X n
    (step (weakOrder (z.2 z.1)) z.1,tickTable z.1 z.2)

def pathOf (step : Link → Network → Network) (X : Network) (n : ℕ) :=
  (engine step X n).1

theorem tableLaw (step : Link → Network → Network) (X Y : Network) (n : ℕ) :
    (engine step X n).2 Y = counter (pathOf step X) Y n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [counter,← ih]
    rfl

theorem engineLaw (step : Link → Network → Network) (X : Network) (n : ℕ) :
    pathOf step X (n+1) = step (due (pathOf step X) n) (pathOf step X n) := by
  rw [due,← tableLaw]
  rfl

def claims (replica : Link → Table) (X : Network) (c : Link) :=
  weakOrder (replica c X) = c

theorem uniqueClaim (step : Link → Network → Network) (X : Network) (n : ℕ)
    (replica : Link → Table) (h : ∀ c, replica c = (engine step X n).2) :
    ∃! c, claims replica (pathOf step X n) c := by
  refine ⟨due (pathOf step X) n,?_,?_⟩
  · change weakOrder (replica (due (pathOf step X) n) (pathOf step X n)) = due (pathOf step X) n
    rw [h,tableLaw]
    rfl
  · intro c t
    rw [claims,h,tableLaw] at t
    exact t.symm

def replicas (readAt : Link → ℕ → Network) (n : ℕ) (c : Link) : Table :=
  fun Y => counter (readAt c) Y n

theorem replicatedClaim (step : Link → Network → Network) (X : Network) (n : ℕ)
    (readAt : Link → ℕ → Network)
    (seen : ∀ c m, m < n → readAt c m = pathOf step X m) :
    ∃! c, claims (replicas readAt n) (pathOf step X n) c := by
  apply uniqueClaim step X n
  intro c
  funext Y
  rw [tableLaw]
  change counter (readAt c) Y n = counter (pathOf step X) Y n
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [counter,counter,seen c n (by omega),ih (fun d m h => seen d m (by omega))]

theorem autonomousMinimum (X : Network) :
    ∃ n, ∀ m ≥ n, minimumAtMass (pathOf relaxEdge X m) ∧
      total stock (pathOf relaxEdge X m) = total stock X :=
  optimalTail _ _ (engineLaw relaxEdge X) (endogenous _)

def measureRate (X Y : Network) : Rate := fun f => (Y f).1 - (X f).1
def readClock (X Y : Network) : Network := fun f => (measureRate X Y f,(X f).2)
def tune (X Y : Network) (n : ℕ) : Rate :=
  fun f => (pathOf imitate (readClock X Y) n f).1 - measureRate X Y f

theorem observedRate (X : Network) (w : Rate) :
    measureRate X (drift w (fun _ => 0) X) = w := by
  funext f
  simp [measureRate,drift]

theorem learnedLock (X : Network) (w : Rate) :
    let Y := drift w (fun _ => 0) X
    ∃ n r, (∃ i, r = w i) ∧ ∀ m ≥ n, ∀ f, w f + tune X Y m f = r := by
  let Y := drift w (fun _ => 0) X
  let z := pathOf imitate (readClock X Y)
  have eq : measureRate X Y = w := observedRate X w
  have source (n : ℕ) (f : Polygon) : ∃ i, (z n f).1 = w i := by
    induction n generalizing f with
    | zero => exact ⟨f,congrFun eq f⟩
    | succ n ih =>
      have k : z (n+1) = imitate (due z n) (z n) := engineLaw _ _ _
      rw [k,copyRule]
      split
      · exact ih _
      · exact ih _
  obtain ⟨n,s,h⟩ := fairLock z (due z) (engineLaw _ _) (endogenous z)
  let a := Polygon.pentagon .north
  refine ⟨n,(z n a).1,source n a,?_⟩
  intro m k f
  change w f + ((z m f).1 - measureRate X Y f) = _
  rw [eq,h m k,s f a]
  abel


def potential (A B : ℤ) (T : ℕ) (X : Network) :=
  freeCost (fun Y => A * contacts Y - B * total full Y) T X

def slope (B : ℤ) (T : ℕ) := 2 * (1 + (T : ℤ)) - B

theorem difference (A B : ℤ) (T : ℕ) (X : Network)
    (h : total stock X = total stock flatState) :
    potential A B T X - potential A B T flatState =
      A * contacts X + slope B T * total full X := by
  have k : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  have z : contacts flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
  unfold potential slope
  rw [costGap _ _ _ _ h,energyCount,energyCount,h,k,z]
  push_cast
  ring

set_option maxHeartbeats 20000000 in
theorem firstContact : contacts (transport firstHop flatState) = 1 := by
  have k : ∀ e : Edge, contact (transport firstHop flatState) e =
      if firstHop.1 = e then 1 else 0 := by decide
  simp [contacts,k]

theorem afterTwo (A B : ℤ) (T : ℕ) :
    potential A B T escaped - potential A B T flatState = slope B T := by
  have h : total stock escaped = total stock flatState :=
    (conserved _ _).trans (conserved _ _)
  have z : contacts escaped = 0 :=
    Finset.sum_eq_zero (fun i _ => (by decide : ∀ e, contact escaped e = 0) i)
  have k : total full escaped = 1 := by
    have a := book full flatState firstHop
    have b := book full (transport firstHop flatState) nextHop
    have t : total full flatState = 0 := Finset.sum_eq_zero (fun _ _ => rfl)
    change total full (transport firstHop flatState) + 0 = total full flatState + 1 at a
    change total full escaped + 1 = total full (transport firstHop flatState) + 1 at b
    omega

  rw [difference A B T escaped h,z,k]
  simp

theorem firstMargin (A B : ℤ) (T : ℕ) (ha : 0 ≤ A) (c : Link) :
    A + slope B T ≤ potential A B T (transport c flatState) - potential A B T flatState := by
  rw [difference _ _ _ _ (conserved c flatState),firstFull]
  have h := touching _ _ (firstReverse c)
  rw [Nat.cast_one,mul_one]
  have k : A ≤ A * (contacts (transport c flatState) : ℤ) :=
    le_mul_of_one_le_right ha (by omega)
  exact add_le_add k le_rfl

def flatOptimalAt (A B : ℤ) (T : ℕ) :=
  ∀ X, total stock X = total stock flatState →
    potential A B T flatState ≤ potential A B T X

theorem threshold (A B : ℤ) (T : ℕ) (ha : 0 ≤ A) :
    flatOptimalAt A B T ↔ B ≤ 2 * (1 + (T : ℤ)) := by
  constructor
  · intro h
    have p := h escaped beyondBarrier.1
    have q := afterTwo A B T
    unfold slope at q
    omega
  · intro b X h
    apply sub_nonneg.mp
    rw [difference _ _ _ _ h]
    exact add_nonneg (mul_nonneg ha (by omega)) (mul_nonneg (by unfold slope; omega) (by omega))

theorem trapWindow (A B : ℤ) (T : ℕ) (ha : 0 ≤ A) :
    ((∀ c, potential A B T flatState < potential A B T (transport c flatState)) ∧
      ¬ flatOptimalAt A B T) ↔
      2 * (1 + (T : ℤ)) < B ∧ B < A + 2 * (1 + (T : ℤ)) := by
  rw [threshold A B T ha]
  constructor
  · rintro ⟨h,k⟩
    have t := h firstHop
    have e := difference A B T _ (conserved firstHop flatState)
    rw [firstContact,firstFull] at e
    simp only [Nat.cast_one,mul_one,slope] at e
    omega
  · rintro ⟨h,k⟩
    refine ⟨?_,by omega⟩
    intro c
    have e := firstMargin A B T ha c
    unfold slope at e
    omega

theorem persistentRepair (v : ℕ → Link → ℕ) (q : ℕ → Link → Votes) (old goal : EdgeLog)
    (ok : ∀ c, ∃ N, ∀ n ≥ N, v n c = v (n+1) c →
      (dissent (q n c) (goal c)).card ≤ 2)
    (liveSlot : ∀ c N, ∃ n ≥ N, v n c = v (n+1) c) :
    ∃ N, ∀ m ≥ N, retry v q old m = goal := by
  have each (c : Link) : ∃ n, ∀ m ≥ n, retry v q old m c = goal c := by
    obtain ⟨N,k⟩ := ok c
    obtain ⟨n,l,e⟩ := liveSlot c N
    refine ⟨n+1,?_⟩
    intro m t
    induction m, t using Nat.le_induction with
    | base => rw [retryLaw v q old n c _ (k n l e),if_pos e]
    | succ i h ih =>
      by_cases a : v i c = v (i+1) c
      · rw [retryLaw v q old i c _ (k i (by omega) a),if_pos a]
      · simp only [retry,writeIf,settle,if_neg a,ih]
  choose b hb using each
  refine ⟨Finset.univ.sup b,?_⟩
  intro m h
  funext c
  exact hb c m (le_trans (Finset.le_sup (f := b) (Finset.mem_univ c)) h)


section Search
open Filter Topology
variable {I : Type} [Fintype I]

def best (F : Network → ℤ) (X : Network) :=
  ∀ Y, total stock Y = total stock X → F X ≤ F Y

/-- Independent proposals from a fixed snapshot. Retain the lowest cost seen. -/
def miss (F : Network → ℤ) (X : Network) (l : I → List Link) (p : I → ℝ) : ℕ → ℝ
  | 0 => 1
  | n+1 => by
    classical
    exact ∑ i, if best F (finishRun X (l i)) then 0 else p i * miss F X l p n

theorem searchLimit (F : Network → ℤ) (X : Network) (l : I → List Link) (p : I → ℝ)
    (h : ∀ i, 0 ≤ p i) (norm : ∑ i, p i = 1)
    (hit : ∃ i, 0 < p i ∧ best F (finishRun X (l i))) :
    Tendsto (miss F X l p) atTop (𝓝 0) := by
  classical
  let q := fun i => if best F (finishRun X (l i)) then (0 : ℝ) else p i
  have a : 0 ≤ ∑ i, q i := by
    apply Finset.sum_nonneg
    intro i _
    unfold q
    split <;> simp [h i]
  have b : ∑ i, q i < 1 := by
    rw [← norm]
    apply Finset.sum_lt_sum
    · intro i _
      unfold q
      split <;> simp [h i]
    · obtain ⟨i,k,t⟩ := hit
      exact ⟨i,Finset.mem_univ _,by simp [q,t,k]⟩
  have formula (n : ℕ) : miss F X l p n = (∑ i, q i)^n := by
    induction n with
    | zero => simp [miss]
    | succ n ih =>
      rw [miss,pow_succ',Finset.sum_mul,ih]
      apply Finset.sum_congr rfl
      intro i _
      unfold q
      split <;> simp
  have eq : miss F X l p = fun n => (∑ i, q i)^n := funext formula
  rw [eq]
  exact tendsto_pow_atTop_nhds_zero_of_lt_one a b

theorem coverLimit (F : Network → ℤ) (X : Network) (l : I → List Link) (p : I → ℝ)
    (pos : ∀ i, 0 < p i) (norm : ∑ i, p i = 1)
    (cover : ∀ Y, total stock Y = total stock X →
      ∃ i, F (finishRun X (l i)) ≤ F Y) :
    Tendsto (miss F X l p) atTop (𝓝 0) := by
  classical
  let s := Finset.univ.filter (fun Y => total stock Y = total stock X)
  obtain ⟨Y,h,k⟩ := Finset.exists_min_image s F
    (show s.Nonempty from ⟨X,Finset.mem_filter.mpr ⟨Finset.mem_univ _,rfl⟩⟩)
  obtain ⟨i,a⟩ := cover Y (Finset.mem_filter.mp h).2
  apply searchLimit F X l p (fun i => (pos i).le) norm
  refine ⟨i,pos i,?_⟩
  intro Z hz
  rw [batchStock] at hz
  exact le_trans a (k Z (Finset.mem_filter.mpr ⟨Finset.mem_univ _,hz⟩))

def proposal (b : Bool) : List Link := if b then [firstHop,nextHop] else []
def downhill (X : Network) : ℤ := if cost 0 X < cost 0 flatState then 0 else 1

theorem crossingLimit :
    Tendsto (miss downhill flatState proposal (fun _ => (1:ℝ)/2)) atTop (𝓝 0) := by
  apply searchLimit
  · intro i
    norm_num
  · norm_num [Fintype.sum_bool]
  · refine ⟨true,by norm_num,?_⟩
    intro Y _
    have h := beyondBarrier.2
    change downhill escaped ≤ downhill Y
    unfold downhill
    rw [if_pos (show cost 0 escaped < cost 0 flatState by omega)]
    split <;> omega

end Search


section Local
open CategoryTheory

structure Window (U : Patch) where
  atLink : ∀ c : Link, c ∈ U → Stage

instance windowCategory (U : Patch) : Category.{0} (Window U) where
  Hom x y := ∀ c (h : c ∈ U), x.atLink c h ⟶ y.atLink c h
  id _ := fun _ _ => 𝟙 _
  comp a b := fun c h => a c h ≫ b c h
  id_comp a := by funext c h; exact Category.id_comp (a c h)
  comp_id a := by funext c h; exact Category.comp_id (a c h)
  assoc a b d := by funext c h; exact Category.assoc (a c h) (b c h) (d c h)

def narrow {U V : Patch} (k : V ⊆ U) : Window U ⥤ Window V where
  obj x := ⟨fun c h => x.atLink c (k h)⟩
  map a := fun c h => a c (k h)
  map_id _ := rfl
  map_comp _ _ := rfl

theorem narrowTwice {U V W : Patch} (i : V ⊆ U) (j : W ⊆ V) :
    narrow i ⋙ narrow j = narrow (Set.Subset.trans j i) := rfl

theorem forgetOutside {U V : Patch} (k : V ⊆ U) {x y : Window U} (a b : x ⟶ y) :
    (narrow k).map a = (narrow k).map b ↔ ∀ c (h : c ∈ V), a c (k h) = b c (k h) := by
  constructor
  · intro e c h
    exact congrFun (congrFun e c) h
  · intro e
    exact funext (fun c => funext (e c))

universe u
abbrev Panels (A : Link → Type u) := ∀ f : Polygon, ∀ c : Link, c ∈ starAt f → A c
def compatiblePanels {A : Link → Type u} (p : Panels A) :=
  ∀ f g c (h : c ∈ starAt f) (k : c ∈ starAt g), p f c h = p g c k
def assemblePanels {A : Link → Type u} (p : Panels A) (c : Link) : A c :=
  p (tailFace c) c (starUnion c).1
def panelsOf {A : Link → Type u} (a : ∀ c, A c) : Panels A := fun _ c _ => a c

theorem starDescent {A : Link → Type u} (p : Panels A) :
    compatiblePanels p ↔ ∃! a : ∀ c, A c, panelsOf a = p := by
  constructor
  · intro h
    refine ⟨assemblePanels p,?_,?_⟩
    · funext f c k
      exact h _ _ _ _ _
    · intro b e
      rw [← e]
      rfl
  · rintro ⟨b,rfl,_⟩
    exact fun _ _ _ _ _ => rfl

theorem historyDescent (x y : Link → Stage) (p : Panels (fun c => x c ⟶ y c))
    (h : compatiblePanels p) :
    ∃! a : ∀ c, x c ⟶ y c, panelsOf a = p := (starDescent p).mp h

theorem obstructionDescent {A : Link → Type u} (a : ∀ c, A c)
    (Fill : ∀ c, A c → Prop) :
    (¬ ∀ c, Fill c (a c)) ↔
      ∃ f c, ∃ h : c ∈ starAt f, ¬ Fill c (panelsOf a f c h) := by
  constructor
  · intro k
    obtain ⟨c,b⟩ := not_forall.mp k
    exact ⟨tailFace c,c,(starUnion c).1,b⟩
  · rintro ⟨f,c,h,k⟩ t
    exact k (t c)

end Local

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



theorem nativeRecovery {r s : Rte} (f : Tri r s) :
    ∃ (X : S f f) (u v : X ⟶ X) (a : Link → (X ⟶ X)),
      (∃! b : Link → (X ⟶ X), panelsOf b = panelsOf a) ∧
      (let j := assemblePanels (panelsOf a) firstHop
       let k := assemblePanels (panelsOf a) nextHop
       j = u ∧ k = v ∧ selectedV763Genuine f f j ∧ selectedV763Genuine f f k ∧
       j ≫ k ≠ k ≫ j ∧ ¬ ∃ (T : S f f) (w : X ⟶ T), selectedV763Upper f f j k w) := by
  obtain ⟨X,u,v,gu,gv,bad,ne,_,_⟩ := selectedV7123Native f
  let a : Link → (X ⟶ X) := fun c => if c = firstHop then u else v
  have hu : a firstHop = u := if_pos rfl
  have hv : a nextHop = v := if_neg (by decide : nextHop ≠ firstHop)
  refine ⟨X,u,v,a,?_,?_⟩
  · exact (starDescent (A := fun _ => X ⟶ X) (panelsOf a)).mp (fun _ _ _ _ _ => rfl)
  · simp only [assemblePanels,panelsOf,hu,hv]
    exact ⟨trivial,trivial,gu,gv,ne,bad⟩

end Native
end
#print axioms bump
#print axioms test139
#print axioms counter
#print axioms due
#print axioms nextVisit
#print axioms visitNumber
#print axioms endogenous
#print axioms Table
#print axioms tickTable
#print axioms engine
#print axioms pathOf
#print axioms tableLaw
#print axioms engineLaw
#print axioms claims
#print axioms uniqueClaim
#print axioms replicas
#print axioms replicatedClaim
#print axioms autonomousMinimum
#print axioms measureRate
#print axioms readClock
#print axioms tune
#print axioms observedRate
#print axioms learnedLock
#print axioms potential
#print axioms slope
#print axioms difference
#print axioms firstContact
#print axioms afterTwo
#print axioms firstMargin
#print axioms flatOptimalAt
#print axioms threshold
#print axioms trapWindow
#print axioms persistentRepair
#print axioms best
#print axioms miss
#print axioms searchLimit
#print axioms coverLimit
#print axioms proposal
#print axioms downhill
#print axioms crossingLimit
#print axioms Window
#print axioms windowCategory
#print axioms narrow
#print axioms narrowTwice
#print axioms forgetOutside
#print axioms Panels
#print axioms compatiblePanels
#print axioms assemblePanels
#print axioms panelsOf
#print axioms starDescent
#print axioms historyDescent
#print axioms obstructionDescent
#print axioms nativeRecovery
end KUOS.Architecture.DependentOriginationEtaV139
