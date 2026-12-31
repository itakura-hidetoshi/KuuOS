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
set_option maxHeartbeats 720000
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
  let ins : C(Box232,I × Box232) := ⟨fun z => (0,z),continuous_const.prodMk continuous_id⟩
  let R : C(I × Box232,Box232) := ⟨fun a => rotate234 a.1 a.2,selectedV7234Continuous⟩
  ⟨q.val.comp (R.comp ins),
    fun z hz => q.property _ (selectedV7234Boundary 0 z hz)⟩

theorem selectedV7234Swap (q : GenLoop (Fin 2) X o) :
    cls232 (transpose234 q) = -cls232 q := by
  let R : C(I × Box232,Box232) := ⟨fun a => rotate234 a.1 a.2,selectedV7234Continuous⟩
  have a : GenLoop.Homotopic (transpose234 q) (GenLoop.symmAt 1 q) := by
    refine ⟨{ toFun := fun z => q (rotate234 z.1 z.2)
              continuous_toFun := (q.val.comp R).continuous
              map_zero_left := fun _ => rfl
              map_one_left := ?_
              prop' := ?_ }⟩
    · intro z
      change q (rotate234 1 z) = q (fun j => if j = 1 then σ (z 1) else z j)
      rw [(selectedV7234Ends z).2]
      apply congrArg (⇑q)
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

open KUOS.Architecture.QiC60KanV7220 KUOS.Architecture.QiC60KanV7221
open KUOS.Architecture.QiC60KanV7226 KUOS.Architecture.QiC60KanV7207
open KUOS.Architecture.QiC60KanV7128 Homeomorph

abbrev Red234 := Red231 (X := target231) base230

def patch234 (s : Red234) : C(Panels220,Cover230) :=
  ⟨Sum.elim s.val (fun _ => base230),continuous_sum_dom.mpr ⟨s.val.continuous,continuous_const⟩⟩

theorem selectedV7234Paste (s : Red234) (a b : Panels220) (e : cover220 a = cover220 b) :
    patch234 s a = patch234 s b := by
  have h : enter220 a = enter220 b := congrArg Subtype.val e
  have ne : (_root_.stdSimplex.vertex 0 : _root_.stdSimplex ℝ (Fin 2)) ≠
      _root_.stdSimplex.vertex 1 := by
    intro k
    have w := congrArg (⇑stdSimplexHomeomorphUnitInterval) k
    rw [stdSimplexHomeomorphUnitInterval_zero,stdSimplexHomeomorphUnitInterval_one] at w
    exact zero_ne_one w
  rcases a with y|y|⟨i,y,t⟩ <;> rcases b with w|w|⟨j,w,u⟩ <;>
    simp only [enter220,Sum.elim_inl,Sum.elim_inr,Prod.mk.injEq] at h
  · exact congrArg s.val h.1
  · exact (ne h.2).elim
  · obtain ⟨rfl,rfl⟩ := h
    exact DFunLike.congr_fun (s.property j) w
  · exact (ne h.2.symm).elim
  · rfl
  · rfl
  · obtain ⟨rfl,rfl⟩ := h
    exact (DFunLike.congr_fun (s.property i) y).symm
  · rfl
  rfl

theorem selectedV7234Surface (s : Red234) :
    ∃ f : C(Shell220,Cover230), f pole220 = base230 ∧ f.comp low226 = s.val ∧
      surface230 f = (cell231 (X := target231) base230 s).val := by
  obtain ⟨f,e⟩ := selectedV7231Descend (X := target231) cover220 selectedV7220CoverOnto
    (patch234 s) (selectedV7234Paste s)
  have a : f.comp low226 = s.val := ContinuousMap.ext fun y => e (.inl y)
  have b : f.comp high226 = (zeroRed231 (X := target231) base230).val :=
    ContinuousMap.ext fun y => e (.inr (.inl y))
  have k (i : Fin 3) : panel230 f i = 0 := by
    have c (v w : Fin 3 →o Fin 2) : f.comp (wall226 i v w) = ContinuousMap.const _ base230 :=
      ContinuousMap.ext fun y => e (.inr (.inr (i,_,_)))
    rw [panel230,c,c,sub_self]
  refine ⟨f,(e (.inl _)).trans (selectedV7232Tip s),a,?_⟩
  rw [surface230,a,b,k,k,k,sub_zero,sub_zero,add_zero]
  rfl

theorem selectedV7234Compare (s : Red234) :
    ∃ (u : P233) (f : C(Shell220,Cover230)) (q : Loop207 selectedV7128Base),
      f pole220 = base230 ∧ f.comp low226 = s.val ∧
      (down230.comp f).comp chart221 = eval207 q ∧ class207 q = liftIso230 u ∧
      hurewicz231 u = new233 (degree232 s) := by
  obtain ⟨f,a,b,c⟩ := selectedV7234Surface s
  obtain ⟨q,d⟩ := selectedV7207Represent (y := selectedV7128Base)
    ((down230.comp f).comp chart221) (by
      intro z hz
      rw [ContinuousMap.comp_apply,selectedV7221Pole hz,ContinuousMap.comp_apply,a]
      exact selectedV7230Point)
  let u := liftIso230.symm (class207 q)
  have h : class207 q = liftIso230 u := (liftIso230.apply_symm_apply _).symm
  obtain ⟨z,r,k⟩ := selectedV7230Push u f a q h d.symm
  have j : z = cell231 (X := target231) base230 s := Subtype.ext (r.trans c)
  refine ⟨u,f,q,a,b,d.symm,h,?_⟩
  change categorical231 (singularHurewicz230 u) = hurewicz232 (X := target231) base230 _
  rw [k,j,selectedV7233Cell]
  rfl

theorem selectedV7234Family {T : Type} [TopologicalSpace T] [CompactSpace T] [T2Space T]
    (b : T → X) (g : C(T × Box232,X)) (h : ∀ t z, z ∈ Cube.boundary (Fin 2) → g (t,z) = b t) :
    ∃ F : C(T × _root_.stdSimplex ℝ (Fin 3),X), (∀ t z, F (t,disk232 z) = g (t,z)) ∧
      ∀ t (i : Fin 3) p, F (t,selectedV7128Face i p) = b t := by
  let f : C(T × Box232,T × _root_.stdSimplex ℝ (Fin 3)) :=
    ⟨fun a => (a.1,disk232 a.2),continuous_fst.prodMk (disk232.continuous.comp continuous_snd)⟩
  have a : Function.Surjective f := by
    rintro ⟨t,p⟩
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto p
    exact ⟨(t,z),rfl⟩
  obtain ⟨F,e⟩ := selectedV7231Descend f a g (by
    rintro ⟨t,z⟩ ⟨u,w⟩ k
    have b : t = u := congrArg Prod.fst k
    subst u
    obtain ⟨c,d⟩ := selectedV7232Fibres ((stdSimplexHomeomorphUnitInterval).symm (z 0)) ((stdSimplexHomeomorphUnitInterval).symm (w 0)) (z 1) (w 1)
      (congrArg Prod.snd k)
    rcases d with d|d
    · exact (h t z ⟨1,Or.inl d⟩).trans (h t w ⟨1,Or.inl (c.symm.trans d)⟩).symm
    have l : z = w := by
      funext i
      fin_cases i
      · exact (stdSimplexHomeomorphUnitInterval).symm.injective d
      exact c
    rw [l])
  refine ⟨F,fun t z => e (t,z),?_⟩
  intro t i p
  obtain ⟨z,hz,r⟩ := selectedV7232Edge i p
  rw [← r]
  exact (e (t,z)).trans (h _ _ hz)

theorem selectedV7234SquarePath [SimplyConnectedSpace X] (γ : Path o p)
    (a : GenLoop (Fin 2) X o) (b : GenLoop (Fin 2) X p) (H : C(I × Box232,X))
    (l : ∀ z, H (0,z) = a z) (r : ∀ z, H (1,z) = b z)
    (h : ∀ u z, z ∈ Cube.boundary (Fin 2) → H (u,z) = γ u) :
    move233 o p (cls232 a) = cls232 b := by
  obtain ⟨F,e,k⟩ := selectedV7234Family (X := X) γ H h
  obtain ⟨s,rfl⟩ := selectedV7232Represent a
  obtain ⟨t,rfl⟩ := selectedV7232Represent b
  apply selectedV7234Move γ s t
  refine ⟨F,?_,?_,fun i u => k u i⟩
  · intro y
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
    exact (e 0 z).trans (l z)
  intro y
  obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
  exact (e 1 z).trans (r z)

def transfer234 (n : ℕ) : Tw233 n →+ C233 n :=
  QuotientAddGroup.lift (rel233 n) (AddMonoidHom.id (C233 n) - swap233 n) (by
    have h : (swap233 n).comp (swap233 n) = AddMonoidHom.id (C233 n) := by
      apply selectedV7231Ext
      intro s
      simp only [AddMonoidHom.comp_apply,swap233,selectedV7231Basis,AddMonoidHom.id_apply]
      apply congrArg basis231
      apply ContinuousMap.ext
      intro y
      exact ConcreteCategory.congr_hom selectedV7233Deck (s y)
    rintro _ ⟨c,rfl⟩
    have e : swap233 n (swap233 n c) = c := DFunLike.congr_fun h c
    change (c + swap233 n c) - swap233 n (c + swap233 n c) = 0
    rw [map_add,e,add_comm c,sub_self])

theorem selectedV7234Transfer (n : ℕ) (x : Tw233 n) :
    proj233 n (transfer234 n x) = x + x := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 n) x
  change proj233 n (c - swap233 n c) = proj233 n c + proj233 n c
  rw [map_sub,selectedV7233Relation,sub_neg_eq_add]

