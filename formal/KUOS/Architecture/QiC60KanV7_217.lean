import KUOS.Architecture.QiC60KanV7_216

/-! Relative filling from finite lower-dimensional data and the mapping path of evaluation.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60KanV7217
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

local notation "Z₁₇" => SSet.toTop.obj
local notation "V₆" => _root_.stdSimplex.vertex
variable {B X Y : SSet.{0}} {n m : ℕ}

/-- At dimension n the input only uses maps between ordinals of length at most n+1. -/
def fill217 (p : X ⟶ Y) : Prop :=
  ∀ (n : ℕ) (y : Y _⦋n⦌)
    (a : ∀ m : ℕ, m < n → (⦋m⦌ ⟶ ⦋n⦌) → X _⦋m⦌),
    (∀ m h f, p.app _ (a m h f) = Y.map f.op y) →
    (∀ m h f k l (g : ⦋k⦌ ⟶ ⦋m⦌), X.map g.op (a m h f) = a k l (g ≫ f)) →
    ∃ x : X _⦋n⦌, p.app _ x = y ∧ ∀ m h (f : ⦋m⦌ ⟶ ⦋n⦌), X.map f.op x = a m h f

abbrev Graph217 (B X : SSet.{0}) := ∀ n : ℕ, B _⦋n⦌ → X _⦋n⦌ → Prop

structure Good217 (p : X ⟶ Y) (u : B ⟶ Y) (R : Graph217 B X) : Prop where
  over : ∀ n b x, R n b x → p.app _ x = u.app _ b
  single : ∀ n b x z, R n b x → R n b z → x = z
  pull : ∀ n b x, R n b x → ∀ m (f : ⦋m⦌ ⟶ ⦋n⦌), R m (B.map f.op b) (X.map f.op x)

variable {p : X ⟶ Y} {u : B ⟶ Y} {R : Graph217 B X}

theorem selectedV7217Max (h : Good217 p u R) :
    ∃ M, R ≤ M ∧ Maximal (Good217 p u) M := by
  apply zorn_le_nonempty₀ {Q | Good217 p u Q} _ R h
  intro c hc chain _ _
  let W : Graph217 B X := fun n b x => ∃ Q ∈ c, Q n b x
  refine ⟨W,?_,fun Q a n b x e => ⟨Q,a,e⟩⟩
  change Good217 p u W
  constructor
  · rintro n b x ⟨Q,a,e⟩
    exact (show Good217 p u Q from hc a).over n b x e
  · rintro n b x z ⟨Q,a,e⟩ ⟨S,d,k⟩
    have v : Q ≤ S ∨ S ≤ Q := by
      by_cases t : Q = S
      · exact Or.inl (le_of_eq t)
      exact chain a d t
    rcases v with v|v
    · exact (show Good217 p u S from hc d).single n b x z (v n b x e) k
    exact (show Good217 p u Q from hc a).single n b x z e (v n b z k)
  rintro n b x ⟨Q,a,e⟩ m f
  exact ⟨Q,a,(show Good217 p u Q from hc a).pull n b x e m f⟩

theorem selectedV7217Factor (f : ⦋m⦌ ⟶ ⦋n⦌) (h : ¬ Epi f) :
    ∃ (k : ℕ) (_ : k < n) (a : ⦋m⦌ ⟶ ⦋k⦌) (b : ⦋k⦌ ⟶ ⦋n⦌), a ≫ b = f := by
  have v : ⦋n⦌ ≠ image f := by
    intro e
    have z : ∀ (D : SimplexCategory) (_ : ⦋n⦌ = D) (i : D ⟶ ⦋n⦌) [Mono i], Epi i := by
      rintro _ rfl i _
      rw [SimplexCategory.eq_id_of_mono i]
      infer_instance
    haveI := z _ e (image.ι f)
    exact h (by rw [← image.fac f]; infer_instance)
  exact ⟨(image f).len,SimplexCategory.len_lt_of_mono (image.ι f) v,
    factorThruImage f,image.ι f,image.fac f⟩

