import KUOS.Architecture.QiC60KanV7_254

/-! Mesh control on signed chains, relative comparisons and tree contractions.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7255
open KUOS.Architecture.QiC60KanV7254
open KUOS.Architecture.QiC60KanV7253
open KUOS.Architecture.QiC60KanV7252
open KUOS.Architecture.QiC60KanV7251
open KUOS.Architecture.QiC60KanV7250
open KUOS.Architecture.QiC60KanV7249
open KUOS.Architecture.QiC60KanV7248
open KUOS.Architecture.QiC60KanV7245
set_option autoImplicit false
set_option maxHeartbeats 3200000
noncomputable section

section Mesh
variable {m : ℕ}
local notation "D" => Delta254 m
def near255 (x y : D) (r : ℝ) := ∀ i, |x.val i - y.val i| ≤ r
def tight255 (l : List D) (r : ℝ) := ∀ x ∈ l, ∀ y ∈ l, near255 x y r
def closed255 (P : Set D) := ∀ v l, (∀ x ∈ v::l, x ∈ P) → center254 (v::l) ∈ P

theorem selectedV7255Average (v w : D) (l : List D) (i : Fin (m+1)) (t : ℝ) :
    ((l.length : ℝ)+2) * ((center254 (v::w::l)).val i - t) =
      (v.val i-t) + ((l.length : ℝ)+1) * ((center254 (w::l)).val i-t) := by
  rw [center254]
  simp only [mix252,ratio253,eps253]
  have h : (l.length : ℝ)+2 ≠ 0 := by positivity
  field_simp
  ring

theorem selectedV7255Bound (v : D) (l : List D) (y : D) (r : ℝ)
    (h : ∀ x ∈ v::l, near255 x y r) (i : Fin (m+1)) :
    |((l.length : ℝ)+1) * ((center254 (v::l)).val i - y.val i)| ≤
      ((l.length : ℝ)+1)*r ∧
    (y ∈ v::l → |((l.length : ℝ)+1) * ((center254 (v::l)).val i - y.val i)| ≤
      (l.length : ℝ)*r) := by
  induction l generalizing v with
  | nil =>
    simp only [List.length_nil,Nat.cast_zero,zero_add,one_mul,center254,zero_mul]
    refine ⟨h v (by simp) i,?_⟩
    intro e
    rw [List.mem_singleton.mp e,sub_self,abs_zero]
  | cons w l ih =>
    obtain ⟨a,b⟩ := ih w (fun x hx => h x (List.mem_cons_of_mem _ hx))
    have c := h v (by simp) i
    simp only [List.length_cons,Nat.cast_add,Nat.cast_one]
    rw [show (l.length : ℝ)+1+1 = (l.length : ℝ)+2 by ring,selectedV7255Average]
    constructor
    · exact (abs_add_le _ _).trans (by linarith)
    intro hy
    rcases List.mem_cons.mp hy with e|e
    · subst v
      rwa [sub_self,zero_add]
    exact (abs_add_le _ _).trans (by linarith [b e])

theorem selectedV7255Ball (y : D) (r : ℝ) :
    closed255 {x : D | near255 x y r} := by
  intro v l h i
  have a := (selectedV7255Bound v l y r h i).1
  rw [abs_mul,abs_of_pos (by positivity : (l.length : ℝ)+1 > 0)] at a
  exact le_of_mul_le_mul_left a (by positivity)

theorem selectedV7255Radius (N : ℕ) (v : D) (l : List D) (r : ℝ) (hr : 0 ≤ r)
    (h : tight255 (v::l) r) (hn : l.length ≤ N+1) (y : D) (hy : y ∈ v::l) :
    near255 y (center254 (v::l)) (ratio253 N * r) := by
  intro i
  have a := (selectedV7255Bound v l y r (fun x hx => h x hx y hy) i).2 hy
  rw [abs_mul,abs_of_pos (by positivity : (l.length : ℝ)+1 > 0),abs_sub_comm] at a
  apply le_of_mul_le_mul_left _ (by positivity : (l.length : ℝ)+1 > 0)
  refine a.trans ?_
  rw [← mul_assoc]
  apply mul_le_mul_of_nonneg_right _ hr
  unfold ratio253 eps253
  have b : (l.length : ℝ) ≤ (N : ℝ)+1 := by exact_mod_cast hn
  have c : (N : ℝ)+2 > 0 := by positivity
  field_simp
  nlinarith