theorem selectedV7234Chain {m n : ℕ} (d : C233 m →+ C233 n)
    (h : d.comp (swap233 m) = (swap233 n).comp d) (x : Tw233 m) :
    d (transfer234 m x) = transfer234 n (descend233 d h x) := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (rel233 m) x
  change d (c - swap233 m c) = d c - swap233 n (d c)
  rw [map_sub,show d (swap233 m c) = swap233 n (d c) from DFunLike.congr_fun h c]

def back234 : d2tw233.ker →+ Z231 target231 :=
  ((transfer234 2).comp d2tw233.ker.subtype).codRestrict _ (by
    intro c
    change dTwo231 target231 (transfer234 2 c.val) = 0
    rw [selectedV7234Chain _ selectedV7233Two,show descend233 _ selectedV7233Two c.val = 0
      from c.property,map_zero])

def tr234 : TwH233 →+ H231 target231 :=
  QuotientAddGroup.lift (d3tw233.range.comap d2tw233.ker.subtype)
    ((QuotientAddGroup.mk' (B231 target231)).comp back234) (by
      intro c hc
      obtain ⟨u,hu⟩ := hc
      change d3tw233 u = c.val at hu
      change QuotientAddGroup.mk (back234 c) = (0 : H231 target231)
      apply (QuotientAddGroup.eq_zero_iff _).mpr
      refine ⟨transfer234 3 u,?_⟩
      change dThree231 target231 (transfer234 3 u) = transfer234 2 c.val
      rw [← hu]
      exact selectedV7234Chain _ selectedV7233Three _)

theorem selectedV7234Double (x : TwH233) : local233 (tr234 x) = x + x := by
  obtain ⟨c,rfl⟩ := QuotientAddGroup.mk'_surjective (d3tw233.range.comap d2tw233.ker.subtype) x
  have h : pushCycle233 (back234 c) = c + c := Subtype.ext (selectedV7234Transfer 2 c.val)
  change QuotientAddGroup.mk (pushCycle233 (back234 c)) =
    (QuotientAddGroup.mk c + QuotientAddGroup.mk c : TwH233)
  rw [h,QuotientAddGroup.mk_add]

theorem selectedV7234Trace (x : H231 target231) : tr234 (local233 x) = x + x := by
  obtain ⟨u,rfl⟩ := (iso232 (X := target231) base230).surjective x
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree (X := target231) base230 u
  let z := cell231 (X := target231) base230 s
  let w := cell231 (deck233 base230) (push232 deck233 s)
  have h : back234 (pushCycle233 z) = z - w := by
    apply Subtype.ext
    change z.val - swap233 2 z.val = z.val - w.val
    congr 1
    change swap233 2 (basis231 s.val - basis231 (zeroRed231 (X := target231) base230).val) = _
    rw [map_sub,swap233,selectedV7231Basis,selectedV7231Basis]
    rfl
  have e : (QuotientAddGroup.mk w : H231 target231) = -QuotientAddGroup.mk z := by
    apply (comparison231 target231).injective
    change comparison231 _ (sphere231 (deck233 base230) (push232 deck233 s)) =
      comparison231 _ (-sphere231 (X := target231) base230 s)
    rw [map_neg,← selectedV7232NaturalCell,selectedV7233Anti]
  change tr234 (local233 (forward232 (X := target231) base230 (degree232 s))) =
    forward232 (X := target231) base230 (degree232 s) + forward232 (X := target231) base230 (degree232 s)
  rw [selectedV7232Forward]
  change QuotientAddGroup.mk (back234 (pushCycle233 z)) =
    (QuotientAddGroup.mk z + QuotientAddGroup.mk z : H231 target231)
  rw [h,QuotientAddGroup.mk_sub,e,sub_neg_eq_add]

def number234 : H231 target231 ≃+ ℤ := compare230.trans degree230

theorem selectedV7234Injective : Function.Injective local233 := by
  intro x y h
  have e := congrArg tr234 h
  rw [selectedV7234Trace,selectedV7234Trace] at e
  have a := congrArg number234 e
  rw [map_add,map_add] at a
  exact number234.injective (by omega)

theorem selectedV7234Kernel (x : TwH233) : tr234 x = 0 ↔ x + x = 0 := by
  constructor
  · intro h
    rw [← selectedV7234Double,h,map_zero]
  intro h
  have a := congrArg (fun u => number234 (tr234 u)) h
  simp only [map_add,map_zero] at a
  apply number234.injective
  rw [map_zero]
  omega

section Higher
variable (o : X) [Subsingleton (Pi232 o)]

theorem selectedV7234Shrink (s : Red231 o) :
    ∃ H : C(Cylinder231 2,X), (∀ y, H (0,y) = s.val y) ∧
      (∀ y, H (1,y) = o) ∧ ∀ i t y, H (t,face228 i y) = o := by
  have a : degree232 s = degree232 (zeroRed231 o) := Subsingleton.elim _ _
  have b : GenLoop.Homotopic (loop232 s) (loop232 (zeroRed231 o)) :=
    Quotient.exact (show (⟦loop232 s⟧ : HomotopyGroup.Pi 2 X o) = ⟦loop232 (zeroRed231 o)⟧ from
      congrArg Additive.toMul a)
  obtain ⟨H⟩ := b
  obtain ⟨F,e,h⟩ := selectedV7232Family (o := o) H.toContinuousMap (fun u z hz =>
    (H.eq_fst u hz).trans ((loop232 s).property z hz))
  refine ⟨F,?_,?_,fun i u => h u i⟩
  · intro y
    obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
    exact (e 0 z).trans (H.apply_zero z)
  intro y
  obtain ⟨z,rfl⟩ := selectedV7232DiskOnto y
  exact (e 1 z).trans (H.apply_one z)

def Reduced234 (q : Sim231 X 3) := ∀ i, face231 q i = ContinuousMap.const _ o
def walls234 (q : Sim231 X 3) := ∀ i, reduced231 o (face231 q i)

theorem selectedV7234Fill (q : Sim231 X 3) (a : walls234 o q) :
    ∃ F : C(Cylinder231 3,X), (∀ y, F (0,y) = q y) ∧
      ∀ i t y, F (t,face228 i y) = (selectedV7234Shrink o ⟨face231 q i,a i⟩).choose (t,y) := by
  apply selectedV7231Extend q
  · exact fun i => (selectedV7234Shrink o _).choose_spec.1
  intro i j _ t y
  exact ((selectedV7234Shrink o _).choose_spec.2.2 i t y).trans
    ((selectedV7234Shrink o _).choose_spec.2.2 j t y).symm

def cap234 (q : Sim231 X 3) (a : walls234 o q) := (selectedV7234Fill o q a).choose
def normalized234 (q : Sim231 X 3) (a : walls234 o q) : Sim231 X 3 :=
  ⟨fun y => cap234 o q a (1,y),(cap234 o q a).continuous.comp (continuous_const.prodMk continuous_id)⟩

theorem selectedV7234Reduced (q : Sim231 X 3) (a : walls234 o q) :
    Reduced234 o (normalized234 o q a) := by
  intro i
  apply ContinuousMap.ext
  intro y
  exact ((selectedV7234Fill o q a).choose_spec.2 i 1 y).trans
    ((selectedV7234Shrink o _).choose_spec.2.1 y)

theorem selectedV7234Four (s : Sim231 X 4) (a : ∀ i, walls234 o (face231 s i)) :
    ∃ F : C(Cylinder231 4,X), (∀ y, F (0,y) = s y) ∧
      ∀ i t y, F (t,face228 i y) = cap234 o (face231 s i) (a i) (t,y) := by
  apply selectedV7231Extend s
  · exact fun i => (selectedV7234Fill o _ _).choose_spec.1
  intro i j h t y
  have e : face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  unfold cap234
  rw [(selectedV7234Fill o _ _).choose_spec.2,(selectedV7234Fill o _ _).choose_spec.2]
  have k : (⟨face231 (face231 s j.succ) i,a _ _⟩ : Red231 o) =
      ⟨face231 (face231 s i.castSucc) j,a _ _⟩ := Subtype.ext e
  rw [k]

end Higher

abbrev Tri234 := _root_.stdSimplex ℝ (Fin 3)
def inside234 (x y : ℝ) := 0 < x ∧ 0 < y ∧ x+y < 1

def tri234 (x y : ℝ) : Tri234 :=
  let a := (clip232 x).val
  let b := min (1-a) (max 0 y)
  ⟨![1-a-b,a,b],by
    have k : 0 ≤ b := le_min (sub_nonneg.mpr (clip232 x).property.2) (le_max_left _ _)
    intro i
    fin_cases i
    · exact sub_nonneg.mpr (min_le_left _ _)
    · exact (clip232 x).property.1
    exact k,by rw [Fin.sum_univ_three]; change 1-a-b+a+b = 1; ring⟩

theorem selectedV7234Tri : Continuous (fun q : ℝ × ℝ => tri234 q.1 q.2) := by
  apply Continuous.subtype_mk
  apply continuous_pi
  intro i
  have h := selectedV7232Clip.comp (continuous_fst : Continuous (Prod.fst : ℝ × ℝ → ℝ))
  have a : Continuous (fun q : ℝ × ℝ => (clip232 q.1).val) := continuous_subtype_val.comp h
  fin_cases i
  · change Continuous (fun q : ℝ × ℝ => 1-(clip232 q.1).val-min (1-(clip232 q.1).val) (max 0 q.2))
    fun_prop
  · exact a
  change Continuous (fun q : ℝ × ℝ => min (1-(clip232 q.1).val) (max 0 q.2))
  fun_prop

theorem selectedV7234Coordinates (p : Tri234) : tri234 (p.val 1) (p.val 2) = p := by
  have a := p.property.2
  rw [Fin.sum_univ_three] at a
  have k := p.property.1 0
  have b : clip232 (p.val 1) = (⟨p.val 1,p.property.1 1,by linarith [p.property.1 2]⟩ : I) :=
    Set.projIcc_val (zero_le_one : (0:ℝ) ≤ 1) (⟨p.val 1,p.property.1 1,by linarith [p.property.1 2]⟩ : I)
  have c : (clip232 (p.val 1)).val = p.val 1 := congrArg Subtype.val b
  have d : min (1-(clip232 (p.val 1)).val) (max 0 (p.val 2)) = p.val 2 := by
    rw [c,max_eq_right (p.property.1 2),min_eq_right (by linarith)]
  apply Subtype.ext
  funext i
  fin_cases i
  · change 1-(clip232 (p.val 1)).val-min (1-(clip232 (p.val 1)).val) (max 0 (p.val 2)) = p.val 0
    rw [d,c]
    linarith
  · exact c
  exact d

theorem selectedV7234Outside (s : Red234) (x y : ℝ) (h : ¬ inside234 x y) :
    s.val (tri234 x y) = base230 := by
  suffices ∃ i, (tri234 x y).val i = 0 by
    obtain ⟨i,a⟩ := this
    obtain ⟨q,e⟩ := selectedV7220Cover _ i a
    rw [← e]
    exact DFunLike.congr_fun (s.property i) q
  by_cases a : x ≤ 0
  · refine ⟨1,?_⟩
    change max 0 (min 1 x) = 0
    exact max_eq_left ((min_le_right _ _).trans a)
  by_cases b : y ≤ 0
  · refine ⟨2,?_⟩
    change min (1-(clip232 x).val) (max 0 y) = 0
    rw [max_eq_left b,min_eq_right (sub_nonneg.mpr (clip232 x).property.2)]
  refine ⟨0,?_⟩
  change 1-(clip232 x).val-min (1-(clip232 x).val) (max 0 y) = 0
  rw [min_eq_left,sub_self]
  rw [max_eq_right (le_of_not_ge b)]
  have u : 1 ≤ x+y := le_of_not_gt fun e => h ⟨lt_of_not_ge a,lt_of_not_ge b,e⟩
  change 1-max 0 (min 1 x) ≤ y
  have k : 1-y ≤ max 0 (min 1 x) := le_max_of_le_right (le_min (by linarith) (by linarith))
  linarith

def den234 (q : I × I) := max (1/10 : ℝ) (1-2*radius221 q)
def flat234 (d : ℝ) (x : I) := (line221 x/d + 2)/3
def top234 (q : I × I) := tri234 (flat234 (den234 q) q.1) (flat234 (den234 q) q.2)

theorem selectedV7234Small (q : I × I) (d : ℝ) (a : 0 < d)
    (b : inside234 (flat234 d q.1) (flat234 d q.2)) : radius221 q < 2*d := by
  obtain ⟨l,r,k⟩ := b
  unfold flat234 at l r k
  have e (t : I) (h : 0 < (line221 t/d+2)/3) (w : (line221 t/d+2)/3 < 1) :
      |line221 t| < 2*d := by
    have i := (lt_div_iff₀ a).mp (show -2 < line221 t/d by linarith)
    have j := (div_lt_iff₀ a).mp (show line221 t/d < 1 by linarith)
    exact abs_lt.mpr ⟨by linarith,by linarith⟩
  exact max_lt (e _ l (by linarith)) (e _ r (by linarith))

theorem selectedV7234Ray (q : I × I) (p : Tri234) (d : ℝ) (a : 0 < d)
    (e : dir221 q = times221 d (read221 (high226 p))) :
    den234 q = d ∧ flat234 d q.1 = p.val 1 ∧ flat234 d q.2 = p.val 2 := by
  have w : weight220 (high226 p).val (.inr 1) = 2 := by
    change 2 * (_root_.stdSimplex.vertex (1 : Fin 2) : _root_.stdSimplex ℝ (Fin 2)).val 1 = 2
    simp
  unfold times221 read221 at e
  rw [w] at e
  change (factor221 (radius221 q)*line221 q.1,factor221 (radius221 q)*line221 q.2,1-2*radius221 q) = (d*(3*p.val 1-2),d*(3*p.val 2-2),d*(2-1)) at e
  rw [Prod.mk.injEq,Prod.mk.injEq] at e
  have z : 1-2*radius221 q = d := by linarith [e.2.2]
  have f : factor221 (radius221 q) = 1 := by
    rw [factor221,max_eq_right (by linarith),div_self (by linarith)]
  have l : factor221 (radius221 q)*line221 q.1 = d*(3*p.val 1-2) := e.1
  have r : factor221 (radius221 q)*line221 q.2 = d*(3*p.val 2-2) := e.2.1
  rw [f,one_mul] at l r
  have b := p.property.2
  rw [Fin.sum_univ_three] at b
  have t (i : Fin 3) : p.val i ≤ 1 := by
    fin_cases i
    · change p.val 0 ≤ 1
      linarith [p.property.1 1,p.property.1 2]
    · change p.val 1 ≤ 1
      linarith [p.property.1 0,p.property.1 2]
    change p.val 2 ≤ 1
    linarith [p.property.1 0,p.property.1 1]
  have m : radius221 q ≤ 2*d := by
    unfold radius221
    rw [l,r]
    apply max_le
    · rw [abs_le]
      constructor <;> nlinarith [p.property.1 1,t 1]
    rw [abs_le]
    constructor <;> nlinarith [p.property.1 2,t 2]
  refine ⟨by rw [den234,z,max_eq_right (by linarith)],?_,?_⟩
  · rw [flat234,l,mul_div_cancel_left₀ _ a.ne']
    ring
  rw [flat234,r,mul_div_cancel_left₀ _ a.ne']
  ring

theorem selectedV7234Hit (q : I × I)
    (h : inside234 (flat234 (den234 q) q.1) (flat234 (den234 q) q.2)) :
    chart221 q = high226 (top234 q) := by
  let d := den234 q
  have a : 0 < d := lt_of_lt_of_le (by norm_num : (0:ℝ) < 1/10) (le_max_left _ _)
  have m := selectedV7234Small q d a h
  have z : d = 1-2*radius221 q := by
    rcases max_choice (1/10:ℝ) (1-2*radius221 q) with e|e
    · change d = 1/10 at e
      have l : 1-2*radius221 q ≤ d := le_max_right _ _
      linarith
    exact e
  have f : factor221 (radius221 q) = 1 := by
    rw [factor221,max_eq_right (by linarith),div_self (by linarith)]
  let x := flat234 d q.1
  let y := flat234 d q.2
  have k : 0 < x ∧ 0 < y ∧ x+y < 1 := h
  have c : (clip232 x).val = x := congrArg Subtype.val (show clip232 x =
    (⟨x,k.1.le,by linarith [k.2.1,k.2.2]⟩ : I) from Set.projIcc_val (zero_le_one : (0:ℝ) ≤ 1) (⟨x,k.1.le,by linarith [k.2.1,k.2.2]⟩ : I))
  have b : (top234 q).val 2 = y := by
    change min (1-(clip232 x).val) (max 0 y) = y
    rw [c,max_eq_right k.2.1.le,min_eq_right (by linarith [k.2.2])]
  have l : (top234 q).val 1 = x := c
  apply selectedV7221Hit q _ a
  have w : weight220 (high226 (top234 q)).val (.inr 1) = 2 := by
    change 2 * (_root_.stdSimplex.vertex (1 : Fin 2) : _root_.stdSimplex ℝ (Fin 2)).val 1 = 2
    simp
  unfold times221 read221
  rw [w]
  change (factor221 (radius221 q)*line221 q.1,factor221 (radius221 q)*line221 q.2,
    1-2*radius221 q) = (d*(3*(top234 q).val 1-2),d*(3*(top234 q).val 2-2),d*(2-1))
  rw [f,l,b,← z,Prod.mk.injEq,Prod.mk.injEq]
  dsimp only [x,y,flat234]
  refine ⟨?_,?_,by ring⟩ <;> field_simp <;> ring

def upper234 (s : Red234) : C(Panels220,Cover230) :=
  ⟨Sum.elim (fun _ => base230) (Sum.elim s.val (fun _ => base230)),
    continuous_sum_dom.mpr ⟨continuous_const,continuous_sum_dom.mpr ⟨s.val.continuous,continuous_const⟩⟩⟩

theorem selectedV7234Upper (s : Red234) :
    ∃ f : C(Shell220,Cover230), (∀ a, f (cover220 a) = upper234 s a) ∧
      surface230 f = -(cell231 (X := target231) base230 s).val := by
  have paste (a b : Panels220) (e : cover220 a = cover220 b) :
      upper234 s a = upper234 s b := by
    have h : enter220 a = enter220 b := congrArg Subtype.val e
    have ne : (_root_.stdSimplex.vertex 0 : _root_.stdSimplex ℝ (Fin 2)) ≠
        _root_.stdSimplex.vertex 1 := by
      intro k
      have w := congrArg (⇑stdSimplexHomeomorphUnitInterval) k
      rw [stdSimplexHomeomorphUnitInterval_zero,stdSimplexHomeomorphUnitInterval_one] at w
      exact zero_ne_one w
    rcases a with y|y|⟨i,y,t⟩ <;> rcases b with w|w|⟨j,w,u⟩ <;>
      simp only [enter220,Sum.elim_inl,Sum.elim_inr,Prod.mk.injEq] at h
    · rfl
    · exact (ne h.2).elim
    · rfl
    · exact (ne h.2.symm).elim
    · exact congrArg s.val h.1
    · obtain ⟨rfl,rfl⟩ := h
      exact DFunLike.congr_fun (s.property j) w
    · rfl
    · obtain ⟨rfl,rfl⟩ := h
      exact (DFunLike.congr_fun (s.property i) y).symm
    rfl
  obtain ⟨f,e⟩ := selectedV7231Descend (X := target231) cover220 selectedV7220CoverOnto
    (upper234 s) paste
  have a : f.comp low226 = (zeroRed231 (X := target231) base230).val :=
    ContinuousMap.ext fun y => e (.inl y)
  have b : f.comp high226 = s.val := ContinuousMap.ext fun y => e (.inr (.inl y))
  have k (i : Fin 3) : panel230 f i = 0 := by
    have c (v w : Fin 3 →o Fin 2) : f.comp (wall226 i v w) = ContinuousMap.const _ base230 :=
      ContinuousMap.ext fun y => e (.inr (.inr (i,_,_)))
    rw [panel230,c,c,sub_self]
  refine ⟨f,e,?_⟩
  rw [surface230,a,b,k,k,k,sub_zero,sub_zero,add_zero]
  exact (neg_sub _ _).symm

theorem selectedV7234Flat (s : Red234) (f : C(Shell220,Cover230))
    (e : ∀ a, f (cover220 a) = upper234 s a) (q : I × I) :
    f (chart221 q) = s.val (top234 q) := by
  by_cases h : inside234 (flat234 (den234 q) q.1) (flat234 (den234 q) q.2)
  · rw [selectedV7234Hit q h]
    exact e (.inr (.inl _))
  obtain ⟨a,ha⟩ := selectedV7220CoverOnto (chart221 q)
  rw [← ha,e]
  rcases a with y|y|w
  · exact (selectedV7234Outside s _ _ h).symm
  · have t : chart221 q = high226 y := ha.symm
    have v := selectedV7221Recover q
    rw [t] at v
    obtain ⟨l,r,k⟩ := selectedV7234Ray q y _ (selectedV7221Pos _ (selectedV7221Unit q)) v.symm
    rw [top234,l,r,k,selectedV7234Coordinates]
    rfl
  exact (selectedV7234Outside s _ _ h).symm

open KUOS.Architecture.QiC60KanV7139
abbrev B234 := I × I
def mix234 (t : I) (x y : ℝ) := (1-t.val)*x + t.val*y
def draw234 (s : Red234) (x y : ℝ) := down230 (s.val (tri234 x y))

theorem selectedV7234Draw (s : Red234) :
    Continuous (fun z : ℝ × ℝ => draw234 s z.1 z.2) :=
  down230.continuous.comp (s.val.continuous.comp selectedV7234Tri)

theorem selectedV7234Blend (s : Red234) (a b : Loop207 selectedV7128Base)
    (u v : B234 → ℝ) (cu : Continuous u) (cv : Continuous v)
    (l : ∀ q, eval207 a q = draw234 s (u q) (v q))
    (r : ∀ q, eval207 b q = draw234 s q.1.val q.2.val)
    (h : ∀ q ∈ selectedV7139Boundary, ∀ t : I,
      ¬ inside234 (mix234 t (u q) q.1.val) (mix234 t (v q) q.2.val)) :
    class207 a = class207 b := by
  apply (selectedV7207Class a b).mpr
  let g : I × B234 → ℝ × ℝ := fun z =>
    (mix234 z.1 (u z.2) z.2.1.val,mix234 z.1 (v z.2) z.2.2.val)
  have cg : Continuous g := by unfold g mix234; fun_prop
  refine ⟨{ toFun := fun z => draw234 s (g z).1 (g z).2
            continuous_toFun := (selectedV7234Draw s).comp cg
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro q
    simp [g,mix234,l]
  · intro q
    simp [g,mix234,r]
  intro t q hq
  change down230 (s.val (tri234 _ _)) = eval207 a q
  rw [selectedV7207Wall a q hq,selectedV7234Outside s _ _ (h q hq t),selectedV7230Point]

theorem selectedV7234Vertical (s : Red234) (a b : Loop207 selectedV7128Base)
    (u v : B234 → ℝ) (cu : Continuous u) (cv : Continuous v)
    (l : ∀ q, eval207 a q = draw234 s (u q) (v q))
    (r : ∀ q, eval207 b q = draw234 s (u q) q.2.val)
    (h : ∀ q ∈ selectedV7139Boundary, ∀ t : I,
      ¬ inside234 (u q) (mix234 t (v q) q.2.val)) :
    class207 a = class207 b := by
  apply (selectedV7207Class a b).mpr
  let g : I × B234 → ℝ × ℝ := fun z =>
    (u z.2,mix234 z.1 (v z.2) z.2.2.val)
  have cg : Continuous g := by unfold g mix234; fun_prop
  refine ⟨{ toFun := fun z => draw234 s (g z).1 (g z).2
            continuous_toFun := (selectedV7234Draw s).comp cg
            map_zero_left := ?_
            map_one_left := ?_
            prop' := ?_ }⟩
  · intro q
    simp [g,mix234,l]
  · intro q
    simp [g,mix234,r]
  intro t q hq
  change down230 (s.val (tri234 _ _)) = eval207 a q
  rw [selectedV7207Wall a q hq,selectedV7234Outside s _ _ (h q hq t),selectedV7230Point]

theorem selectedV7234Middle (s : Red234) :
    ∃ b : Loop207 selectedV7128Base, ∀ q, eval207 b q = draw234 s q.1.val q.2.val := by
  let g : C(B234,_) := ⟨fun q => draw234 s q.1.val q.2.val,
    (selectedV7234Draw s).comp ((continuous_subtype_val.comp continuous_fst).prodMk
      (continuous_subtype_val.comp continuous_snd))⟩
  obtain ⟨b,e⟩ := selectedV7207Represent (y := selectedV7128Base) g (by
    intro q h
    change down230 (s.val (tri234 q.1.val q.2.val)) = _
    rw [selectedV7234Outside,selectedV7230Point]
    rintro ⟨i,j,k⟩
    rcases h with (h|h)|(h|h)
    · rw [h] at i
      exact (lt_irrefl (0:ℝ)) i
    · rw [h] at k
      change 1 + q.2.val < 1 at k
      linarith
    · rw [h] at j
      exact (lt_irrefl (0:ℝ)) j
    rw [h] at k
    change q.1.val + 1 < 1 at k
    linarith)
  exact ⟨b,fun q => DFunLike.congr_fun e q⟩

theorem selectedV7234FlatPath (s : Red234) (a b : Loop207 selectedV7128Base)
    (l : ∀ q, eval207 a q = down230 (s.val (top234 q)))
    (r : ∀ q, eval207 b q = draw234 s q.1.val q.2.val) : class207 a = class207 b := by
  have c : Continuous den234 := by unfold den234 radius221 line221; fun_prop
  have h (q : B234) : 0 < den234 q :=
    lt_of_lt_of_le (by norm_num : (0:ℝ) < 1/10) (le_max_left _ _)
  apply selectedV7234Blend s a b (fun q => flat234 (den234 q) q.1)
    (fun q => flat234 (den234 q) q.2) _ _ l r
  · intro q hq t
    have e : den234 q = 1/10 := by
      rw [den234,(selectedV7221Radius q).2.mpr hq]
      norm_num
    rw [e]
    have j := t.property
    rintro ⟨x,y,z⟩
    rcases hq with (k|k)|(k|k) <;> norm_num [k,flat234,line221,mix234] at x y z <;> linarith [j.1,j.2]
  · unfold flat234 line221
    fun_prop (disch := exact fun q => (h q).ne')
  unfold flat234 line221
  fun_prop (disch := exact fun q => (h q).ne')

theorem selectedV7234ConePath (s : Red234) (a b : Loop207 selectedV7128Base)
    (l : ∀ q, eval207 a q = down230 (s.val (disk232 (box232 q.2 q.1))))
    (r : ∀ q, eval207 b q = draw234 s q.1.val q.2.val) : class207 a = class207 b := by
  have e (q : B234) : eval207 a q =
      draw234 s (q.1.val*(1-q.2.val)) (q.1.val*q.2.val) := by
    let y := stdSimplexHomeomorphUnitInterval.symm q.2
    have k : y.val 1 = q.2.val :=
      congrArg Subtype.val (stdSimplexHomeomorphUnitInterval.apply_symm_apply q.2)
    have j := y.property.2
    rw [Fin.sum_univ_two] at j
    let p := disk232 (box232 q.2 q.1)
    have m : p.val 1 = q.1.val*(1-q.2.val) := by
      have d : p.val 1 = q.1.val*y.val 0 := selectedV7232Tail y q.1 0
      rw [d,show y.val 0 = 1-q.2.val by linarith]
    have n : p.val 2 = q.1.val*q.2.val := by
      have d : p.val 2 = q.1.val*y.val 1 := selectedV7232Tail y q.1 1
      rw [d,k]
    rw [l,draw234,← m,← n,selectedV7234Coordinates]
  let u : B234 → ℝ := fun q => q.1.val*(1-q.2.val)
  have cu : Continuous u := by unfold u; fun_prop
  let g : C(B234,_) := ⟨fun q => draw234 s (u q) q.2.val,
    (selectedV7234Draw s).comp (cu.prodMk (continuous_subtype_val.comp continuous_snd))⟩
  obtain ⟨c,hc⟩ := selectedV7207Represent (y := selectedV7128Base) g (by
    intro q h
    change down230 (s.val (tri234 (u q) q.2.val)) = _
    rw [selectedV7234Outside,selectedV7230Point]
    rintro ⟨i,j,k⟩
    unfold u at i k
    rcases h with (h|h)|(h|h)
    · rw [h] at i
      norm_num at i
    · rw [h] at k
      change 1*(1-q.2.val)+q.2.val < 1 at k
      linarith
    · rw [h] at j
      exact (lt_irrefl (0:ℝ)) j
    rw [h] at i
    norm_num at i)
  have m (q : B234) : eval207 c q = draw234 s (u q) q.2.val := DFunLike.congr_fun hc q
  trans class207 c
  · apply selectedV7234Vertical s a c u (fun q => q.1.val*q.2.val) cu (by fun_prop) e m
    intro q hq t
    rintro ⟨x,y,z⟩
    unfold u at x z
    rcases hq with (k|k)|(k|k)
    · rw [k] at x
      norm_num at x
    · rw [k] at z
      norm_num [mix234] at z
      linarith
    · rw [k] at y
      norm_num [mix234] at y
    rw [k] at x
    norm_num at x
  apply selectedV7234Blend s c b u (fun q => q.2.val) cu (by fun_prop) m r
  intro q hq t
  rintro ⟨x,y,z⟩
  unfold u at x z
  rcases hq with (k|k)|(k|k)
  · rw [k] at x
    norm_num [mix234] at x
  · rw [k] at z
    norm_num [mix234] at z
    linarith [mul_nonneg t.property.1 q.2.property.1]
  · rw [k] at y
    norm_num [mix234] at y
  rw [k] at z
  norm_num [mix234] at z
  linarith [mul_nonneg t.property.1 q.1.property.1]

local notation "axisIndex234" => Classical.arbitrary (Fin 2)

def old234 (a : GenLoop (Fin 2) Cover230 base230) : Loop207 selectedV7128Base :=
  GenLoop.toLoop axisIndex234 (loop230 a)

theorem selectedV7234InverseClass (a : GenLoop (Fin 2) Cover230 base230) :
    class207 (old234 a) = -liftIso230 (cls232 (X := target231) a) := by
  apply Additive.toMul.injective
  apply (selectedV7128Shift (X := SSet.toTop.obj KUOS.Architecture.QiC60SharedEdgeV7120.selectedV7120Nerve) selectedV7128Base).injective
  change selectedV7128Shift (X := SSet.toTop.obj KUOS.Architecture.QiC60SharedEdgeV7120.selectedV7120Nerve) selectedV7128Base
    ((selectedV7128Shift (X := SSet.toTop.obj KUOS.Architecture.QiC60SharedEdgeV7120.selectedV7120Nerve) selectedV7128Base).symm (selectedV7128Class (old234 a))) =
    selectedV7128Shift (X := SSet.toTop.obj KUOS.Architecture.QiC60SharedEdgeV7120.selectedV7120Nerve) selectedV7128Base (raw232 (X := SSet.toTop.obj KUOS.Architecture.QiC60SharedEdgeV7120.selectedV7120Nerve) (loop230 a))⁻¹
  rw [MulEquiv.apply_symm_apply,map_inv]
  rfl

def ordered234 (s : Red234) : GenLoop (Fin 2) Cover230 base230 :=
  if axisIndex234 = 0 then transpose234 (loop232 s) else loop232 s

theorem selectedV7234Order (s : Red234) (q : B234) :
    eval207 (old234 (ordered234 s)) q = down230 (s.val (disk232 (box232 q.2 q.1))) := by
  let z : Box232 := Cube.insertAt axisIndex234 (q.1,fun _ => q.2)
  have a : z axisIndex234 = q.1 := by unfold z Cube.insertAt; rw [funSplitAt_symm_apply,dif_pos rfl]
  have b (i : Fin 2) (h : i ≠ axisIndex234) : z i = q.2 := by
    unfold z Cube.insertAt
    rw [funSplitAt_symm_apply,dif_neg h]
  change down230 (ordered234 s z) = _
  by_cases e : axisIndex234 = 0
  · rw [ordered234,if_pos e]
    change down230 (s.val (disk232 (rotate234 0 z))) = _
    rw [e] at a
    rw [(selectedV7234Ends z).1,a,b 1 (by rw [e]; decide)]
  rw [ordered234,if_neg e]
  have j : axisIndex234 = 1 := by omega
  rw [j] at a
  have k : z = box232 q.2 q.1 := by
    funext i
    fin_cases i
    · exact b 0 (Ne.symm e)
    exact a
  rw [k]
  rfl

theorem selectedV7234Signed (s : Red234) :
    hurewicz231 (cls232 (X := target231) (ordered234 s)) = new233 (degree232 s) := by
  obtain ⟨f,e,c⟩ := selectedV7234Upper s
  have a : f pole220 = base230 := e (.inl _)
  obtain ⟨q,d⟩ := selectedV7207Represent (y := selectedV7128Base)
    ((down230.comp f).comp chart221) (by
      intro z hz
      rw [ContinuousMap.comp_apply,selectedV7221Pole hz,ContinuousMap.comp_apply,a]
      exact selectedV7230Point)
  obtain ⟨b,r⟩ := selectedV7234Middle s
  have j := selectedV7234FlatPath s q b (by
    intro z
    rw [d,ContinuousMap.comp_apply,ContinuousMap.comp_apply,selectedV7234Flat s f e]) r
  have k := selectedV7234ConePath s (old234 (ordered234 s)) b (selectedV7234Order s) r
  let u := cls232 (X := target231) (ordered234 s)
  have h : class207 q = liftIso230 (-u) := by
    rw [j,← k,selectedV7234InverseClass,map_neg]
  obtain ⟨z,w,m⟩ := selectedV7230Push (-u) f a q h d.symm
  have g : z = -(cell231 (X := target231) base230 s) := Subtype.ext (w.trans c)
  have l : hurewicz231 (-u) = -new233 (degree232 s) := by
    change categorical231 (singularHurewicz230 (-u)) = -hurewicz232 (X := target231) base230 _
    rw [m,g,selectedV7233Cell]
    change comparison231 target231 ((QuotientAddGroup.mk' (B231 target231)) (-(cell231 (X := target231) base230 s))) = _
    rw [map_neg,map_neg]
    rfl
  rw [map_neg] at l
  exact neg_injective l

theorem selectedV7234Orientation (u : P233) :
    new233 u = if axisIndex234 = 0 then -hurewicz231 u else hurewicz231 u := by
  obtain ⟨s,rfl⟩ := selectedV7232OntoDegree (X := target231) base230 u
  rw [← selectedV7234Signed,ordered234]
  split
  · rw [selectedV7234Swap,map_neg]
    rfl
  rfl

theorem selectedV7234Agreement :
    new233 = hurewicz231 ↔ axisIndex234 = 1 := by
  constructor
  · intro e
    by_contra h
    have k : axisIndex234 = 0 := by omega
    have a := selectedV7234Orientation gen233
    rw [e,if_pos k] at a
    have b := congrArg metric233 a
    rw [map_neg,selectedV7233Calibration,gen233,AddEquiv.apply_symm_apply] at b
    norm_num at b
  intro h
  apply AddEquiv.ext
  intro u
  rw [selectedV7234Orientation,if_neg (by rw [h]; decide)]

def count234 : TwH233 →+ ℤ := number234.toAddMonoidHom.comp tr234

theorem selectedV7234Index :
    ∃ (a : TwH233) (d : ℤ), (d = 1 ∨ d = 2) ∧ count234 a = d ∧
      ∀ x, ∃ n : ℤ, count234 x = n*d := by
  let b := local233 (number234.symm 1)
  have e : count234 b = 2 := by
    change number234 (tr234 (local233 (number234.symm 1))) = 2
    rw [selectedV7234Trace,map_add,AddEquiv.apply_symm_apply]
    norm_num
  by_cases h : ∃ a, count234 a = 1
  · obtain ⟨a,ha⟩ := h
    exact ⟨a,1,Or.inl rfl,ha,fun x => ⟨count234 x,(mul_one _).symm⟩⟩
  refine ⟨b,2,Or.inr rfl,e,?_⟩
  intro x
  let n := count234 x / 2
  have k : count234 x - n*2 ≠ 1 := by
    intro c
    apply h
    refine ⟨x - n • b,?_⟩
    rw [map_sub,map_zsmul,e,zsmul_eq_mul,Int.cast_id]
    exact c
  exact ⟨n,by omega⟩

theorem selectedV7234Split :
    Nonempty ((ℤ × tr234.ker) ≃+ TwH233) := by
  obtain ⟨a,d,h,e,r⟩ := selectedV7234Index
  let f : (ℤ × tr234.ker) →+ TwH233 :=
    { toFun := fun x => x.1 • a + x.2.val
      map_zero' := by change (0 : ℤ) • a + (0 : TwH233) = 0; simp
      map_add' := by
        intro x y
        change (x.1+y.1) • a + (x.2.val+y.2.val) = (x.1 • a+x.2.val) + (y.1 • a+y.2.val)
        rw [add_zsmul]
        abel }
  have k (x : ℤ × tr234.ker) : count234 (f x) = x.1*d := by
    have b : count234 x.2.val = 0 := by
      change number234 (tr234 x.2.val) = 0
      rw [show tr234 x.2.val = 0 from x.2.property,map_zero]
    change count234 (x.1 • a + x.2.val) = _
    rw [map_add,map_zsmul,b,e,zsmul_eq_mul,Int.cast_id,add_zero]
  refine ⟨AddEquiv.ofBijective f ⟨?_,?_⟩⟩
  · intro x y l
    have j := congrArg count234 l
    rw [k,k] at j
    have n : x.1 = y.1 := by rcases h with rfl|rfl <;> omega
    change x.1 • a + x.2.val = y.1 • a + y.2.val at l
    rw [n] at l
    have b := congrArg (fun v : TwH233 => -(y.1 • a) + v) l
    simp only [neg_add_cancel_left] at b
    exact Prod.ext n (Subtype.ext b)
  intro x
  obtain ⟨n,j⟩ := r x
  have b : tr234 (x - n • a) = 0 := by
    apply number234.injective
    rw [map_zero]
    change count234 (x - n • a) = 0
    rw [map_sub,map_zsmul,e,j,zsmul_eq_mul,Int.cast_id,sub_self]
  exact ⟨(n,⟨x - n • a,b⟩),show n • a + (x - n • a) = x by abel⟩

section DimensionThree
variable (o : X) [SimplyConnectedSpace X]

theorem selectedV7234First (q : Sim231 X 3) :
    ∃ F : C(Cylinder231 3,X), (∀ y, F (0,y) = q y) ∧
      ∀ i t y, F (t,face228 i y) = F231 o (face231 q i) (t,y) := by
  have e (i j : Fin 3) (h : i ≤ j) :
      face231 (face231 q j.succ) i = face231 (face231 q i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg q (selectedV7228Square i j h p))
  apply selectedV7231Extend q
  · exact fun i => (selectedV7231Triangle o (face231 q i)).choose_spec.1
  intro i j h t p
  unfold F231
  rw [(selectedV7231Triangle o _).choose_spec.2.1,(selectedV7231Triangle o _).choose_spec.2.1,e i j h]

def end234 {n : ℕ} (F : C(Cylinder231 n,X)) : Sim231 X n :=
  ⟨fun y => F (1,y),F.continuous.comp (continuous_const.prodMk continuous_id)⟩

theorem selectedV7234Skeleton (s : Sim231 X 4) :
    ∃ H : C(Cylinder231 4,X), (∀ y, H (0,y) = s y) ∧
      ∀ i, walls234 o (face231 (end234 H) i) := by
  let A (i : Fin 5) := (selectedV7234First o (face231 s i)).choose
  have e (i j : Fin 4) (h : i ≤ j) :
      face231 (face231 s j.succ) i = face231 (face231 s i.castSucc) j :=
    ContinuousMap.ext (fun p => congrArg s (selectedV7228Square i j h p))
  obtain ⟨H,l,r⟩ := selectedV7231Extend s A
    (fun i => (selectedV7234First o _).choose_spec.1) (by
      intro i j h t y
      unfold A
      rw [(selectedV7234First o _).choose_spec.2,(selectedV7234First o _).choose_spec.2,e i j h])
  refine ⟨H,l,?_⟩
  intro i j
  have k : face231 (face231 (end234 H) i) j = normal231 o (face231 (face231 s i) j) :=
    ContinuousMap.ext fun y => (r i 1 (face228 j y)).trans
      ((selectedV7234First o _).choose_spec.2 j 1 y)
  rw [k]
  exact selectedV7231Reduced o _

theorem selectedV7234Normalize [Subsingleton (Pi232 o)] (s : Sim231 X 4) :
    ∃ H G : C(Cylinder231 4,X), (∀ y, H (0,y) = s y) ∧
      (∀ y, G (0,y) = H (1,y)) ∧ ∀ i, Reduced234 o (face231 (end234 G) i) := by
  obtain ⟨H,l,a⟩ := selectedV7234Skeleton o s
  obtain ⟨G,m,r⟩ := selectedV7234Four o (end234 H) a
  refine ⟨H,G,l,m,?_⟩
  intro i
  have k : face231 (end234 G) i = normalized234 o (face231 (end234 H) i) (a i) :=
    ContinuousMap.ext fun y => r i 1 y
  rw [k]
  exact selectedV7234Reduced o _ _

end DimensionThree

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
#print axioms selectedV7234Paste
#print axioms selectedV7234Surface
#print axioms selectedV7234Compare
#print axioms selectedV7234Family
#print axioms selectedV7234SquarePath
#print axioms selectedV7234Transfer
#print axioms selectedV7234Chain
#print axioms selectedV7234Double
#print axioms selectedV7234Trace
#print axioms selectedV7234Injective
#print axioms selectedV7234Kernel
#print axioms selectedV7234Shrink
#print axioms selectedV7234Fill
#print axioms selectedV7234Reduced
#print axioms selectedV7234Four
#print axioms selectedV7234Tri
#print axioms selectedV7234Coordinates
#print axioms selectedV7234Outside
#print axioms selectedV7234Small
#print axioms selectedV7234Ray
#print axioms selectedV7234Hit
#print axioms selectedV7234Upper
#print axioms selectedV7234Flat
#print axioms selectedV7234Draw
#print axioms selectedV7234Blend
#print axioms selectedV7234Vertical
#print axioms selectedV7234Middle
#print axioms selectedV7234FlatPath
#print axioms selectedV7234ConePath
#print axioms selectedV7234InverseClass
#print axioms selectedV7234Order
#print axioms selectedV7234Signed
#print axioms selectedV7234Orientation
#print axioms selectedV7234Agreement
#print axioms selectedV7234Index
#print axioms selectedV7234Split
#print axioms selectedV7234First
#print axioms selectedV7234Skeleton
#print axioms selectedV7234Normalize
end
end KUOS.Architecture.QiC60KanV7234
