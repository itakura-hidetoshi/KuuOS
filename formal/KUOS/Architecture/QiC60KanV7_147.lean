import KUOS.Architecture.QiC60KanV7_146

/-! Affine descent, labelled tetrahedra and relative Kan comparison.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7147
open KUOS.Architecture.QiC60KanV7146
open KUOS.Architecture.QiC60KanV7145
open KUOS.Architecture.QiC60KanV7144
open KUOS.Architecture.QiC60KanV7143
open KUOS.Architecture.QiC60KanV7142
open KUOS.Architecture.QiC60KanV7141
open KUOS.Architecture.QiC60KanV7125
open KUOS.Architecture.QiC60KanV7140
open KUOS.Architecture.QiC60KanV7139
open KUOS.Architecture.QiC60KanV7138
open KUOS.Architecture.QiC60KanV7137
open KUOS.Architecture.QiC60KanV7136
open KUOS.Architecture.QiC60KanV7135
open KUOS.Architecture.QiC60KanV7123
open KUOS.Architecture.QiC60KanV7134
open KUOS.Architecture.QiC60KanV7133
open KUOS.Architecture.QiC60KanV7132
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7130
open KUOS.Architecture.QiC60KanV7129
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60KanV7126
open KUOS.Architecture.QiC60KanV7124
open KUOS.Architecture.QiC60SharedEdgeV7121
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 4000000
noncomputable section

local notation "X₀" => SSet.toTop.obj selectedV7120Nerve

local notation "A₁" => AddCircle (1 : ℝ)
local notation "π₃" => ((↑) : ℝ → A₁)

