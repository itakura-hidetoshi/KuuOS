import KUOS.Architecture.QiC60CatalogueV7_147

/-! Dihedral actions and six-line observations on C60. Copyright Hidetoshi Itakura. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7148
open KUOS.Architecture.QiC60SharedEdgeV7147
open KUOS.Architecture.QiC60SharedEdgeV7146
open KUOS.Architecture.QiC60SharedEdgeV7145
open KUOS.Architecture.QiC60SharedEdgeV7144
open KUOS.Architecture.QiC60SharedEdgeV7143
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
set_option maxHeartbeats 2400000000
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


local notation "Par₄" => SelectedV7143Parity
local notation "Sig₄" => SelectedV7142Signed
local notation "Key₄" => SelectedV7143Key
local notation "Plan₄" => Fin 60 → (Port₃)
local notation "Line₄" => SelectedV7143Line
local notation "Best₄" => SelectedV7143Best
local notation "Pole₄" => SelectedV7141Pole


local notation "Q₄" => SelectedV7144Layout
local notation "N₄" => SelectedV7144Near
local notation "Dist₄" => SelectedV7144Dist
local notation "State₄" => (Fin 6 → Bool) × ZMod 5 × Fin 60
local notation "Act₄" => SelectedV7144Act
local notation "Eta₄" => SelectedV7140Eta
local notation "Face₅" => SelectedV7144Face

local notation "A₅" => SelectedV7145Auto
local notation "Row₅" => SelectedV7145Row
local notation "Low₅" => SelectedV7145Low
local notation "Param₅" => Fin 120 × Equiv.Perm (Fin 6) × (L₆)
local notation "Order₅" => SelectedV7144Order
local notation "Im₅" => SelectedV7145Image
local notation "Orb₅" => SelectedV7145Orbit
local notation "G₇" => Fin 120
local notation "I₇" => Fin 164
local notation "F₀" => (Polygon.pentagon Vertex.north)
local notation "F₁" => (Polygon.hexagon (Triangle.top 0))
local notation "F₂" => (Polygon.hexagon (Triangle.top 1))


local notation "P₈" => Equiv.Perm (Fin 6)
local notation "Ω₈" => Polygon → (L₆)
local notation "R₈" => A₅ 3
local notation "J₈" => A₅ 1
local notation "Z₈" => A₅ 15
local notation "μ₇" => SelectedV7147Mul
local notation "Grp₇" => SelectedV7147Group
local notation "Inc₅" => SelectedV7145Inc

def SelectedV7148Forty := SelectedV7143Word 1309022603524555109643050721566542965325367372428823545856
local notation "Fort₈" => SelectedV7148Forty
theorem selectedV7148Forty :
    Function.Bijective (Ext₃ Fort₈) ∧ Score₃ Fort₈ = 40 ∧
    ∀ i : Fin 20, ∃ (σ : P₈) (b : L₆), ∀ f,
      Fort₈ (A₅ (Inc₅ i) f) = Sig₄ σ b (Fort₈ f) := by
  have k : ∀ x y : P₂, (∀ j, Ext₃ Fort₈ x j = Ext₃ Fort₈ y j) → x = y := by decide +kernel
  refine ⟨(Fintype.bijective_iff_injective_and_card _).mpr ⟨fun x y e => k x y (congrFun e),
    selectedV7141Count.1.trans (selectedV7140SixtyFour.1.symm.trans
      (Fintype.card_congr SelectedV7140Lines))⟩,by decide +kernel,?_⟩
  have a : ∀ i j k, SelectedV7145Axis i j = SelectedV7145Axis i k → j = k := by decide +kernel
  have b : ∀ i f j, Fort₈ (A₅ (Inc₅ i) f) j =
      (SelectedV7145Flip i j != Fort₈ f (SelectedV7145Axis i j)) := by decide +kernel
  intro i
  exact ⟨Equiv.ofBijective _ ((Fintype.bijective_iff_injective_and_card _).mpr ⟨a i,rfl⟩),
    SelectedV7145Flip i,fun f => funext (b i f)⟩

def SelectedV7148Base (i : I₇) : G₇ := (![0,20,50,30,60,40] : Fin 6 → Fin 120)
    ⟨(i.val-151)%6,by omega⟩
local notation "B₈" => SelectedV7148Base
theorem selectedV7148Conjugate : ∀ i : I₇, (Grp₇ i).card = 20 →
    151 ≤ i.val ∧ i.val ≤ 156 ∧ ∀ j : Fin 20,
      μ₇ (μ₇ (B₈ i) (Inc₅ j)) (SelectedV7145Inverse (B₈ i)) ∈ Grp₇ i := by decide +kernel

def SelectedV7148Acts (q : Ω₈) (g : Polygon → Polygon) :=
  ∃ (σ : P₈) (b : L₆), ∀ f, q (g f) = Sig₄ σ b (q f)