theorem selectedV7217Fresh (h : Good217 p u R) (b : B _⦋n⦌)
    (miss : ¬ ∃ x, R n b x) (f : ⦋m⦌ ⟶ ⦋n⦌) [Epi f] :
    ¬ ∃ x, R m (B.map f.op b) x := by
  rintro ⟨x,e⟩
  obtain ⟨⟨s⟩⟩ := isSplitEpi_of_epi f
  have w := h.pull _ _ _ e n s.section_
  have k : B.map s.section_.op (B.map f.op b) = b := by
    rw [← comp_apply,← B.map_comp,← op_comp,SplitEpi.id,op_id,B.map_id,id_apply]
  rw [k] at w
  exact miss ⟨_,w⟩

def add217 (R : Graph217 B X) (b : B _⦋n⦌) (x : X _⦋n⦌) : Graph217 B X :=
  fun m c z => R m c z ∨ ∃ f : ⦋m⦌ ⟶ ⦋n⦌, Epi f ∧ c = B.map f.op b ∧ z = X.map f.op x

theorem selectedV7217Step (h : Good217 p u R) (b : B _⦋n⦌)
    (miss : ¬ ∃ x, R n b x) (nd : b ∈ B.nonDegenerate n) (x : X _⦋n⦌)
    (e : p.app _ x = u.app _ b)
    (bd : ∀ m : ℕ, m < n → ∀ f : ⦋m⦌ ⟶ ⦋n⦌, R m (B.map f.op b) (X.map f.op x)) :
    Good217 p u (add217 R b x) := by
  constructor
  · rintro m c z (w|⟨f,_,rfl,rfl⟩)
    · exact h.over _ _ _ w
    exact (ConcreteCategory.congr_hom (p.naturality f.op) x).trans
      ((congrArg (fun y => Y.map f.op y) e).trans
        (ConcreteCategory.congr_hom (u.naturality f.op) b).symm)
  · rintro m c z t w k
    rcases w with w|⟨f,hf,rfl,rfl⟩
    · rcases k with k|⟨g,hg,rfl,rfl⟩
      · exact h.single _ _ _ _ w k
      exact (selectedV7217Fresh h b miss g ⟨_,w⟩).elim
    rcases k with k|⟨g,_,a,rfl⟩
    · exact (selectedV7217Fresh h b miss f ⟨_,k⟩).elim
    have d := B.unique_nonDegenerate_map (B.map f.op b) f ⟨b,nd⟩ rfl g ⟨b,nd⟩ a
    rw [d]
  rintro m c z (w|⟨f,_,rfl,rfl⟩) k g
  · exact Or.inl (h.pull _ _ _ w _ g)
  have t (D : SSet.{0}) (y : D _⦋n⦌) :
      D.map g.op (D.map f.op y) = D.map (g ≫ f).op y := by
    rw [op_comp,D.map_comp]
    rfl
  rw [t,t]
  by_cases a : Epi (g ≫ f)
  · exact Or.inr ⟨_,a,rfl,rfl⟩
  obtain ⟨j,l,v,w,d⟩ := selectedV7217Factor _ a
  have z := h.pull _ _ _ (bd j l w) k v
  rw [← d,op_comp,B.map_comp,X.map_comp]
  exact Or.inl z

