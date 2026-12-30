import KUOS.Architecture.QiC60KanV7_216

/-! Skeletal descent of singular homotopies.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7217Skeletal
open KUOS.Architecture.QiC60KanV7216
open KUOS.Architecture.QiC60KanV7215
open KUOS.Architecture.QiC60KanV7214
open KUOS.Architecture.QiC60KanV7213
open KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7211
open KUOS.Architecture.QiC60KanV7210
open KUOS.Architecture.QiC60KanV7209
open KUOS.Architecture.QiC60KanV7208
open KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7205
open KUOS.Architecture.QiC60KanV7143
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
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Simplicial SSet Opposite Topology unitInterval
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 1000000
noncomputable section


open CategoryTheory.MonoidalCategory CategoryTheory.Limits
local notation "N₆" => selectedV7120Nerve
local notation "p₉" => (SSet.toTop.map project207)
local notation "P₉" => (TopCat.toSSet.map p₉)
variable {A B : SSet.{0}}


variable {m n l : ℕ}

structure Root217 (x : A _⦋m⦌) where
  dim : ℕ
  cell : A.nonDegenerate dim
  p : ⦋m⦌ ⟶ ⦋dim⦌
  epi : Epi p
  eqn : x = A.map p.op cell.val

def root217 (x : A _⦋m⦌) : Root217 x :=
  Classical.choice (by
    obtain ⟨d,p,e,y,h⟩ := A.exists_nonDegenerate x
    exact ⟨⟨d,y,p,e,h⟩⟩)

theorem selectedV7217Root (x : A _⦋m⦌) (u v : Root217 x) : u = v := by
  obtain ⟨i,y,p,h,e⟩ := u
  obtain ⟨j,z,q,k,r⟩ := v
  haveI : Epi p := h
  haveI : Epi q := k
  obtain rfl := A.unique_nonDegenerate_dim x p y e q z r
  obtain rfl := A.unique_nonDegenerate_simplex x p y e q z r
  obtain rfl := A.unique_nonDegenerate_map x p y e q y r
  rfl

def rank217 (x : A _⦋m⦌) := (root217 x).dim

theorem selectedV7217Rank (x : A _⦋m⦌) : rank217 x ≤ m := by
  exact @SimplexCategory.le_of_epi m (root217 x).dim (root217 x).p (root217 x).epi

theorem selectedV7217Bound (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) :
    rank217 (A.map f.op x) ≤ n := by
  let r := root217 (A.map f.op x)
  haveI := r.epi
  obtain ⟨⟨s⟩⟩ := isSplitEpi_of_epi r.p
  have k : A.map (s.section_ ≫ f).op x = r.cell.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply]
    refine (congrArg (fun z => A.map s.section_.op z) r.eqn).trans ?_
    rw [← ConcreteCategory.comp_apply,← Functor.map_comp,← op_comp,s.id,op_id,Functor.map_id]
    rfl
  haveI := A.mono_of_nonDegenerate r.cell _ x k
  exact SimplexCategory.len_le_of_mono (s.section_ ≫ f)

theorem selectedV7217Down (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) :
    rank217 (A.map f.op x) ≤ rank217 x := by
  have h : A.map f.op x = A.map (f ≫ (root217 x).p).op (root217 x).cell.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply,← (root217 x).eqn]
  rw [h]
  exact selectedV7217Bound _ _

theorem selectedV7217Proper (x : A _⦋n⦌) (f : ⦋m⦌ ⟶ ⦋n⦌) (e : ¬ Epi f) :
    rank217 (A.map f.op x) < n := by
  have k : (image f).len < n := by
    apply lt_of_le_of_ne (SimplexCategory.len_le_of_mono (image.ι f))
    intro h
    haveI := (SimplexCategory.isIso_iff_of_mono (image.ι f)).mpr h
    apply e
    rw [← image.fac f]
    infer_instance
  have w : A.map f.op x = A.map (factorThruImage f).op (A.map (image.ι f).op x) := by
    rw [← ConcreteCategory.comp_apply,← Functor.map_comp,← op_comp,image.fac f]
  rw [w]
  exact lt_of_le_of_lt (selectedV7217Bound _ (factorThruImage f)) k

