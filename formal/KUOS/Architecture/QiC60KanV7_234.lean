import KUOS.Architecture.QiC60KanV7_233

/-! Signed coordinates, geometric transport and integral transfer.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7234
open KUOS.Architecture.QiC60KanV7233 KUOS.Architecture.QiC60KanV7232
open KUOS.Architecture.QiC60KanV7231 KUOS.Architecture.QiC60KanV7230
open KUOS.Architecture.QiC60KanV7228 KUOS.Architecture.QiC60KanV7223
open CategoryTheory Topology unitInterval
set_option autoImplicit false
set_option maxRecDepth 16384
set_option maxHeartbeats 4800000
noncomputable section
variable {X : TopCat.{0}} {o p : X}

def turn234 (t : I) (x y : ℝ) :=
  ((1-t.val)*y + t.val*x) / ((1-t.val)^2+t.val^2)

theorem selectedV7234Positive (t : I) : 0 < (1-t.val)^2+t.val^2 := by
  nlinarith [sq_nonneg (t.val-1/2)]

theorem selectedV7234Inverse (t : I) (x y : ℝ) :
    x = (1-t.val)*turn234 t (-y) x + t.val*turn234 t x y ∧
    y = (1-t.val)*turn234 t x y - t.val*turn234 t (-y) x := by
  have h := selectedV7234Positive t
  unfold turn234
  constructor <;> field_simp <;> ring

def clamp234 (x : ℝ) := clip232 ((x+1)/2)
def axis234 (x : I) : ℝ := 2*x.val-1
def rotate234 (t : I) (z : Box232) : Box232 :=
  box232 (clamp234 (turn234 t (axis234 (z 0)) (axis234 (z 1))))
    (clamp234 (turn234 t (-axis234 (z 1)) (axis234 (z 0))))

theorem selectedV7234Interior (x : ℝ) (a : clamp234 x ≠ 0) (b : clamp234 x ≠ 1) :
    -1 < x ∧ x < 1 := by
  constructor
  · by_contra! e
    apply a
    apply Subtype.ext
    change max 0 (min 1 ((x+1)/2)) = (0:ℝ)
    exact max_eq_left ((min_le_right _ _).trans (by linarith))
  by_contra! e
  apply b
  apply Subtype.ext
  change max 0 (min 1 ((x+1)/2)) = (1:ℝ)
  rw [min_eq_left (by linarith),max_eq_right (by norm_num)]

theorem selectedV7234Convex (t : I) (u v : ℝ) (a : -1 < u ∧ u < 1)
    (b : -1 < v ∧ v < 1) :
    -1 < (1-t.val)*u+t.val*v ∧ (1-t.val)*u+t.val*v < 1 := by
  have h := t.property
  rcases eq_or_lt_of_le h.1 with e|e
  · rw [← e]
    simpa using a
  constructor
  · nlinarith [mul_nonneg (sub_nonneg.mpr h.2) (sub_nonneg.mpr a.1.le),
      mul_pos e (sub_pos.mpr b.1)]
  nlinarith [mul_nonneg (sub_nonneg.mpr h.2) (sub_nonneg.mpr a.2.le),
    mul_pos e (sub_pos.mpr b.2)]

theorem selectedV7234Boundary (t : I) (z : Box232) (h : z ∈ Cube.boundary (Fin 2)) :
    rotate234 t z ∈ Cube.boundary (Fin 2) := by
  by_contra e
  let x := axis234 (z 0)
  let y := axis234 (z 1)
  have a : -1 < turn234 t x y ∧ turn234 t x y < 1 :=
    selectedV7234Interior _ (fun r => e ⟨0,Or.inl r⟩) (fun r => e ⟨0,Or.inr r⟩)
  have b : -1 < turn234 t (-y) x ∧ turn234 t (-y) x < 1 :=
    selectedV7234Interior _ (fun r => e ⟨1,Or.inl r⟩) (fun r => e ⟨1,Or.inr r⟩)
  obtain ⟨l,r⟩ := selectedV7234Inverse t x y
  have c := selectedV7234Convex t _ _ b a
  have d := selectedV7234Convex t _ (-turn234 t (-y) x) a (by constructor <;> linarith)
  have k (i : Fin 2) : -1 < axis234 (z i) ∧ axis234 (z i) < 1 := by
    fin_cases i
    · change -1 < x ∧ x < 1
      rw [l]
      exact c
    change -1 < y ∧ y < 1
    rw [r,sub_eq_add_neg,← mul_neg]
    exact d
  obtain ⟨i,hi⟩ := h
  specialize k i
  rcases hi with hi|hi <;> rw [hi] at k <;> norm_num [axis234] at k

