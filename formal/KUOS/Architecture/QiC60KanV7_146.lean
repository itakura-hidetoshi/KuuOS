import KUOS.Architecture.QiC60KanV7_145

/-! Supported paths, finite relative patching and comparison obstructions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7146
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

theorem selectedV7146Nonvertex : ∃ y : X₀, y ≠ o₀ := by
  by_contra! h
  have e : selectedV7120Sphere 0 = selectedV7120Sphere 1 := by
    apply selectedV7145Unit N₂ 2
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋2⦌)).injective
    apply ContinuousMap.ext
    intro x
    exact (h _).trans (h _).symm
  exact zero_ne_one (selectedV7120SphereInj e)

theorem selectedV7146Obstruction :
    ∃ F : C(T₈,X₀), ∀ a : C(S₂ 2,T₈), ¬ ∃ q : D₂ 2, F.comp a = A₂ q := by
  obtain ⟨y,h⟩ := selectedV7146Nonvertex
  refine ⟨ContinuousMap.const _ y,?_⟩
  rintro a ⟨q,e⟩
  exact h ((DFunLike.congr_fun e (_root_.stdSimplex.vertex (0 : Fin 3))).trans
    (selectedV7133Vertex q 0))

theorem selectedV7146Mix (x y : S₂ n) (i : Fin (n+1)) (a : x.val i ≠ 0) (b : y.val i ≠ 0)
    (t : I) : (selectedV7133Line x y t).val i ≠ 0 := by
  change (1-t.val)*x.val i + t.val*y.val i ≠ 0
  have hx := lt_of_le_of_ne (x.property.1 i) (Ne.symm a)
  have hy := lt_of_le_of_ne (y.property.1 i) (Ne.symm b)
  rcases t.property.1.eq_or_lt with e|e
  · rw [← e,sub_zero,one_mul,zero_mul,add_zero]
    exact a
  exact ne_of_gt (add_pos_of_nonneg_of_pos (mul_nonneg (sub_nonneg.mpr t.property.2) hx.le)
    (mul_pos e hy))

theorem selectedV7146Local (K : SSet.{0}) (q : K _⦋n⦌) (g : ⦋m⦌ ⟶ ⦋n⦌)
    (c : S₂ m) (h : ∀ i, c.val i ≠ 0) :
    ∃ H : C(I × S₂ n,SSet.toTop.obj K),
      (∀ x, H (0,x) = selectedV7143Simplex K q x) ∧
      (∀ x, H (1,x) = selectedV7143Simplex K (K.map g.op q) c) ∧
      ∀ x : S₂ n, (∀ i, x.val (g i) ≠ 0) → ∀ t : I,
        ∃ y : S₂ n, H (t,x) = selectedV7143Simplex K q y ∧
          SelectedV7145Seen q y (K.map g.op q) := by
  let y := M₂ g c
  let r : I × S₂ n → S₂ n := fun z => selectedV7133Line z.2 y z.1
  have a : Continuous r := by
    apply Continuous.subtype_mk
    change Continuous (fun z : I × S₂ n => (1 - z.1.val) • z.2.val + z.1.val • y.val)
    fun_prop
  refine ⟨(selectedV7143Simplex K q).comp ⟨r,a⟩,?_,?_,?_⟩
  · intro x
    exact congrArg (selectedV7143Simplex K q) (selectedV7133Line x y).source
  · intro x
    exact (congrArg (selectedV7143Simplex K q) (selectedV7133Line x y).target).trans
      (selectedV7143Unit K g q c).symm
  · intro x hx t
    exact ⟨r (t,x),rfl,g,rfl,fun i => selectedV7146Mix x y (g i) (hx i)
      ((selectedV7144Support g c _).mpr ⟨i,rfl,h i⟩) t⟩