theorem selectedV7148Reduce (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (S : Finset (G₇)) (cl : SelectedV7147Closed S) (n : S.card = 20)
    (act : ∀ i ∈ S, SelectedV7148Acts q (A₅ i)) :
    ∃ g : Equiv.Perm Polygon, Function.Bijective (Ext₃ (q ∘ g)) ∧
      Score₃ (q ∘ g) = Score₃ q ∧ ∀ i : Fin 20, SelectedV7148Acts (q ∘ g) (A₅ (Inc₅ i)) := by
  obtain ⟨i,rfl⟩ := selectedV7147Complete S cl
  let g := SelectedV7145Perm (B₈ i)
  obtain ⟨a,b⟩ := (selectedV7142Complete _).mp bij
  refine ⟨g,(selectedV7142Complete _).mpr ⟨a.comp g.injective,fun f z => b (g f) (g z)⟩,
    selectedV7145Score g (selectedV7145Near _) q,?_⟩
  intro j
  obtain ⟨σ,c,t⟩ := act _ ((selectedV7148Conjugate i n).2.2 j)
  refine ⟨σ,c,fun f => ?_⟩
  have u := t (A₅ (B₈ i) f)
  rw [selectedV7147Mul,selectedV7145Auto.1,selectedV7147Mul] at u
  exact u

-- Recentring the polarity at a face and changing the six-axis frame.
def SelectedV7148Gauge (q : Ω₈) (e : P₈) (f : Polygon) (j : Fin 6) :=
  q F₀ (e j) != q f (e j)
local notation "Gauge₈" => SelectedV7148Gauge

theorem selectedV7148Gauge (q : Ω₈) (bij : Function.Bijective (Ext₃ q)) (e : P₈) :
    Function.Bijective (Ext₃ (Gauge₈ q e)) ∧ Score₃ (Gauge₈ q e) = Score₃ q ∧
    (∀ j, Gauge₈ q e F₀ j = false) ∧
    ∀ g, SelectedV7148Acts q g → SelectedV7148Acts (Gauge₈ q e) g := by
  let b := fun j => q F₀ (e j)
  let s := Sig₄ e b
  have inj : Function.Injective s := by
    intro u v h
    funext i
    obtain ⟨j,rfl⟩ := e.surjective i
    exact (show ∀ a b c : Bool, (a != b) = (a != c) → b = c by decide) _ _ _ (congrFun h j)
  have opp (y : L₆) : s (Op₂ y) = Op₂ (s y) := by
    funext i
    exact (show ∀ a b : Bool, (a != !b) = !(a != b) by decide) _ _
  obtain ⟨a,d⟩ := (selectedV7142Complete _).mp bij
  refine ⟨(selectedV7142Complete _).mpr ⟨inj.comp a,fun f z t =>
      d f z (inj (t.trans (opp _).symm))⟩,?_,fun j => by simp [SelectedV7148Gauge],?_⟩
  · have k (u v : L₆) : One₃ (s u) (s v) = One₃ u v := by
      rw [(selectedV7145Metric _ _).1,(selectedV7145Metric u v).1]
      unfold s
      rw [selectedV7144Iso]
    exact Finset.sum_congr rfl fun i _ => k (q (faceAt i false)) (q (faceAt i true))
  · rintro g ⟨τ,c,h⟩
    refine ⟨(e.trans τ).trans e.symm,fun j => ((b j != c (e j)) != q F₀ (τ (e j))),?_⟩
    intro f
    funext j
    change (b j != q (g f) (e j)) = (((b j != c (e j)) != q F₀ (τ (e j))) != Gauge₈ q e f (e.symm (τ (e j))))
    rw [h]
    unfold SelectedV7148Gauge SelectedV7142Signed
    rw [e.apply_symm_apply]
    exact (show ∀ w x y z : Bool, (w != (x != z)) = (((w != x) != y) != (y != z)) by decide)
      _ _ _ _

-- The action of a nonidentity fifth root on six letters is a single five-cycle.
def SelectedV7148R : Fin 6 → Fin 6 := ![4,0,1,2,3,5]
def SelectedV7148J : Fin 6 → Fin 6 := ![0,4,3,2,1,5]
local notation "r₈" => SelectedV7148R
local notation "j₈" => SelectedV7148J
def SelectedV7148Orbit (r : Fin 6 → Fin 6) (a z : Fin 6) : Fin 6 → Fin 6 :=
  ![a,r (r (r (r a))),r (r (r a)),r (r a),r a,z]
def SelectedV7148Cycle (r : Fin 6 → Fin 6) : Prop :=
  (∀ x, r (r (r (r (r x)))) = x) → (∃ x, r x ≠ x) →
  ∃ a z, let u := SelectedV7148Orbit r a z
         (∀ i j, u i = u j → i = j) ∧ ∀ i, r (u i) = u (r₈ i)
@[reducible]
def SelectedV7148DecCycle (r : Fin 6 → Fin 6) : Decidable (SelectedV7148Cycle r) := by
  unfold SelectedV7148Cycle
  infer_instance

attribute [local instance] SelectedV7148DecCycle
theorem selectedV7148Cycle (r : P₈) : SelectedV7148Cycle r := by
  have h : ∀ a b c d e f : Fin 6, SelectedV7148Cycle ![a,b,c,d,e,f] := by
    intro a
    fin_cases a <;> decide +kernel
  have eq : ![r 0,r 1,r 2,r 3,r 4,r 5] = (r : Fin 6 → Fin 6) := by
    funext i
    fin_cases i <;> rfl
  rw [← eq]
  exact h _ _ _ _ _ _

def SelectedV7148Shift (k : Fin 5) (i : Fin 6) : Fin 6 :=
  if i = 5 then 5 else ⟨(i.val+k.val)%5,by omega⟩
local notation "Sh₈" => SelectedV7148Shift

theorem selectedV7148Axes (s : P₈) :
    ((∀ i, r₈ (s (r₈ i)) = s i) → (∀ i j, s i = s j → i = j) →
      ∃ k, ∀ i, s (Sh₈ k i) = Sh₈ k (j₈ i)) ∧
    ((∀ i, s (r₈ i) = r₈ (s i)) → (∀ i, s (s i) = i) → ∀ i, s i = i) := by
  have u : ∀ a b c d e f : Fin 6,
      let t := ![a,b,c,d,e,f]
      ((∀ i, r₈ (t (r₈ i)) = t i) → (∀ i j, t i = t j → i = j) →
        ∃ k, ∀ i, t (Sh₈ k i) = Sh₈ k (j₈ i)) ∧
      ((∀ i, t (r₈ i) = r₈ (t i)) → (∀ i, t (t i) = i) → ∀ i, t i = i) := by
    intro a
    fin_cases a <;> decide +kernel
  have eq : ![s 0,s 1,s 2,s 3,s 4,s 5] = (s : Fin 6 → Fin 6) := by
    funext i
    fin_cases i <;> rfl
  have v := u (s 0) (s 1) (s 2) (s 3) (s 4) (s 5)
  dsimp only at v
  rw [eq] at v
  exact v

theorem selectedV7148Separate (q : Ω₈) (bij : Function.Bijective (Ext₃ q)) (a b : Fin 6)
    (h : ∀ f, q f a = q f b) : a = b := by
  obtain ⟨⟨f,t⟩,e⟩ := bij.2 (fun i => decide (a = i))
  have z : Ext₃ q (f,t) a = Ext₃ q (f,t) b := by
    cases t
    · exact h f
    · exact congrArg Bool.not (h f)
  rw [e] at z
  simpa using z

theorem selectedV7148Start (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (g : Polygon → Polygon) (hg : g F₀ = F₀)
    (h : SelectedV7148Acts q g) :
    ∃ r : P₈, ∀ f i, Gauge₈ q (Equiv.refl _) (g f) i = Gauge₈ q (Equiv.refl _) f (r i) := by
  obtain ⟨r,b,t⟩ := (selectedV7148Gauge q bij (Equiv.refl _)).2.2.2 g h
  have z := (selectedV7148Gauge q bij (Equiv.refl _)).2.2.1
  refine ⟨r,fun f i => ?_⟩
  have a := congrFun (t F₀) i
  rw [hg] at a
  unfold SelectedV7142Signed at a
  rw [z,z] at a
  rw [t]
  unfold SelectedV7142Signed
  exact (show ∀ u v : Bool, false = (u != false) → (u != v) = v by decide) _ _ a

theorem selectedV7148Frame (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (ar : SelectedV7148Acts q R₈) (aj : SelectedV7148Acts q J₈) :
    ∃ e : P₈, (∀ f i, Gauge₈ q e (R₈ f) i = Gauge₈ q e f (r₈ i)) ∧
      (∀ f i, Gauge₈ q e (J₈ f) i = Gauge₈ q e f (j₈ i)) := by
  let w := Gauge₈ q (Equiv.refl _)
  have wb : Function.Bijective (Ext₃ w) := (selectedV7148Gauge q bij _).1
  obtain ⟨r,hr⟩ := selectedV7148Start q bij R₈ (by decide +kernel) ar
  obtain ⟨j,hj⟩ := selectedV7148Start q bij J₈ (by decide +kernel) aj
  change ∀ f i, w (R₈ f) i = w f (r i) at hr
  change ∀ f i, w (J₈ f) i = w f (j i) at hj
  have fifth (i : Fin 6) : r (r (r (r (r i)))) = i := by
    apply selectedV7148Separate w wb
    intro f
    rw [← hr,← hr,← hr,← hr,← hr]
    rw [(show ∀ x, R₈ (R₈ (R₈ (R₈ (R₈ x)))) = x by decide +kernel) f]
  have moved : ∃ i, r i ≠ i := by
    by_contra! a
    have eq : w (R₈ F₁) = w F₁ := funext fun i => (hr F₁ i).trans (congrArg (w F₁) (a i))
    exact (by decide +kernel : R₈ F₁ ≠ F₁) (((selectedV7142Complete w).mp wb).1 eq)
  obtain ⟨x,z,inj,cycle⟩ := selectedV7148Cycle r fifth moved
  let p : P₈ := Equiv.ofBijective (SelectedV7148Orbit r x z)
    ((Fintype.bijective_iff_injective_and_card _).mpr ⟨inj,rfl⟩)
  change ∀ i, r (p i) = p (r₈ i) at cycle
  let s := (p.trans j).trans p.symm
  have ps (i) : j (p i) = p (s i) := (p.apply_symm_apply _).symm
  have rev (i : Fin 6) : r₈ (s (r₈ i)) = s i := by
    apply p.injective
    rw [← cycle,← ps,← cycle,← ps]
    apply selectedV7148Separate w wb
    intro f
    rw [← hr,← hj,← hr,← hj]
    rw [(show ∀ y, R₈ (J₈ (R₈ y)) = J₈ y by decide +kernel) f]
  obtain ⟨k,t⟩ := (selectedV7148Axes s).1 rev (fun _ _ h => s.injective h)
  have u : ∀ n i j, Sh₈ n i = Sh₈ n j → i = j := by decide +kernel
  let l : P₈ := Equiv.ofBijective (Sh₈ k) ((Fintype.bijective_iff_injective_and_card _).mpr ⟨u k,rfl⟩)
  refine ⟨l.trans p,?_,?_⟩
  · intro f i
    change w (R₈ f) (p (Sh₈ k i)) = w f (p (Sh₈ k (r₈ i)))
    rw [hr,cycle,(show ∀ n a, r₈ (Sh₈ n a) = Sh₈ n (r₈ a) by decide +kernel) k i]
  · intro f i
    change w (J₈ f) (p (Sh₈ k i)) = w f (p (Sh₈ k (j₈ i)))
    rw [hj,ps,t]

def SelectedV7148Mask (b : Bool) (i : Fin 6) := b != decide (i = 5)
local notation "Mask₈" => SelectedV7148Mask
theorem selectedV7148Center (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (zero : ∀ i, q F₀ i = false)
    (rot : ∀ f i, q (R₈ f) i = q f (r₈ i)) (az : SelectedV7148Acts q Z₈) :
    ∃ b, ∀ f i, q (Z₈ f) i = (Mask₈ b i != q f i) := by
  obtain ⟨s,c,h⟩ := az
  have t (f i) : q (Z₈ f) i = (c i != q f (s i)) := congrFun (h f) i
  have d (i) : c (r₈ i) = c i := by
    have u := congrArg (fun f => q f i)
      ((show ∀ y, R₈ (Z₈ y) = Z₈ (R₈ y) by decide +kernel) F₀)
    dsimp only at u
    rw [rot,t,t,rot,zero,zero] at u
    simpa using u
  have comm (i) : s (r₈ i) = r₈ (s i) := by
    apply selectedV7148Separate q bij
    intro f
    have e := (show ∀ y, R₈ (Z₈ y) = Z₈ (R₈ y) by decide +kernel) f
    have a : q (R₈ (Z₈ f)) i = q (Z₈ (R₈ f)) i := congrArg (fun y => q y i) e
    rw [rot,t,t,rot,d] at a
    exact (show ∀ x y z : Bool, (x != y) = (x != z) → y = z by decide) _ _ _ a
  have sq (i) : s (s i) = i := by
    have e (f) : (c i != (c (s i) != q f (s (s i)))) = q f i := by
      rw [← t,← t,(show ∀ y, Z₈ (Z₈ y) = y by decide +kernel) f]
    have a := e F₀
    rw [zero,zero] at a
    apply selectedV7148Separate q bij
    intro f
    exact (show ∀ x y v w : Bool, (x != (y != false)) = false →
      (x != (y != v)) = w → v = w by decide) _ _ _ _ a (e f)
  have idc := (selectedV7148Axes s).2 comm sq
  have ne : c 0 ≠ c 5 := by
    intro e
    have same : ∀ i, c i = c 0 := by
      intro i
      fin_cases i
      · rfl
      · exact (d 1).symm
      · exact (d 2).symm.trans (d 1).symm
      · exact (d 3).symm.trans ((d 2).symm.trans (d 1).symm)
      · exact d 0
      · exact e.symm
    obtain ⟨inj,opp⟩ := (selectedV7142Complete _).mp bij
    cases u : c 0
    · apply (by decide +kernel : Z₈ F₀ ≠ F₀)
      apply inj
      funext i
      rw [t,same,u,idc]
      simp
    · apply opp (Z₈ F₀) F₀
      funext i
      rw [t,same,u,idc]
      change (true != q F₀ i) = !(q F₀ i)
      cases q F₀ i <;> rfl
  obtain ⟨w,rfl⟩ := SelectedV7140Lines.surjective c
  have k : ∀ z : Y₆, (∀ i, SelectedV7140Lines z (r₈ i) = SelectedV7140Lines z i) →
      SelectedV7140Lines z 0 ≠ SelectedV7140Lines z 5 →
      ∀ j, SelectedV7140Lines z j = Mask₈ (SelectedV7140Lines z 0) j := by decide +kernel
  exact ⟨SelectedV7140Lines w 0,fun f i => by rw [t,idc,k w d ne i]⟩

-- A reflection-fixed seed has four independent bits. Its first five lines
-- have three orbits under the reflection. Fold their simultaneous complement.
def SelectedV7148Seed (x : Fin 16) (i : Fin 6) :=
  x.val.testBit ((![0,1,2,2,1,3] : Fin 6 → ℕ) i)
local notation "Seed₈" => SelectedV7148Seed
def SelectedV7148Family (x : Fin 16) := min (x.val%8) (7-x.val%8)
local notation "Fam₈" => SelectedV7148Family
def SelectedV7148Anchor : Fin 4 → Polygon := ![F₀,Face₅ 2,Face₅ 14,Face₅ 24]
local notation "Anc₈" => SelectedV7148Anchor
def SelectedV7148Address (f : Polygon) :=
  ([0,4,1,9,17,25,33,29,37,5,13,21,26,34,2,10,18,14,22,30,38,6,27,35,3,11,19,15,23,31,39,7] : List ℕ).getD (Key₄ f) 0
def SelectedV7148Slot (f : Polygon) : Fin 4 := ⟨SelectedV7148Address f % 4,by omega⟩
def SelectedV7148South (f : Polygon) := (SelectedV7148Address f).testBit 2
def SelectedV7148Turn (f : Polygon) : Fin 5 := ⟨SelectedV7148Address f / 8 % 5,by omega⟩
local notation "Slot₈" => SelectedV7148Slot
local notation "South₈" => SelectedV7148South
local notation "Turn₈" => SelectedV7148Turn
def SelectedV7148Normal (b : Bool) (x y z : Fin 16) (f : Polygon) (i : Fin 6) :=
  let a := (![0,x,y,z] : Fin 4 → Fin 16) (Slot₈ f)
  ((South₈ f && Mask₈ b i) != Seed₈ a ((r₈^[ (Turn₈ f).val ]) i))
local notation "Norm₈" => SelectedV7148Normal

theorem selectedV7148Address : ∀ f : Polygon, (R₈^[ (Turn₈ f).val ])
    (if South₈ f then Z₈ (Anc₈ (Slot₈ f)) else Anc₈ (Slot₈ f)) = f := by decide +kernel

theorem selectedV7148Family : ∀ (b : Bool) (x y : Fin 16), Fam₈ x = Fam₈ y →
    (∀ i, Seed₈ x i = Seed₈ y i) ∨ (∀ i, Seed₈ x i = !(Seed₈ y i)) ∨
    (∀ i, Seed₈ x i = (Mask₈ b i != Seed₈ y i)) ∨
    (∀ i, Seed₈ x i = !(Mask₈ b i != Seed₈ y i)) := by decide +kernel

def SelectedV7148Valid (x y z : Fin 16) : Prop :=
  Fam₈ x ≠ 0 ∧ Fam₈ y ≠ 0 ∧ Fam₈ z ≠ 0 ∧
  Fam₈ x ≠ Fam₈ y ∧ Fam₈ x ≠ Fam₈ z ∧ Fam₈ y ≠ Fam₈ z
@[reducible]
def SelectedV7148DecValid (x y z : Fin 16) : Decidable (SelectedV7148Valid x y z) := by
  unfold SelectedV7148Valid
  infer_instance
attribute [local instance] SelectedV7148DecValid

theorem selectedV7148Seeds (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (zero : ∀ i, q F₀ i = false) (rot : ∀ f i, q (R₈ f) i = q f (r₈ i))
    (rev : ∀ f i, q (J₈ f) i = q f (j₈ i)) (b : Bool)
    (south : ∀ f i, q (Z₈ f) i = (Mask₈ b i != q f i)) :
    ∃ x y z, SelectedV7148Valid x y z ∧ q = Norm₈ b x y z := by
  have fixed (k : Fin 4) : ∃ a, ∀ i, q (Anc₈ k) i = Seed₈ a i := by
    have eq (i) := rev (Anc₈ k) i
    simp only [(show ∀ t, J₈ (Anc₈ t) = Anc₈ t by decide +kernel) k] at eq
    obtain ⟨w,hw⟩ := SelectedV7140Lines.surjective (q (Anc₈ k))
    rw [← hw] at eq ⊢
    exact (show ∀ u : Y₆, (∀ i, SelectedV7140Lines u i = SelectedV7140Lines u (j₈ i)) →
      ∃ a, ∀ i, SelectedV7140Lines u i = Seed₈ a i by decide +kernel) w eq
  choose t ht using fixed
  have inj : Function.Injective (fun k => Fam₈ (t k)) := by
    intro u v h
    obtain ⟨a,d⟩ := (selectedV7142Complete q).mp bij
    have ok : ∀ k l, Anc₈ k = Anc₈ l → k = l := by decide +kernel
    have no : ∀ k l, Anc₈ k ≠ Z₈ (Anc₈ l) := by decide +kernel
    rcases selectedV7148Family b _ _ h with e|e|e|e
    · exact ok _ _ (a (funext fun i => by rw [ht,ht,e]))
    · exact (d (Anc₈ u) (Anc₈ v) (funext fun i => by
        change q (Anc₈ u) i = !(q (Anc₈ v) i)
        rw [ht,ht,e])).elim
    · exact (no u v (a (funext fun i => by rw [south,ht,ht,e]))).elim
    · exact (d (Anc₈ u) (Z₈ (Anc₈ v)) (funext fun i => by
        change q (Anc₈ u) i = !(q (Z₈ (Anc₈ v)) i)
        rw [south,ht,ht,e])).elim
  have t0 : t 0 = 0 := by
    apply (show ∀ a, (∀ i, Seed₈ a i = false) → a = 0 by decide +kernel)
    intro i
    exact (ht 0 i).symm.trans (zero i)
  have ne (u v : Fin 4) (h : u ≠ v) : Fam₈ (t u) ≠ Fam₈ (t v) := fun e => h (inj e)
  have nz (u : Fin 4) (h : u ≠ 0) : Fam₈ (t u) ≠ 0 := by
    have e := ne u 0 h
    rw [t0] at e
    exact e
  refine ⟨t 1,t 2,t 3,⟨nz 1 (by decide),nz 2 (by decide),nz 3 (by decide),
    ne 1 2 (by decide),ne 1 3 (by decide),ne 2 3 (by decide)⟩,?_⟩
  have recu (n : ℕ) (f : Polygon) (i : Fin 6) : q ((R₈^[n]) f) i = q f ((r₈^[n]) i) := by
    induction n generalizing i with
    | zero => rfl
    | succ n ih => rw [Function.iterate_succ_apply',rot,ih,Function.iterate_succ_apply r₈]
  have table : (![0,t 1,t 2,t 3] : Fin 4 → Fin 16) = t := by
    funext k
    fin_cases k
    · exact t0.symm
    all_goals rfl
  funext f i
  refine (congrArg (fun g => q g i) (selectedV7148Address f).symm).trans ?_
  dsimp only [SelectedV7148Normal]
  rw [recu,table]
  have bit := (show ∀ (a : Bool) (k : Fin 5) (l : Fin 6),
    Mask₈ a ((r₈^[k.val]) l) = Mask₈ a l by decide +kernel) b (Turn₈ f) i
  cases South₈ f
  · simp [ht]
  · simp [south,ht,bit]

theorem selectedV7148Classify (q : Ω₈) (bij : Function.Bijective (Ext₃ q))
    (S : Finset (G₇)) (cl : SelectedV7147Closed S) (n : S.card = 20)
    (act : ∀ i ∈ S, SelectedV7148Acts q (A₅ i)) :
    ∃ (g : Equiv.Perm Polygon) (e : P₈) (b : Bool) (x y z : Fin 16),
      SelectedV7148Valid x y z ∧ Gauge₈ (q ∘ g) e = Norm₈ b x y z ∧
      Score₃ q = Score₃ (Norm₈ b x y z) := by
  obtain ⟨g,h,t,a⟩ := selectedV7148Reduce q bij S cl n act
  obtain ⟨e,r,j⟩ := selectedV7148Frame _ h (a 3) (a 1)
  obtain ⟨v,s,w,l⟩ := selectedV7148Gauge _ h e
  obtain ⟨b,u⟩ := selectedV7148Center _ v w r (l _ (a 15))
  obtain ⟨x,y,z,k,p⟩ := selectedV7148Seeds _ v w r j b u
  exact ⟨g,e,b,x,y,z,k,p,t.symm.trans (s.symm.trans (congrArg Score₃ p))⟩


def SelectedV7148Fast (q : Ω₈) : ℕ :=
  ∑ e : Edge, if Dist₄ (q (faceAt e false)) (q (faceAt e true)) = 1 then 1 else 0
theorem selectedV7148Fast (q : Ω₈) : Score₃ q = SelectedV7148Fast q :=
  Finset.sum_congr rfl fun _ _ => (selectedV7145Metric _ _).1

def SelectedV7148Win (b : Bool) (x y z : Fin 16) : Bool :=
  if b then decide ((x,y,z) ∈ ([(1,5,4),(4,1,2),(6,2,3),(9,13,12),(14,10,11)] :
    List (Fin 16 × Fin 16 × Fin 16))) else decide ((x,y,z) = (4,1,13))

set_option maxHeartbeats 3500000000 in
theorem selectedV7148Cap : ∀ (b : Bool) (x y z : Fin 16), SelectedV7148Valid x y z →
    let m := SelectedV7148Fast (Norm₈ b x y z)
    m ≤ 40 ∧ (m = 40 ↔ SelectedV7148Win b x y z = true) := by
  intro b x
  cases b <;> fin_cases x <;> decide +kernel

theorem selectedV7148Maximum :
    IsGreatest {n : ℕ | ∃ (q : Ω₈) (S : Finset (G₇)),
      Function.Bijective (Ext₃ q) ∧ SelectedV7147Closed S ∧ S.card = 20 ∧
      (∀ i ∈ S, SelectedV7148Acts q (A₅ i)) ∧ Score₃ q = n} 40 := by
  constructor
  · let S := Finset.univ.image SelectedV7145Inc
    obtain ⟨bij,score,k⟩ := selectedV7148Forty
    refine ⟨Fort₈,S,bij,⟨?_,?_⟩,?_,?_,score⟩
    · exact Finset.mem_image.mpr ⟨0,Finset.mem_univ _,rfl⟩
    · have t : ∀ i j : Fin 20, μ₇ (Inc₅ i) (Inc₅ j) ∈ S := by unfold S; decide +kernel
      intro a ha b hb
      obtain ⟨i,_,rfl⟩ := Finset.mem_image.mp ha
      obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hb
      exact t _ _
    · unfold S
      decide +kernel
    · intro i hi
      obtain ⟨j,_,rfl⟩ := Finset.mem_image.mp hi
      exact k j
  · rintro n ⟨q,S,h,cl,num,t,rfl⟩
    obtain ⟨_,_,b,x,y,z,v,_,e⟩ := selectedV7148Classify q h S cl num t
    rw [e,selectedV7148Fast]
    exact (selectedV7148Cap b x y z v).1


-- Loss of two faces; an adjacent pair is a correlated local fault.
def SelectedV7148Remain (q : Ω₈) (a b : Polygon) : ℕ :=
  ∑ d : Dart, if SelectedV7145Radius q d 1 ≠ SelectedV7145Radius q d 2 ∧
    (∀ i : Fin 3, SelectedV7142At d i ≠ a ∧ SelectedV7142At d i ≠ b) then 1 else 0
local notation "Remain₈" => SelectedV7148Remain

theorem selectedV7148Pair :
    (∀ a b, 16 ≤ Remain₈ (Q₄ 2) a b ∧ 20 ≤ Remain₈ (Q₄ 4) a b) ∧
    Remain₈ (Q₄ 2) (Face₅ 14) (Face₅ 18) = 16 ∧ Remain₈ (Q₄ 4) (Face₅ 16) (Face₅ 20) = 20 ∧
    (∀ a b, b ∈ N₄ a → 20 ≤ Remain₈ (Q₄ 2) a b ∧ 23 ≤ Remain₈ (Q₄ 4) a b) ∧
    Face₅ 22 ∈ N₄ (Face₅ 12) ∧ Remain₈ (Q₄ 2) (Face₅ 12) (Face₅ 22) = 20 ∧
    Face₅ 16 ∈ N₄ (Face₅ 12) ∧ Remain₈ (Q₄ 4) (Face₅ 12) (Face₅ 16) = 23 := by decide +kernel

-- Both charts have access to the two distance tests. Only sites where
-- both tests tie remain undecided under sequential refinement.
def SelectedV7148Joint (a b : Polygon) : ℕ :=
  ∑ d : Dart, if (SelectedV7145Radius (Q₄ 2) d 1 ≠ SelectedV7145Radius (Q₄ 2) d 2 ∨
    SelectedV7145Radius (Q₄ 4) d 1 ≠ SelectedV7145Radius (Q₄ 4) d 2) ∧
    (∀ i : Fin 3, SelectedV7142At d i ≠ a ∧ SelectedV7142At d i ≠ b) then 1 else 0

theorem selectedV7148Joint :
    (∀ a b, 35 ≤ SelectedV7148Joint a b) ∧ SelectedV7148Joint (Face₅ 12) (Face₅ 14) = 35 ∧
    (∀ a b, b ∈ N₄ a → 37 ≤ SelectedV7148Joint a b) ∧
    SelectedV7148Joint (Face₅ 12) (Face₅ 16) = 37 := by decide +kernel


-- Arbitrary walks of the actual face graph with six independent sign changes.
-- G may be restricted to the surviving subgraph; no global frame is prescribed.
local notation "Pt₈" => Polygon × (L₆)
def SelectedV7148Link (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆))
    (x y : Pt₈) := G x.1 y.1 ∧ ∀ i, (x.2 i != d x.1 y.1 i) = y.2 i
local notation "Link₈" => SelectedV7148Link
local notation "RT₈" => Relation.ReflTransGen
def SelectedV7148Flat (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆)) :=
  ∀ (f : Polygon) (x y : L₆), RT₈ (Link₈ G d) (f,x) (f,y) → x = y
def SelectedV7148FrameOK (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆))
    (s : Ω₈) := ∀ f z, G f z → ∀ i, (s f i != d f z i) = s z i

theorem selectedV7148Invariant (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆))
    (s : Ω₈) (ok : SelectedV7148FrameOK G d s) (x y : Pt₈) (h : RT₈ (Link₈ G d) x y) :
    ∀ i, (x.2 i != s x.1 i) = (y.2 i != s y.1 i) := by
  induction h with
  | refl => exact fun _ => rfl
  | tail _ step ih =>
    intro i
    rw [ih,← step.2 i,← ok _ _ step.1 i]
    exact (show ∀ a b c : Bool, (a != b) = ((a != c) != (b != c)) by decide) _ _ _

theorem selectedV7148Walk (G : Polygon → Polygon → Prop) (sym : ∀ a b, G a b → G b a)
    (d : Polygon → Polygon → (L₆)) (rev : ∀ a b, G a b → d a b = d b a)
    (r : Polygon) (reach : ∀ f, RT₈ G r f) :
    SelectedV7148Flat G d ↔ ∃ s, SelectedV7148FrameOK G d s := by
  constructor
  · intro flat
    let root : Pt₈ := (r,fun _ => false)
    have paths (f : Polygon) : ∃ v, RT₈ (Link₈ G d) root (f,v) := by
      induction (reach f) with
      | refl => exact ⟨_,Relation.ReflTransGen.refl⟩
      | @tail a b _ h ih =>
        obtain ⟨v,k⟩ := ih
        exact ⟨fun i => v i != d a b i,k.tail ⟨h,fun _ => rfl⟩⟩
    choose s hs using paths
    have back (x y : Pt₈) (k : RT₈ (Link₈ G d) x y) : RT₈ (Link₈ G d) y x := by
      induction k with
      | refl => exact Relation.ReflTransGen.refl
      | @tail a b _ h ih =>
        refine Relation.ReflTransGen.head ⟨sym _ _ h.1,?_⟩ ih
        intro i
        rw [← rev _ _ h.1,← h.2 i]
        exact (show ∀ u v : Bool, ((u != v) != v) = u by decide) _ _
    refine ⟨s,fun f z h i => ?_⟩
    have w : RT₈ (Link₈ G d) root (z,fun j => s f j != d f z j) :=
      (hs f).tail ⟨h,fun _ => rfl⟩
    exact congrFun (flat z _ _ ((back _ _ w).trans (hs z))) i
  · rintro ⟨s,ok⟩ f x y h
    funext i
    exact (show ∀ a b c : Bool, (a != c) = (b != c) → a = b by decide)
      _ _ _ (selectedV7148Invariant G d s ok _ _ h i)

-- For a connected surviving graph, the values at one root parametrize
-- exactly the entire compatible family of refinements.
theorem selectedV7148Information (G : Polygon → Polygon → Prop)
    (d : Polygon → Polygon → (L₆)) (r : Polygon) (reach : ∀ f, RT₈ G r f)
    (w : Ω₈) (ok : SelectedV7148FrameOK G d w) :
    Function.Bijective (fun s : {t : Ω₈ // SelectedV7148FrameOK G d t} => s.val r) := by
  constructor
  · intro a b e
    apply Subtype.ext
    funext f i
    have same (z : Polygon) : a.val z = b.val z := by
      induction (reach z) with
      | refl => exact e
      | tail _ h ih =>
        funext j
        rw [← a.property _ _ h,← b.property _ _ h,ih]
    exact congrFun (same f) i
  · intro x
    refine ⟨⟨fun f i => (x i != w r i) != w f i,?_⟩,?_⟩
    · intro f z h i
      dsimp only
      rw [← ok _ _ h i]
      exact (show ∀ a b c : Bool, ((a != b) != c) = (a != (b != c)) by decide) _ _ _
    · funext i
      exact (show ∀ a b : Bool, ((a != b) != b) = a by decide) _ _


-- Removing the signed frame from a leaf witness preserves the actual
-- automorphism in the orbit parameter.
theorem selectedV7148Undo (q : Ω₈) (e : P₈) (r : Fin 9) (x : Param₅)
    (h : Gauge₈ q e = Im₅ r x) : ∃ y, q = Im₅ r y := by
  refine ⟨(x.1,e.symm.trans x.2.1,fun i => q F₀ i != x.2.2 (e.symm i)),?_⟩
  funext f i
  have k := congrFun (congrFun h f) (e.symm i)
  unfold SelectedV7148Gauge SelectedV7145Image SelectedV7142Signed at k
  rw [Equiv.apply_symm_apply] at k
  exact (show ∀ a b c d : Bool, (a != b) = (c != d) → b = ((a != c) != d) by decide)
    _ _ _ _ k

theorem selectedV7148Root :
    SelectedV7146Node (fun _ => Finset.univ) ↔
    ∀ q : Ω₈, Function.Bijective (Ext₃ q) → 56 ≤ Score₃ q →
      (∀ j, q F₀ j = false) → ∃ r x, q = Im₅ r x := by
  constructor
  · intro h q bij n _
    obtain ⟨a,b⟩ := h q bij (fun _ => Finset.mem_univ _)
    exact b (le_antisymm a n)
  · intro h q bij _
    by_cases n : 56 ≤ Score₃ q
    · obtain ⟨a,b,c,_⟩ := selectedV7148Gauge q bij (Equiv.refl _)
      obtain ⟨r,x,k⟩ := h _ a (b.symm ▸ n) c
      obtain ⟨y,e⟩ := selectedV7148Undo _ _ _ _ k
      exact ⟨le_of_eq ((congrArg Score₃ e).trans (selectedV7145Valid r y).2),fun _ => ⟨r,y,e⟩⟩
    · exact ⟨by omega,fun e => (n e.ge).elim⟩

-- XOR collision pruning: every step is an actual coordinate change.
-- Formal colours can be mapped to the same physical axis.
def SelectedV7148Xor {D : Type} (axis : D → Fin 6) : List D → (L₆) → (L₆)
  | [], x => x
  | a::l, x => Ch₂ (axis a) (SelectedV7148Xor axis l x)

theorem selectedV7148Swap {D : Type} (axis : D → Fin 6) (l m : List D)
    (p : l.Perm m) (x : L₆) : SelectedV7148Xor axis l x = SelectedV7148Xor axis m x := by
  induction p with
  | nil => rfl
  | cons a _ ih => exact congrArg (Ch₂ (axis a)) ih
  | swap a b l =>
    exact (show ∀ (i j : Fin 6) (y : L₆), Ch₂ i (Ch₂ j y) = Ch₂ j (Ch₂ i y) by
      intro i j y
      obtain ⟨z,rfl⟩ := SelectedV7140Lines.surjective y
      exact funext ((show ∀ i j (z : Y₆) k, Ch₂ i (Ch₂ j (SelectedV7140Lines z)) k =
        Ch₂ j (Ch₂ i (SelectedV7140Lines z)) k by decide +kernel) i j z)) _ _ _
  | trans _ _ a b => exact a.trans b

theorem selectedV7148Collision {D : Type} (axis : D → Fin 6) (q : Ω₈)
    (bij : Function.Bijective (Ext₃ q)) (f z : Polygon) (ne : f ≠ z)
    (l m : List D) (a : D) (x : L₆) (u : q f = SelectedV7148Xor axis l x)
    (v : q z = SelectedV7148Xor axis m x) (p : l.Perm (a::a::m)) : False := by
  apply ne
  apply ((selectedV7142Complete _).mp bij).1
  rw [u,v,selectedV7148Swap axis l _ p]
  change Ch₂ (axis a) (Ch₂ (axis a) _) = _
  generalize SelectedV7148Xor axis m x = y
  obtain ⟨w,rfl⟩ := SelectedV7140Lines.surjective y
  exact funext ((show ∀ i (r : Y₆) j, Ch₂ i (Ch₂ i (SelectedV7140Lines r)) j =
    SelectedV7140Lines r j by decide +kernel) (axis a) w)

theorem selectedV7148Numbers :
    (∑ x : Fin 16, ∑ y : Fin 16, ∑ z : Fin 16,
      if SelectedV7148Valid x y z then 2 else 0 : ℕ) = 768 ∧
    (∑ b : Bool, ∑ x : Fin 16, ∑ y : Fin 16, ∑ z : Fin 16,
      if SelectedV7148Valid x y z ∧ SelectedV7148Win b x y z then 1 else 0 : ℕ) = 6 := by
  decide +kernel

-- Repair by a closest compatible sign field. Counts are directional per
-- observation, so a missing reverse channel carries no artificial cost.
open scoped Classical
def SelectedV7148Delta (s : Ω₈) (a b : Polygon) (i : Fin 6) := s a i != s b i
def SelectedV7148Loss (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆)) (s : Ω₈) :=
  ∑ a : Polygon, ∑ b : Polygon, if G a b then Dist₄ (d a b) (SelectedV7148Delta s a b) else 0

theorem selectedV7148Repair (G : Polygon → Polygon → Prop) (d : Polygon → Polygon → (L₆)) :
    ∃ s, SelectedV7148Flat G (SelectedV7148Delta s) ∧
      ∀ t, SelectedV7148Loss G d s ≤ SelectedV7148Loss G d t := by
  obtain ⟨s,_,best⟩ := Finset.exists_min_image Finset.univ (SelectedV7148Loss G d) Finset.univ_nonempty
  refine ⟨s,?_,fun t => best t (Finset.mem_univ _)⟩
  have ok : SelectedV7148FrameOK G (SelectedV7148Delta s) s := by
    intro a b _ i
    exact (show ∀ x y : Bool, (x != (x != y)) = y by decide) _ _
  intro f x y h
  funext i
  exact (show ∀ a b c : Bool, (a != c) = (b != c) → a = b by decide)
    _ _ _ (selectedV7148Invariant G _ _ ok _ _ h i)

-- Failures remove vertices. A hop is allowed only along a surviving physical edge.
def SelectedV7148Edge (live : Polygon → Prop) (a b : Polygon) :=
  live a ∧ b ∈ N₄ a ∧ live b
def SelectedV7148Path (live : Polygon → Prop) (a : Polygon) : ℕ → Polygon → Prop
  | 0, b => b = a
  | k+1, b => ∃ c, SelectedV7148Path live a k c ∧ SelectedV7148Edge live c b
local notation "Path₈" => SelectedV7148Path
local notation "Hop₈" => SelectedV7148Edge

theorem selectedV7148Shortest (live : Polygon → Prop) (a b : Polygon) :
    RT₈ (Hop₈ live) a b ↔ ∃ k, IsLeast {n | Path₈ live a n b} k := by
  constructor
  · intro h
    have ex : ∃ k, Path₈ live a k b := by
      induction h with
      | refl => exact ⟨0,rfl⟩
      | tail _ e ih =>
        obtain ⟨n,p⟩ := ih
        exact ⟨n+1,_,p,e⟩
    exact ⟨Nat.find ex,Nat.find_spec ex,fun _ t => Nat.find_min' ex t⟩
  · rintro ⟨k,p,lower⟩
    clear lower
    change Path₈ live a k b at p
    induction k generalizing b with
    | zero =>
      change b = a at p
      rw [p]
    | succ k ih =>
      obtain ⟨c,t,e⟩ := p
      exact (ih c t).tail e

-- One complete delivery consumes the chosen number of hops. For distinct
-- active endpoints no additional assumption on future service is needed.
theorem selectedV7148Reroute (live : Polygon → Prop) (a b : Polygon) (ha : live a) (hb : live b)
    (u v : ℕ → ℕ) (hu : Monotone u) (hv : Monotone v) (n m : ℕ) :
    let k := SelectedV7145Epoch n m
    (∃ l, Path₈ live a l b ∧ ∃ T, ∀ t ≥ T,
      n + min (u t-l) (960*k-n) = 960*k ∧ m + min (v t-l) (3264*k-m) = 3264*k) ↔
    (live a ∧ live b ∧ ∃ l, IsLeast {j | Path₈ live a j b} l ∧
      (∃ t, 960*k-n ≤ u t-l) ∧ (∃ t, 3264*k-m ≤ v t-l)) := by
  dsimp only
  have sync (l : ℕ) := selectedV7147Sync n m (fun t => u t-l) (fun t => v t-l)
    (fun _ _ h => Nat.sub_le_sub_right (hu h) l) (fun _ _ h => Nat.sub_le_sub_right (hv h) l)
  constructor
  · rintro ⟨l,p,t⟩
    have ex : ∃ j, Path₈ live a j b := ⟨l,p⟩
    have le : Nat.find ex ≤ l := Nat.find_min' ex p
    obtain ⟨⟨i,h⟩,⟨j,g⟩⟩ := (sync l).mp t
    exact ⟨ha,hb,_,⟨Nat.find_spec ex,fun _ z => Nat.find_min' ex z⟩,
      ⟨i,le_trans h (Nat.sub_le_sub_left le _)⟩,⟨j,le_trans g (Nat.sub_le_sub_left le _)⟩⟩
  · rintro ⟨_,_,l,p,t⟩
    exact ⟨l,p.1,(sync l).mpr t⟩

-- The clock, learned weights and memory can all be included in the state.
-- A recurring whole state forces eventual periodicity without a ranking.
def SelectedV7148Period {X : Type} (x : ℕ → X) (p : ℕ) :=
  ∃ t, ∀ n ≥ t, x (n+p) = x n
local notation "Period₈" => SelectedV7148Period

theorem selectedV7148Finite {X : Type} [Finite X] (x : ℕ → X)
    (closed : ∀ i j, x i = x j → x (i+1) = x (j+1)) :
    ∃ p, 0 < p ∧ Period₈ x p := by
  have notinj : ¬ Function.Injective x := by
    intro h
    letI : Finite ℕ := Finite.of_injective x h
    exact not_finite ℕ
  have pair0 : ∃ i j, x i = x j ∧ i ≠ j := by
    by_contra! hn
    exact notinj (fun {i j} => hn i j)
  obtain ⟨i,j,e,h⟩ := pair0
  have pair : ∃ a b : ℕ, a < b ∧ x a = x b := by
    rcases lt_or_gt_of_ne h with t|t
    · exact ⟨i,j,t,e⟩
    · exact ⟨j,i,t,e.symm⟩
  obtain ⟨a,b,t,u⟩ := pair
  refine ⟨b-a,by omega,a,?_⟩
  intro n hn
  induction n,hn using Nat.le_induction with
  | base => rw [show a+(b-a) = b by omega,u]
  | succ n _ ih =>
    rw [show n+1+(b-a) = n+(b-a)+1 by omega]
    exact closed _ _ ih

theorem selectedV7148Regime {X : Type} (x : ℕ → X) :
    (∃ t, ∀ n ≥ t, x n = x t) ∨
    (∃ p, 1 < p ∧ Period₈ x p ∧ ∀ q, 0 < q → q < p → ¬ Period₈ x q) ∨
    (∀ p : ℕ, 0 < p → ∀ t, ∃ n ≥ t, x (n+p) ≠ x n) := by
  by_cases ex : ∃ p, 0 < p ∧ Period₈ x p
  · obtain ⟨h,u⟩ := Nat.find_spec ex
    by_cases e : Nat.find ex = 1
    · left
      rw [e] at u
      obtain ⟨t,v⟩ := u
      refine ⟨t,?_⟩
      intro n hn
      induction n,hn using Nat.le_induction with
      | base => rfl
      | succ n le ih => exact (v n le).trans ih
    · exact Or.inr (Or.inl ⟨Nat.find ex,by omega,u,fun q a b c =>
        (Nat.find_min ex b) ⟨a,c⟩⟩)
  · right
    right
    intro p hp t
    by_contra! e
    exact ex ⟨p,hp,t,e⟩

-- Decode arrows themselves from a separating family. The category laws
-- are transported via the inverse on the attained observations.
section
variable {C D : Type} [Category.{0} C] (u : D → C)
    (O : D → D → Type) (decode : ∀ a b, O a b ≃ (u a ⟶ u b))
@[reducible]
def SelectedV7148Observed : Category.{0} D where
  Hom := O
  id a := (decode a a).symm (𝟙 (u a))
  comp {a b c} f g := (decode a c).symm (decode a b f ≫ decode b c g)
  id_comp := by
    intro a b f
    exact (show (decode a b).symm
      (decode a a ((decode a a).symm (𝟙 (u a))) ≫ decode a b f) = f by simp)
  comp_id := by
    intro a b f
    exact (show (decode a b).symm
      (decode a b f ≫ decode b b ((decode b b).symm (𝟙 (u b)))) = f by simp)
  assoc := by
    intro a b c d f g h
    apply (decode a d).injective
    change decode a d ((decode a d).symm
      (decode a c ((decode a c).symm (decode a b f ≫ decode b c g)) ≫ decode c d h)) =
      decode a d ((decode a d).symm
        (decode a b f ≫ decode b d ((decode b d).symm (decode b c g ≫ decode c d h))))
    simp

def SelectedV7148Decode :
    letI := SelectedV7148Observed u O decode
    D ⥤ C := by
  letI := SelectedV7148Observed u O decode
  exact {
    obj := u
    map := fun {a b} f => decode a b f
    map_id := fun a => (decode a a).apply_symm_apply _
    map_comp := fun {a b c} _ _ => (decode a c).apply_symm_apply _ }

open CategoryTheory.Bicategory
def SelectedV7148Pseudo :
    letI := SelectedV7148Observed u O decode
    LocallyDiscrete D ⥤ᵖ LocallyDiscrete C := by
  letI := SelectedV7148Observed u O decode
  exact (SelectedV7148Decode u O decode).toPseudofunctor
end

section
variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)

local notation "FiveCat₈" => SelectedV675Space

theorem selectedV7148Five {r s : Rte} (f : Tri r s) {I B : Type}
    (live : I → Prop)
    (read : ∀ X Y : FiveCat₈ f f, (X ⟶ Y) → B)
    (test : ∀ X Y : FiveCat₈ f f, I → (X ⟶ Y) → Bool)
    (spec : ∀ X Y a b, read X Y a = read X Y b ↔ ∀ i, live i → test X Y i a = test X Y i b)
    (sep : ∀ X Y a b, a ≠ b → ∃ i, live i ∧ test X Y i a ≠ test X Y i b) :
    ∃ decode : ∀ X Y : FiveCat₈ f f, Set.range (read X Y) ≃ (X ⟶ Y),
      (∀ X Y a, decode X Y ⟨read X Y a,a,rfl⟩ = a) ∧
      ∃ (X : FiveCat₈ f f) (a b : Set.range (read X X)),
        selectedV763Genuine f f (decode X X a) ∧ selectedV763Genuine f f (decode X X b) ∧
        ¬ ∃ (T : FiveCat₈ f f) (w : Set.range (read X T)),
          selectedV763Upper f f (decode X X a) (decode X X b) (decode X T w) := by
  have inj (X Y) : Function.Injective (read X Y) := by
    intro a b e
    by_contra h
    obtain ⟨i,k,t⟩ := sep X Y a b h
    exact t ((spec X Y a b).mp e i k)
  let dec := fun X Y => (Equiv.ofInjective (read X Y) (inj X Y)).symm
  have law (X Y a) : dec X Y ⟨read X Y a,a,rfl⟩ = a :=
    (Equiv.ofInjective (read X Y) (inj X Y)).symm_apply_apply _
  obtain ⟨X,v,w,h,k,bad⟩ := selectedV764Counter f
  refine ⟨dec,law,X,⟨read X X v,v,rfl⟩,⟨read X X w,w,rfl⟩,?_,?_,?_⟩
  · rw [law]
    exact h
  · rw [law]
    exact k
  · rintro ⟨T,z,t⟩
    rw [law,law] at t
    exact bad ⟨T,_,t⟩

theorem selectedV7148Raw {r s : Rte} {f g : Tri r s} {α β : Four f g}
    {B : Type} (read : Five α β → B) (sep : Function.Injective read) (w : Five α β) :
    (Equiv.ofInjective read sep).symm ⟨read w,w,rfl⟩ = w ∧
    selectedV675Step ((Equiv.ofInjective read sep).symm ⟨read w,w,rfl⟩) = selectedV675Step w := by
  have t : (Equiv.ofInjective read sep).symm ⟨read w,w,rfl⟩ = w :=
    (Equiv.ofInjective read sep).symm_apply_apply w
  exact ⟨t,by rw [t]⟩
end

-- Conversely each of the 768 parameter choices gives a genuine layout.
def SelectedV7148Letter (b : Bool) (x : Fin 16) (s : Bool) (t : Fin 5) (i : Fin 6) :=
  (s && Mask₈ b i) != Seed₈ x ((r₈^[t.val]) i)
local notation "Letter₈" => SelectedV7148Letter

theorem selectedV7148Disjoint : ∀ (b : Bool) (x y : Fin 16) (s t : Bool) (u v : Fin 5),
    ((∀ i, Letter₈ b x s u i = Letter₈ b y t v i) ∨
     (∀ i, Letter₈ b x s u i = !(Letter₈ b y t v i))) → Fam₈ x = Fam₈ y := by
  intro b x
  cases b <;> fin_cases x <;> decide +kernel

theorem selectedV7148Within : ∀ (b : Bool) (x : Fin 16) (s t : Bool) (u v : Fin 5),
    (Fam₈ x = 0 → u = 0 ∧ v = 0) →
    ((∀ i, Letter₈ b x s u i = Letter₈ b x t v i) → s = t ∧ u = v) ∧
    ¬ (∀ i, Letter₈ b x s u i = !(Letter₈ b x t v i)) := by decide +kernel

theorem selectedV7148Valid (b : Bool) (x y z : Fin 16) (good : SelectedV7148Valid x y z) :
    Function.Bijective (Ext₃ (Norm₈ b x y z)) ∧
    ∀ i : Fin 20, SelectedV7148Acts (Norm₈ b x y z) (A₅ (Inc₅ i)) := by
  let t : Fin 4 → Fin 16 := ![0,x,y,z]
  let a := fun f => t (Slot₈ f)
  have distinct : ∀ X Y Z : Fin 16, SelectedV7148Valid X Y Z →
      ∀ i j : Fin 4, Fam₈ (![0,X,Y,Z] i) = Fam₈ (![0,X,Y,Z] j) → i = j := by decide +kernel
  have inj : Function.Injective (fun i => Fam₈ (t i)) := fun {i j} => distinct x y z good i j
  have u (f) (h : Fam₈ (a f) = 0) : Turn₈ f = 0 := by
    have e : Slot₈ f = 0 := inj (show Fam₈ (t (Slot₈ f)) = Fam₈ (t 0) from h)
    exact (show ∀ g, Slot₈ g = 0 → Turn₈ g = 0 by decide +kernel) f e
  have close (f g) (h : Fam₈ (a f) = Fam₈ (a g)) : Slot₈ f = Slot₈ g := inj h
  constructor
  · apply (selectedV7142Complete _).mpr
    constructor
    · intro f g h
      have e := close f g (selectedV7148Disjoint b (a f) (a g) (South₈ f) (South₈ g) (Turn₈ f) (Turn₈ g)
        (Or.inl (show ∀ i, Letter₈ b (a f) (South₈ f) (Turn₈ f) i =
          Letter₈ b (a g) (South₈ g) (Turn₈ g) i from congrFun h)))
      have eq : a g = a f := congrArg t e.symm
      have same : ∀ i, Letter₈ b (a f) (South₈ f) (Turn₈ f) i =
          Letter₈ b (a g) (South₈ g) (Turn₈ g) i := congrFun h
      rw [eq] at same
      obtain ⟨v,w⟩ := (selectedV7148Within b (a f) (South₈ f) (South₈ g) (Turn₈ f) (Turn₈ g)
        (fun r => ⟨u f r,u g (by rw [eq]; exact r)⟩)).1 same
      exact (show ∀ i j, Slot₈ i = Slot₈ j → South₈ i = South₈ j → Turn₈ i = Turn₈ j →
        i = j by decide +kernel) f g e v w
    · intro f g h
      have same : ∀ i, Letter₈ b (a f) (South₈ f) (Turn₈ f) i =
          !(Letter₈ b (a g) (South₈ g) (Turn₈ g) i) := congrFun h
      have e := close f g (selectedV7148Disjoint b (a f) (a g) (South₈ f) (South₈ g) (Turn₈ f) (Turn₈ g) (Or.inr same))
      have eq : a g = a f := congrArg t e.symm
      rw [eq] at same
      exact (selectedV7148Within b (a f) (South₈ f) (South₈ g) (Turn₈ f) (Turn₈ g)
        (fun r => ⟨u f r,u g (by rw [eq]; exact r)⟩)).2 same
  · intro j
    have perm : ∀ i l k, SelectedV7145Axis i l = SelectedV7145Axis i k → l = k := by decide +kernel
    have maps : ∀ i f, Slot₈ (A₅ (Inc₅ i) f) = Slot₈ f ∧
      ∀ (m : Bool) (w : Fin 16) (l : Fin 6), (Slot₈ f = 0 → w = 0) →
        Letter₈ m w (South₈ (A₅ (Inc₅ i) f)) (Turn₈ (A₅ (Inc₅ i) f)) l =
        ((decide (10 ≤ i.val) && Mask₈ m l) !=
          Letter₈ m w (South₈ f) (Turn₈ f) (SelectedV7145Axis i l)) := by
      intro i
      fin_cases i <;> decide +kernel
    refine ⟨Equiv.ofBijective _ ((Fintype.bijective_iff_injective_and_card _).mpr ⟨perm j,rfl⟩),
      fun i => decide (10 ≤ j.val) && Mask₈ b i,?_⟩
    intro f
    funext i
    unfold SelectedV7148Normal SelectedV7142Signed
    rw [(maps j f).1]
    exact (maps j f).2 b (a f) i (fun e => congrArg t e)

#print axioms SelectedV7148Forty
#print axioms selectedV7148Forty
#print axioms SelectedV7148Base
#print axioms selectedV7148Conjugate
#print axioms SelectedV7148Acts
#print axioms selectedV7148Reduce
#print axioms SelectedV7148Gauge
#print axioms selectedV7148Gauge
#print axioms SelectedV7148R
#print axioms SelectedV7148J
#print axioms SelectedV7148Orbit
#print axioms SelectedV7148Cycle
#print axioms SelectedV7148DecCycle
#print axioms selectedV7148Cycle
#print axioms SelectedV7148Shift
#print axioms selectedV7148Axes
#print axioms selectedV7148Separate
#print axioms selectedV7148Start
#print axioms selectedV7148Frame
#print axioms SelectedV7148Mask
#print axioms selectedV7148Center
#print axioms SelectedV7148Seed
#print axioms SelectedV7148Family
#print axioms SelectedV7148Anchor
#print axioms SelectedV7148Address
#print axioms SelectedV7148Slot
#print axioms SelectedV7148South
#print axioms SelectedV7148Turn
#print axioms SelectedV7148Normal
#print axioms selectedV7148Address
#print axioms selectedV7148Family
#print axioms SelectedV7148Valid
#print axioms SelectedV7148DecValid
#print axioms selectedV7148Seeds
#print axioms selectedV7148Classify
#print axioms SelectedV7148Fast
#print axioms selectedV7148Fast
#print axioms SelectedV7148Win
#print axioms selectedV7148Cap
#print axioms selectedV7148Maximum
#print axioms SelectedV7148Remain
#print axioms selectedV7148Pair
#print axioms SelectedV7148Joint
#print axioms selectedV7148Joint
#print axioms SelectedV7148Link
#print axioms SelectedV7148Flat
#print axioms SelectedV7148FrameOK
#print axioms selectedV7148Invariant
#print axioms selectedV7148Walk
#print axioms selectedV7148Information
#print axioms selectedV7148Undo
#print axioms selectedV7148Root
#print axioms SelectedV7148Xor
#print axioms selectedV7148Swap
#print axioms selectedV7148Collision
#print axioms selectedV7148Numbers
#print axioms SelectedV7148Delta
#print axioms SelectedV7148Loss
#print axioms selectedV7148Repair
#print axioms SelectedV7148Edge
#print axioms SelectedV7148Path
#print axioms selectedV7148Shortest
#print axioms selectedV7148Reroute
#print axioms SelectedV7148Period
#print axioms selectedV7148Finite
#print axioms selectedV7148Regime
#print axioms SelectedV7148Observed
#print axioms SelectedV7148Decode
#print axioms SelectedV7148Pseudo
#print axioms selectedV7148Five
#print axioms selectedV7148Raw
#print axioms SelectedV7148Letter
#print axioms selectedV7148Disjoint
#print axioms selectedV7148Within
#print axioms selectedV7148Valid

end
end KUOS.Architecture.QiC60SharedEdgeV7148