def fine255 (P : Set D) (n : ℕ) (r : ℝ) : AddSubgroup (Chain254 D) :=
  AddSubgroup.closure {x | ∃ l : List D, l.length = n ∧ (∀ v ∈ l, v ∈ P) ∧
    tight255 l r ∧ x = gen254 l}

theorem selectedV7255Extend {P : Set D} {n : ℕ} {r : ℝ} (A : AddSubgroup (Chain254 D))
    (f : Chain254 D →+ Chain254 D)
    (h : ∀ l : List D, l.length = n → (∀ v ∈ l, v ∈ P) → tight255 l r → f (gen254 l) ∈ A)
    {x : Chain254 D} (hx : x ∈ fine255 P n r) : f x ∈ A := by
  have e : fine255 P n r ≤ A.comap f := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,a,b,c,rfl⟩
    exact h l a b c
  exact e hx

theorem selectedV7255Cone {P : Set D} {n : ℕ} {r : ℝ} (hr : 0 ≤ r) (v : D) (hv : v ∈ P)
    {x : Chain254 D} (hx : x ∈ fine255 {z | z ∈ P ∧ near255 z v r} n r) :
    cone254 v x ∈ fine255 P (n+1) r := by
  refine selectedV7255Extend _ (cone254 v) ?_ hx
  intro l hl a b
  have e : cone254 v (gen254 l) = gen254 (v::l) := by simp [cone254,gen254]
  refine AddSubgroup.subset_closure ⟨v::l,by rw [List.length_cons,hl],?_,?_,e⟩
  · intro w hw
    rcases List.mem_cons.mp hw with rfl|h
    · exact hv
    exact (a w h).1
  intro u hu w hw i
  rcases List.mem_cons.mp hu with rfl|h <;> rcases List.mem_cons.mp hw with rfl|k
  · simpa only [sub_self,abs_zero] using hr
  · rw [abs_sub_comm]; exact (a w k).2 i
  · exact (a u h).2 i
  exact b u h w k i

theorem selectedV7255Shrink (N n : ℕ) (r : ℝ) (hr : 0 ≤ r) (hn : n ≤ N+2)
    (P : Set D) (hp : closed255 P) (x : Chain254 D) (hx : x ∈ fine255 P n r) :
    sd254 center254 n x ∈ fine255 P n (ratio253 N*r) := by
  induction n generalizing P x with
  | zero =>
    refine selectedV7255Extend _ (sd254 center254 0) ?_ hx
    intro l hl _ _
    have e := List.length_eq_zero_iff.mp hl
    subst l
    exact AddSubgroup.subset_closure ⟨[],rfl,by simp,by simp [tight255],rfl⟩
  | succ n ih =>
    refine selectedV7255Extend _ (sd254 center254 (n+1)) ?_ hx
    rintro (⟨⟩|⟨v,l⟩) hl a b
    · simp at hl
    simp only [List.length_cons,Nat.succ.injEq] at hl
    subst n
    let y := center254 (v::l)
    let Q := {z : D | z ∈ P ∧ near255 z y (ratio253 N*r)}
    have hq : closed255 Q := by
      intro z t h
      exact ⟨hp z t (fun w hw => (h w hw).1),
        selectedV7255Ball y _ z t (fun w hw => (h w hw).2)⟩
    have c : faces254 (v::l) ∈ fine255 Q l.length r := by
      have d := selectedV7254BoundarySupport (P := {z | z ∈ v::l}) v l (fun _ h => h)
      refine selectedV7254Extend _ (AddMonoidHom.id _) ?_ d
      intro t ht k
      exact AddSubgroup.subset_closure ⟨t,ht,fun w hw =>
        ⟨a w (k w hw),selectedV7255Radius N v l r hr b (by omega) w (k w hw)⟩,
        fun z hz w hw => b z (k z hz) w (k w hw),rfl⟩
    rw [selectedV7254Step,selectedV7254Faces]
    exact selectedV7255Cone (mul_nonneg (selectedV7253Ratio N).1.le hr)
      y (hp v l a) (ih (by omega) Q hq _ c)