local notation "E₆" => {v : ℝ → ℝ // ∃ t, v t ≠ 0}
local notation "B₆" => {p : X₀ × E₆ // selectedV7129Proj (Prod.snd p) = selectedV7131Real (Prod.fst p)}
variable {m n : ℕ}

local notation "s₇" => selectedV7137Scale
local notation "D₇" => selectedV7137FiberSet
local notation "E₇" => (AddCircle.homeomorphCircle (one_ne_zero : (1 : ℝ) ≠ 0))
local notation "Y₈" => (ℝ → ℂ)
local notation "T₈" => (I × I)

local notation "Z₉" => {u : B₆ × Y₈ // Prod.snd u ∈ D₇ (Prod.fst u)}

local notation "o₀" => selectedV7128Base
local notation "i₀" => Classical.arbitrary (Fin 2)
local notation "L₀" => GenLoop { j : Fin 2 // j ≠ i₀ } X₀ o₀
local notation "z₀" => (GenLoop.const : L₀)
local notation "a₀" => selectedV7128Integer
local notation "G₀" => Additive (HomotopyGroup.Pi 2 X₀ o₀)
local notation "w₀" => selectedV7130Sphere
local notation "Γ₈" => Path z₀ z₀
local notation "e₈" => selectedV7138Eval
local notation "d₈" => selectedV7138Winding
local notation "b₉" => selectedV7139Boundary
local notation "z₉" => selectedV7139Base
local notation "q₉" => selectedV7139Proj


open CategoryTheory.Limits
local notation "N₂" => selectedV7120Nerve
local notation "S₂" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "D₂" => (fun n : ℕ => SelectedV7120Data (Fin (n+1)))
local notation "A₂" => selectedV7133Cell
local notation "M₂" => _root_.stdSimplex.map
local notation "R₂" => SelectedV7134Rim




local notation "j₇" => { j : Fin 2 // j ≠ i₀ }
local notation "Sph₃" => selectedV7124Sphere


local notation "L₇" => selectedV7133Line
local notation "R₇" => selectedV7143Simplex

theorem selectedV7147Affine (f : ⦋m⦌ ⟶ ⦋n⦌) (x y : S₂ m) (t : I) :
    M₂ f (L₇ x y t) = L₇ (M₂ f x) (M₂ f y) t := by
  apply Subtype.ext
  change FunOnFinite.linearMap ℝ ℝ f ((1-t.val) • x.val + t.val • y.val) =
    (1-t.val) • FunOnFinite.linearMap ℝ ℝ f x.val + t.val • FunOnFinite.linearMap ℝ ℝ f y.val
  rw [map_add,map_smul,map_smul]

theorem selectedV7147Fixed (x : S₂ n) (t : I) : L₇ x x t = x := by
  apply Subtype.ext
  change (1-t.val) • x.val + t.val • x.val = x.val
  rw [← add_smul,sub_add_cancel,one_smul]

variable {K : SSet.{0}}

theorem selectedV7147Shared {l : ℕ} (q r : K _⦋n⦌)
    (f g : ⦋l⦌ ⟶ ⦋n⦌) (e : K.map f.op q = K.map g.op r) (x y : S₂ l) (t : I) :
    R₇ K q (L₇ (M₂ f x) (M₂ f y) t) = R₇ K r (L₇ (M₂ g x) (M₂ g y) t) := by
  rw [← selectedV7147Affine,← selectedV7147Affine,← selectedV7143Unit,
    ← selectedV7143Unit,e]

theorem selectedV7147Chart (q : K _⦋n⦌) (g : ⦋m⦌ ⟶ ⦋n⦌)
    (c : S₂ m) (h : ∀ i, c.val i ≠ 0)
    (U : Set (SSet.toTop.obj K)) (s : C(U,S₂ n))
    (rep : ∀ x : U, R₇ K q (s x) = x.val)
    (pos : ∀ (x : U) i, (s x).val (g i) ≠ 0) :
    ∃ H : C(I × U,SSet.toTop.obj K), (∀ x : U, H (0,x) = x.val) ∧
      (∀ x, H (1,x) = R₇ K (K.map g.op q) c) ∧
      ∀ t x, ∃ y : S₂ n, H (t,x) = R₇ K q y ∧ SelectedV7145Seen q y (K.map g.op q) := by
  obtain ⟨F,a,b,d⟩ := selectedV7146Local K q g c h
  exact ⟨F.comp ⟨fun z => (z.1,s z.2),continuous_fst.prodMk (s.continuous.comp continuous_snd)⟩,
    fun x => (a _).trans (rep x),fun x => b _,fun t x => d _ (pos x) t⟩

theorem selectedV7147Patch {J D : Type} [Finite J] [TopologicalSpace D] [CompactSpace D]
    (γ : Γ₈) (l : List ℤ) (a : J → C(D,T₈)) (cov : ∀ y, ∃ j x, a j x = y)
    (q : J → (N₂) _⦋2⦌) (u v : J → C(D,S₂ 2))
    (start : ∀ j x, R₇ N₂ (q j) (u j x) = e₈ γ (a j x))
    (stop : ∀ j x, R₇ N₂ (q j) (v j x) = e₈ (selectedV7146Word l) (a j x))
    (rim : ∀ j x, a j x ∈ b₉ → u j x = v j x)
    (overlap : ∀ i j x y, a i x = a j y →
      ∃ (k : ℕ) (f g : ⦋k⦌ ⟶ ⦋2⦌) (p r : S₂ k),
        (N₂).map f.op (q i) = (N₂).map g.op (q j) ∧
        u i x = M₂ f p ∧ v i x = M₂ f r ∧ u j y = M₂ g p ∧ v j y = M₂ g r) :
    γ.Homotopic (selectedV7146Word l) ∧ (SelectedV7139Closed γ →
      ∃ L : (N₂).Subcomplex, SSet.Finite L ∧ ∃ F : C(T₈,SSet.toTop.obj L.toSSet),
        ∃ z : SSet.toTop.obj L.toSSet, (∀ x, SSet.toTop.map L.ι (F x) = e₈ γ x) ∧
          SSet.toTop.map L.ι z = o₀ ∧ F.HomotopicRel (ContinuousMap.const _ z) b₉) := by
  have h : γ.Homotopic (selectedV7146Word l) := by
    apply (selectedV7146Square _ _).mpr
    let H (j : J) : C(I × D,S₂ 2) :=
      ⟨fun z => L₇ (u j z.2) (v j z.2) z.1,by
        apply Continuous.subtype_mk
        change Continuous (fun z : I × D => (1-z.1.val) • (u j z.2).val + z.1.val • (v j z.2).val)
        fun_prop⟩
    apply selectedV7146Relative a cov _ _ _ (fun j => (R₇ N₂ (q j)).comp (H j))
    · intro j x
      exact (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (v j x)).source).trans (start j x)
    · intro j x
      exact (congrArg (R₇ N₂ (q j)) (L₇ (u j x) (v j x)).target).trans (stop j x)
    · intro j t x b
      change R₇ N₂ (q j) (L₇ (u j x) (v j x) t) = _
      rw [← rim j x b,selectedV7147Fixed]
      exact start j x
    · intro i j t x y e
      obtain ⟨k,f,g,p,r,d,h₁,h₂,h₃,h₄⟩ := overlap i j x y e
      change R₇ N₂ (q i) (L₇ (u i x) (v i x) t) = R₇ N₂ (q j) (L₇ (u j y) (v j y) t)
      rw [h₁,h₂,h₃,h₄]
      exact selectedV7147Shared (K := N₂) _ _ f g d p r t
  exact ⟨h,selectedV7146Finite γ l h⟩


theorem selectedV7147Flip (b : Fin 4 → Fin 4 → ℤ) (x y z : ℤ × ℤ)
    (u : SelectedV7120Triangle (b 0 1) (b 1 2) (b 0 2) x)
    (v : SelectedV7120Triangle (b 0 2) (b 2 3) (b 0 3) y)
    (w : SelectedV7120Triangle (b 1 2) (b 2 3) (b 1 3) z) :
    ∃! d, ∃ q : D₂ 3, (∀ i j, i < j → q.val.1 i j = b i j) ∧
      q.val.2 0 1 2 = x ∧ q.val.2 0 2 3 = y ∧ q.val.2 1 2 3 = z ∧ q.val.2 0 1 3 = d := by
  obtain ⟨d,⟨s,t⟩,uniq⟩ := selectedV7121Fourth _ _ _ _ _ _ _ _ _ u v w
  let a := fun i j k : Fin 4 => if i = 1 then z else if j = 2 then y else if k = 2 then x else d
  obtain ⟨q,h,r⟩ := selectedV7123Normalize (n := 3) b a (by
    intro i j k e f
    have p := (show ∀ i j k : Fin 4, i < j → j < k → (i = 0 ∧ j = 1 ∧ k = 2) ∨ (i = 0 ∧ j = 1 ∧ k = 3) ∨
        (i = 0 ∧ j = 2 ∧ k = 3) ∨ (i = 1 ∧ j = 2 ∧ k = 3) by decide) i j k e f
    rcases p with ⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩|⟨rfl,rfl,rfl⟩
    · exact u
    · exact s
    · exact v
    · exact w) (by
    intro i j k l e f g
    obtain ⟨rfl,rfl,rfl,rfl⟩ := (show ∀ i j k l : Fin 4, i < j → j < k → k < l → i = 0 ∧ j = 1 ∧ k = 2 ∧ l = 3 by decide) i j k l e f g
    exact t)
  refine ⟨d,⟨q,h,r 0 1 2 (by decide) (by decide),r 0 2 3 (by decide) (by decide),
    r 1 2 3 (by decide) (by decide),r 0 1 3 (by decide) (by decide)⟩,?_⟩
  rintro e ⟨Q,B,X,Y,Z,E⟩
  apply uniq
  have p := Q.property.2.2.1 0 1 3 (by decide) (by decide)
  have m := Q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)
  rw [B 0 1 (by decide),B 1 3 (by decide),B 0 3 (by decide),E] at p
  rw [B 0 1 (by decide),X,Y,Z,E] at m
  exact ⟨p,m⟩

theorem selectedV7147Cancel (q : D₂ 3) :
    q.val.1 0 1 + q.val.1 1 2 + q.val.1 2 3 - q.val.1 0 3 =
      (q.val.1 0 1 + q.val.1 1 2 - q.val.1 0 2) +
      (q.val.1 0 2 + q.val.1 2 3 - q.val.1 0 3) ∧
    SelectedV7120Tetra (q.val.1 0 1) (q.val.2 0 1 2) (q.val.2 0 2 3)
      (q.val.2 1 2 3) (q.val.2 0 1 3) :=
  ⟨by omega,q.property.2.2.2 0 1 2 3 (by decide) (by decide) (by decide)⟩

variable {A B : SSet.{0}}

theorem selectedV7147Horn [SSet.KanComplex K] (n : ℕ) (p : Fin (n+2))
    (F : (Λ[n+1,p] : SSet.{0}) ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) :
    SelectedV7146Image K F ↔
    ∃ G : Δ[n+1] ⟶ TopCat.toSSet.obj (SSet.toTop.obj K),
      Λ[n+1,p].ι ≫ G = F ∧ SelectedV7146Image K G := by
  constructor
  · intro h
    obtain ⟨f,e,_⟩ := (selectedV7146Descent K F).mpr h
    obtain ⟨g,a⟩ := SSet.KanComplex.hornFilling f
    refine ⟨g ≫ sSetTopAdj.unit.app K,?_,?_⟩
    · rw [← Category.assoc,← a]
      exact e
    exact (selectedV7146Descent K _).mp ⟨g,rfl,fun y b => selectedV7145Faithful K y g b⟩
  · rintro ⟨G,rfl,h⟩
    obtain ⟨g,e,_⟩ := (selectedV7146Descent K G).mpr h
    have d : (Λ[n+1,p].ι ≫ g) ≫ sSetTopAdj.unit.app K = Λ[n+1,p].ι ≫ G :=
      (Category.assoc Λ[n+1,p].ι g (sSetTopAdj.unit.app K)).trans (congrArg (fun v : Δ[n+1] ⟶ TopCat.toSSet.obj (SSet.toTop.obj K) =>
        Λ[n+1,p].ι ≫ v) e)
    exact (selectedV7146Descent K _).mp ⟨Λ[n+1,p].ι ≫ g,d,fun y b =>
      selectedV7145Faithful K y _ (Eq.trans b d.symm)⟩

theorem selectedV7147Square {Z : SSet.{0}} (i : A ⟶ B) (p : K ⟶ Z) (f : A ⟶ K) (g : B ⟶ Z)
    (sq : CommSq f i p g) :
    sq.HasLift ↔ ∃ F : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K),
      i ≫ F = f ≫ sSetTopAdj.unit.app K ∧
      F ≫ TopCat.toSSet.map (SSet.toTop.map p) = g ≫ sSetTopAdj.unit.app Z ∧
      SelectedV7146Image K F := by
  have nat : p ≫ sSetTopAdj.unit.app Z = sSetTopAdj.unit.app K ≫ TopCat.toSSet.map (SSet.toTop.map p) :=
    sSetTopAdj.unit.naturality p
  let v := TopCat.toSSet.map (SSet.toTop.map p)
  have comp (u : B ⟶ K) : (u ≫ p) ≫ sSetTopAdj.unit.app Z = (u ≫ sSetTopAdj.unit.app K) ≫ v :=
    (Category.assoc u p _).trans ((congrArg (fun w : K ⟶ TopCat.toSSet.obj (SSet.toTop.obj Z) =>
      u ≫ w) nat).trans (Category.assoc u (sSetTopAdj.unit.app K) v).symm)
  constructor
  · intro h
    refine ⟨sq.lift ≫ sSetTopAdj.unit.app K,?_,?_,?_⟩
    · exact (Category.assoc i sq.lift (sSetTopAdj.unit.app K)).symm.trans
        (congrArg (fun w : A ⟶ K => w ≫ sSetTopAdj.unit.app K) sq.fac_left)
    · exact (comp sq.lift).symm.trans (congrArg (fun w : B ⟶ Z => w ≫ sSetTopAdj.unit.app Z) sq.fac_right)
    exact (selectedV7146Descent K _).mp ⟨sq.lift,rfl,fun y b => selectedV7145Faithful K y sq.lift b⟩
  · rintro ⟨F,a,b,h⟩
    obtain ⟨u,e,_⟩ := (selectedV7146Descent K F).mpr h
    refine CommSq.HasLift.mk' { l := u, fac_left := ?_, fac_right := ?_ }
    · apply selectedV7145Faithful K
      exact (Category.assoc i u (sSetTopAdj.unit.app K)).trans
        ((congrArg (fun w : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K) => i ≫ w) e).trans a)
    apply selectedV7145Faithful Z
    exact (comp u).trans
      ((congrArg (fun w : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K) => w ≫ v) e).trans b)

#print axioms selectedV7147Affine
#print axioms selectedV7147Fixed
#print axioms selectedV7147Shared
#print axioms selectedV7147Chart
#print axioms selectedV7147Patch
#print axioms selectedV7147Flip
#print axioms selectedV7147Cancel
#print axioms selectedV7147Horn
#print axioms selectedV7147Square
end
end KUOS.Architecture.QiC60KanV7147