/- A value need not be unique. Only its restrictions and validity are prescribed. -/
structure Scheme217 (A : SSet.{0}) where
  D : ℕ → Type
  res : ∀ {m n}, (⦋m⦌ ⟶ ⦋n⦌) → D n → D m
  comp : ∀ {l m n} (f : ⦋l⦌ ⟶ ⦋m⦌) (g : ⦋m⦌ ⟶ ⦋n⦌) (d : D n),
    res f (res g d) = res (f ≫ g) d
  valid : ∀ {n}, A _⦋n⦌ → D n → Prop
  pull : ∀ {m n} (f : ⦋m⦌ ⟶ ⦋n⦌) (x : A _⦋n⦌) (d : D n),
    valid x d → valid (A.map f.op x) (res f d)

variable (S : Scheme217 A)

structure Layer217 (n : ℕ) where
  val : ∀ {m} (x : A _⦋m⦌), rank217 x < n → S.D m
  ok : ∀ {m} (x : A _⦋m⦌) (h : rank217 x < n), S.valid x (val x h)
  nat : ∀ {l m} (f : ⦋l⦌ ⟶ ⦋m⦌) (x : A _⦋m⦌) (h : rank217 x < n),
    val (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) h) = S.res f (val x h)

def fills217 (n : ℕ) : Prop :=
  ∀ (L : Layer217 S n) (x : A.nonDegenerate n), ∃ d : S.D n, S.valid x.val d ∧
    ∀ {m} (f : ⦋m⦌ ⟶ ⦋n⦌) (e : ¬ Epi f),
      L.val (A.map f.op x.val) (selectedV7217Proper x.val f e) = S.res f d

theorem selectedV7217Step (L : Layer217 S n) (h : fills217 S n) :
    ∃ M : Layer217 S (n+1), ∀ {m} (x : A _⦋m⦌) (a : rank217 x < n),
      M.val x (Nat.lt_succ_of_lt a) = L.val x a := by
  classical
  let d := fun x => Classical.choose (h L x)
  have b := fun x => Classical.choose_spec (h L x)
  have lift (m : ℕ) (x : A _⦋m⦌) (a : rank217 x < n+1) :
      ∃ v : S.D m, S.valid x v ∧ (∀ k : rank217 x < n, v = L.val x k) ∧
        (∀ (y : A.nonDegenerate n) (p : ⦋m⦌ ⟶ ⦋n⦌), Epi p → x = A.map p.op y.val →
          v = S.res p (d y)) := by
    by_cases k : rank217 x < n
    · refine ⟨L.val x k,L.ok x k,fun _ => rfl,?_⟩
      intro y p ep e
      have w := selectedV7217Root x (root217 x) ⟨n,y,p,ep,e⟩
      have u : rank217 x = n := congrArg Root217.dim w
      exact False.elim (k.ne u)
    have u : (root217 x).dim = n := Nat.le_antisymm (Nat.le_of_lt_succ a) (Nat.le_of_not_lt k)
    have r : ∃ (y : A.nonDegenerate n) (p : ⦋m⦌ ⟶ ⦋n⦌), Epi p ∧ x = A.map p.op y.val := by
      generalize w : root217 x = t at u
      obtain ⟨i,z,q,eq,r⟩ := t
      change i = n at u
      subst i
      exact ⟨z,q,eq,r⟩
    obtain ⟨z,q,eq,r⟩ := r
    refine ⟨S.res q (d z),?_,fun l => (k l).elim,?_⟩
    · exact r.symm ▸ S.pull q z.val (d z) (b z).1
    intro v g eg w
    haveI := eq
    haveI := eg
    obtain rfl := A.unique_nonDegenerate_simplex x q z r g v w
    obtain rfl := A.unique_nonDegenerate_map x q z r g z w
    rfl
  choose V hv using lift
  refine ⟨⟨fun x a => V _ x a,fun x a => (hv _ x a).1,?_⟩,fun x a => (hv _ x _).2.1 a⟩
  intro l m f x a
  change V l (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) a) = S.res f (V m x a)
  by_cases k : rank217 x < n
  · rw [(hv _ x a).2.1 k,(hv l (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) a)).2.1 (lt_of_le_of_lt (selectedV7217Down x f) k)]
    exact L.nat f x k
  have u : (root217 x).dim = n := Nat.le_antisymm (Nat.le_of_lt_succ a) (Nat.le_of_not_lt k)
  generalize w : root217 x = t at u
  obtain ⟨i,y,p,ep,e⟩ := t
  change i = n at u
  subst i
  rw [(hv _ x a).2.2 y p ep e,S.comp]
  have j : A.map f.op x = A.map (f ≫ p).op y.val := by
    rw [op_comp,Functor.map_comp,ConcreteCategory.comp_apply,← e]
  by_cases g : Epi (f ≫ p)
  · exact (hv l (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) a)).2.2 y _ g j
  have z := selectedV7217Proper y.val (f ≫ p) g
  have c : rank217 (A.map f.op x) < n := j.symm ▸ z
  rw [(hv l (A.map f.op x) (lt_of_le_of_lt (selectedV7217Down x f) a)).2.1 c]
  exact (show L.val (A.map f.op x) c = L.val (A.map (f ≫ p).op y.val) z by
    simp only [j]).trans ((b y).2 _ g)