theorem selectedV7146Star (K : SSet.{0}) (l : ℕ) :
    ∃ V : K _⦋l⦌ → Set (SSet.toTop.obj K), (∀ p, IsOpen (V p)) ∧
      (∀ y, ∃ p, y ∈ V p) ∧ ∃ c : S₂ l, (∀ i, c.val i ≠ 0) ∧
      ∀ p y, y ∈ V p → ∃ r : Path y (selectedV7143Simplex K p c), ∀ t, r t ∈ V p := by
  obtain ⟨V,o,h,d⟩ := selectedV7145Stars K l
  obtain ⟨c,u⟩ := selectedV7145Center l
  refine ⟨V,o,h,c,u,?_⟩
  intro p y hy
  obtain ⟨k,q,x,rfl⟩ := selectedV7143Present y
  obtain ⟨g,rfl,w⟩ := (d k q x p).mp hy
  rw [selectedV7143Unit]
  refine ⟨(selectedV7133Line x (M₂ g c)).map (selectedV7143Simplex K q).continuous,?_⟩
  intro t
  exact (d k q _ _).mpr ⟨g,rfl,fun i => selectedV7146Mix x (M₂ g c) (g i) (w i)
    ((selectedV7144Support g c _).mpr ⟨i,rfl,u i⟩) t⟩

theorem selectedV7146Grid (F : C(T₈,X₀)) (l : ℕ) :
    ∃ s : Finset I, (0 : I) ∈ s ∧ (1 : I) ∈ s ∧ ∃ c : S₂ l,
      ∀ a b d e, SelectedV7144Gap s a b → SelectedV7144Gap s d e →
        ∃ p : D₂ l, ∀ side u, Nonempty (Path (F (selectedV7143Tri a b d e side u)) (A₂ p c)) := by
  obtain ⟨V,o,h,c,_,r⟩ := selectedV7146Star N₂ l
  obtain ⟨s,z,t,bands⟩ := selectedV7144Grid F V o (fun x => h (F x))
  refine ⟨s,z,t,c,?_⟩
  intro a b d e x y
  obtain ⟨p,v⟩ := bands a b d e x y
  refine ⟨p,?_⟩
  intro side u
  obtain ⟨k,_⟩ := r p _ (v side u)
  exact ⟨k⟩

section Patching
variable {J D Y Z : Type} [Finite J] [TopologicalSpace D] [CompactSpace D]
  [TopologicalSpace Y] [T2Space Y] [TopologicalSpace Z]

theorem selectedV7146Glue (a : J → C(D,Y)) (cover : ∀ y, ∃ j x, a j x = y)
    (f : J → C(D,Z)) (coh : ∀ i j x y, a i x = a j y → f i x = f j y) :
    ∃! F : C(Y,Z), ∀ j x, F (a j x) = f j x := by
  choose k u e using cover
  let F := fun y => f (k y) (u y)
  have val (j) (x) : F (a j x) = f j x := coh _ _ _ _ (e _)
  have c : Continuous F := by
    rw [continuous_iff_isClosed]
    intro T h
    have eq : F ⁻¹' T = ⋃ j, (a j) '' ((f j) ⁻¹' T) := by
      ext y
      constructor
      · intro hy
        exact Set.mem_iUnion.mpr ⟨k y,u y,hy,e y⟩
      · intro hy
        obtain ⟨j,x,hx,rfl⟩ := Set.mem_iUnion.mp hy
        change F (a j x) ∈ T
        rw [val]
        exact hx
    rw [eq]
    exact isClosed_iUnion_of_finite fun j =>
      (((h.preimage (f j).continuous).isCompact).image (a j).continuous).isClosed
  refine ⟨⟨F,c⟩,val,?_⟩
  intro G h
  apply ContinuousMap.ext
  intro y
  exact (congrArg G (e y).symm).trans (h (k y) (u y))

