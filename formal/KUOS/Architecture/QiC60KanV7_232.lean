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
    convex_stdSimplex ℝ _ (V (S := ℝ) (0 : Fin (n+1))).property y.property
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
def cls232 (p : GenLoop (Fin 2) X o) : Pi232 o := Additive.ofMul ⟦p⟧
def degree232 (s : Red231 o) : Pi232 o := cls232 (loop232 s)

theorem selectedV7232Zero : degree232 (zeroRed231 o) = 0 := by
  change Additive.ofMul (⟦(GenLoop.const : GenLoop (Fin 2) X o)⟧ : HomotopyGroup.Pi 2 X o) = 0
  rfl

theorem selectedV7232Sub (p q : GenLoop (Fin 2) X o) :
    cls232 (GenLoop.transAt 1 p (GenLoop.symmAt 1 q)) = cls232 p - cls232 q := by
  rw [sub_eq_add_neg,add_comm]
  apply Additive.toMul.injective
  change (⟦GenLoop.transAt 1 p (GenLoop.symmAt 1 q)⟧ : HomotopyGroup.Pi 2 X o) =
    (⟦q⟧ : HomotopyGroup.Pi 2 X o)⁻¹ * ⟦p⟧
  rw [HomotopyGroup.inv_spec (i := (1 : Fin 2)),HomotopyGroup.mul_spec (i := (1 : Fin 2))]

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
  change (⟦r⟧ : HomotopyGroup.Pi 2 X o) = ⟦q⟧ * ⟦p⟧
  rw [HomotopyGroup.mul_spec (i := (0 : Fin 2)),← GenLoop.fromLoop_trans_toLoop]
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
  · exact s.continuous.comp (selectedV7232Cone.comp (continuous_fst.prodMk
      (selectedV7232Clip.comp (continuous_const.mul (continuous_subtype_val.comp continuous_snd)))))
  · exact (face231 s 0).continuous.comp (selectedV7232Ray.comp (continuous_fst.prodMk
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
  simp only [disk232,ContinuousMap.coe_mk,if_neg (by decide : (0:Fin 2) ≠ 1),if_pos rfl,
    Function.update_self,Function.update_of_ne (by decide : (0:Fin 2) ≠ 1),a]
  rfl

include h in
theorem selectedV7232Tetra :
    degree232 (piece232 s h 0) + degree232 (piece232 s h 2) =
    degree232 (piece232 s h 3) + degree232 (piece232 s h 1) := by
  obtain ⟨A,e⟩ := selectedV7232Film s h
  have k (i : Fin 3) (t : I) : A (selectedV7128Side i t) = GenLoop.toLoop 0 (line232 s h i) t :=
    GenLoop.ext (fun z => (e _ z).trans (selectedV7232Line s h i t z))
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
end
end KUOS.Architecture.QiC60KanV7232
