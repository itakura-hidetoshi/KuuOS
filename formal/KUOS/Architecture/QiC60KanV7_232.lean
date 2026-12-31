import KUOS.Architecture.QiC60KanV7_231

/-! Degree two via conical coordinates on a triangle.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231 KUOS.Architecture.QiC60KanV7228
open KUOS.Architecture.QiC60KanV7128
open CategoryTheory Topology unitInterval Homeomorph
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 16384
set_option maxHeartbeats 3200000
noncomputable section

local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "J" => stdSimplexHomeomorphUnitInterval
local notation "C₀" => selectedV7128Cone
local notation "δ" => selectedV7128Face
local notation "Q" => selectedV7128Class
local notation "L" => {i : Fin 2 // i ≠ 0}
abbrev Box232 := Fin 2 → I
abbrev Pi232 {X : TopCat.{0}} (o : X) := Additive (HomotopyGroup.Pi 2 X o)
variable {X Y : TopCat.{0}} {o : X} {n : ℕ}

def ray232 (y : D n) (u : I) : D n :=
  ⟨(1-u.val) • (V (0 : Fin (n+1)) : D n).val + u.val • y.val,
    convex_stdSimplex ℝ _ (_root_.stdSimplex.vertex (S := ℝ) (0 : Fin (n+1))).property y.property
      (sub_nonneg.mpr u.property.2) u.property.1 (sub_add_cancel _ _)⟩

theorem selectedV7232Ray : Continuous (fun z : D n × I => ray232 z.1 z.2) := by
  apply Continuous.subtype_mk
  exact ((continuous_const.sub (continuous_subtype_val.comp continuous_snd)).smul continuous_const).add
    ((continuous_subtype_val.comp continuous_snd).smul (continuous_subtype_val.comp continuous_fst))

theorem selectedV7232Cone : Continuous (fun z : D n × I => C₀ z.1 z.2) :=
  selectedV7232Ray.comp (((δ 0).continuous.comp continuous_fst).prodMk continuous_snd)

theorem selectedV7232Side (i : Fin (n+1)) (y : D n) (u : I) :
    ray232 (δ i.succ y) u = δ i.succ (ray232 y u) := by
  have a : δ i.succ (V 0) = V 0 := by
    rw [selectedV7128Vertex]
    exact congrArg (fun j : Fin (n+2) => (V j : D (n+1))) (Fin.succ_succAbove_zero i)
  apply Subtype.ext
  change (ray232 (δ i.succ y) u).val =
    FunOnFinite.linearMap ℝ ℝ (SimplexCategory.δ i.succ).toOrderHom (ray232 y u).val
  simp only [ray232,map_add,map_smul]
  exact congrArg (fun v : D (n+1) => (1-u.val) • v.val + u.val • (δ i.succ y).val) a.symm

def disk232 : C(Box232,D 2) :=
  ⟨fun z => C₀ ((J).symm (z 0)) (z 1),selectedV7232Cone.comp
    (((J).symm.continuous.comp (continuous_apply 0)).prodMk (continuous_apply 1))⟩

theorem selectedV7232Tip (s : Red231 o) : s.val (V 0) = o := by
  have h : s.val (δ 1 (V 0)) = o := DFunLike.congr_fun (s.property 1) (V 0)
  rw [selectedV7128Vertex] at h
  exact h

theorem selectedV7232Boundary (s : Red231 o) (z : Box232) (hz : z ∈ Cube.boundary (Fin 2)) :
    s.val (disk232 z) = o := by
  have e (i : Fin 2) : s.val (C₀ (δ i (V 0)) (z 1)) = o := by
    rw [selectedV7128Natural]
    exact DFunLike.congr_fun (s.property i.succ) _
  change s.val (C₀ ((J).symm (z 0)) (z 1)) = o
  obtain ⟨j,h⟩ := hz
  fin_cases j
  · change z 0 = 0 ∨ z 0 = 1 at h
    rcases h with h|h
    · rw [h,← stdSimplexHomeomorphUnitInterval_zero,Homeomorph.symm_apply_apply]
      have a := e 1
      rw [selectedV7128Vertex] at a
      exact a
    rw [h,← stdSimplexHomeomorphUnitInterval_one,Homeomorph.symm_apply_apply]
    have a := e 0
    rw [selectedV7128Vertex] at a
    exact a
  change z 1 = 0 ∨ z 1 = 1 at h
  rcases h with h|h
  · rw [h,(selectedV7128Ends _).1,selectedV7232Tip]
  rw [h,(selectedV7128Ends _).2]
  exact DFunLike.congr_fun (s.property 0) _

def loop232 (s : Red231 o) : GenLoop (Fin 2) X o :=
  ⟨s.val.comp disk232,selectedV7232Boundary s⟩
def raw232 (p : GenLoop (Fin 2) X o) : HomotopyGroup.Pi 2 X o := ⟦p⟧
def cls232 (p : GenLoop (Fin 2) X o) : Pi232 o := Additive.ofMul ⟦p⟧
def degree232 (s : Red231 o) : Pi232 o := cls232 (loop232 s)

theorem selectedV7232Zero : degree232 (zeroRed231 o) = 0 := by
  rfl

theorem selectedV7232Sub (p q : GenLoop (Fin 2) X o) :
    cls232 (GenLoop.transAt 1 p (GenLoop.symmAt 1 q)) = cls232 p - cls232 q := by
  rw [sub_eq_add_neg,add_comm]
  apply Additive.toMul.injective
  change raw232 (GenLoop.transAt 1 p (GenLoop.symmAt 1 q)) = (raw232 q)⁻¹ * raw232 p
  have a : (raw232 q)⁻¹ = raw232 (GenLoop.symmAt 1 q) := HomotopyGroup.inv_spec
  rw [a]
  exact (HomotopyGroup.mul_spec (i := (1 : Fin 2)) (p := GenLoop.symmAt 1 q) (q := p)).symm

theorem selectedV7232Triangle (A : C(D 2, GenLoop L X o)) (p q r : GenLoop (Fin 2) X o)
    (a : ∀ t, A (selectedV7128Side 2 t) = GenLoop.toLoop 0 p t)
    (b : ∀ t, A (selectedV7128Side 0 t) = GenLoop.toLoop 0 q t)
    (c : ∀ t, A (selectedV7128Side 1 t) = GenLoop.toLoop 0 r t) :
    cls232 r = cls232 p + cls232 q := by
  have e := selectedV7128Triangle A _ _ _ a b c
  unfold selectedV7128Class at e
  rw [← mul_inv_rev,inv_inj] at e
  rw [add_comm]
  apply Additive.toMul.injective
  change raw232 r = raw232 q * raw232 p
  have d : raw232 q * raw232 p = raw232 (GenLoop.transAt 0 p q) :=
    HomotopyGroup.mul_spec
  rw [d,← GenLoop.fromLoop_trans_toLoop]
  apply (homotopyGroupEquivFundamentalGroup (0 : Fin 2)).injective
  change FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk (GenLoop.toLoop 0 r)) =
    FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk
      (GenLoop.toLoop 0 (GenLoop.fromLoop 0 ((GenLoop.toLoop 0 p).trans (GenLoop.toLoop 0 q)))))
  rw [show GenLoop.toLoop 0 (GenLoop.fromLoop 0 ((GenLoop.toLoop 0 p).trans (GenLoop.toLoop 0 q))) =
    (GenLoop.toLoop 0 p).trans (GenLoop.toLoop 0 q) from (GenLoop.loopHomeo 0).apply_symm_apply _]
  exact e