def repeat255 (n : ℕ) : ℕ → Chain254 D → Chain254 D
  | 0,x => x
  | k+1,x => sd254 center254 n (repeat255 n k x)

theorem selectedV7255Iterate (n k : ℕ) (x : Chain254 D) (h : x ∈ span254 Set.univ n) :
    repeat255 n k x ∈ fine255 Set.univ n (ratio253 (n-2) ^ k) := by
  induction k with
  | zero =>
    rw [repeat255,pow_zero]
    refine selectedV7254Extend _ (AddMonoidHom.id _) ?_ h
    intro l hl a
    refine AddSubgroup.subset_closure ⟨l,hl,a,?_,rfl⟩
    intro u _ v _ i
    rw [abs_le]
    constructor <;> linarith [selectedV7252Unit u i,selectedV7252Unit v i,
      u.property.1 i,v.property.1 i]
  | succ k ih =>
    rw [repeat255,pow_succ']
    exact selectedV7255Shrink (n-2) n _ (pow_nonneg (selectedV7253Ratio (n-2)).1.le k)
      (by omega) _ (fun _ _ _ => Set.mem_univ _) _ ih

def hull255 (l : List D) : Set D := {z | ∀ i a b, (∀ x ∈ l, a ≤ x.val i ∧ x.val i ≤ b) →
  a ≤ z.val i ∧ z.val i ≤ b}

theorem selectedV7255Convex (l : List D) (x y : D) (hx : x ∈ hull255 l) (hy : y ∈ hull255 l)
    (t : Set.Icc (0 : ℝ) 1) : mix252 t x y ∈ hull255 l := by
  intro i a b h
  obtain ⟨u,v⟩ := hx i a b h
  obtain ⟨p,q⟩ := hy i a b h
  have ht := sub_nonneg.mpr t.property.2
  simp only [mix252]
  constructor
  · nlinarith [mul_le_mul_of_nonneg_left u ht,mul_le_mul_of_nonneg_left p t.property.1]
  nlinarith [mul_le_mul_of_nonneg_left v ht,mul_le_mul_of_nonneg_left q t.property.1]

theorem selectedV7255Diameter (v : D) (l : List D) (r : ℝ) (hr : 0 ≤ r)
    (h : tight255 (v::l) r) (z : D) (hz : z ∈ hull255 (v::l)) : dist z v ≤ r := by
  change dist z.val v.val ≤ _
  apply (dist_pi_le_iff hr).mpr
  intro i
  have e := hz i (v.val i-r) (v.val i+r) (by
    intro w hw
    have k := abs_le.mp (h w hw v (by simp) i)
    constructor <;> linarith)
  rw [Real.dist_eq,abs_le]
  constructor <;> linarith

variable {Z J : Type} [TopologicalSpace Z]
def small255 (s : C(D,Z)) (V : J → Set Z) (n : ℕ) : AddSubgroup (Chain254 D) :=
  AddSubgroup.closure {x | ∃ l : List D, l.length = n ∧ (∃ j, s '' hull255 l ⊆ V j) ∧ x = gen254 l}

theorem selectedV7255Small (s : C(D,Z)) (V : J → Set Z) (n : ℕ)
    (h : ∀ j, IsOpen (V j)) (a : ∀ x, ∃ j, s x ∈ V j) :
    ∃ k : ℕ, ∀ t ≥ k, ∀ x ∈ span254 Set.univ (n+1),
      repeat255 (n+1) t x ∈ small255 s V (n+1) := by
  have c : (Set.univ : Set D) ⊆ ⋃ j, s ⁻¹' V j := by
    intro x _
    exact Set.mem_iUnion.mpr (a x)
  obtain ⟨d,hd,g⟩ := lebesgue_number_lemma_of_metric isCompact_univ
    (fun j => (h j).preimage s.continuous) c
  obtain ⟨k,b⟩ := Filter.eventually_atTop.1
    ((tendsto_pow_atTop_nhds_zero_of_lt_one (selectedV7253Ratio (n+1-2)).1.le
      (selectedV7253Ratio (n+1-2)).2).eventually (gt_mem_nhds hd))
  refine ⟨k,?_⟩
  intro t ht x hx
  refine selectedV7255Extend _ (AddMonoidHom.id _) ?_ (selectedV7255Iterate _ t x hx)
  rintro (⟨⟩|⟨v,l⟩) hl _ e
  · simp at hl
  obtain ⟨j,r⟩ := g v (Set.mem_univ _)
  refine AddSubgroup.subset_closure ⟨v::l,hl,⟨j,?_⟩,rfl⟩
  rintro _ ⟨z,hz,rfl⟩
  exact r (Metric.mem_ball.mpr ((selectedV7255Diameter v l _
    (pow_nonneg (selectedV7253Ratio (n+1-2)).1.le t) e z hz).trans_lt (b _ ht)))

theorem selectedV7255Chain (n t : ℕ) (x : Chain254 D) :
    d254 (repeat255 (n+1) t x) = repeat255 n t (d254 x) := by
  induction t with
  | zero => rfl
  | succ t ih => rw [repeat255,selectedV7254Signed,ih,repeat255]

def prism255 (n : ℕ) : ℕ → Chain254 D → Chain254 D
  | 0,_ => 0
  | t+1,x => prism255 n t x + hom254 center254 n (repeat255 n t x)

theorem selectedV7255Prism (n t : ℕ) (x : Chain254 D) :
    d254 (prism255 (n+1) t x) + prism255 n t (d254 x) = x - repeat255 (n+1) t x := by
  induction t with
  | zero => simp [prism255,repeat255]
  | succ t ih =>
    rw [prism255,prism255,map_add,selectedV7254Hom,selectedV7255Chain,repeat255]
    rw [show d254 (prism255 (n+1) t x) = x - repeat255 (n+1) t x -
      prism255 n t (d254 x) from eq_sub_of_add_eq ih]
    abel

theorem selectedV7255Relative (J : Set (Fin (m+1))) (n t : ℕ) (x : Chain254 D)
    (hx : d254 x ∈ span254 (face254 J) n) :
    x - repeat255 (n+1) t x - d254 (prism255 (n+1) t x) ∈ span254 (face254 J) (n+1) := by
  rw [← selectedV7255Prism,add_sub_cancel_left]
  have a := selectedV7254Carrier center254 (face254 J) (selectedV7254Center J) n
  have e (k : ℕ) : repeat255 n k (d254 x) ∈ span254 (face254 J) n := by
    induction k with
    | zero => exact hx
    | succ k ih => exact a.1 _ ih
  induction t with
  | zero => exact AddSubgroup.zero_mem _
  | succ t ih => exact (span254 _ _).add_mem ih (a.2 _ (e t))

def affine255 {q : ℕ} (u : Fin (q+1) → D) : C(Delta254 q,D) where
  toFun t := ⟨fun i => ∑ j, t.val j * (u j).val i,by
    constructor
    · intro i
      exact Finset.sum_nonneg (fun j _ => mul_nonneg (t.property.1 j) ((u j).property.1 i))
    rw [Finset.sum_comm]
    simp only [← Finset.mul_sum,fun j => (u j).property.2,mul_one,t.property.2]⟩
  continuous_toFun := by
    apply Continuous.subtype_mk
    apply continuous_pi
    intro i
    have c (S : Finset (Fin (q+1))) :
        Continuous (fun t : Delta254 q => ∑ j ∈ S, t.val j * (u j).val i) := by
      induction S using Finset.induction_on with
      | empty => simp only [Finset.sum_empty]; exact continuous_const
      | @insert j S hj ih =>
        simp only [Finset.sum_insert hj]
        have h : Continuous (fun t : Delta254 q => t.val j) :=
          (continuous_apply j).comp continuous_subtype_val
        exact (h.mul continuous_const).add ih
    exact c Finset.univ

theorem selectedV7255Hull {q : ℕ} (l : List D) (u : Fin (q+1) → D)
    (h : ∀ j, u j ∈ l) (t : Delta254 q) : affine255 u t ∈ hull255 l := by
  intro i a b e
  change a ≤ ∑ j, t.val j * (u j).val i ∧ (∑ j, t.val j * (u j).val i) ≤ b
  constructor
  · calc
      a = ∑ j, t.val j * a := by rw [← Finset.sum_mul,t.property.2,one_mul]
      _ ≤ _ := Finset.sum_le_sum fun j _ =>
        mul_le_mul_of_nonneg_left (e _ (h j)).1 (t.property.1 j)
  calc
    _ ≤ ∑ j, t.val j * b := Finset.sum_le_sum fun j _ =>
      mul_le_mul_of_nonneg_left (e _ (h j)).2 (t.property.1 j)
    _ = b := by rw [← Finset.sum_mul,t.property.2,one_mul]

def covers255 (s : C(D,Z)) (V : J → Set Z) (l : List D) :=
  ∃ j, ∀ q (u : Fin (q+1) → D), (∀ i, u i ∈ l) → Set.range (s.comp (affine255 u)) ⊆ V j

theorem selectedV7255Singular (s : C(D,Z)) (V : J → Set Z) (n : ℕ)
    (h : ∀ j, IsOpen (V j)) (a : ∀ x, ∃ j, s x ∈ V j) :
    ∃ k : ℕ, ∀ t ≥ k, ∀ x ∈ span254 Set.univ (n+1),
      repeat255 (n+1) t x ∈ AddSubgroup.closure
        {w | ∃ l : List D, l.length = n+1 ∧ covers255 s V l ∧ w = gen254 l} := by
  obtain ⟨k,hk⟩ := selectedV7255Small s V n h a
  refine ⟨k,?_⟩
  intro t ht x hx
  have sub : small255 s V (n+1) ≤ AddSubgroup.closure
      {w | ∃ l : List D, l.length = n+1 ∧ covers255 s V l ∧ w = gen254 l} := by
    apply (AddSubgroup.closure_le _).mpr
    rintro _ ⟨l,hl,⟨j,hj⟩,rfl⟩
    refine AddSubgroup.subset_closure ⟨l,hl,⟨j,?_⟩,rfl⟩
    rintro q u hu _ ⟨p,rfl⟩
    exact hj ⟨_,selectedV7255Hull l u hu p,rfl⟩
  exact sub (hk t ht x hx)
end Mesh

section Bar
variable {Y : Type} [TopologicalSpace Y]
def labels255 (m : ℕ) (b : Labels252) (t : Delta254 m) : Word251 :=
  weighted251 (trace249 (m+1) b) (fun i => t.val (KUOS.Architecture.QiC60KanV7242.ix242 m i))

theorem selectedV7255Final (f : Real252 → Y) :
    Continuous f ↔ ∀ m e, Continuous (f ∘ chart252 m (path252 e)) := by
  constructor
  · intro h m e
    exact h.comp (selectedV7252Continuous _ _)
  intro h
  apply continuous_def.mpr
  intro s hs m b
  have e := h m (edge252 b)
  rw [selectedV7252Normalize] at e
  exact hs.preimage e

theorem selectedV7255Descent (g : Word251 → Y)
    (join : ∀ l a x y t, g (l ++ (a,x)::(a,y)::t) = g (l ++ (a,x+y)::t))
    (hflip : ∀ l, g (turn253 l) = g l)
    (cont : ∀ m e, Continuous (fun t => g (labels255 m (path252 e) t))) :
    ∃! f : C(Real252,Y), ∀ m e t, f (chart252 m (path252 e) t) =
      g (labels255 m (path252 e) t) := by
  have h : ∀ x y, Move251 x y → g x = g y := by
    intro x y r
    cases r with
    | join l a u v t => exact join l a u v t
    | flip => exact hflip _
  let f : Real252 → Y := fun z => Quot.lift g h
    (show {z : Bar251 // ∃ m b t, baseMap251 m b t = z} from z).val
  have c : Continuous f := (selectedV7255Final f).mpr cont
  refine ⟨⟨f,c⟩,fun _ _ _ => rfl,?_⟩
  intro u hu
  ext z
  obtain ⟨m,e,t,rfl⟩ := selectedV7252Coverage z
  exact hu m e t
end Bar

section Relative
variable {M N L : Type} [AddCommGroup M] [AddCommGroup N] [AddCommGroup L]
variable {S : Tower245 M} {T : Tower245 N} {U : Tower245 L}
variable (A : FilterMap245 S T) (B : FilterMap245 T U)
def onto255 (i : ℤ) := ∀ y ∈ T.level i, ∃ x ∈ S.level i, y - A.f x ∈ T.level (i+1)
def comp255 : FilterMap245 S U where
  f := B.f.comp A.f
  levels := fun i x h => B.levels i _ (A.levels i x h)
  chain := by intro x; rw [AddMonoidHom.comp_apply,A.chain,B.chain,AddMonoidHom.comp_apply]

theorem selectedV7255Lift (i : ℤ) (a : onto255 A i) (b : onto255 B i) :
    onto255 (comp255 A B) i := by
  intro z hz
  obtain ⟨y,k,e⟩ := b z hz
  obtain ⟨x,t,h⟩ := a y k
  have d := (U.level _).add_mem e (B.levels _ _ h)
  rw [map_sub,sub_add_sub_cancel] at d
  exact ⟨x,t,d⟩

theorem selectedV7255Fill (i : ℤ) (a : onto255 A i) (u : fill253 A i) (v : fill253 B i) :
    fill253 (comp255 A B) i := by
  intro z hz dz fz
  have k := A.levels _ _ dz
  rw [A.chain] at k
  obtain ⟨w,hw,ew,fw⟩ := v _ (A.levels _ _ hz) k fz
  obtain ⟨x,hx,ex⟩ := a w hw
  have j := (T.level _).add_mem ew (T.preserves _ _ ex)
  rw [map_sub,sub_add_sub_cancel,← A.chain,← map_sub] at j
  have d : S.delta (z-S.delta x) ∈ S.level (i+1) := by
    rw [map_sub,S.square,sub_zero]
    exact dz
  obtain ⟨t,ht,et,ft⟩ := u _ ((S.level i).sub_mem hz (S.preserves _ _ hx)) d j
  refine ⟨x+t,(S.level i).add_mem hx ht,?_,?_⟩
  · rw [map_add,← sub_sub]; exact et
  have g := (U.level _).sub_mem fw (B.levels _ _ ex)
  rw [map_sub,sub_sub_cancel] at g
  change B.f (A.f (x+t)) ∈ _
  rw [map_add,map_add]
  exact (U.level _).add_mem g (B.levels _ _ ft)

theorem selectedV7255Geometric (k i : ℤ) (F : FilterMap245 S (singularTower251 k))
    (a : onto255 F i) (u : fill253 F i) :
    coneExact253 (comp255 F (comparison251 k)) i := by
  apply selectedV7253Local
  · apply selectedV7255Lift _ _ _ a
    intro y hy
    obtain ⟨z,hz,e⟩ := selectedV7254Lift k i y hy
    exact ⟨z,hz,by rw [e,sub_self]; exact AddSubgroup.zero_mem _⟩
  exact selectedV7255Fill _ _ _ a u (selectedV7254SectionFill k i)
end Relative

section Products
variable {R : Type} [CommRing R]

theorem selectedV7255Generate (P : Subring Form248) (b : b248 ∈ P)
    (c : c248 ∈ P) (v : v248 ∈ P) (x : Form248) : x ∈ P := by
  let E := Polynomial.eval₂RingHom (Int.castRingHom P) (⟨v248,v⟩ : P)
  have e : E Polynomial.X = (⟨v248,v⟩ : P) := by simp [E]
  have a : b248+b248 = 0 ∧ b248^3 = 0 ∧ b248*c248 = 0 ∧ c248^2 = 4*v248 := by
    obtain ⟨u,w,t,z⟩ := selectedV7252Relations
    obtain ⟨i,j,k⟩ := selectedV7252Encode
    have inj : Function.Injective encode252 := Function.LeftInverse.injective selectedV7252Left
    refine ⟨inj ?_,inj ?_,inj ?_,
      inj ?_⟩ <;> simp only [map_add,map_zero,map_pow,map_mul,map_ofNat,i,j,k] <;> assumption
  obtain ⟨f,⟨h,l,r⟩,_⟩ := selectedV7248Universal E (⟨b248,b⟩ : P) (⟨c248,c⟩ : P)
    (Subtype.ext a.1) (Subtype.ext a.2.1) (Subtype.ext a.2.2.1)
    (by rw [e]; exact Subtype.ext a.2.2.2)
  have d : P.subtype.comp f = RingHom.id Form248 := by
    apply selectedV7248Generators
    · rw [RingHom.comp_apply,h]; rfl
    · rw [RingHom.comp_apply,l]; rfl
    rw [RingHom.comp_apply,r,e]; rfl
  have m : (f x).val = x := DFunLike.congr_fun d x
  rw [← m]; exact (f x).property

def left255 (g : R →+ Form248) (unit : g 1 = 1) : Subring R where
  carrier := {x | ∀ y, g (x*y) = g x * g y}
  zero_mem' := by intro y; simp
  one_mem' := by intro y; simp [unit]
  add_mem' := by
    intro x z h k y
    rw [add_mul,map_add,h y,k y,map_add,add_mul]
  neg_mem' := by intro x h y; rw [neg_mul,map_neg,h y,map_neg,neg_mul]
  mul_mem' := by intro x z h k y; rw [mul_assoc,h (z*y),k y,h z,mul_assoc]

theorem selectedV7255Product (g : R →+ Form248) (unit : g 1 = 1)
    (b c v : R) (gen : ∀ P : Subring R, b ∈ P → c ∈ P → v ∈ P → ∀ x, x ∈ P)
    (bh : ∀ y, g (b*y) = g b * g y) (ch : ∀ y, g (c*y) = g c * g y)
    (vh : ∀ y, g (v*y) = g v * g y) (x y : R) : g (x*y) = g x * g y :=
  gen (left255 g unit) bh ch vh x y

theorem selectedV7255Ring (g : R →+ Form248) (unit : g 1 = 1)
    (b c v : R) (gen : ∀ P : Subring R, b ∈ P → c ∈ P → v ∈ P → ∀ x, x ∈ P)
    (bh : ∀ y, g (b*y) = g b * g y) (ch : ∀ y, g (c*y) = g c * g y)
    (vh : ∀ y, g (v*y) = g v * g y)
    (hb : g b = b248) (hc : g c = c248) (hv : g v = v248)
    (a : b+b = 0) (s : b^3 = 0) (t : b*c = 0) (w : c^2 = 4*v) :
    ∃ φ : R ≃+* Ring252, ∀ x, φ x = normal252 (g x) := by
  let F : R →+* Form248 :=
    { g with map_one' := unit,
             map_mul' := selectedV7255Product g unit b c v gen bh ch vh }
  let E := Polynomial.eval₂RingHom (Int.castRingHom R) v
  have e : E Polynomial.X = v := by simp [E]
  obtain ⟨f,⟨i,j,k⟩,_⟩ := selectedV7248Universal E b c a s t (by rwa [e])
  rw [e] at k
  have d : F.comp f = RingHom.id Form248 := by
    apply selectedV7248Generators
    · rw [RingHom.comp_apply,i]; exact hb
    · rw [RingHom.comp_apply,j]; exact hc
    rw [RingHom.comp_apply,k]; exact hv
  have h : Function.Surjective f := gen f.range ⟨_,i⟩ ⟨_,j⟩ ⟨_,k⟩
  have u : Function.LeftInverse F f := fun x => DFunLike.congr_fun d x
  have q : Function.Injective F := by
    intro x y eq
    obtain ⟨p,rfl⟩ := h x
    obtain ⟨r,rfl⟩ := h y
    rw [u p,u r] at eq
    rw [eq]
  exact ⟨(RingEquiv.ofBijective F ⟨q,Function.RightInverse.surjective u⟩).trans normal252,fun _ => rfl⟩
end Products


section Trees
variable {Z : Type} [TopologicalSpace Z] {n : ℕ}
def flat255 (x : Tree254 Z n) : Tree254 Z n :=
  .node ⟨eval254 x,selectedV7254Continuous x⟩

inductive Step255 {Z : Type} [TopologicalSpace Z] :
    {i : ℕ} → Tree254 Z i → Tree254 Z i → Prop where
  | root {i j : ℕ} (a : Fin (j+1)) (x : C(Z,Metric248 i)) (y : C(Z,Metric248 j)) :
      Step255 (.insertAt a (.node x) (.node y)) (flat255 (.insertAt a (.node x) (.node y)))
  | left {i j : ℕ} (a : Fin (j+1)) {x u : Tree254 Z i} (y : Tree254 Z j)
      (h : Step255 x u) : Step255 (.insertAt a x y) (.insertAt a u y)
  | right {i j : ℕ} (a : Fin (j+1)) (x : Tree254 Z i) {y v : Tree254 Z j}
      (h : Step255 y v) : Step255 (.insertAt a x y) (.insertAt a x v)

def size255 : {i : ℕ} → Tree254 Z i → ℕ
  | _, .node _ => 0
  | _, .insertAt _ x y => size255 x + size255 y + 1

theorem selectedV7255Decrease {x y : Tree254 Z n} (h : Step255 x y) :
    size255 y < size255 x := by
  induction h with
  | root => simp [size255,flat255]
  | left _ _ _ ih => simp only [size255]; omega
  | right _ _ _ ih => simp only [size255]; omega

theorem selectedV7255Eval {x y : Tree254 Z n} (h : Step255 x y) :
    eval254 x = eval254 y := by
  induction h with
  | root => rfl
  | left _ _ _ ih => simp only [eval254,ih]
  | right _ _ _ ih => simp only [eval254,ih]

theorem selectedV7255Path {x y : Tree254 Z n} (h : Relation.ReflTransGen Step255 x y) :
    eval254 x = eval254 y := by
  induction h with
  | refl => rfl
  | tail _ e ih => exact ih.trans (selectedV7255Eval e)

theorem selectedV7255Left {i j : ℕ} (a : Fin (j+1)) {x u : Tree254 Z i} (y : Tree254 Z j)
    (h : Relation.ReflTransGen Step255 x u) :
    Relation.ReflTransGen Step255 (.insertAt a x y) (.insertAt a u y) := by
  induction h with
  | refl => exact .refl
  | tail _ k ih => exact .tail ih (.left a y k)

theorem selectedV7255Right {i j : ℕ} (a : Fin (j+1)) (x : Tree254 Z i) {y v : Tree254 Z j}
    (h : Relation.ReflTransGen Step255 y v) :
    Relation.ReflTransGen Step255 (.insertAt a x y) (.insertAt a x v) := by
  induction h with
  | refl => exact .refl
  | tail _ k ih => exact .tail ih (.right a x k)

theorem selectedV7255Normal (x : Tree254 Z n) :
    Relation.ReflTransGen Step255 x (flat255 x) := by
  induction x with
  | node f => exact .refl
  | insertAt a u v ih jh =>
    have h := (selectedV7255Left a v ih).trans (selectedV7255Right a (flat255 u) jh)
    exact .tail h (.root a ⟨eval254 u,selectedV7254Continuous u⟩
      ⟨eval254 v,selectedV7254Continuous v⟩)

theorem selectedV7255Confluent {x y z : Tree254 Z n}
    (h : Relation.ReflTransGen Step255 x y) (k : Relation.ReflTransGen Step255 x z) :
    ∃ w, Relation.ReflTransGen Step255 y w ∧ Relation.ReflTransGen Step255 z w := by
  have e : flat255 y = flat255 z := by
    unfold flat255
    congr 1
    exact ContinuousMap.ext (congrFun ((selectedV7255Path h).symm.trans (selectedV7255Path k)))
  exact ⟨flat255 y,selectedV7255Normal y,by rw [e]; exact selectedV7255Normal z⟩
end Trees

#print axioms selectedV7255Average
#print axioms selectedV7255Bound
#print axioms selectedV7255Ball
#print axioms selectedV7255Radius
#print axioms selectedV7255Extend
#print axioms selectedV7255Cone
#print axioms selectedV7255Shrink
#print axioms selectedV7255Iterate
#print axioms selectedV7255Convex
#print axioms selectedV7255Diameter
#print axioms selectedV7255Small
#print axioms selectedV7255Chain
#print axioms selectedV7255Prism
#print axioms selectedV7255Relative
#print axioms selectedV7255Hull
#print axioms selectedV7255Singular
#print axioms selectedV7255Final
#print axioms selectedV7255Descent
#print axioms selectedV7255Lift
#print axioms selectedV7255Fill
#print axioms selectedV7255Geometric
#print axioms selectedV7255Generate
#print axioms selectedV7255Product
#print axioms selectedV7255Ring
#print axioms selectedV7255Decrease
#print axioms selectedV7255Eval
#print axioms selectedV7255Path
#print axioms selectedV7255Left
#print axioms selectedV7255Right
#print axioms selectedV7255Normal
#print axioms selectedV7255Confluent
end
end KUOS.Architecture.QiC60KanV7255
