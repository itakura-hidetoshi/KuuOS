import KUOS.Architecture.QiC60KanV7_238

/-! Higher Hurewicz via based loop descent and signed prisms.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7239
open KUOS.Architecture.QiC60KanV7238
open KUOS.Architecture.QiC60KanV7237
open KUOS.Architecture.QiC60KanV7236
open KUOS.Architecture.QiC60KanV7235
open KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233
open KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231
open KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7206
open KUOS.Architecture.QiC60KanV7131
open KUOS.Architecture.QiC60KanV7128
open KUOS.Architecture.QiC60SharedEdgeV7120
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 2400000
noncomputable section
variable {X : TopCat.{0}} {o : X}
local notation "X₀" => SSet.toTop.obj selectedV7120Nerve
local notation "o₀" => selectedV7128Base


open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7212
open KUOS.Architecture.QiC60KanV7210 KUOS.Architecture.QiC60KanV7209
local notation "D" => (fun n : ℕ => _root_.stdSimplex ℝ (Fin (n+1)))
local notation "V" => _root_.stdSimplex.vertex
local notation "Cone" => selectedV7128Cone
local notation "Face" => selectedV7128Face
open Homeomorph KUOS.Architecture.QiC60KanV7223
open KUOS.Architecture.QiC60KanV7207 KUOS.Architecture.QiC60KanV7208
variable {n : ℕ}

def unc239 (p : GenLoop (Fin (n+2)) (Loop235 o) (pt235 o)) : GenLoop (Fin (n+3)) X o :=
  ⟨⟨fun z => p (tailBox237 z) (fun _ => z 0),
    continuous_eval.comp ((continuous_subtype_val.comp (p.val.continuous.comp
      (continuous_pi fun i => continuous_apply i.succ))).prodMk (continuous_pi fun _ => continuous_apply 0))⟩,by
    rintro z ⟨i,h⟩
    change p (tailBox237 z) (fun _ => z 0) = o
    cases i using Fin.cases with
    | zero => exact (p (tailBox237 z)).property _ ⟨0,h⟩
    | succ i => exact congrArg (fun v : Loop235 o => v (fun _ => z 0)) (p.property _ ⟨i,h⟩)⟩