theorem selectedV7146Relative (a : J → C(D,Y)) (cover : ∀ y, ∃ j x, a j x = y)
    (F G : C(Y,Z)) (B : Set Y) (H : J → C(I × D,Z))
    (start : ∀ j x, H j (0,x) = F (a j x)) (stop : ∀ j x, H j (1,x) = G (a j x))
    (rim : ∀ j t x, a j x ∈ B → H j (t,x) = F (a j x))
    (coh : ∀ i j t x y, a i x = a j y → H i (t,x) = H j (t,y)) :
    F.HomotopicRel G B := by
  let A : J → C(I × D,I × Y) := fun j => ⟨fun p => (p.1,a j p.2),
    continuous_fst.prodMk ((a j).continuous.comp continuous_snd)⟩
  have cov (p : I × Y) : ∃ j x, A j x = p := by
    obtain ⟨j,x,h⟩ := cover p.2
    exact ⟨j,(p.1,x),Prod.ext rfl h⟩
  have glue (i j) (x y : I × D) (e : A i x = A j y) : H i x = H j y := by
    obtain ⟨s,x⟩ := x
    obtain ⟨t,y⟩ := y
    have d : s = t := congrArg Prod.fst e
    subst t
    exact coh i j s x y (congrArg Prod.snd e)
  obtain ⟨P,h,_⟩ := selectedV7146Glue A cov H glue
  have v (j t x) : P (t,a j x) = H j (t,x) := h j (t,x)
  refine ⟨{ toFun := P
            continuous_toFun := P.continuous
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro y
    obtain ⟨j,x,rfl⟩ := cover y
    exact (v j 0 x).trans (start j x)
  · intro y
    obtain ⟨j,x,rfl⟩ := cover y
    exact (v j 1 x).trans (stop j x)
  · intro t y h
    obtain ⟨j,x,rfl⟩ := cover y
    exact (v j t x).trans (rim j t x h)

end Patching


theorem selectedV7146Rim (γ : Γ₈) (x : T₈) (h : x ∈ b₉) : e₈ γ x = o₀ := by
  rcases h with h|h
  · exact selectedV7138Side γ x.1 x.2 h
  exact GenLoop.boundary (γ x.1) _ ⟨selectedV7128Index,h⟩

theorem selectedV7146Square (γ δ : Γ₈) :
    γ.Homotopic δ ↔ (e₈ γ).HomotopicRel (e₈ δ) b₉ := by
  constructor
  · rintro ⟨H⟩
    refine ⟨{ toFun := fun x => H (x.1,x.2.1) (fun _ => x.2.2)
              continuous_toFun := ?_
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · have c : Continuous (fun x : I × T₈ => fun _ : j₇ => x.2.2) :=
        continuous_pi fun _ => continuous_snd.comp continuous_snd
      exact continuous_eval.comp ((H.continuous.comp
        (continuous_fst.prodMk (continuous_fst.comp continuous_snd))).prodMk c)
    · intro x
      rw [H.apply_zero]
      rfl
    · intro x
      rw [H.apply_one]
      rfl
    · intro t x hx
      change H (t,x.1) (fun _ => x.2) = γ x.1 (fun _ => x.2)
      rcases hx with l|l
      · have ep : H (t,x.1) = γ x.1 := H.prop t x.1 l
        rw [ep]
      · exact (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).trans
          (GenLoop.boundary _ _ ⟨selectedV7128Index,l⟩).symm
  · rintro ⟨H⟩
    let f : I × I → C(T₈,X₀) := fun p => ⟨fun x => H (p.1,x),
      H.continuous.comp (continuous_const.prodMk continuous_id)⟩
    have h (p : I × I) (x : T₈) (a : x ∈ b₉) : f p x = o₀ := (H.eq_fst p.1 a).trans (selectedV7146Rim γ x a)
    refine ⟨{ toFun := fun p => selectedV7139Row (f p) (h p) p.2
              continuous_toFun := selectedV7139Family f h Prod.snd continuous_snd
                (H.continuous.comp ((continuous_fst.comp continuous_fst).prodMk continuous_snd))
              map_zero_left := ?_
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro s
      apply GenLoop.ext
      intro t
      change H (0,(s,t selectedV7128Index)) = γ s t
      rw [H.apply_zero]
      exact congrArg (fun u => γ s u) (funext fun j => congrArg t (selectedV7139Index j))
    · intro s
      apply GenLoop.ext
      intro t
      change H (1,(s,t selectedV7128Index)) = δ s t
      rw [H.apply_one]
      exact congrArg (fun u => δ s u) (funext fun j => congrArg t (selectedV7139Index j))
    · intro r s a
      apply GenLoop.ext
      intro t
      change H (r,(s,t selectedV7128Index)) = γ s t
      refine (H.eq_fst r (x := (s,t selectedV7128Index)) (.inl a)).trans ?_
      exact congrArg (fun u => γ s u) (funext fun j => congrArg t (selectedV7139Index j))

def selectedV7146Word (l : List ℤ) : Γ₈ := selectedV7143Fold (l.map Sph₃)

theorem selectedV7146Class (l r : List ℤ) :
    (e₈ (selectedV7146Word l)).HomotopicRel (e₈ (selectedV7146Word r)) b₉ ↔ l.sum = r.sum := by
  rw [← selectedV7146Square]
  constructor
  · intro h
    have u := ((selectedV7144Fold l).symm.trans h).trans (selectedV7144Fold r)
    have v : a₀ l.sum = a₀ r.sum := by
      have w : (a₀ l.sum).toMul = (a₀ r.sum).toMul := by
        apply (selectedV7128Shift (X := X₀) o₀).injective
        rw [selectedV7130Read,selectedV7130Read,selectedV7130Eq]
        exact u
      exact congrArg Additive.ofMul w
    have q := congrArg d₈ v
    rwa [selectedV7138Retract,selectedV7138Retract] at q
  · intro e
    have p := selectedV7144Fold l
    rw [e] at p
    exact p.trans (selectedV7144Fold r).symm

theorem selectedV7146Exchange (l r : List ℤ) (a b c d : ℤ) :
    (e₈ (selectedV7146Word (l ++ a :: b :: r))).HomotopicRel
      (e₈ (selectedV7146Word (l ++ c :: d :: r))) b₉ ↔ a+b = c+d := by
  rw [selectedV7146Class]
  simp only [List.sum_append,List.sum_cons]
  omega

theorem selectedV7146Erase (l r : List ℤ) (a : ℤ) :
    (e₈ (selectedV7146Word (l ++ a :: (-a) :: r))).HomotopicRel
      (e₈ (selectedV7146Word (l ++ r))) b₉ := by
  rw [selectedV7146Class]
  simp only [List.sum_append,List.sum_cons]
  omega

theorem selectedV7146Patch {J D : Type} [Finite J] [TopologicalSpace D] [CompactSpace D]
    (γ : Γ₈) (l : List ℤ) (a : J → C(D,T₈)) (cover : ∀ y, ∃ j x, a j x = y)
    (H : J → C(I × D,X₀)) (start : ∀ j x, H j (0,x) = e₈ γ (a j x))
    (stop : ∀ j x, H j (1,x) = e₈ (selectedV7146Word l) (a j x))
    (rim : ∀ j t x, a j x ∈ b₉ → H j (t,x) = o₀)
    (coh : ∀ i j t x y, a i x = a j y → H i (t,x) = H j (t,y)) :
    γ.Homotopic (w₀ l.sum) ∧ (SelectedV7139Closed γ ↔ l.sum = 0) ∧
      (SelectedV7139Closed γ → γ.Homotopic (Path.refl z₀)) := by
  have h := (selectedV7146Square γ (selectedV7146Word l)).mpr
    (selectedV7146Relative a cover _ _ b₉ H start stop
      (fun j t x hx => (rim j t x hx).trans (selectedV7146Rim γ _ hx).symm) coh)
  exact ⟨h.trans (selectedV7144Fold l),selectedV7144Erase γ l h,
    fun c => selectedV7143Zero γ c _ h⟩

theorem selectedV7146Finite (γ : Γ₈) (l : List ℤ)
    (h : γ.Homotopic (selectedV7146Word l)) (c : SelectedV7139Closed γ) :
    ∃ L : (N₂).Subcomplex, SSet.Finite L ∧ ∃ f : C(T₈,SSet.toTop.obj L.toSSet),
      ∃ z : SSet.toTop.obj L.toSSet, (∀ x, SSet.toTop.map L.ι (f x) = e₈ γ x) ∧
        SSet.toTop.map L.ι z = o₀ ∧ f.HomotopicRel (ContinuousMap.const _ z) b₉ := by
  obtain ⟨L,t,f,g,p,q,r⟩ := (selectedV7144Relative N₂ _ _ b₉).mp
    ((selectedV7139Null γ).mp (selectedV7143Zero γ c _ h))
  let z := g (0,0)
  have eq : g = ContinuousMap.const _ z := by
    apply ContinuousMap.ext
    intro x
    exact selectedV7143Injective L ((q x).trans (q (0,0)).symm)
  exact ⟨L,t,f,z,p,q (0,0),eq ▸ r⟩


section Comparison
variable {K A B X Y : SSet.{0}}

def SelectedV7146Image (K : SSet.{0}) (F : A ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) : Prop :=
  ∀ n (x : A.nonDegenerate n), ∃ q : K _⦋n⦌, (sSetTopAdj.unit.app K).app (op ⦋n⦌) q =
    F.app (op ⦋n⦌) x.val

theorem selectedV7146Degenerate {Z : SSet.{0}} (u : K ⟶ Z) (F : A ⟶ Z)
    (h : ∀ n (x : A.nonDegenerate n), ∃ q : K _⦋n⦌, u.app (op ⦋n⦌) q = F.app (op ⦋n⦌) x.val)
    (i : SimplexCategoryᵒᵖ) (x : A.obj i) : ∃ q : K.obj i, u.app i q = F.app i x := by
  change A _⦋i.unop.len⦌ at x
  obtain ⟨n,f,_,p,rfl⟩ := A.exists_nonDegenerate x
  obtain ⟨q,e⟩ := h n p
  refine ⟨K.map f.op q,?_⟩
  exact (ConcreteCategory.congr_hom (u.naturality f.op) q).trans
    ((congrArg (Z.map f.op) e).trans
      (ConcreteCategory.congr_hom (F.naturality f.op) p.val).symm)

theorem selectedV7146Descent (K : SSet.{0}) (F : A ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) :
    (∃! G : A ⟶ K, G ≫ sSetTopAdj.unit.app K = F) ↔ SelectedV7146Image K F := by
  rw [selectedV7145Descent]
  constructor
  · exact fun h n x => h (op ⦋n⦌) x.val
  · intro h
    exact selectedV7146Degenerate (sSetTopAdj.unit.app K) F h

theorem selectedV7146New (K : SSet.{0}) (i : A ⟶ B) (f : A ⟶ K)
    (F : B ⟶ TopCat.toSSet.obj (SSet.toTop.obj K)) (eq : i ≫ F = f ≫ sSetTopAdj.unit.app K)
    (h : ∀ n (x : B.nonDegenerate n), (¬ ∃ a, i.app (op ⦋n⦌) a = x.val) →
      ∃ q : K _⦋n⦌, (sSetTopAdj.unit.app K).app (op ⦋n⦌) q = F.app (op ⦋n⦌) x.val) :
    SelectedV7146Image K F := by
  intro n x
  by_cases d : ∃ a, i.app (op ⦋n⦌) a = x.val
  · obtain ⟨a,r⟩ := d
    rw [← r]
    exact ⟨f.app _ a,(ConcreteCategory.congr_hom (NatTrans.congr_app eq _) a).symm⟩
  exact h n x d

local notation "Row₃" => selectedV7125Row
local notation "res₃" => selectedV7125Restrict

theorem selectedV7146Frame (i : A ⟶ B) (j : X ⟶ Y) (f : X ⟶ Row₃ B) (g : Y ⟶ Row₃ A)
    (sq : CommSq f j (res₃ i) g)
    (F : Y ⟶ TopCat.toSSet.obj (SSet.toTop.obj (Row₃ B)))
    (left : j ≫ F = f ≫ sSetTopAdj.unit.app (Row₃ B))
    (right : F ≫ TopCat.toSSet.map (SSet.toTop.map (res₃ i)) = g ≫ sSetTopAdj.unit.app (Row₃ A))
    (h : ∀ n (x : Y.nonDegenerate n), (¬ ∃ a, j.app (op ⦋n⦌) a = x.val) →
      ∃ q : (Row₃ B) _⦋n⦌, (sSetTopAdj.unit.app (Row₃ B)).app (op ⦋n⦌) q = F.app (op ⦋n⦌) x.val) :
    sq.HasLift := by
  have e := (selectedV7146Descent _ F).mpr (selectedV7146New _ j f F left h)
  exact selectedV7145Frame i j f g sq F left right
    (fun k x _ => (selectedV7145Descent _ F).mp e k x)

local notation "x₂" => (selectedV7124Base 0 : (N₂) _⦋0⦌)

theorem selectedV7146Reflect {i : Fin (n+1)} {f g : SSet.PtSimplex N₂ n x₂}
    (r : SSet.PtSimplex.RelStruct (selectedV7124Unit f) (selectedV7124Unit g) i)
    (h : SelectedV7146Image N₂ r.map) :
    Nonempty (SSet.PtSimplex.RelStruct f g i) := by
  obtain ⟨u,e,_⟩ := (selectedV7146Descent N₂ r.map).mpr h
  refine ⟨⟨u,?_,?_,?_,?_⟩⟩
  · apply selectedV7145Faithful N₂
    rw [Category.assoc,e]
    exact r.δ_castSucc_map
  · apply selectedV7145Faithful N₂
    rw [Category.assoc,e]
    exact r.δ_succ_map
  · intro j a
    apply selectedV7145Faithful N₂
    rw [Category.assoc,e,SSet.const_comp]
    exact r.δ_map_of_lt j a
  · intro j a
    apply selectedV7145Faithful N₂
    rw [Category.assoc,e,SSet.const_comp]
    exact r.δ_map_of_gt j a

theorem selectedV7146Horn (n : ℕ) (p : Fin (n+2))
    (F : (Λ[n+1,p] : SSet.{0}) ⟶ TopCat.toSSet.obj X₀)
    (h : SelectedV7146Image N₂ F) :
    ∃ G : Δ[n+1] ⟶ TopCat.toSSet.obj X₀, Λ[n+1,p].ι ≫ G = F ∧ SelectedV7146Image N₂ G := by
  obtain ⟨f,e,_⟩ := (selectedV7146Descent N₂ F).mpr h
  obtain ⟨g,a⟩ := selectedV7123Fill f
  refine ⟨g ≫ sSetTopAdj.unit.app N₂,?_,?_⟩
  · rw [← Category.assoc,a]
    exact e
  exact (selectedV7146Descent N₂ _).mp ⟨g,rfl,fun y b => selectedV7145Faithful N₂ y g b⟩

end Comparison

#print axioms selectedV7146Nonvertex
#print axioms selectedV7146Obstruction
#print axioms selectedV7146Mix
#print axioms selectedV7146Local
#print axioms selectedV7146Star
#print axioms selectedV7146Grid
#print axioms selectedV7146Glue
#print axioms selectedV7146Relative
#print axioms selectedV7146Rim
#print axioms selectedV7146Square
#print axioms selectedV7146Word
#print axioms selectedV7146Class
#print axioms selectedV7146Exchange
#print axioms selectedV7146Erase
#print axioms selectedV7146Patch
#print axioms selectedV7146Finite
#print axioms SelectedV7146Image
#print axioms selectedV7146Degenerate
#print axioms selectedV7146Descent
#print axioms selectedV7146New
#print axioms selectedV7146Frame
#print axioms selectedV7146Reflect
#print axioms selectedV7146Horn
end
end KUOS.Architecture.QiC60KanV7146