theorem selectedV7217Total (hp : fill217 p) (h : Maximal (Good217 p u) R) :
    ∀ n b, ∃ x, R n b x := by
  intro n
  induction n using Nat.strong_induction_on with
  | h n ih =>
    intro b
    by_contra miss
    have nd : b ∈ B.nonDegenerate n := by
      rw [B.mem_nonDegenerate_iff_notMem_degenerate,B.mem_degenerate_iff]
      rintro ⟨m,l,f,_,c,rfl⟩
      obtain ⟨x,w⟩ := ih m l c
      exact miss ⟨_,h.1.pull _ _ _ w _ f⟩
    have known : ∀ m : ℕ, m < n → ∀ f : ⦋m⦌ ⟶ ⦋n⦌, ∃ x, R m (B.map f.op b) x :=
      fun m l _ => ih m l _
    choose a ha using known
    obtain ⟨x,e,w⟩ := hp n (u.app _ b) a (fun m l f =>
      (h.1.over _ _ _ (ha m l f)).trans (ConcreteCategory.congr_hom (u.naturality f.op) b)) (by
        intro m l f k j g
        have d := h.1.pull _ _ _ (ha m l f) k g
        rw [← comp_apply,← B.map_comp,← op_comp] at d
        exact h.1.single _ _ _ _ d (ha k j (g ≫ f)))
    have ok := selectedV7217Step h.1 b miss nd x e (by
      intro m l f
      rw [w m l f]
      exact ha m l f)
    have v : add217 R b x ≤ R := h.2 ok (fun _ _ _ k => Or.inl k)
    exact miss ⟨x,v n b x (Or.inr ⟨𝟙 _,inferInstance,by simp,by simp⟩)⟩

theorem selectedV7217Extend (hp : fill217 p) (h : Good217 p u R) :
    ∃ G : B ⟶ X, G ≫ p = u ∧ ∀ n b x, R n b x → G.app (op ⦋n⦌) b = x := by
  obtain ⟨M,l,k⟩ := selectedV7217Max h
  choose a ha using selectedV7217Total hp k
  let G : B ⟶ X := {
    app := fun i => TypeCat.ofHom (a i.unop.len)
    naturality := by
      intro i j f
      obtain ⟨⟨n⟩⟩ := i
      obtain ⟨⟨m⟩⟩ := j
      apply ConcreteCategory.hom_ext
      intro b
      exact k.1.single _ _ _ _ (ha m (B.map f b)) (k.1.pull _ _ _ (ha n b) m f.unop) }
  refine ⟨G,?_,fun n b x w => k.1.single _ _ _ _ (ha n b) (l n b x w)⟩
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro b
  exact k.1.over _ _ _ (ha n b)

open CategoryTheory.CartesianMonoidalCategory

def ends217 (a b : B ⟶ X) : Graph217 (B ⊗ T₁) X :=
  fun n z x =>
    (z = (SSet.ι₀ : B ⟶ B ⊗ T₁).app (op ⦋n⦌) z.1 ∧ x = a.app _ z.1) ∨
    (z = (SSet.ι₁ : B ⟶ B ⊗ T₁).app (op ⦋n⦌) z.1 ∧ x = b.app _ z.1)

theorem selectedV7217Ends (a b : B ⟶ X) (e : a ≫ p = b ≫ p) :
    Good217 p (fst B T₁ ≫ a ≫ p) (ends217 a b) := by
  constructor
  · rintro n z x (⟨_,rfl⟩|⟨_,rfl⟩)
    · rfl
    exact ConcreteCategory.congr_hom (NatTrans.congr_app e.symm _) z.1
  · intro n z x y w k
    have d (r : z = (SSet.ι₀ : B ⟶ B ⊗ T₁).app _ z.1)
        (s : z = (SSet.ι₁ : B ⟶ B ⊗ T₁).app _ z.1) : False := by
      have t : (0 : Fin 2) = 1 :=
        congrArg (fun q : (B ⊗ T₁) _⦋n⦌ => SSet.stdSimplex.asOrderHom q.2 0) (r.symm.trans s)
      exact zero_ne_one t
    rcases w with ⟨r,rfl⟩|⟨r,rfl⟩ <;> rcases k with ⟨s,rfl⟩|⟨s,rfl⟩
    · rfl
    · exact (d r s).elim
    · exact (d s r).elim
    · rfl
  intro n z x w m f
  rcases w with ⟨r,rfl⟩|⟨r,rfl⟩
  · exact Or.inl ⟨(congrArg (fun q => (B ⊗ T₁).map f.op q) r).trans
      (ConcreteCategory.congr_hom ((SSet.ι₀ : B ⟶ B ⊗ T₁).naturality f.op) z.1).symm,
      (ConcreteCategory.congr_hom (a.naturality f.op) z.1).symm⟩
  exact Or.inr ⟨(congrArg (fun q => (B ⊗ T₁).map f.op q) r).trans
      (ConcreteCategory.congr_hom ((SSet.ι₁ : B ⟶ B ⊗ T₁).naturality f.op) z.1).symm,
      (ConcreteCategory.congr_hom (b.naturality f.op) z.1).symm⟩