structure Global217 where
  val : ∀ {m}, A _⦋m⦌ → S.D m
  ok : ∀ {m} (x : A _⦋m⦌), S.valid x (val x)
  nat : ∀ {l m} (f : ⦋l⦌ ⟶ ⦋m⦌) (x : A _⦋m⦌),
    val (A.map f.op x) = S.res f (val x)

def empty217 : Layer217 S 0 where
  val _ h := (Nat.not_lt_zero _ h).elim
  ok _ h := (Nat.not_lt_zero _ h).elim
  nat _ _ h := (Nat.not_lt_zero _ h).elim

def stages217 (h : ∀ n, fills217 S n) : ∀ n, Layer217 S n :=
  Nat.rec (motive := fun n => Layer217 S n) (empty217 S)
    (fun n L => Classical.choose (selectedV7217Step S L (h n)))

theorem selectedV7217Stable (h : ∀ n, fills217 S n) (x : A _⦋m⦌)
    (i j : ℕ) (a : rank217 x < i) (b : i ≤ j) :
    (stages217 S h j).val x (a.trans_le b) = (stages217 S h i).val x a := by
  induction b with
  | refl => rfl
  | @step j b ih =>
    exact (Classical.choose_spec (selectedV7217Step S (stages217 S h j) (h j))
      x (a.trans_le b)).trans ih

theorem selectedV7217Global (h : ∀ n, fills217 S n) : Nonempty (Global217 S) := by
  let F (m : ℕ) (x : A _⦋m⦌) : S.D m :=
    (stages217 S h (m+1)).val x (Nat.lt_succ_of_le (selectedV7217Rank x))
  refine ⟨⟨fun x => F _ x,fun {m} x => (stages217 S h (m+1)).ok x (Nat.lt_succ_of_le (selectedV7217Rank x)),?_⟩⟩
  intro l m f x
  let j := l + m + 1
  have a : rank217 x < m+1 := Nat.lt_succ_of_le (selectedV7217Rank x)
  have b : rank217 (A.map f.op x) < l+1 := Nat.lt_succ_of_le (selectedV7217Rank _)
  have k : m+1 ≤ j := by unfold j; omega
  have r : l+1 ≤ j := by unfold j; omega
  exact (selectedV7217Stable S h _ _ _ b r).symm.trans
    (((stages217 S h j).nat f x (a.trans_le k)).trans
      (congrArg (S.res f) (selectedV7217Stable S h x _ _ a k)))

