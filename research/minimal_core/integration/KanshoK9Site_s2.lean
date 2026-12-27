import K8Site
open K6Site CategoryTheory Opposite R85CE R85CFSite KanshoK4 K7Site
open scoped CategoryTheory.Bicategory CategoryTheory.Pseudofunctor.StrongTrans
open Kuu.F112.Physical (Polygon)
namespace K9Site
noncomputable section
set_option autoImplicit false
set_option maxHeartbeats 16000000
set_option maxRecDepth 16384
set_option backward.isDefEq.respectTransparency false

variable {X : Type} (D : X → X → Prop) {U : Set X}
abbrev At (V : Over U) := {q : X × X // D q.1 q.2 ∧ q.1 ∈ V.left ∧ q.2 ∈ V.left}
def push {V W : Over U} (f : W ⟶ V) (q : At D W) : At D V :=
  ⟨q.val,q.property.1,leOfHom f.left q.property.2.1,leOfHom f.left q.property.2.2⟩

def point (V : Over U) (q : At D V) : Over U :=
  Over.mk ((incl (A := asSet (pair q.val.1 q.val.2)) (B := V.left)
    (maximal D V.left _ _ q.property.1 q.property.2.1 q.property.2.2)) ≫ V.hom)
def slot (V : Over U) (q : At D V) : point D V q ⟶ V :=
  Over.homMk (incl (maximal D V.left _ _ q.property.1 q.property.2.1 q.property.2.2)) rfl
def inside (V : Over U) (q : At D V) : At D (point D V q) :=
  ⟨q.val,q.property.1,Or.inl rfl,Or.inr rfl⟩

theorem requiredSlot (V : Over U) (S : Sieve V) (h : S ∈ ((topology D).over U) V)
    (q : At D V) : S (slot D V q) := by
  have cov : Sieve.overEquiv V S ∈ topology D V.left := h
  obtain ⟨f,hf⟩ := cov _ _ q.property.1 q.property.2.1 q.property.2.2
  have e : Sieve.overEquiv V S (slot D V q).left := by
    rw [Subsingleton.elim (slot D V q).left f]
    exact hf
  have k := (Sieve.overEquiv_symm_iff (Sieve.overEquiv V S) (slot D V q)).mpr e
  rw [Equiv.symm_apply_apply] at k
  exact k

structure Coordinates (P : (Over U)ᵒᵖ ⥤ Type) where
  Value : X × X → Type
  read : ∀ V : Over U, P.obj (op V) ≃ ((q : At D V) → Value q.val)
  restrict : ∀ {V W : Over U} (f : W ⟶ V) (a : P.obj (op V)) (q : At D W),
    read W (P.map f.op a) q = read V a (push D f q)

theorem actualDescent (P : (Over U)ᵒᵖ ⥤ Type) (c : Coordinates D P) :
    Presieve.IsSheaf ((topology D).over U) P := by
  intro V S cov x hx
  let part := fun q : At D V => x (slot D V q) (requiredSlot D V S cov q)
  let data := fun q : At D V => c.read _ (part q) (inside D V q)
  let a := (c.read V).symm data
  have reads : c.read V a = data := (c.read V).apply_symm_apply data
  refine ⟨a,?_,?_⟩
  · intro W f hf
    apply (c.read W).injective
    funext q
    rw [c.restrict,reads]
    let u := push D f q
    let g : point D V u ⟶ W := Over.homMk
      (incl (A := asSet (pair q.val.1 q.val.2)) (B := W.left)
        (maximal D W.left _ _ q.property.1 q.property.2.1 q.property.2.2)) (Subsingleton.elim _ _)
    have e := hx g (𝟙 (point D V u)) hf (requiredSlot D V S cov u)
      (by ext; apply Subsingleton.elim)
    have k := congrArg (fun b => c.read (point D V u) b (inside D V u)) e
    dsimp only at k
    rw [c.restrict,c.restrict] at k
    exact k.symm
  · intro b hb
    apply (c.read V).injective
    rw [reads]
    funext q
    have e := hb (slot D V q) (requiredSlot D V S cov q)
    have k := congrArg (fun z => c.read _ z (inside D V q)) e
    dsimp only at k
    rw [c.restrict] at k
    exact k

def raw (B : Set X) (T : X × X → Type) : (Over B)ᵒᵖ ⥤ Type where
  obj W := (q : At D W.unop) → T q.val
  map f := TypeCat.ofHom fun a q => a (push D f.unop q)
  map_id _ := rfl
  map_comp _ _ := rfl

def rawCoordinates (B : Set X) (T : X × X → Type) :
    Coordinates D (raw D B T) where
  Value := T
  read _ := Equiv.refl _
  restrict _ _ _ := rfl

variable (s : KanshoK3.Env) (r : Polygon)
variable (A : Pseudofunctor (LocallyDiscrete (Set (Paths s r))ᵒᵖ) Cat.{0,0})
def Charted := ∀ (B : Set (Paths s r)) (a b : A.obj ⟨op B⟩),
  Nonempty (Coordinates (demand s r) (A.presheafHom a b))
theorem direct (h : Charted s r A) : A.IsPrestack (generatedJ s r) := by
  apply (K8Site.compatibleIff s r A).mpr
  intro B a b
  obtain ⟨c⟩ := h B a b
  exact actualDescent _ _ c

theorem distinct (h : Charted s r A)
    {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩}
    (code : KanshoK3.Reading → (a ⟶ b)) (inj : Function.Injective code) :
    K8Site.apart s r A code := by
  letI := direct s r A h
  exact K8Site.fromOld s r A code inj

def comparison (q : Paths s r × Paths s r) : Type :=
  {b : Bool // b = true → reading s r q.1 = reading s r q.2}

theorem rawDescent (B : Set (Paths s r)) :
    Presieve.IsSheaf ((generatedJ s r).over B)
      (raw (demand s r) B (comparison s r)) :=
  actualDescent _ _ (rawCoordinates _ _ _)

theorem retainNonIso (h : Charted s r A) (B : Set (Paths s r))
    {a b : A.obj ⟨op B⟩} (f : a ⟶ b) (bad : ¬ IsIso f) :
    ¬ IsIso ((KUOS.Architecture.DependentOriginationEtaV126.observe
      (generatedJ s r) A B).map f) := by
  letI := direct s r A h
  exact fun k => bad ((KUOS.Architecture.DependentOriginationEtaV126.prestackDetects
    (generatedJ s r) A B f).mp k)

theorem review (h : Charted s r A)
    {a b : A.obj ⟨op (Set.univ : Set (Paths s r))⟩}
    (code : KanshoK3.Reading → (a ⟶ b)) (inj : Function.Injective code)
    (H : R85CI.Sections (stage s r) → Type) (o : Bool × Bool) :
    attested s r H o ↔ (∀ t : Paths s r, Nonempty (H (siteOf s r t))) ∧
      K5Binding.recheck (generatedJ s r) A (arrow (paired s r) (required s r))
        (atlasFromReview s r) code s r o := by
  letI := direct s r A h
  exact K7Site.stack s r A code inj H o
end
end K9Site
#print axioms K9Site.requiredSlot
#print axioms K9Site.actualDescent
#print axioms K9Site.direct
#print axioms K9Site.distinct
#print axioms K9Site.rawDescent
#print axioms K9Site.retainNonIso
#print axioms K9Site.review