def clip232 : ℝ → I := Set.projIcc 0 1 zero_le_one
theorem selectedV7232Clip : Continuous clip232 := by unfold clip232; fun_prop
theorem selectedV7232Ends : clip232 0 = 0 ∧ clip232 1 = 1 :=
  ⟨Set.projIcc_left _,Set.projIcc_right _⟩

def travel232 (s : Sim231 X 3) (y : D 2) (t : I) : X :=
  if t.val ≤ 1/2 then s (C₀ y (clip232 (2*t.val)))
  else face231 s 0 (ray232 y (σ (clip232 (2*t.val-1))))

theorem selectedV7232Travel (s : Sim231 X 3) :
    Continuous (fun z : D 2 × I => travel232 s z.1 z.2) := by
  unfold travel232
  apply continuous_if_le (continuous_subtype_val.comp continuous_snd) continuous_const
  · apply Continuous.continuousOn
    exact s.continuous.comp (selectedV7232Cone.comp (continuous_fst.prodMk
      (selectedV7232Clip.comp (continuous_const.mul (continuous_subtype_val.comp continuous_snd)))))
  · apply Continuous.continuousOn
    exact (face231 s 0).continuous.comp (selectedV7232Ray.comp (continuous_fst.prodMk
      (unitInterval.continuous_symm.comp (selectedV7232Clip.comp
        ((continuous_const.mul (continuous_subtype_val.comp continuous_snd)).sub continuous_const)))))
  intro z h
  change z.2.val = 1/2 at h
  rw [h,show (2:ℝ)*(1/2) = 1 by norm_num,sub_self,selectedV7232Ends.1,selectedV7232Ends.2,
    (selectedV7128Ends _).2,unitInterval.symm_zero]
  change face231 s 0 z.1 = face231 s 0 (ray232 z.1 1)
  congr 1
  apply Subtype.ext
  simp [ray232]