local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆

abbrev Data217 (n : ℕ) := (N₆ _⦋n⦌) × C(S₆ n × S₆ 1,X₀)

def res217 (f : ⦋m⦌ ⟶ ⦋n⦌) (d : Data217 n) : Data217 m :=
  ((N₆).map f.op d.1,⟨fun z => d.2 (M₆ f.toOrderHom z.1,z.2),d.2.continuous.comp
    (((_root_.stdSimplex.continuous_map f.toOrderHom).comp continuous_fst).prodMk continuous_snd)⟩)

def valid217 (x : Y₇ _⦋n⦌) (d : Data217 n) :=
  (∀ y, d.2 (y,V₆ 0) = R₉ N₆ d.1 y) ∧ ∀ y, d.2 (y,V₆ 1) = geo213 x y

def scheme217 : Scheme217 Y₇ where
  D := Data217
  res := res217
  comp := by
    intro l m n f g d
    apply Prod.ext
    · exact ConcreteCategory.congr_hom ((N₆).map_comp g.op f.op).symm d.1
    apply ContinuousMap.ext
    intro z
    change d.2 (M₆ g.toOrderHom (M₆ f.toOrderHom z.1),z.2) =
      d.2 (M₆ (g.toOrderHom ∘ f.toOrderHom) z.1,z.2)
    rw [_root_.stdSimplex.map_comp_apply]
  valid := valid217
  pull := by
    intro m n f x d h
    exact ⟨fun y => (h.1 _).trans (selectedV7143Unit N₆ f d.1 y).symm,
      fun y => h.2 (M₆ f.toOrderHom y)⟩

abbrev Plan217 := Global217 scheme217

def code217 (p : Plan217) : Y₇ ⟶ N₆ where
  app i := TypeCat.ofHom fun x => (show Data217 i.unop.len from p.val x).1
  naturality {i j} f := by
    obtain ⟨⟨n⟩⟩ := i
    obtain ⟨⟨m⟩⟩ := j
    apply ConcreteCategory.hom_ext
    intro x
    exact congrArg (fun z : Data217 m => z.1) (p.nat f.unop x)

def film217 (p : Plan217) (x : Y₇ _⦋n⦌) : C(S₆ n × S₆ 1,X₀) :=
  (show Data217 n from p.val x).2

def sample217 (p : Plan217) (q : (Y₇ ⊗ T₁) _⦋n⦌) : C(S₆ n,X₀) :=
  ⟨fun x => film217 p q.1 (x,M₆ (idx q.2) x),(film217 p q.1).continuous.comp
    (continuous_id.prodMk (_root_.stdSimplex.continuous_map (idx q.2)))⟩

def movie217 (p : Plan217) : Y₇ ⊗ T₁ ⟶ Y₇ where
  app i := TypeCat.ofHom fun q => (TopCat.toSSetObjEquiv X₀ i).symm (sample217 p q)
  naturality {i j} g := by
    obtain ⟨⟨n⟩⟩ := i
    obtain ⟨⟨m⟩⟩ := j
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋m⦌)).injective
    apply ContinuousMap.ext
    intro x
    change film217 p ((Y₇).map g q.1) (x,M₆ (idx q.2 ∘ g.unop.toOrderHom) x) =
      film217 p q.1 (M₆ g.unop.toOrderHom x,M₆ (idx q.2) (M₆ g.unop.toOrderHom x))
    rw [← _root_.stdSimplex.map_comp_apply]
    exact congrArg (fun z : Data217 m => z.2 (x,M₆ (idx q.2) (M₆ g.unop.toOrderHom x)))
      (p.nat g.unop q.1)