theorem selectedV7239H (p q : GenLoop (Fin (n+2)) (Loop235 o) (pt235 o))
    (h : GenLoop.Homotopic p q) : GenLoop.Homotopic (unc239 p) (unc239 q) := by
  obtain ⟨H⟩ := h
  refine ⟨{ toFun := fun z => H (z.1,tailBox237 z.2) (fun _ => z.2 0)
            continuous_toFun := ?_
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · have v : Continuous (fun z : I × Box237 (n+3) => (fun _ : Fin 1 => z.2 0)) := by fun_prop
    exact continuous_eval.comp ((continuous_subtype_val.comp (H.continuous.comp
      (continuous_fst.prodMk ((continuous_pi fun i => continuous_apply i.succ).comp continuous_snd)))).prodMk
      v)
  · intro z
    rw [H.apply_zero]
    rfl
  · intro z
    rw [H.apply_one]
    rfl
  rintro t z ⟨i,hi⟩
  change H (t,tailBox237 z) (fun _ => z 0) = p (tailBox237 z) (fun _ => z 0)
  cases i using Fin.cases with
  | zero => exact ((H (t,tailBox237 z)).property _ ⟨0,hi⟩).trans ((p (tailBox237 z)).property _ ⟨0,hi⟩).symm
  | succ i => rw [H.eq_fst t (show tailBox237 z ∈ Cube.boundary (Fin (n+2)) from ⟨i,hi⟩)]; rfl

theorem selectedV7239Join (p q : GenLoop (Fin (n+2)) (Loop235 o) (pt235 o)) :
    unc239 (GenLoop.transAt 0 p q) = GenLoop.transAt (Fin.succ (0 : Fin (n+2))) (unc239 p) (unc239 q) := by
  apply GenLoop.ext
  intro z
  let i := (0 : Fin (n+2)).succ
  have k (u : I) : tailBox237 (Function.update z i u) = Function.update (tailBox237 z) 0 u := by
    funext j
    by_cases e : j = 0
    · subst j; simp [tailBox237,i]
    rw [Function.update_of_ne e]
    exact Function.update_of_ne (show j.succ ≠ i from fun h => e (Fin.succ_injective _ h)) _ _
  change GenLoop.transAt 0 p q (tailBox237 z) (fun _ => z 0) = _
  unfold GenLoop.transAt
  simp only [GenLoop.coe_copy,show tailBox237 z 0 = z i from rfl]
  split
  · change _ = unc239 p (Function.update z i _)
    change _ = p (tailBox237 (Function.update z i _)) (fun _ => Function.update z i _ 0)
    rw [k,Function.update_of_ne (Ne.symm (Fin.succ_ne_zero _))]
  change _ = unc239 q (Function.update z i _)
  change _ = q (tailBox237 (Function.update z i _)) (fun _ => Function.update z i _ 0)
  rw [k,Function.update_of_ne (Ne.symm (Fin.succ_ne_zero _))]

def flat239 (o : X) (n : ℕ) : Group238 (pt235 o) n →+ Group238 o (n+1) where
  toFun v := Additive.ofMul (Quotient.map unc239 selectedV7239H v.toMul)
  map_zero' := rfl
  map_add' u v := by
    obtain ⟨s,rfl⟩ := selectedV7238Onto (pt235 o) n u
    obtain ⟨t,rfl⟩ := selectedV7238Onto (pt235 o) n v
    let p := loopN237 s
    let q := loopN237 t
    have k : deg238 s + deg238 t = Additive.ofMul (⟦GenLoop.transAt 0 q p⟧ : HomotopyGroup.Pi (n+2) (Loop235 o) (pt235 o)) := by
      apply Additive.toMul.injective
      exact HomotopyGroup.mul_spec
    rw [k]
    apply Additive.toMul.injective
    change (⟦unc239 (GenLoop.transAt 0 q p)⟧ : HomotopyGroup.Pi (n+3) X o) = _
    rw [selectedV7239Join]
    exact (HomotopyGroup.mul_spec (i := (0 : Fin (n+2)).succ) (p := unc239 p) (q := unc239 q)).symm

def travel239 (s : Sim231 X (n+4)) (y : D (n+3)) (t : I) : X :=
  if t.val ≤ 1/2 then s (Cone y (clip232 (2*t.val)))
  else face231 s 0 (ray232 y (σ (clip232 (2*t.val-1))))

theorem selectedV7239Travel (s : Sim231 X (n+4)) :
    Continuous (fun z : D (n+3) × I => travel239 s z.1 z.2) := by
  unfold travel239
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

section Higher
variable (s : Sim231 X (n+4)) (h : ∀ i, ∀ j, face231 (face231 s i) j = ContinuousMap.const _ o)
def piece239 (i : Fin (n+5)) : reduced236 o (n+2) := ⟨face231 s i,h i⟩

include h in
theorem selectedV7239Based (y : D (n+3)) :
    travel239 s y 0 = o ∧ travel239 s y 1 = o := by
  have a : s (V 0) = o := by
    have b : s (Face 1 (V 0)) = o := selectedV7238Tip (piece239 s h 1)
    rw [selectedV7128Vertex] at b
    exact b
  constructor
  · unfold travel239
    rw [if_pos (by norm_num),show (0:I).val = 0 by rfl,mul_zero,selectedV7232Ends.1,
      (selectedV7128Ends _).1,a]
  unfold travel239
  rw [if_neg (by norm_num),show (1:I).val = 1 by rfl,show (2:ℝ)*1-1 = 1 by norm_num,
    selectedV7232Ends.2,unitInterval.symm_one]
  have b : ray232 y 0 = V 0 := by apply Subtype.ext; simp [ray232]
  rw [b]
  exact selectedV7238Tip (piece239 s h 0)

def back239 (i : Fin (n+4)) : reduced236 o (n+2) := if i = 0 then piece239 s h 0 else point238 o (n+2)

theorem selectedV7239Back (i : Fin (n+4)) (y : D (n+2)) (t : I) :
    face231 s 0 (ray232 (Face i y) t) = (back239 s h i).val (Cone y t) := by
  unfold back239
  cases i using Fin.cases with
  | zero => rw [if_pos rfl]; rfl
  | succ j =>
    rw [if_neg (Fin.succ_ne_zero j),selectedV7232Side]
    exact DFunLike.congr_fun (h 0 j.succ) _

def trace239 : Sim231 (Loop235 o) (n+3) := by
  let g : C(D (n+3) × (Fin 1 → I),X) := ⟨fun z => travel239 s z.1 (z.2 0),
    (selectedV7239Travel s).comp (continuous_fst.prodMk ((continuous_apply 0).comp continuous_snd))⟩
  have a (y : D (n+3)) : g.curry y ∈ GenLoop (Fin 1) X o := by
    rintro t ⟨i,k⟩
    rw [Subsingleton.elim i 0] at k
    change travel239 s y (t 0) = _
    rcases k with k|k
    · rw [k]; exact (selectedV7239Based s h y).1
    rw [k]; exact (selectedV7239Based s h y).2
  exact ⟨fun y => ⟨_,a y⟩,Continuous.subtype_mk g.curry.continuous a⟩

theorem selectedV7239Rim (i : Fin (n+4)) : ∀ j, face231 (face231 (trace239 s h) i) j = ContinuousMap.const _ (pt235 o) := by
  intro j
  apply ContinuousMap.ext
  intro y
  apply GenLoop.ext
  intro t
  change travel239 s (Face i (Face j y)) (t 0) = o
  unfold travel239
  split
  · rw [selectedV7128Natural,selectedV7128Natural]
    exact DFunLike.congr_fun (h i.succ j.succ) _
  rw [selectedV7239Back s h,selectedV7128Natural]
  exact DFunLike.congr_fun ((back239 s h i).property j.succ) _

def line239 (i : Fin (n+4)) : reduced236 (pt235 o) (n+1) :=
  ⟨face231 (trace239 s h) i,selectedV7239Rim s h i⟩

theorem selectedV7239Line (i : Fin (n+4)) :
    unc239 (loopN237 (line239 s h i)) =
      GenLoop.transAt 0 (loopN237 (piece239 s h i.succ)) (GenLoop.symmAt 0 (loopN237 (back239 s h i))) := by
  apply GenLoop.ext
  intro z
  change travel239 s (Face i (ball237 (n+2) (tailBox237 z))) (z 0) = _
  have k (u : I) : tailBox237 (Function.update z 0 u) = tailBox237 z := by
    funext j; exact Function.update_of_ne (Fin.succ_ne_zero j) _ _
  have read (a : reduced236 o (n+2)) (w : Box237 (n+3)) :
      loopN237 a w = a.val (Cone (ball237 (n+2) (tailBox237 w)) (w 0)) := rfl
  unfold GenLoop.transAt
  rw [GenLoop.coe_copy]
  unfold travel239
  split
  · rw [selectedV7128Natural,read,k,Function.update_self]
    rfl
  rw [selectedV7239Back s h]
  unfold GenLoop.symmAt
  rw [GenLoop.coe_copy,read]
  simp only [Function.update_self]
  rfl

theorem selectedV7239Sub (i : Fin (n+4)) :
    flat239 o n (deg238 (line239 s h i)) =
      deg238 (piece239 s h i.succ) - deg238 (back239 s h i) := by
  change Additive.ofMul (⟦unc239 (loopN237 (line239 s h i))⟧ : HomotopyGroup.Pi (n+3) X o) = _
  rw [selectedV7239Line,sub_eq_add_neg,add_comm (deg238 (piece239 s h i.succ))]
  let p := loopN237 (piece239 s h i.succ)
  let q := loopN237 (back239 s h i)
  apply Additive.toMul.injective
  change (⟦GenLoop.transAt 0 p (GenLoop.symmAt 0 q)⟧ : HomotopyGroup.Pi (n+3) X o) =
    (⟦q⟧ : HomotopyGroup.Pi (n+3) X o)⁻¹ * ⟦p⟧
  have a : (⟦q⟧ : HomotopyGroup.Pi (n+3) X o)⁻¹ = ⟦GenLoop.symmAt 0 q⟧ := HomotopyGroup.inv_spec
  rw [a]
  exact (HomotopyGroup.mul_spec (i := (0:Fin (n+3))) (p := GenLoop.symmAt 0 q) (q := p)).symm
end Higher

local notation "L₉" => {i : Fin 2 // i ≠ 1}
local notation "J" => stdSimplexHomeomorphUnitInterval
theorem selectedV7239Diff (p q : GenLoop (Fin 2) X o) :
    cls232 (GenLoop.transAt 0 p (GenLoop.symmAt 0 q)) = cls232 p - cls232 q := by
  rw [sub_eq_add_neg,add_comm]
  apply Additive.toMul.injective
  change raw232 (GenLoop.transAt 0 p (GenLoop.symmAt 0 q)) = (raw232 q)⁻¹ * raw232 p
  have a : (raw232 q)⁻¹ = raw232 (GenLoop.symmAt 0 q) := HomotopyGroup.inv_spec
  rw [a]
  exact (HomotopyGroup.mul_spec (i := (0 : Fin 2)) (p := GenLoop.symmAt 0 q) (q := p)).symm

theorem selectedV7239Triangle (A : C(D 2, GenLoop L₉ X o)) (p q r : GenLoop (Fin 2) X o)
    (a : ∀ t, A (selectedV7128Side 2 t) = GenLoop.toLoop 1 p t)
    (b : ∀ t, A (selectedV7128Side 0 t) = GenLoop.toLoop 1 q t)
    (c : ∀ t, A (selectedV7128Side 1 t) = GenLoop.toLoop 1 r t) :
    cls232 r = cls232 p + cls232 q := by
  have e := selectedV7128Triangle A _ _ _ a b c
  unfold selectedV7128Class at e
  rw [← mul_inv_rev,inv_inj] at e
  rw [add_comm]
  apply Additive.toMul.injective
  change raw232 r = raw232 q * raw232 p
  have d : raw232 q * raw232 p = raw232 (GenLoop.transAt 1 p q) :=
    HomotopyGroup.mul_spec
  rw [d,← GenLoop.fromLoop_trans_toLoop]
  apply (homotopyGroupEquivFundamentalGroup (1 : Fin 2)).injective
  change FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk (GenLoop.toLoop 1 r)) =
    FundamentalGroup.fromPath (Path.Homotopic.Quotient.mk
      (GenLoop.toLoop 1 (GenLoop.fromLoop 1 ((GenLoop.toLoop 1 p).trans (GenLoop.toLoop 1 q)))))
  rw [show GenLoop.toLoop 1 (GenLoop.fromLoop 1 ((GenLoop.toLoop 1 p).trans (GenLoop.toLoop 1 q))) =
    (GenLoop.toLoop 1 p).trans (GenLoop.toLoop 1 q) from (GenLoop.loopHomeo 1).apply_symm_apply _]
  exact e



theorem selectedV7239Segment (t : I) : Cone (V (0 : Fin 1)) t = (J).symm t := by
  apply (J).injective
  rw [Homeomorph.apply_symm_apply]
  apply Subtype.ext
  change (Cone (V (0 : Fin 1)) t).val (0 : Fin 1).succ = t.val
  rw [selectedV7232Tail]
  simp

section Base
variable (s : Sim231 X 3) (h : ∀ i, reduced231 o (face231 s i))
def axis239 : L₉ := ⟨0,by decide⟩

include h in
theorem selectedV7239Film :
    ∃ A : C(D 2,GenLoop L₉ X o), ∀ y t, A y t = travel232 s y (t axis239) := by
  let B : C(D 2 × (L₉ → I),X) := ⟨fun z => travel232 s z.1 (z.2 axis239),
    (selectedV7232Travel s).comp (continuous_fst.prodMk ((continuous_apply axis239).comp continuous_snd))⟩
  have a (y : D 2) : B.curry y ∈ GenLoop L₉ X o := by
    rintro t ⟨j,hj⟩
    have e : j = axis239 := by
      apply Subtype.ext
      change j.val = 0
      have k := j.property
      omega
    subst j
    change travel232 s y (t axis239) = o
    rcases hj with k|k
    · rw [k]; exact (selectedV7232Based s h y).1
    rw [k]; exact (selectedV7232Based s h y).2
  exact ⟨⟨fun y => ⟨_,a y⟩,Continuous.subtype_mk B.curry.continuous a⟩,fun _ _ => rfl⟩

def edge239 (i : Fin 3) := GenLoop.transAt 0 (loopN237 (piece232 s h i.succ))
  (GenLoop.symmAt 0 (loopN237 (return232 s h i)))

theorem selectedV7239Edge (i : Fin 3) (t : I) (z : L₉ → I) :
    travel232 s (selectedV7128Side i t) (z axis239) = GenLoop.toLoop 1 (edge239 s h i) t z := by
  let u : Box232 := Cube.insertAt (1 : Fin 2) (t,z)
  have a : u 1 = t := by unfold u Cube.insertAt; rw [funSplitAt_symm_apply,dif_pos rfl]
  have b : u 0 = z axis239 := by
    unfold u Cube.insertAt
    rw [funSplitAt_symm_apply,dif_neg (by decide : (0:Fin 2) ≠ 1)]
    rfl
  have read (p : Red231 o) (w : Box232) : loopN237 p w = p.val (Cone ((J).symm (w 1)) (w 0)) := by
    change p.val (Cone (Cone (V (0 : Fin 1)) (w 1)) (w 0)) = _
    rw [selectedV7239Segment]
  change travel232 s (Face i ((J).symm t)) (z axis239) = edge239 s h i u
  unfold edge239 GenLoop.transAt
  rw [GenLoop.coe_copy,b]
  unfold travel232
  split
  · rw [selectedV7128Natural,read,Function.update_self,Function.update_of_ne (by decide : (1:Fin 2) ≠ 0),a]
    rfl
  rw [selectedV7232Return s h]
  unfold GenLoop.symmAt
  rw [GenLoop.coe_copy,read]
  simp only [Function.update_self,Function.update_of_ne (by decide : (1:Fin 2) ≠ 0),a]
  rfl

theorem selectedV7239Base :
    deg238 (piece232 s h 0) + deg238 (piece232 s h 2) =
    deg238 (piece232 s h 3) + deg238 (piece232 s h 1) := by
  obtain ⟨A,e⟩ := selectedV7239Film s h
  have k (i : Fin 3) (t : I) : A (selectedV7128Side i t) = GenLoop.toLoop 1 (edge239 s h i) t :=
    GenLoop.ext _ _ (fun z => (e _ z).trans (selectedV7239Edge s h i t z))
  have r := selectedV7239Triangle A _ _ _ (k 2) (k 0) (k 1)
  have m (i : Fin 3) : cls232 (edge239 s h i) =
      deg238 (piece232 s h i.succ) - deg238 (return232 s h i) := selectedV7239Diff _ _
  rw [m,m,m,show return232 s h 1 = point238 o 1 by rfl,
    show return232 s h 2 = point238 o 1 by rfl,show return232 s h 0 = piece232 s h 0 by rfl,
    selectedV7238Zero,sub_zero,sub_zero] at r
  change deg238 (piece232 s h 2) = deg238 (piece232 s h 3) +
    (deg238 (piece232 s h 1) - deg238 (piece232 s h 0)) at r
  rw [r]
  abel
end Base

theorem selectedV7239Alt (o : X) (n : ℕ) : Alt238 o n := by
  induction n generalizing X with
  | zero =>
    intro s f e
    have h (i) : reduced231 o (face231 s i) := by rw [← e]; exact (f i).property
    have a (i) : piece232 s h i = f i := Subtype.ext (e i).symm
    have b := selectedV7239Base s h
    simp only [a] at b
    rw [Fin.sum_univ_four]
    norm_num
    rw [show deg238 (f 0) = deg238 (f 3) + deg238 (f 1) - deg238 (f 2) from eq_sub_of_add_eq b]
    abel
  | succ n ih =>
    intro s f e
    have h (i) : ∀ j, face231 (face231 s i) j = ContinuousMap.const _ o := by rw [← e]; exact (f i).property
    have k (i) : piece239 s h i = f i := Subtype.ext (e i).symm
    have b := congrArg (flat239 o n) (ih (pt235 o) (trace239 s h) (line239 s h) (fun _ => rfl))
    simp only [map_sum,map_zsmul,selectedV7239Sub,map_zero,k,smul_sub,Finset.sum_sub_distrib] at b
    have c : (∑ i : Fin (n+4), (-1:ℤ)^i.val • deg238 (back239 s h i)) = deg238 (f 0) := by
      rw [Fin.sum_univ_succ]
      simp [back239,k,selectedV7238Zero]
    rw [c] at b
    rw [Fin.sum_univ_succ]
    simp only [Fin.val_zero,pow_zero,one_smul,Fin.val_succ,pow_succ,mul_neg_one,neg_smul,Finset.sum_neg_distrib]
    rw [sub_eq_zero.mp b,add_neg_cancel]

section Prisms
local notation "δ₀" => SimplexCategory.δ
local notation "M₀" => _root_.stdSimplex.map
def drop239 (i : Fin (n+1)) : Fin (n+2) →o Fin (n+1) where
  toFun j := ⟨if j.val ≤ i.val then j.val else j.val-1,by split <;> omega⟩
  monotone' := by intro a b h; change (if a.val ≤ i.val then a.val else a.val-1) ≤ (if b.val ≤ i.val then b.val else b.val-1) ; split_ifs <;> omega

def cut239 {m : ℕ} (r : ℕ) : Fin m →o Fin 2 where
  toFun j := if j.val < r then 0 else 1
  monotone' := by intro a b h; split_ifs <;> omega

def tile239 (H : C(Cylinder231 n,X)) (i : Fin (n+1)) :=
  graph231 H (drop239 i) (cut239 (i.val+1))

def slab239 (H : C(Cylinder231 n,X)) (i : Fin (n+2)) :=
  graph231 H (OrderHom.id _) (cut239 i.val)

def wall239 (H : C(Cylinder231 (n+1),X)) (i : Fin (n+2)) : C(Cylinder231 n,X) :=
  ⟨fun z => H (z.1,face228 i z.2),H.continuous.comp
    (continuous_fst.prodMk ((face228 i).continuous.comp continuous_snd))⟩

theorem selectedV7239Graph (H : C(Cylinder231 n,X)) (i : Fin (n+1)) (j : Fin (n+2)) :
    face231 (tile239 H i) j = graph231 H ((drop239 i).comp (δ₀ j).toOrderHom)
      ((cut239 (i.val+1)).comp (δ₀ j).toOrderHom) := by
  apply ContinuousMap.ext
  intro z
  change H (J (M₀ (cut239 (i.val+1) : Fin (n+2) →o Fin 2) (M₀ (δ₀ j).toOrderHom z)),
    M₀ (drop239 i) (M₀ (δ₀ j).toOrderHom z)) = _
  rw [_root_.stdSimplex.map_comp_apply,_root_.stdSimplex.map_comp_apply]
  rfl

theorem selectedV7239Skip {m : ℕ} (i : Fin (m+1)) (j : Fin m) :
    (i.succAbove j).val = if j.val < i.val then j.val else j.val+1 := by
  simp only [Fin.succAbove,Fin.lt_def,Fin.val_castSucc]
  split <;> rfl

theorem selectedV7239Middle (H : C(Cylinder231 n,X)) (i : Fin (n+1)) :
    face231 (tile239 H i) i.castSucc = slab239 H i.castSucc ∧
    face231 (tile239 H i) i.succ = slab239 H i.succ := by
  constructor <;> rw [selectedV7239Graph] <;> unfold slab239 <;> congr 1
  · ext j
    change (if (i.castSucc.succAbove j).val ≤ i.val then (i.castSucc.succAbove j).val else
      (i.castSucc.succAbove j).val-1) = j.val
    rw [selectedV7239Skip]; split_ifs <;> omega
  · apply OrderHom.ext; intro j
    change (if (i.castSucc.succAbove j).val < i.val+1 then (0:Fin 2) else 1) =
      if j.val < i.castSucc.val then 0 else 1
    rw [selectedV7239Skip]; split_ifs <;> omega
  · ext j
    change (if (i.succ.succAbove j).val ≤ i.val then (i.succ.succAbove j).val else
      (i.succ.succAbove j).val-1) = j.val
    rw [selectedV7239Skip]; split_ifs <;> omega
  · apply OrderHom.ext; intro j
    change (if (i.succ.succAbove j).val < i.val+1 then (0:Fin 2) else 1) =
      if j.val < i.succ.val then 0 else 1
    rw [selectedV7239Skip]; split_ifs <;> omega

theorem selectedV7239Side (H : C(Cylinder231 (n+1),X)) (k : Fin (n+2)) (l : Fin (n+1)) :
    face231 (tile239 H (k.succAbove l)) ((k.succAbove l).castSucc.succAbove k) =
      tile239 (wall239 H k) l := by
  let i := k.succAbove l
  let j := i.castSucc.succAbove k
  have a : (drop239 i).comp (δ₀ j).toOrderHom = (δ₀ k).toOrderHom.comp (drop239 l) := by
    apply OrderHom.ext; intro x; apply Fin.ext
    change (if (j.succAbove x).val ≤ i.val then (j.succAbove x).val else (j.succAbove x).val-1) =
      (k.succAbove (drop239 l x)).val
    have d : (drop239 l x).val = if x.val ≤ l.val then x.val else x.val-1 := rfl
    simp only [j,i,selectedV7239Skip,d,Fin.val_castSucc]
    split_ifs <;> omega
  have b : (cut239 (i.val+1)).comp (δ₀ j).toOrderHom = cut239 (l.val+1) := by
    apply OrderHom.ext; intro x
    change (if (j.succAbove x).val < i.val+1 then (0:Fin 2) else 1) = if x.val < l.val+1 then 0 else 1
    simp only [j,i,selectedV7239Skip,Fin.val_castSucc]
    split_ifs <;> omega
  rw [selectedV7239Graph,a,b]
  apply ContinuousMap.ext; intro z
  change _ = H (J (M₀ (cut239 (l.val+1) : Fin (n+2) →o Fin 2) z),M₀ (δ₀ k).toOrderHom (M₀ (drop239 l) z))
  rw [_root_.stdSimplex.map_comp_apply]
  rfl

def prism239 (H : C(Cylinder231 n,X)) : Ch231 X (n+1) :=
  ∑ i : Fin (n+1), (-1:ℤ)^i.val • basis231 (tile239 H i)

def term239 (H : C(Cylinder231 n,X)) (i : Fin (n+1)) (j : Fin (n+2)) :=
  (-1:ℤ)^(i.val+j.val) • basis231 (face231 (tile239 H i) j)

theorem selectedV7239Row (H : C(Cylinder231 (n+1),X)) (i : Fin (n+2)) :
    ∑ j, term239 H i j =
      (basis231 (slab239 H i.castSucc) - basis231 (slab239 H i.succ)) +
      ∑ k : Fin (n+2), if k = i then 0 else term239 H i (i.castSucc.succAbove k) := by
  rw [Fin.sum_univ_succAbove _ i.castSucc,Fin.sum_univ_succAbove _ i,
      Fin.sum_univ_succAbove (fun k => if k = i then 0 else term239 H i (i.castSucc.succAbove k)) i]
  have e : i.castSucc.succAbove i = i.succ := by
    apply Fin.ext; rw [selectedV7239Skip]; split <;> omega
  have p : (-1:ℤ)^(i.val+i.val) = 1 := by rw [← two_mul,pow_mul]; norm_num
  simp only [e,if_pos rfl,if_neg (Fin.succAbove_ne _ _),zero_add]
  rw [← add_assoc]
  congr 1
  simp only [term239,(selectedV7239Middle H i).1,(selectedV7239Middle H i).2,
    Fin.val_castSucc,Fin.val_succ,← Nat.add_assoc,p,pow_succ,one_mul,one_smul,neg_smul,sub_eq_add_neg]

theorem selectedV7239Column (H : C(Cylinder231 (n+1),X)) (k : Fin (n+2)) :
    (∑ i : Fin (n+2), if k = i then 0 else term239 H i (i.castSucc.succAbove k)) =
      - ((-1:ℤ)^k.val • prism239 (wall239 H k)) := by
  rw [Fin.sum_univ_succAbove _ k,if_pos rfl,zero_add,prism239,Finset.smul_sum,← Finset.sum_neg_distrib]
  apply Finset.sum_congr rfl
  intro l _
  rw [if_neg (Ne.symm (Fin.succAbove_ne k l)),term239,selectedV7239Side]
  have e : (k.succAbove l).val + ((k.succAbove l).castSucc.succAbove k).val = k.val+l.val+1 := by
    simp only [selectedV7239Skip,Fin.val_castSucc]; split_ifs <;> omega
  rw [e,pow_succ,pow_add,mul_neg_one,neg_smul,mul_smul]

theorem selectedV7239Tel {G : Type} [AddCommGroup G] (f : Fin (n+2) → G) :
    ∑ i : Fin (n+1), (f i.castSucc - f i.succ) = f 0 - f (Fin.last _) := by
  have h := (Fin.sum_univ_castSucc f).symm.trans (Fin.sum_univ_succ f)
  rw [Finset.sum_sub_distrib]
  exact sub_eq_sub_iff_add_eq_add.mpr (by rw [h])

theorem selectedV7239Prism (H : C(Cylinder231 (n+1),X)) (s t : Sim231 X (n+1))
    (a : ∀ p, H (0,p) = s p) (b : ∀ p, H (1,p) = t p) :
    boundary236 X (n+1) (prism239 H) = basis231 t - basis231 s -
      ∑ k : Fin (n+2), (-1:ℤ)^k.val • prism239 (wall239 H k) := by
  have top : slab239 H 0 = t := by
    have e : (cut239 0 : Fin (n+2) →o Fin 2) = OrderHom.const _ 1 := by
      apply OrderHom.ext; intro i; simp [cut239]
    unfold slab239
    rw [Fin.val_zero,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (n+2)) (1:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_one,b]
  have bot : slab239 H (Fin.last _) = s := by
    have e : (cut239 (n+2) : Fin (n+2) →o Fin 2) = OrderHom.const _ 0 := by
      apply OrderHom.ext; intro i; simp [cut239,i.isLt]
    unfold slab239
    rw [Fin.val_last,e]
    apply ContinuousMap.ext; intro z
    change H (J (M₀ (OrderHom.const (Fin (n+2)) (0:Fin 2)) z),M₀ id z) = _
    rw [_root_.stdSimplex.map_id_apply,selectedV7223Const,stdSimplexHomeomorphUnitInterval_zero,a]
  have e : boundary236 X (n+1) (prism239 H) = ∑ i, ∑ j, term239 H i j := by
    simp only [prism239,map_sum,map_zsmul,boundary236,selectedV7231Basis,Finset.smul_sum,
      term239,pow_add,mul_smul]
  rw [e]
  simp only [selectedV7239Row,Finset.sum_add_distrib]
  rw [selectedV7239Tel (fun i => basis231 (slab239 H i)),top,bot]
  rw [sub_eq_add_neg (basis231 t - basis231 s),Finset.sum_comm]
  simp only [selectedV7239Column,Finset.sum_neg_distrib]


def constant239 (o : X) (n : ℕ) : Ch231 X n := basis231 (ContinuousMap.const _ o)

theorem selectedV7239Constant (o : X) (n : ℕ) :
    boundary236 X (n+1) (constant239 o (n+2)) =
      constant239 o (n+1) - ∑ i : Fin (n+2), (-1:ℤ)^i.val • constant239 o (n+1) := by
  unfold constant239 boundary236
  rw [selectedV7231Basis,Fin.sum_univ_succ]
  simp only [Fin.val_zero,pow_zero,one_smul,Fin.val_succ,pow_succ,mul_neg_one,neg_smul,
    Finset.sum_neg_distrib,sub_eq_add_neg]
  rfl

def sweep239 (P : Stage238 o n) : Ch231 X (n+2) →+ Ch231 X (n+3) :=
  extend231 fun s => prism239 (selectedV7238Extend P s).choose - constant239 o (n+3)

def sides239 (P : Stage238 o n) : Ch231 X (n+1) →+ Ch231 X (n+2) :=
  extend231 fun s => prism239 (P.move s) - constant239 o (n+2)

theorem selectedV7239Chain (P : Stage238 o n) :
    (boundary236 X (n+2)).comp (sweep239 P) =
      (Cy236 X (n+1)).subtype.comp (extend231 (fun s => cell236 (norm238 P s))) -
      AddMonoidHom.id _ - (sides239 P).comp (boundary236 X (n+1)) := by
  apply selectedV7231Ext
  intro s
  let H := (selectedV7238Extend P s).choose
  have w (i : Fin (n+3)) : wall239 H i = P.move (face231 s i) :=
    ContinuousMap.ext fun z => (selectedV7238Extend P s).choose_spec.2.1 i z.1 z.2
  have e := selectedV7239Prism H s (norm238 P s).val (selectedV7238Extend P s).choose_spec.1 (fun _ => rfl)
  simp only [AddMonoidHom.comp_apply,AddMonoidHom.sub_apply,AddMonoidHom.id_apply,
    sweep239,selectedV7231Basis,map_sub,selectedV7239Constant,e,w]
  have b : boundary236 X (n+1) (basis231 s) =
      ∑ i, (-1:ℤ)^i.val • basis231 (face231 s i) := selectedV7231Basis _ _
  rw [b]
  simp only [map_sum,map_zsmul,sides239,selectedV7231Basis,smul_sub,Finset.sum_sub_distrib]
  change _ = (basis231 (norm238 P s).val - constant239 o (n+2)) - basis231 s - _
  abel

theorem selectedV7239Sweep (P : Stage238 o n) (z : Cy236 X (n+1)) :
    boundary236 X (n+2) (sweep239 P z.val) =
      (extend231 (fun s => cell236 (norm238 P s)) z.val).val - z.val := by
  have h : boundary236 X (n+1) z.val = 0 := z.property
  rw [← AddMonoidHom.comp_apply,selectedV7239Chain]
  simp only [AddMonoidHom.sub_apply,AddMonoidHom.comp_apply,AddMonoidHom.id_apply,h,map_zero,sub_zero]
  rfl

theorem selectedV7239Iso (P : Stage238 o n) :
    ∃ e : Group238 o n ≃+ (functor236 (n+1)).obj X,
      ∀ s, e (deg238 s) = comparison236 (n+1) X (cl236 s) :=
  selectedV7238Iso P (selectedV7239Alt o n) (fun z => ⟨_,selectedV7239Sweep P z⟩)

theorem selectedV7239Hurewicz (o : X) [SimplyConnectedSpace X] (m : ℕ)
    (h : ∀ i : ℕ, i ≤ m → Subsingleton (HomotopyGroup.Pi (i+2) X o)) :
    ∃ e : Group238 o (m+1) ≃+ (functor236 (m+2)).obj X,
      ∀ s, e (deg238 s) = comparison236 (m+2) X (cl236 s) :=
  selectedV7239Iso (selectedV7238Stages o m h).some

theorem selectedV7239Unique (e f : Group238 o n →+ (functor236 (n+1)).obj X)
    (h : ∀ s, e (deg238 s) = f (deg238 s)) : e = f := by
  apply AddMonoidHom.ext
  intro x
  obtain ⟨s,rfl⟩ := selectedV7238Onto o n x
  exact h s
end Prisms

section Transfer
def obstruction239 : H231 target231 →+ H3₇ where
  toFun y := number234 y • postnikov207
  map_zero' := by rw [map_zero,zero_smul]
  map_add' x y := by rw [map_add,add_zsmul]

theorem selectedV7239Transfer (x : TwH233) :
    obstruction239 (tr234 x) = parity238 (QuotientAddGroup.mk x) := rfl

theorem selectedV7239Kernel (y : H231 target231) :
    obstruction239 y = 0 ↔ ∃ u, y = u + u := by
  obtain ⟨x,rfl⟩ := selectedV7235IndexOne.2 y
  change residue238 x = 0 ↔ _
  rw [selectedV7238Period,selectedV7236Even]
  constructor
  · rintro ⟨k,h⟩
    refine ⟨number234.symm k,number234.injective ?_⟩
    rw [map_add,AddEquiv.apply_symm_apply,← two_mul]
    exact h
  rintro ⟨u,h⟩
  refine ⟨number234 u,?_⟩
  change number234 (tr234 x) = _
  rw [h,map_add,two_mul]

theorem selectedV7239Change (u v : H231 target231) :
    obstruction239 u = obstruction239 v ↔ ∃ w, u-v = w+w := by
  rw [← sub_eq_zero,← map_sub,selectedV7239Kernel]

theorem selectedV7239Sign (u : H231 target231) :
    obstruction239 (-u) = obstruction239 u := by
  rw [selectedV7239Change]
  exact ⟨-u,sub_eq_add_neg _ _⟩

theorem selectedV7239Intrinsic (g : H231 target231 →+ H3₇)
    (e : g (number234.symm 1) = postnikov207) : g = obstruction239 := by
  apply AddMonoidHom.ext
  intro y
  have h : number234 y • number234.symm 1 = y := by
    apply number234.injective
    rw [map_zsmul,AddEquiv.apply_symm_apply,zsmul_eq_mul,mul_one,Int.cast_id]
  exact (congrArg g h.symm).trans ((map_zsmul g _ _).trans (by rw [e]; rfl))

theorem selectedV7239Lift (x : TwH233) :
    (∃ y, local233 y = x) ↔ x ∈ localHur233.range := by
  rw [← selectedV7238Period]
  change _ ↔ obstruction239 (tr234 x) = 0
  rw [selectedV7239Kernel]
  constructor
  · rintro ⟨y,rfl⟩
    exact ⟨y,selectedV7234Trace y⟩
  rintro ⟨y,h⟩
  exact ⟨y,selectedV7235IndexOne.1 ((selectedV7234Trace y).trans h.symm)⟩
end Transfer

#print axioms selectedV7239H
#print axioms selectedV7239Join
#print axioms selectedV7239Travel
#print axioms selectedV7239Based
#print axioms selectedV7239Back
#print axioms selectedV7239Rim
#print axioms selectedV7239Line
#print axioms selectedV7239Sub
#print axioms selectedV7239Diff
#print axioms selectedV7239Triangle
#print axioms selectedV7239Segment
#print axioms selectedV7239Film
#print axioms selectedV7239Edge
#print axioms selectedV7239Base
#print axioms selectedV7239Alt
#print axioms selectedV7239Graph
#print axioms selectedV7239Skip
#print axioms selectedV7239Middle
#print axioms selectedV7239Side
#print axioms selectedV7239Row
#print axioms selectedV7239Column
#print axioms selectedV7239Tel
#print axioms selectedV7239Prism
#print axioms selectedV7239Constant
#print axioms selectedV7239Chain
#print axioms selectedV7239Sweep
#print axioms selectedV7239Iso
#print axioms selectedV7239Hurewicz
#print axioms selectedV7239Unique
#print axioms selectedV7239Transfer
#print axioms selectedV7239Kernel
#print axioms selectedV7239Change
#print axioms selectedV7239Sign
#print axioms selectedV7239Intrinsic
#print axioms selectedV7239Lift
end
end KUOS.Architecture.QiC60KanV7239