section Tetra
variable (s : Sim231 X 3) (h : ∀ i, reduced231 o (face231 s i))
def piece232 (i : Fin 4) : Red231 o := ⟨face231 s i,h i⟩

include h in
theorem selectedV7232Based (y : D 2) :
    travel232 s y 0 = o ∧ travel232 s y 1 = o := by
  have a : s (V 0) = o := by
    have b : s (δ 1 (V 0)) = o := selectedV7232Tip (piece232 s h 1)
    rw [selectedV7128Vertex] at b
    exact b
  constructor
  · unfold travel232
    rw [if_pos (by norm_num),show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,
      (selectedV7128Ends _).1,a]
  unfold travel232
  rw [if_neg (by norm_num),show (1:I).val = 1 by rfl,show (2:ℝ)*1-1 = 1 by norm_num,
    selectedV7232Ends.2,unitInterval.symm_one]
  have b : ray232 y 0 = V 0 := by apply Subtype.ext; simp [ray232]
  rw [b]
  exact selectedV7232Tip (piece232 s h 0)

def axis232 : L := ⟨1,by decide⟩

include h in
theorem selectedV7232Film :
    ∃ A : C(D 2,GenLoop L X o), ∀ y t, A y t = travel232 s y (t axis232) := by
  let B : C(D 2 × (L → I),X) := ⟨fun z => travel232 s z.1 (z.2 axis232),
    (selectedV7232Travel s).comp (continuous_fst.prodMk ((continuous_apply axis232).comp continuous_snd))⟩
  have a (y : D 2) : B.curry y ∈ GenLoop L X o := by
    rintro t ⟨j,hj⟩
    have e : j = axis232 := by
      apply Subtype.ext
      change j.val = 1
      have k := j.property
      omega
    subst j
    change travel232 s y (t axis232) = o
    rcases hj with k|k
    · rw [k]; exact (selectedV7232Based s h y).1
    rw [k]; exact (selectedV7232Based s h y).2
  exact ⟨⟨fun y => ⟨_,a y⟩,Continuous.subtype_mk B.curry.continuous a⟩,fun _ _ => rfl⟩

def return232 (i : Fin 3) : Red231 o :=
  if i = 0 then piece232 s h 0 else zeroRed231 o

theorem selectedV7232Return (i : Fin 3) (y : D 1) (t : I) :
    face231 s 0 (ray232 (δ i y) t) = (return232 s h i).val (C₀ y t) := by
  unfold return232
  cases i using Fin.cases with
  | zero => rw [if_pos rfl]; rfl
  | succ j =>
    rw [if_neg (Fin.succ_ne_zero j),selectedV7232Side]
    exact DFunLike.congr_fun (h 0 j.succ) _

def line232 (i : Fin 3) := GenLoop.transAt 1 (loop232 (piece232 s h i.succ))
  (GenLoop.symmAt 1 (loop232 (return232 s h i)))

theorem selectedV7232Line (i : Fin 3) (t : I) (z : L → I) :
    travel232 s (selectedV7128Side i t) (z axis232) = GenLoop.toLoop 0 (line232 s h i) t z := by
  let u : Box232 := Cube.insertAt (0 : Fin 2) (t,z)
  have a : u 0 = t := by unfold u Cube.insertAt; rw [funSplitAt_symm_apply,dif_pos rfl]
  have b : u 1 = z axis232 := by
    unfold u Cube.insertAt
    rw [funSplitAt_symm_apply,dif_neg (by decide : (1:Fin 2) ≠ 0)]
    rfl
  change travel232 s (δ i ((J).symm t)) (z axis232) = line232 s h i u
  unfold line232 GenLoop.transAt
  rw [GenLoop.coe_copy,b]
  unfold travel232
  split
  · rw [selectedV7128Natural]
    change _ = face231 s i.succ (C₀ ((J).symm (Function.update u 1 _ 0)) (Function.update u 1 _ 1))
    rw [Function.update_self,Function.update_of_ne (by decide : (0:Fin 2) ≠ 1),a]
    rfl
  rw [selectedV7232Return s h]
  unfold GenLoop.symmAt
  rw [GenLoop.coe_copy]
  change _ = (return232 s h i).val (disk232 _)
  simp only [disk232,ContinuousMap.coe_mk,if_neg (by decide : (0:Fin 2) ≠ 1),
    Function.update_self,Function.update_of_ne (by decide : (0:Fin 2) ≠ 1),a]
  rfl

