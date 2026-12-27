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
def SelectedV7148DecCycle (r : Fin 6 → Fin 6) : Decidable (SelectedV7148Cycle r) := by
  unfold SelectedV7148Cycle
  infer_instance

attribute [local instance] SelectedV7148DecCycle
theorem selectedV7148Cycle (r : P₈) : SelectedV7148Cycle r := by
  have h : ∀ a b c d e f : Fin 6, SelectedV7148Cycle ![a,b,c,d,e,f] := by decide +kernel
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
      ((∀ i, t (r₈ i) = r₈ (t i)) → (∀ i, t (t i) = i) → ∀ i, t i = i) := by decide +kernel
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
  obtain ⟨k,t⟩ := (selectedV7148Axes s).1 rev (fun _ _ => s.injective)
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

end
end KUOS.Architecture.QiC60SharedEdgeV7148