theorem selectedV7217Cylinder (hp : fill217 p) (a b : B ⟶ X) (e : a ≫ p = b ≫ p) :
    ∃ G : B ⊗ T₁ ⟶ X, SSet.ι₀ ≫ G = a ∧ SSet.ι₁ ≫ G = b ∧ G ≫ p = fst B T₁ ≫ a ≫ p := by
  obtain ⟨G,w,k⟩ := selectedV7217Extend hp (selectedV7217Ends a b e)
  refine ⟨G,?_,?_,w⟩
  · apply NatTrans.ext
    funext i
    obtain ⟨⟨n⟩⟩ := i
    apply ConcreteCategory.hom_ext
    intro x
    exact k n ((SSet.ι₀ : B ⟶ B ⊗ T₁).app _ x) _ (Or.inl ⟨rfl,rfl⟩)
  apply NatTrans.ext
  funext i
  obtain ⟨⟨n⟩⟩ := i
  apply ConcreteCategory.hom_ext
  intro x
  exact k n ((SSet.ι₁ : B ⟶ B ⊗ T₁).app _ x) _ (Or.inr ⟨rfl,rfl⟩)

theorem selectedV7217Hom {D E : TopCat.{0}} (q : D ⟶ E)
    (hp : fill217 (TopCat.toSSet.map q)) (a b : Z₁₇ B ⟶ D) (w : a ≫ q = b ≫ q) :
    ContinuousMap.Homotopic a.hom b.hom := by
  let L := sSetTopAdj.homEquiv B D
  have e : L a ≫ TopCat.toSSet.map q = L b ≫ TopCat.toSSet.map q := by
    unfold L
    rw [← sSetTopAdj.homEquiv_naturality_right,← sSetTopAdj.homEquiv_naturality_right,w]
  obtain ⟨G,l,r,_⟩ := selectedV7217Cylinder hp _ _ e
  let H := (sSetTopAdj.homEquiv (B ⊗ T₁) D).symm G
  have k (i : B ⟶ B ⊗ T₁) (c : Z₁₇ B ⟶ D) (t : i ≫ G = L c) :
      SSet.toTop.map i ≫ H = c := by
    unfold H
    rw [← sSetTopAdj.homEquiv_naturality_left_symm,t]
    exact L.symm_apply_apply _
  let j : _root_.stdSimplex ℝ (Fin 2) ≃ₜ I := stdSimplexHomeomorphUnitInterval
  have h₀ : j (V₆ 0) = 0 := stdSimplexHomeomorphUnitInterval_zero
  have h₁ : j (V₆ 1) = 1 := stdSimplexHomeomorphUnitInterval_one
  refine ⟨{ toFun := fun z => H (cyl214 B (z.2,j.symm z.1))
            continuous_toFun := H.hom.continuous.comp ((cyl214 B).continuous.comp
              (continuous_snd.prodMk (j.symm.continuous.comp continuous_fst)))
            map_zero_left := ?_
            map_one_left := ?_ }⟩
  · intro x
    rw [← h₀,j.symm_apply_apply,(selectedV7214Ends x).1]
    exact ConcreteCategory.congr_hom (k _ _ l) x
  intro x
  rw [← h₁,j.symm_apply_apply,(selectedV7214Ends x).2]
  exact ConcreteCategory.congr_hom (k _ _ r) x

