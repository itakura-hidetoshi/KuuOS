import KUOS.Architecture.QiC60KanV7_217Skeletal

/-! Filling singular edges relative to arbitrary vertex tracks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7218
open KUOS.Architecture.QiC60KanV7217Skeletal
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
local notation "X₀" => SSet.toTop.obj N₆
local notation "S₆" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V₆" => _root_.stdSimplex.vertex
local notation "M₆" => _root_.stdSimplex.map
local notation "R₉" => selectedV7143Simplex
local notation "idx" => SSet.stdSimplex.asOrderHom
local notation "Y₇" => sing211 N₆


local notation "o₀" => selectedV7128Base
local notation "g₀" => selectedV7129Loop
local notation "J₈" => stdSimplexHomeomorphUnitInterval

/- The two broken paths run along opposite halves of the square boundary.
   Interpolate along the diagonals x+y=2s. Only the two end fibres collapse. -/
def low218 (s : I) : ℝ := max (2 * s.val - 1) 0
def high218 (s : I) : ℝ := min (2 * s.val) 1
def mix218 (t s : I) : ℝ := high218 s - t.val * (high218 s - low218 s)

theorem selectedV7218Bounds (s : I) :
    0 ≤ low218 s ∧ low218 s ≤ high218 s ∧ high218 s ≤ 1 ∧
      high218 s + low218 s = 2 * s.val := by
  have a := s.property.1
  have b := s.property.2
  unfold low218 high218
  rcases le_total (2*s.val) 1 with h|h
  · rw [min_eq_left h,max_eq_right (by linarith : 2*s.val-1 ≤ 0)]
    exact ⟨le_rfl,by linarith,h,by ring⟩
  rw [min_eq_right h,max_eq_left (by linarith : 0 ≤ 2*s.val-1)]
  exact ⟨by linarith,by linarith,le_rfl,by ring⟩

theorem selectedV7218Mix (t s : I) :
    mix218 t s ∈ Set.Icc (0 : ℝ) 1 ∧ 2*s.val - mix218 t s ∈ Set.Icc (0 : ℝ) 1 := by
  obtain ⟨a,b,c,d⟩ := selectedV7218Bounds s
  have u := mul_nonneg t.property.1 (sub_nonneg.mpr b)
  have v := mul_nonneg (sub_nonneg.mpr t.property.2) (sub_nonneg.mpr b)
  unfold mix218
  exact ⟨⟨by linarith,by linarith⟩,⟨by linarith,by linarith⟩⟩

def fold218 : C(I × I,I × I) where
  toFun z := (⟨mix218 z.1 z.2,(selectedV7218Mix z.1 z.2).1⟩,
    ⟨2*z.2.val - mix218 z.1 z.2,(selectedV7218Mix z.1 z.2).2⟩)
  continuous_toFun := by unfold mix218 high218 low218; fun_prop

theorem selectedV7218Coordinates (t s x y : I)
    (a : mix218 t s = x.val) (b : 2*s.val = x.val + y.val) :
    fold218 (t,s) = (x,y) := by
  refine Prod.ext (Subtype.ext a) (Subtype.ext ?_)
  change 2*s.val - mix218 t s = y.val
  linarith