theorem selectedV7217Ends (p : Plan217) :
    SSet.ι₀ ≫ movie217 p = code217 p ≫ unit211 N₆ ∧ SSet.ι₁ ≫ movie217 p = 𝟙 Y₇ := by
  constructor
  · apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro q
    apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
    apply ContinuousMap.ext
    intro x
    change film217 p q (x,M₆ (fun _ : Fin (n+1) => (0 : Fin 2)) x) = _
    rw [selectedV7214Const]
    exact (show valid217 q (p.val q) from p.ok q).1 x
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro q
  apply (TopCat.toSSetObjEquiv X₀ (op ⦋n⦌)).injective
  apply ContinuousMap.ext
  intro x
  change film217 p q (x,M₆ (fun _ : Fin (n+1) => (1 : Fin 2)) x) = _
  rw [selectedV7214Const]
  exact (show valid217 q (p.val q) from p.ok q).2 x


theorem selectedV7217Domination (p : Plan217) : dominates216 (unit211 N₆) := by
  let e : S₆ 1 ≃ₜ I := stdSimplexHomeomorphUnitInterval
  have l : e.symm 0 = V₆ 0 := e.symm_apply_eq.mpr stdSimplexHomeomorphUnitInterval_zero.symm
  have r : e.symm 1 = V₆ 1 := e.symm_apply_eq.mpr stdSimplexHomeomorphUnitInterval_one.symm
  let H : C(I × Z₁₄ Y₇,Z₁₄ Y₇) :=
    ⟨fun z => SSet.toTop.map (movie217 p) (cyl214 Y₇ (z.2,e.symm z.1)),
      (SSet.toTop.map (movie217 p)).hom.continuous.comp ((cyl214 Y₇).continuous.comp
        (continuous_snd.prodMk (e.symm.continuous.comp continuous_fst)))⟩
  refine ⟨(SSet.toTop.map (code217 p)).hom,H,fun x => ?_,fun x => ?_⟩
  · change SSet.toTop.map (movie217 p) (cyl214 Y₇ (x,e.symm 0)) = _
    rw [l,(selectedV7214Ends x).1]
    have k : SSet.toTop.map (SSet.ι₀ : Y₇ ⟶ Y₇ ⊗ T₁) ≫ SSet.toTop.map (movie217 p) =
        SSet.toTop.map (code217 p) ≫ SSet.toTop.map (unit211 N₆) := by
      rw [← SSet.toTop.map_comp,(selectedV7217Ends p).1,SSet.toTop.map_comp]
    exact ConcreteCategory.congr_hom k x
  change SSet.toTop.map (movie217 p) (cyl214 Y₇ (x,e.symm 1)) = _
  rw [r,(selectedV7214Ends x).2]
  have k : SSet.toTop.map (SSet.ι₁ : Y₇ ⟶ Y₇ ⊗ T₁) ≫ SSet.toTop.map (movie217 p) =
      𝟙 (Z₁₄ Y₇) := by
    rw [← SSet.toTop.map_comp,(selectedV7217Ends p).2,SSet.toTop.map_id]
  exact ConcreteCategory.congr_hom k x

def faces217 (n : ℕ) : Prop :=
  ∀ (L : Layer217 S (n+1)) (x : A.nonDegenerate (n+1)), ∃ d : S.D (n+1), S.valid x.val d ∧
    ∀ i : Fin (n+2), L.val (A.map (SimplexCategory.δ i).op x.val)
      (Nat.lt_succ_of_le (selectedV7217Rank _)) = S.res (SimplexCategory.δ i) d

theorem selectedV7217Faces (h : faces217 S n) : fills217 S (n+1) := by
  intro L x
  obtain ⟨d,a,b⟩ := h L x
  refine ⟨d,a,?_⟩
  intro m f ef
  obtain ⟨i,g,rfl⟩ := SimplexCategory.eq_comp_δ_of_not_surjective f
    (fun e => ef (SimplexCategory.epi_iff_surjective.mpr e))
  have w := L.nat g (A.map (SimplexCategory.δ i).op x.val)
    (Nat.lt_succ_of_le (selectedV7217Rank _))
  rw [b i,S.comp] at w
  simpa only [op_comp,Functor.map_comp,ConcreteCategory.comp_apply] using w