include h in
theorem selectedV7232Tetra :
    degree232 (piece232 s h 0) + degree232 (piece232 s h 2) =
    degree232 (piece232 s h 3) + degree232 (piece232 s h 1) := by
  obtain ⟨A,e⟩ := selectedV7232Film s h
  have k (i : Fin 3) (t : I) : A (selectedV7128Side i t) = GenLoop.toLoop 0 (line232 s h i) t :=
    GenLoop.ext _ _ (fun z => (e _ z).trans (selectedV7232Line s h i t z))
  have r := selectedV7232Triangle A _ _ _ (k 2) (k 0) (k 1)
  have m (i : Fin 3) : cls232 (line232 s h i) =
      degree232 (piece232 s h i.succ) - degree232 (return232 s h i) := selectedV7232Sub _ _
  rw [m,m,m,show return232 s h 1 = zeroRed231 o by rfl,
    show return232 s h 2 = zeroRed231 o by rfl,show return232 s h 0 = piece232 s h 0 by rfl,
    selectedV7232Zero,sub_zero,sub_zero] at r
  change degree232 (piece232 s h 2) = degree232 (piece232 s h 3) +
    (degree232 (piece232 s h 1) - degree232 (piece232 s h 0)) at r
  rw [r]
  abel

end Tetra

theorem selectedV7232Relations (o : X) : relations231 o degree232 :=
  ⟨selectedV7232Zero,fun s h => selectedV7232Tetra s h⟩

def inverse232 (o : X) [SimplyConnectedSpace X] : H231 X →+ Pi232 o :=
  descend231 o degree232 (selectedV7232Relations o)

theorem selectedV7232Read [SimplyConnectedSpace X] (s : Red231 o) :
    inverse232 o (sphere231 o s) = degree232 s :=
  selectedV7231Read o _ _ s


theorem selectedV7232Head (y : D n) (u : I) : (C₀ y u).val 0 = 1-u.val := by
  have a : (δ 0 y).val 0 = 0 := selectedV7228Zero 0 y
  change (1-u.val)*(V (0 : Fin (n+2)) : D (n+1)).val 0 + u.val*(δ 0 y).val 0 = _
  rw [a]
  simp [_root_.stdSimplex.vertex]

theorem selectedV7232Tail (y : D n) (u : I) (i : Fin (n+1)) :
    (C₀ y u).val i.succ = u.val*y.val i := by
  have a : (δ 0 y).val i.succ = y.val i := by
    have b := selectedV7228Read 0 y i
    rw [Fin.zero_succAbove] at b
    exact b
  change (1-u.val)*(V (0 : Fin (n+2)) : D (n+1)).val i.succ + u.val*(δ 0 y).val i.succ = _
  rw [a]
  simp [_root_.stdSimplex.vertex,Pi.single_eq_of_ne (Fin.succ_ne_zero i)]

theorem selectedV7232Fibres (y z : D n) (t u : I) (h : C₀ y t = C₀ z u) :
    t = u ∧ (t = 0 ∨ y = z) := by
  have a := congrArg (fun p : D (n+1) => p.val 0) h
  dsimp only at a
  rw [selectedV7232Head,selectedV7232Head] at a
  have e : t = u := Subtype.ext (by linarith)
  subst u
  refine ⟨rfl,or_iff_not_imp_left.mpr fun b => ?_⟩
  apply Subtype.ext
  funext i
  apply mul_left_cancel₀ (show t.val ≠ 0 from fun k => b (Subtype.ext k))
  rw [← selectedV7232Tail,← selectedV7232Tail,h]