theorem selectedV7218Onto : Function.Surjective fold218 := by
  rintro ⟨x,y⟩
  have a := x.property.1
  have b := x.property.2
  have c := y.property.1
  have d := y.property.2
  let s : I := ⟨(x.val+y.val)/2,by constructor <;> linarith⟩
  have e : 2*s.val = x.val+y.val := by dsimp [s]; ring
  have l : low218 s ≤ x.val := max_le (by linarith) a
  have r : x.val ≤ high218 s := le_min (by linarith) b
  by_cases h : high218 s = low218 s
  · exact ⟨(0,s),selectedV7218Coordinates _ _ _ _ (by
      change high218 s - (0 : ℝ) * _ = x.val
      linarith) e⟩
  have p := sub_pos.mpr (lt_of_le_of_ne (l.trans r) (Ne.symm h))
  let t : I := ⟨(high218 s - x.val)/(high218 s-low218 s),
    div_nonneg (sub_nonneg.mpr r) p.le,(div_le_one p).mpr (by linarith)⟩
  refine ⟨(t,s),selectedV7218Coordinates _ _ _ _ ?_ e⟩
  unfold mix218
  dsimp only [t]
  rw [div_mul_cancel₀ _ p.ne']
  ring

theorem selectedV7218Fibres (a b : I × I) (h : fold218 a = fold218 b) :
    a = b ∨ (a.2 = 0 ∧ b.2 = 0) ∨ (a.2 = 1 ∧ b.2 = 1) := by
  obtain ⟨t,s⟩ := a
  obtain ⟨u,r⟩ := b
  have x : mix218 t s = mix218 u r := congrArg (fun z : I × I => z.1.val) h
  have y : 2*s.val - mix218 t s = 2*r.val - mix218 u r :=
    congrArg (fun z : I × I => z.2.val) h
  obtain rfl : s = r := Subtype.ext (by linarith)
  have k : (t.val-u.val)*(high218 s-low218 s) = 0 := by
    unfold mix218 at x
    linarith
  rcases mul_eq_zero.mp k with v|v
  · exact Or.inl (Prod.ext (Subtype.ext (sub_eq_zero.mp v)) rfl)
  unfold low218 high218 at v
  rcases le_total (2*s.val) 1 with e|e
  · rw [min_eq_left e,max_eq_right (by linarith : 2*s.val-1 ≤ 0)] at v
    have w : s = 0 := Subtype.ext (show s.val = 0 by linarith)
    exact Or.inr (Or.inl ⟨w,w⟩)
  rw [min_eq_right e,max_eq_left (by linarith : 0 ≤ 2*s.val-1)] at v
  have w : s = 1 := Subtype.ext (show s.val = 1 by linarith)
  exact Or.inr (Or.inr ⟨w,w⟩)

variable {Z : Type} [TopologicalSpace Z] {a b c d : Z}

theorem selectedV7218Descend {p q : Path a d} (H : p.Homotopy q) :
    ∃ F : C(I × I,Z), ∀ t s, F (fold218 (t,s)) = H (t,s) := by
  choose r hr using selectedV7218Onto
  let f := fun z => H (r z)
  have e (z : I × I) : f (fold218 z) = H z := by
    rcases selectedV7218Fibres _ _ (hr (fold218 z)) with h|⟨l,k⟩|⟨l,k⟩
    · exact congrArg (fun w => H w) h
    · exact (congrArg (fun w => H ((r (fold218 z)).1,w)) l).trans
        ((H.source _).trans ((H.source _).symm.trans
          (congrArg (fun w => H (z.1,w)) k.symm)))
    exact (congrArg (fun w => H ((r (fold218 z)).1,w)) l).trans
      ((H.target _).trans ((H.target _).symm.trans
        (congrArg (fun w => H (z.1,w)) k.symm)))
  have hq := fold218.continuous.isClosedMap.isQuotientMap fold218.continuous selectedV7218Onto
  have hc : Continuous f := by
    apply hq.continuous_iff.mpr
    rw [show f ∘ fold218 = fun z => H z from funext e]
    exact H.continuous
  exact ⟨⟨f,hc⟩,fun t s => e (t,s)⟩

def first218 (x : I) : I := ⟨x.val/2,by
  have a := x.property.1
  have b := x.property.2
  constructor <;> linarith⟩
def last218 (x : I) : I := ⟨(x.val+1)/2,by
  have a := x.property.1
  have b := x.property.2
  constructor <;> linarith⟩

theorem selectedV7218First (p : Path a b) (q : Path b d) (x : I) :
    (p.trans q) (first218 x) = p x := by
  have h : (first218 x).val ≤ 1/2 := by dsimp [first218]; linarith [x.property.2]
  rw [Path.trans_apply,dif_pos h]
  apply congrArg (fun t => p t)
  apply Subtype.ext
  change 2 * (x.val / 2) = x.val
  ring

theorem selectedV7218Last (p : Path a b) (q : Path b d) (x : I) :
    (p.trans q) (last218 x) = q x := by
  rw [Path.trans_apply]
  split
  · rename_i h
    have v : x = 0 := Subtype.ext (show x.val = 0 by
      dsimp [last218] at h
      linarith [x.property.1])
    refine Eq.trans (congrArg (fun t => p t) (show _ = (1 : I) from ?_)) ?_
    · apply Subtype.ext
      change 2 * ((x.val+1)/2) = 1
      rw [v]
      norm_num
    rw [v]
    exact p.target.trans q.source.symm
  apply congrArg (fun t => q t)
  apply Subtype.ext
  change 2 * ((x.val+1)/2) - 1 = x.val
  ring

theorem selectedV7218Border (x : I) :
    fold218 (0,first218 x) = (x,0) ∧ fold218 (0,last218 x) = (1,x) ∧
    fold218 (1,first218 x) = (0,x) ∧ fold218 (1,last218 x) = (x,1) := by
  have a := x.property.1
  have b := x.property.2
  have f : 2*(first218 x).val = x.val := by dsimp [first218]; ring
  have l : 2*(last218 x).val = x.val+1 := by dsimp [last218]; ring
  have hf : high218 (first218 x) = x.val := by unfold high218; rw [f,min_eq_left b]
  have hl : high218 (last218 x) = 1 := by unfold high218; rw [l,min_eq_right (by linarith)]
  have lf : low218 (first218 x) = 0 := by unfold low218; rw [f,max_eq_right (by linarith)]
  have ll : low218 (last218 x) = x.val := by unfold low218; rw [l,add_sub_cancel_right,max_eq_left a]
  refine ⟨selectedV7218Coordinates _ _ _ _ ?_ ?_,selectedV7218Coordinates _ _ _ _ ?_ ?_,
    selectedV7218Coordinates _ _ _ _ ?_ ?_,selectedV7218Coordinates _ _ _ _ ?_ ?_⟩ <;>
    simp [mix218,hf,hl,lf,ll,f,l,add_comm]

theorem selectedV7218Square (p : Path a b) (r : Path b d) (l : Path a c) (q : Path c d)
    (h : (p.trans r).Homotopic (l.trans q)) :
    ∃ F : C(I × I,Z), (∀ x, F (x,0) = p x) ∧ (∀ x, F (x,1) = q x) ∧
      (∀ x, F (0,x) = l x) ∧ (∀ x, F (1,x) = r x) := by
  obtain ⟨H⟩ := h
  obtain ⟨F,w⟩ := selectedV7218Descend H
  refine ⟨F,fun x => ?_,fun x => ?_,fun x => ?_,fun x => ?_⟩
  · rw [← (selectedV7218Border x).1,w]
    exact (H.apply_zero (first218 x)).trans (selectedV7218First p r x)
  · rw [← (selectedV7218Border x).2.2.2,w]
    exact (H.apply_one (last218 x)).trans (selectedV7218Last l q x)
  · rw [← (selectedV7218Border x).2.2.1,w]
    exact (H.apply_one (first218 x)).trans (selectedV7218First l q x)
  rw [← (selectedV7218Border x).2.1,w]
  exact (H.apply_zero (last218 x)).trans (selectedV7218Last p r x)

theorem selectedV7218Choice {x y : X₀} (l : Path o₀ x) (q : Path x y) (r : Path o₀ y) :
    ∃! i, ((g₀ i).trans r).Homotopic (l.trans q) := by
  obtain ⟨i,e,k⟩ := selectedV7134Approx ((l.trans q).trans r.symm)
  refine ⟨i,?_,?_⟩
  · exact (e.symm.hcomp (Path.Homotopic.refl r)).trans
      ((Path.Homotopic.trans_assoc _ _ _).trans
        (((Path.Homotopic.refl _).hcomp (Path.Homotopic.symm_trans r)).trans
          (Path.Homotopic.trans_refl _)))
  intro j h
  apply k
  exact (h.symm.hcomp (Path.Homotopic.refl r.symm)).trans
    ((Path.Homotopic.trans_assoc _ _ _).trans
      (((Path.Homotopic.refl _).hcomp (Path.Homotopic.trans_symm r)).trans
        (Path.Homotopic.trans_refl _)))

def edge218 (i : Bool) : N₆ _⦋1⦌ := selectedV7124Read (selectedV7126Loop i).map

theorem selectedV7218Edge (i : Bool) (z : S₆ 1) :
    g₀ i (J₈ z) = R₉ N₆ (edge218 i) z := by
  change R₉ N₆ (edge218 i) ((J₈).symm (J₈ z)) = _
  rw [Homeomorph.symm_apply_apply]

def point218 (x : Y₇ _⦋1⦌) (i : Fin 2) : Y₇ _⦋0⦌ :=
  (Y₇).map (SimplexCategory.δ i).op x

def vertex218 (L : Layer217 scheme217 1) (x : Y₇ _⦋1⦌) (i : Fin 2) : Data217 0 :=
  L.val (point218 x i) (Nat.lt_succ_of_le (selectedV7217Rank _))

def side218 (L : Layer217 scheme217 1) (x : Y₇ _⦋1⦌) (i : Fin 2) :
    C(S₆ 1,X₀) :=
  ⟨fun t => (vertex218 L x i).2 (V₆ 0,t),(vertex218 L x i).2.continuous.comp
    (continuous_const.prodMk continuous_id)⟩

theorem selectedV7218Side (L : Layer217 scheme217 1) (x : Y₇ _⦋1⦌) (i : Fin 2) :
    side218 L x i (V₆ 0) = o₀ ∧ side218 L x i (V₆ 1) =
      geo213 x (V₆ ((SimplexCategory.δ i).toOrderHom 0)) := by
  have h : valid217 (point218 x i) (vertex218 L x i) :=
    L.ok (point218 x i) (Nat.lt_succ_of_le (selectedV7217Rank _))
  refine ⟨(h.1 (V₆ 0)).trans (selectedV7133Vertex _ 0),?_⟩
  refine (h.2 (V₆ 0)).trans ?_
  change geo213 x (M₆ (SimplexCategory.δ i).toOrderHom (V₆ 0)) = _
  rw [_root_.stdSimplex.map_vertex]

def path218 (f : C(S₆ 1,X₀)) {x y : X₀} (a : f (V₆ 0) = x) (b : f (V₆ 1) = y) :
    Path x y where
  toFun t := f ((J₈).symm t)
  continuous_toFun := f.continuous.comp (J₈).symm.continuous
  source' := by rw [← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply,a]
  target' := by rw [← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply,b]

theorem selectedV7218Path (f : C(S₆ 1,X₀)) {x y : X₀} (a : f (V₆ 0) = x)
    (b : f (V₆ 1) = y) (z : S₆ 1) : path218 f a b (J₈ z) = f z := by
  change f ((J₈).symm (J₈ z)) = _
  rw [Homeomorph.symm_apply_apply]

theorem selectedV7218Film (L : Layer217 scheme217 1) (x : Y₇ _⦋1⦌) :
    ∃ d : Data217 1, valid217 x d ∧ ∀ i : Fin 2,
      vertex218 L x i = res217 (SimplexCategory.δ i) d := by
  let l := path218 (side218 L x 1) (selectedV7218Side L x 1).1
    (show side218 L x 1 (V₆ 1) = geo213 x (V₆ 0) from (selectedV7218Side L x 1).2)
  let r := path218 (side218 L x 0) (selectedV7218Side L x 0).1
    (show side218 L x 0 (V₆ 1) = geo213 x (V₆ 1) from (selectedV7218Side L x 0).2)
  let q := path218 (geo213 x) rfl rfl
  obtain ⟨i,h,_⟩ := selectedV7218Choice l q r
  obtain ⟨F,p,t,u,v⟩ := selectedV7218Square _ _ _ _ h
  let D : C(S₆ 1 × S₆ 1,X₀) := ⟨fun z => F (J₈ z.1,J₈ z.2),
    F.continuous.comp (((J₈).continuous.comp continuous_fst).prodMk
      ((J₈).continuous.comp continuous_snd))⟩
  refine ⟨(edge218 i,D),⟨?_,?_⟩,?_⟩
  · intro z
    change F (J₈ z,J₈ (V₆ 0)) = R₉ N₆ (edge218 i) z
    rw [stdSimplexHomeomorphUnitInterval_zero,p,selectedV7218Edge]
  · intro z
    change F (J₈ z,J₈ (V₆ 1)) = geo213 x z
    rw [stdSimplexHomeomorphUnitInterval_one,t]
    exact selectedV7218Path _ _ _ z
  intro j
  apply Prod.ext
  · exact (selectedV7133Point _).trans (selectedV7133Point _).symm
  apply ContinuousMap.ext
  rintro ⟨z,y⟩
  change (vertex218 L x j).2 (z,y) =
    F (J₈ (M₆ (SimplexCategory.δ j).toOrderHom z),J₈ y)
  rw [show z = V₆ 0 from Subsingleton.elim _ _,_root_.stdSimplex.map_vertex]
  fin_cases j
  · change side218 L x 0 y = F (J₈ (V₆ 1),J₈ y)
    rw [stdSimplexHomeomorphUnitInterval_one,v]
    exact (selectedV7218Path _ _ _ y).symm
  change side218 L x 1 y = F (J₈ (V₆ 0),J₈ y)
  rw [stdSimplexHomeomorphUnitInterval_zero,u]
  exact (selectedV7218Path _ _ _ y).symm

theorem selectedV7218One : faces217 scheme217 0 := by
  intro L x
  exact selectedV7218Film L x.val

theorem selectedV7218Next (L : Layer217 scheme217 1) :
    ∃ M : Layer217 scheme217 2, ∀ {m} (x : Y₇ _⦋m⦌) (h : rank217 x < 1),
      M.val x (Nat.lt_succ_of_lt h) = L.val x h := by
  exact selectedV7217Step scheme217 L (selectedV7217Faces scheme217 selectedV7218One)

theorem selectedV7218Obstruction (h : ¬ right214 decoder215) :
    ∃ n, 0 < n ∧ (∀ m < n, faces217 scheme217 m) ∧ ¬ faces217 scheme217 n := by
  obtain ⟨n,a,b⟩ := selectedV7217Obstruction h
  exact ⟨n,Nat.pos_of_ne_zero (fun e => b (e.symm ▸ selectedV7218One)),a,b⟩

def higher218 := ∀ n, faces217 scheme217 (n+1)

theorem selectedV7218Sufficient (h : higher218) : dominates216 (unit211 N₆) :=
  selectedV7217Sufficient (fun n => by
    cases n with
    | zero => exact selectedV7218One
    | succ k => exact h k)

theorem selectedV7218Right (h : higher218) : right214 decoder215 :=
  selectedV7216Geometric (selectedV7218Sufficient h)

theorem selectedV7218Comparison (h : higher218) {A : SSet.{0}} (f : A ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7216Comparison (selectedV7218Sufficient h) f

theorem selectedV7218Classification (h : higher218) {A : SSet.{0}} {f : A ⟶ bar207}
    (s : Lift210 f) : Function.Bijective (invariant214 decoder215 s) :=
  selectedV7216Classification (selectedV7218Sufficient h) s

/-- The edge label is unique for fixed tracks. The square itself need not be. -/
def label218 {x y : X₀} (l : Path o₀ x) (p : Path x y) (r : Path o₀ y) :=
  Classical.choose (selectedV7218Choice l p r).exists

theorem selectedV7218Label {x y : X₀} (l : Path o₀ x) (p : Path x y) (r : Path o₀ y) :
    ((g₀ (label218 l p r)).trans r).Homotopic (l.trans p) :=
  Classical.choose_spec (selectedV7218Choice l p r).exists

theorem selectedV7218Product (i j : Bool) :
    ((g₀ i).trans (g₀ j)).Homotopic (g₀ (xor i j)) := by
  rw [← selectedV7130Eq,selectedV7130Product,← selectedV7130Edge,← selectedV7130Edge,
    ← selectedV7130Edge,selectedV7128Xor,map_mul]

theorem selectedV7218Compose {x y z : X₀} (l : Path o₀ x) (m : Path o₀ y) (r : Path o₀ z)
    (p : Path x y) (q : Path y z) (s : Path x z) (h : (p.trans q).Homotopic s) :
    label218 l s r = xor (label218 l p m) (label218 m q r) := by
  apply (selectedV7218Choice l s r).unique (selectedV7218Label l s r)
  let i := label218 l p m
  let j := label218 m q r
  have a := ((selectedV7218Product i j).symm.hcomp (Path.Homotopic.refl r)).trans
    (Path.Homotopic.trans_assoc (g₀ i) (g₀ j) r)
  have b := ((Path.Homotopic.refl (g₀ i)).hcomp (selectedV7218Label m q r)).trans
    (Path.Homotopic.trans_assoc (g₀ i) m q).symm
  have c := ((selectedV7218Label l p m).hcomp (Path.Homotopic.refl q)).trans
    (Path.Homotopic.trans_assoc l p q)
  exact a.trans (b.trans (c.trans ((Path.Homotopic.refl l).hcomp h)))

theorem selectedV7218Triangle (f : C(S₆ 2,X₀))
    (l : Path o₀ (f (V₆ 0))) (m : Path o₀ (f (V₆ 1))) (r : Path o₀ (f (V₆ 2))) :
    label218 l ((selectedV7128Side 1).map f.continuous) r =
      xor (label218 l ((selectedV7128Side 2).map f.continuous) m)
        (label218 m ((selectedV7128Side 0).map f.continuous) r) := by
  letI : ContractibleSpace (S₆ 2) :=
    (convex_stdSimplex ℝ (Fin 3)).contractibleSpace ⟨_,(_root_.stdSimplex.vertex (S := ℝ) (0 : Fin 3)).property⟩
  apply selectedV7218Compose
  have h := (SimplyConnectedSpace.paths_homotopic
    ((selectedV7128Side 2).trans (selectedV7128Side 0)) (selectedV7128Side 1)).map f
  rw [Path.map_trans] at h
  exact h

theorem selectedV7218Skeleton : Nonempty (Layer217 scheme217 2) := by
  obtain ⟨L,_⟩ := selectedV7217Step scheme217 (empty217 scheme217) selectedV7217Zero
  obtain ⟨M,_⟩ := selectedV7218Next L
  exact ⟨M⟩

#print axioms selectedV7218Bounds
#print axioms selectedV7218Mix
#print axioms selectedV7218Coordinates
#print axioms selectedV7218Onto
#print axioms selectedV7218Fibres
#print axioms selectedV7218Descend
#print axioms selectedV7218First
#print axioms selectedV7218Last
#print axioms selectedV7218Border
#print axioms selectedV7218Square
#print axioms selectedV7218Choice
#print axioms selectedV7218Edge
#print axioms selectedV7218Side
#print axioms selectedV7218Path
#print axioms selectedV7218Film
#print axioms selectedV7218One
#print axioms selectedV7218Next
#print axioms selectedV7218Obstruction
#print axioms selectedV7218Sufficient
#print axioms selectedV7218Right
#print axioms selectedV7218Comparison
#print axioms selectedV7218Classification
#print axioms selectedV7218Label
#print axioms selectedV7218Product
#print axioms selectedV7218Compose
#print axioms selectedV7218Triangle
#print axioms selectedV7218Skeleton
end
end KUOS.Architecture.QiC60KanV7218