theorem selectedV7217Zero : fills217 scheme217 0 := by
  intro L x
  let e : S₆ 1 ≃ₜ I := stdSimplexHomeomorphUnitInterval
  have l : e (V₆ 0) = 0 := stdSimplexHomeomorphUnitInterval_zero
  have r : e (V₆ 1) = 1 := stdSimplexHomeomorphUnitInterval_one
  obtain ⟨k,q,u,h⟩ := selectedV7143Present (K := N₆) (geo213 x.val (V₆ 0))
  let f : ⦋0⦌ ⟶ ⦋k⦌ := SimplexCategory.Hom.mk (OrderHom.const _ (0 : Fin (k+1)))
  let t := selectedV7133Line (M₆ f.toOrderHom (V₆ 0)) u
  let H : C(S₆ 0 × S₆ 1,X₀) := ⟨fun z => R₉ N₆ q (t (e z.2)),
    (R₉ N₆ q).continuous.comp (t.continuous.comp (e.continuous.comp continuous_snd))⟩
  refine ⟨(show Data217 0 from ((N₆).map f.op q,H)),?_,?_⟩
  · change valid217 x.val ((N₆).map f.op q,H)
    constructor
    · intro y
      change R₉ N₆ q (t (e (V₆ 0))) = R₉ N₆ ((N₆).map f.op q) y
      rw [l,t.source,show y = V₆ 0 from Subsingleton.elim _ _]
      exact (selectedV7143Unit N₆ f q (V₆ 0)).symm
    intro y
    change R₉ N₆ q (t (e (V₆ 1))) = geo213 x.val y
    rw [r,t.target,h,show y = V₆ 0 from Subsingleton.elim _ _]
  intro m g eg
  exact (eg (SimplexCategory.epi_iff_surjective.mpr (fun i => ⟨0,@Subsingleton.elim (Fin 1) _ _ _⟩))).elim

def extension217 := ∀ n, faces217 scheme217 n

theorem selectedV7217Sufficient (h : extension217) : dominates216 (unit211 N₆) := by
  apply Nonempty.elim (selectedV7217Global scheme217 _) selectedV7217Domination
  intro n
  cases n with
  | zero => exact selectedV7217Zero
  | succ k => exact selectedV7217Faces scheme217 (h k)

theorem selectedV7217Comparison (h : extension217) (f : A ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7216Comparison (selectedV7217Sufficient h) f

theorem selectedV7217Classification (h : extension217) {f : A ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7216Classification (selectedV7217Sufficient h) s

theorem selectedV7217Obstruction (h : ¬ right214 decoder215) :
    ∃ n, (∀ m < n, faces217 scheme217 m) ∧ ¬ faces217 scheme217 n := by
  classical
  have e : ∃ n, ¬ faces217 scheme217 n := by
    by_contra! a
    exact h (selectedV7216Geometric (selectedV7217Sufficient a))
  exact ⟨Nat.find e,fun _ k => not_not.mp (Nat.find_min e k),Nat.find_spec e⟩

#print axioms selectedV7217Root
#print axioms selectedV7217Rank
#print axioms selectedV7217Bound
#print axioms selectedV7217Down
#print axioms selectedV7217Proper
#print axioms selectedV7217Step
#print axioms selectedV7217Stable
#print axioms selectedV7217Global
#print axioms selectedV7217Ends
#print axioms selectedV7217Domination
#print axioms selectedV7217Faces
#print axioms selectedV7217Zero
#print axioms selectedV7217Sufficient
#print axioms selectedV7217Comparison
#print axioms selectedV7217Classification
#print axioms selectedV7217Obstruction
end
end KUOS.Architecture.QiC60KanV7217Skeletal