/-- Mapping path replacement avoids assuming that evaluation itself is a fibration. -/
abbrev Path217 (K : SSet.{0}) :=
  {z : Z₁₇ (sing211 K) × C(I,Z₁₇ K) // z.2 0 = eval216 K z.1}

def enter217 (K : SSet.{0}) : Z₁₇ (sing211 K) ⟶ TopCat.of (Path217 K) :=
  TopCat.ofHom (⟨fun x => ⟨(x,ContinuousMap.const I (eval216 K x)),rfl⟩,by
    apply Continuous.subtype_mk
    apply Continuous.prodMk continuous_id
    apply ContinuousMap.continuous_of_continuous_uncurry
    exact (eval216 K).hom.continuous.comp continuous_fst⟩ :
      C(Z₁₇ (sing211 K),Path217 K))

def exit217 (K : SSet.{0}) : TopCat.of (Path217 K) ⟶ Z₁₇ K :=
  TopCat.ofHom (⟨fun z => z.val.2 1,by fun_prop⟩ : C(Path217 K,Z₁₇ K))

def forget217 (K : SSet.{0}) : C(Path217 K,Z₁₇ (sing211 K)) :=
  ⟨fun z => z.val.1,by fun_prop⟩

abbrev local217 (K : SSet.{0}) := fill217 (TopCat.toSSet.map (exit217 K))

theorem selectedV7217Evaluation (K : SSet.{0}) :
    enter217 K ≫ exit217 K = eval216 K := by
  apply ConcreteCategory.hom_ext
  intro x
  rfl

theorem selectedV7217Contract (K : SSet.{0}) (h : local217 K) :
    ContinuousMap.Homotopic ((SSet.toTop.map (unit211 K)).hom.comp (eval216 K).hom)
      (ContinuousMap.id (Z₁₇ (sing211 K))) := by
  have w : (eval216 K ≫ SSet.toTop.map (unit211 K) ≫ enter217 K) ≫ exit217 K =
      enter217 K ≫ exit217 K := by
    rw [Category.assoc,Category.assoc,selectedV7217Evaluation,
      selectedV7216Triangle,Category.comp_id]
  have r := selectedV7217Hom (B := sing211 K) (exit217 K) h _ _ w
  exact (ContinuousMap.Homotopic.refl (forget217 K)).comp r

def equivalence217 (K : SSet.{0}) (h : local217 K) :
    ContinuousMap.HomotopyEquiv (Z₁₇ (sing211 K)) (Z₁₇ K) where
  toFun := (eval216 K).hom
  invFun := (SSet.toTop.map (unit211 K)).hom
  left_inv := selectedV7217Contract K h
  right_inv := by
    have w : (eval216 K).hom.comp (SSet.toTop.map (unit211 K)).hom =
        ContinuousMap.id (Z₁₇ K) := by
      apply ContinuousMap.ext
      intro x
      exact ConcreteCategory.congr_hom (selectedV7216Triangle K) x
    rw [w]
    exact ContinuousMap.Homotopic.refl _

theorem selectedV7217Right (h : local217 N₆) : right214 decoder215 :=
  selectedV7216FromCounit (equivalence217 N₆ h) rfl

theorem selectedV7217Kernel (h : local217 N₆) : Subsingleton zeroFibre215 :=
  selectedV7215Kernel.mp (selectedV7217Right h)

theorem selectedV7217Comparison (h : local217 N₆) (f : B ⟶ bar207) :
    Function.Bijective (compare214 f) :=
  selectedV7215Right.mp (selectedV7217Right h) B f

theorem selectedV7217Classification (h : local217 N₆) {f : B ⟶ bar207} (s : Lift210 f) :
    Function.Bijective (invariant214 decoder215 s) :=
  selectedV7214Classification decoder215 selectedV7215Left (selectedV7217Right h) s

#print axioms selectedV7217Max
#print axioms selectedV7217Factor
#print axioms selectedV7217Fresh
#print axioms selectedV7217Step
#print axioms selectedV7217Total
#print axioms selectedV7217Extend
#print axioms selectedV7217Ends
#print axioms selectedV7217Cylinder
#print axioms selectedV7217Hom
#print axioms selectedV7217Evaluation
#print axioms selectedV7217Contract
#print axioms selectedV7217Right
#print axioms selectedV7217Kernel
#print axioms selectedV7217Comparison
#print axioms selectedV7217Classification
end
end KUOS.Architecture.QiC60KanV7217