theorem selectedV7232Onto (p : D (n+1)) : ∃ y : D n, ∃ u, C₀ y u = p := by
  let r := ∑ i : Fin (n+1), p.val i.succ
  have a : p.val 0 + r = 1 := (Fin.sum_univ_succ p.val).symm.trans p.property.2
  have b : 0 ≤ r := Finset.sum_nonneg fun i _ => p.property.1 _
  let u : I := ⟨r,b,by linarith [p.property.1 0]⟩
  suffices e : ∃ y : D n, ∀ i, u.val*y.val i = p.val i.succ by
    obtain ⟨y,h⟩ := e
    refine ⟨y,u,Subtype.ext ?_⟩
    funext i
    cases i using Fin.cases with
    | zero => rw [selectedV7232Head]; change 1-r = _; linarith
    | succ j => rw [selectedV7232Tail,h]
  by_cases c : r = 0
  · refine ⟨V 0,fun i => ?_⟩
    have d : p.val i.succ ≤ r := Finset.single_le_sum
      (f := fun k : Fin (n+1) => p.val k.succ) (fun k _ => p.property.1 _) (Finset.mem_univ i)
    rw [show u.val = 0 from c,zero_mul]
    exact le_antisymm (p.property.1 _) (d.trans c.le)
  let y : D n := ⟨fun i => p.val i.succ / r,fun i => div_nonneg (p.property.1 _) b,by
    rw [← Finset.sum_div]; exact div_self c⟩
  exact ⟨y,fun i => mul_div_cancel₀ _ c⟩

def pair232 (y : D 1) (t : I) : Box232 := ![J y,t]

theorem selectedV7232Disk (y : D 1) (t : I) : disk232 (pair232 y t) = C₀ y t := by
  change C₀ ((J).symm (J y)) t = _
  rw [Homeomorph.symm_apply_apply]

theorem selectedV7232DiskOnto : Function.Surjective disk232 := by
  intro p
  obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
  exact ⟨_,selectedV7232Disk y t⟩

theorem selectedV7232Edge (i : Fin 3) (p : D 1) :
    ∃ z ∈ Cube.boundary (Fin 2), disk232 z = δ i p := by
  cases i using Fin.cases with
  | zero => exact ⟨pair232 p 1,⟨1,Or.inr rfl⟩,(selectedV7232Disk p 1).trans (selectedV7128Ends p).2⟩
  | succ j =>
    obtain ⟨y,t,rfl⟩ := selectedV7232Onto p
    have a : y = V 0 := Subsingleton.elim _ _
    subst y
    refine ⟨pair232 (δ j (V 0)) t,⟨0,?_⟩,(selectedV7232Disk _ t).trans (selectedV7128Natural _ _ _)⟩
    change J (δ j (V 0)) = 0 ∨ J (δ j (V 0)) = 1
    rw [selectedV7128Vertex]
    fin_cases j
    · exact Or.inr stdSimplexHomeomorphUnitInterval_one
    exact Or.inl stdSimplexHomeomorphUnitInterval_zero

theorem selectedV7232Family {T : Type} [TopologicalSpace T] [CompactSpace T] [T2Space T]
    (g : C(T × Box232,X)) (h : ∀ t z, z ∈ Cube.boundary (Fin 2) → g (t,z) = o) :
    ∃ F : C(T × D 2,X), (∀ t z, F (t,disk232 z) = g (t,z)) ∧
      ∀ t (i : Fin 3) p, F (t,δ i p) = o := by
  let f : C(T × Box232,T × D 2) :=
    ⟨fun a => (a.1,disk232 a.2),continuous_fst.prodMk (disk232.continuous.comp continuous_snd)⟩
  have a : Function.Surjective f := by
    rintro ⟨t,p⟩
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto p
    exact ⟨(t,z),rfl⟩
  obtain ⟨F,e⟩ := selectedV7231Descend f a g (by
    rintro ⟨t,z⟩ ⟨u,w⟩ k
    have b : t = u := congrArg Prod.fst k
    subst u
    obtain ⟨c,d⟩ := selectedV7232Fibres ((J).symm (z 0)) ((J).symm (w 0)) (z 1) (w 1)
      (congrArg Prod.snd k)
    rcases d with d|d
    · exact (h t z ⟨1,Or.inl d⟩).trans (h t w ⟨1,Or.inl (c.symm.trans d)⟩).symm
    have l : z = w := by
      funext i
      fin_cases i
      · exact (J).symm.injective d
      exact c
    rw [l])
  refine ⟨F,fun t z => e (t,z),?_⟩
  intro t i p
  obtain ⟨z,b,r⟩ := selectedV7232Edge i p
  rw [← r]
  exact (e (t,z)).trans (h _ _ b)