theorem selectedV7234Continuous : Continuous (fun a : I × Box232 => rotate234 a.1 a.2) := by
  apply continuous_pi
  intro i
  have h (u v : I × Box232 → ℝ) (a : Continuous u) (b : Continuous v) :
      Continuous (fun z : I × Box232 => clamp234 (turn234 z.1 (u z) (v z))) := by
    apply selectedV7232Clip.comp
    unfold turn234
    fun_prop (disch := exact fun z => (selectedV7234Positive z.1).ne')
  fin_cases i
  · exact h (fun z => axis234 (z.2 0)) (fun z => axis234 (z.2 1))
      (by unfold axis234; fun_prop) (by unfold axis234; fun_prop)
  exact h (fun z => -axis234 (z.2 1)) (fun z => axis234 (z.2 0))
    (by unfold axis234; fun_prop) (by unfold axis234; fun_prop)

theorem selectedV7234Clamp (x : I) : clamp234 (axis234 x) = x ∧ clamp234 (-axis234 x) = σ x := by
  unfold clamp234 axis234
  rw [show (2*x.val-1+1)/2 = x.val by ring,
    show (-(2*x.val-1)+1)/2 = (σ x).val by change _ = 1-x.val; ring]
  exact ⟨Set.projIcc_val _ _,Set.projIcc_val _ _⟩

theorem selectedV7234Ends (z : Box232) :
    rotate234 0 z = box232 (z 1) (z 0) ∧ rotate234 1 z = box232 (z 0) (σ (z 1)) := by
  simp [rotate234,turn234,(selectedV7234Clamp _).1,(selectedV7234Clamp _).2]

def transpose234 (q : GenLoop (Fin 2) X o) : GenLoop (Fin 2) X o :=
  ⟨⟨fun z => q (rotate234 0 z),q.val.continuous.comp
    (selectedV7234Continuous.comp (continuous_const.prodMk continuous_id))⟩,
    fun z hz => q.property _ (selectedV7234Boundary 0 z hz)⟩

theorem selectedV7234Swap (q : GenLoop (Fin 2) X o) :
    cls232 (transpose234 q) = -cls232 q := by
  have a : GenLoop.Homotopic (transpose234 q) (GenLoop.symmAt 1 q) := by
    refine ⟨{ toFun := fun z => q (rotate234 z.1 z.2)
              continuous_toFun := q.val.continuous.comp selectedV7234Continuous
              map_zero_left := fun _ => rfl
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro z
      unfold GenLoop.symmAt
      rw [GenLoop.coe_copy]
      change q (rotate234 1 z) = q _
      rw [(selectedV7234Ends z).2]
      congr 1
      funext i
      fin_cases i <;> simp [box232]
    intro t z hz
    exact (q.property _ (selectedV7234Boundary t z hz)).trans ((transpose234 q).property z hz).symm
  apply Additive.toMul.injective
  change raw232 (transpose234 q) = (raw232 q)⁻¹
  have e : (raw232 q)⁻¹ = raw232 (GenLoop.symmAt 1 q) := HomotopyGroup.inv_spec
  rw [e]
  exact Quotient.sound a

def Motion234 (γ : Path o p) (s : Red231 o) (t : Red231 p) : Prop :=
  ∃ F : C(Cylinder231 2,X), (∀ y, F (0,y) = s.val y) ∧ (∀ y, F (1,y) = t.val y) ∧
    ∀ i u y, F (u,face228 i y) = γ u

theorem selectedV7234Exists (γ : Path o p) (s : Red231 o) :
    ∃ t : Red231 p, Motion234 γ s t := by
  let E : C(Cylinder231 1,X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  obtain ⟨F,a,b⟩ := selectedV7231Extend (n := 0) s.val (fun _ => E)
    (fun i y => γ.source.trans (DFunLike.congr_fun (s.property i) y).symm)
    (fun _ _ _ _ _ => rfl)
  refine ⟨⟨⟨fun y => F (1,y),F.continuous.comp (continuous_const.prodMk continuous_id)⟩,
    fun i => ContinuousMap.ext fun y => (b i 1 y).trans γ.target⟩,F,a,fun _ => rfl,b⟩

theorem selectedV7234Prism (γ : Path o p) (s : Red231 o) (t : Red231 p)
    (h : Motion234 γ s t) : sphere231 o s = sphere231 p t := by
  obtain ⟨F,a,b,c⟩ := h
  let G : C(Cylinder231 2,X) := ⟨fun z => γ z.1,γ.continuous.comp continuous_fst⟩
  obtain ⟨l,r⟩ := selectedV7231Ends F s.val t.val a b
  obtain ⟨j,k⟩ := selectedV7231Ends G (zeroRed231 o).val (zeroRed231 p).val
    (fun _ => γ.source) (fun _ => γ.target)
  have e (i : Fin 3) : wall231 F i = wall231 G i :=
    ContinuousMap.ext fun z => c i z.1 z.2
  unfold sphere231
  rw [← sub_eq_zero,← QuotientAddGroup.mk_sub,QuotientAddGroup.eq_zero_iff]
  refine ⟨prism231 G - prism231 F,?_⟩
  change dThree231 X _ = (cell231 o s).val - (cell231 p t).val
  rw [map_sub,selectedV7231Prism,selectedV7231Prism,l,r,j,k,e,e,e]
  dsimp only [cell231]
  abel

section Simply
variable [SimplyConnectedSpace X]

theorem selectedV7234Move (γ : Path o p) (s : Red231 o) (t : Red231 p)
    (h : Motion234 γ s t) : move233 o p (degree232 s) = degree232 t := by
  apply (hurewicz232 p).injective
  rw [selectedV7233Move,selectedV7233Cell,selectedV7233Cell,selectedV7234Prism γ s t h]

def Along234 (γ : Path o p) (u : Pi232 o) (v : Pi232 p) : Prop :=
  ∃ s t, degree232 s = u ∧ degree232 t = v ∧ Motion234 γ s t

theorem selectedV7234Along (γ : Path o p) (u : Pi232 o) (v : Pi232 p) :
    Along234 γ u v ↔ move233 o p u = v := by
  constructor
  · rintro ⟨s,t,rfl,rfl,h⟩
    exact selectedV7234Move γ s t h
  intro h
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree o u
  obtain ⟨t,a⟩ := selectedV7234Exists γ s
  exact ⟨s,t,rfl,(selectedV7234Move γ s t a).symm.trans h,a⟩

theorem selectedV7234Independent (γ δ : Path o p) (u : Pi232 o) (v : Pi232 p) :
    Along234 γ u v ↔ Along234 δ u v := by
  rw [selectedV7234Along,selectedV7234Along]

theorem selectedV7234Deck (f : X ⟶ X) (γ : Path (f o) o) (u : Pi232 o) (v : Pi232 o) :
    Along234 γ (onPi232 f o u) v ↔ act233 f o u = v :=
  selectedV7234Along γ _ _

end Simply

local instance : SimplyConnectedSpace target231 := selectedV7230Simply

theorem selectedV7234Return (γ : Path (deck233 base230) base230) (u v : P233) :
    Along234 (X := target231) γ (onPi232 deck233 base230 u) v ↔ -u = v := by
  rw [selectedV7234Deck,selectedV7233Monodromy,selectedV7233Parity]
  rfl

#print axioms selectedV7234Positive
#print axioms selectedV7234Inverse
#print axioms selectedV7234Interior
#print axioms selectedV7234Convex
#print axioms selectedV7234Boundary
#print axioms selectedV7234Continuous
#print axioms selectedV7234Clamp
#print axioms selectedV7234Ends
#print axioms selectedV7234Swap
#print axioms selectedV7234Exists
#print axioms selectedV7234Prism
#print axioms selectedV7234Move
#print axioms selectedV7234Along
#print axioms selectedV7234Independent
#print axioms selectedV7234Deck
#print axioms selectedV7234Return
end
end KUOS.Architecture.QiC60KanV7234