theorem selectedV7232Represent (p : GenLoop (Fin 2) X o) :
    ∃ s : Red231 o, loop232 s = p := by
  obtain ⟨F,e,h⟩ := selectedV7232Family (o := o)
    (show C(I × Box232,X) from ⟨fun z => p z.2,p.val.continuous.comp continuous_snd⟩)
    (fun _ => p.boundary)
  exact ⟨⟨⟨fun y => F (0,y),F.continuous.comp (continuous_const.prodMk continuous_id)⟩,
    fun i => ContinuousMap.ext (h 0 i)⟩,GenLoop.ext _ _ (fun z => e 0 z)⟩


theorem selectedV7232Equal (s t : Red231 o) (a : degree232 s = degree232 t) :
    sphere231 o s = sphere231 o t := by
  have b : GenLoop.Homotopic (loop232 s) (loop232 t) :=
    Quotient.exact (show (⟦loop232 s⟧ : HomotopyGroup.Pi 2 X o) = ⟦loop232 t⟧ from
      congrArg Additive.toMul a)
  obtain ⟨H⟩ := b
  obtain ⟨F,e,h⟩ := selectedV7232Family (o := o) H.toContinuousMap (fun u z hz =>
    (H.eq_fst (u,z) hz).trans ((loop232 s).boundary z hz))
  obtain ⟨l,r⟩ := selectedV7231Ends F s.val t.val (by
    intro p
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto p
    exact (e 0 z).trans (H.apply_zero z)) (by
    intro p
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto p
    exact (e 1 z).trans (H.apply_one z))
  have w (i : Fin 3) : panel231 (wall231 F i) = 0 := by
    unfold panel231
    apply sub_eq_zero.mpr
    apply congrArg basis231
    apply ContinuousMap.ext
    intro y
    exact (h _ i _).trans (h _ i _).symm
  unfold sphere231
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨-prism231 F,?_⟩
  change dThree231 X (-prism231 F) = (cell231 o s).val - (cell231 o t).val
  rw [map_neg,selectedV7231Prism,l,r,w,w,w]
  dsimp only [cell231]
  abel

theorem selectedV7232OntoDegree (o : X) : Function.Surjective (degree232 (o := o)) := by
  intro u
  obtain ⟨p,h⟩ := Quotient.exists_rep u.toMul
  obtain ⟨s,rfl⟩ := selectedV7232Represent p
  exact ⟨s,congrArg Additive.ofMul h⟩

def forward232 (o : X) (u : Pi232 o) : H231 X :=
  sphere231 o ((selectedV7232OntoDegree o u).choose)

theorem selectedV7232Forward (s : Red231 o) :
    forward232 o (degree232 s) = sphere231 o s :=
  selectedV7232Equal _ _ (selectedV7232OntoDegree o _).choose_spec

theorem selectedV7232Left [SimplyConnectedSpace X] (u : Pi232 o) :
    inverse232 o (forward232 o u) = u := by
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree o u
  rw [selectedV7232Forward,selectedV7232Read]

#print axioms selectedV7232Ray
#print axioms selectedV7232Cone
#print axioms selectedV7232Side
#print axioms selectedV7232Tip
#print axioms selectedV7232Boundary
#print axioms selectedV7232Zero
#print axioms selectedV7232Sub
#print axioms selectedV7232Triangle
#print axioms selectedV7232Clip
#print axioms selectedV7232Ends
#print axioms selectedV7232Travel
#print axioms selectedV7232Based
#print axioms selectedV7232Film
#print axioms selectedV7232Return
#print axioms selectedV7232Line
#print axioms selectedV7232Tetra
#print axioms selectedV7232Relations
#print axioms selectedV7232Read
#print axioms selectedV7232Head
#print axioms selectedV7232Tail
#print axioms selectedV7232Fibres
#print axioms selectedV7232Onto
#print axioms selectedV7232Disk
#print axioms selectedV7232DiskOnto
#print axioms selectedV7232Edge
#print axioms selectedV7232Family
#print axioms selectedV7232Represent
#print axioms selectedV7232Equal
#print axioms selectedV7232OntoDegree
#print axioms selectedV7232Forward
#print axioms selectedV7232Left
end
end KUOS.Architecture.QiC60KanV7232
