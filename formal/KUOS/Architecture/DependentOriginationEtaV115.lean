import KUOS.Architecture.DependentOriginationEtaV114

/-! Intermediate covers and the boundary of the live reflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.DependentOriginationEtaV115
open CategoryTheory Opposite
open scoped CategoryTheory.Pseudofunctor.StrongTrans
open KUOS.Architecture.DependentOriginationEtaV31
open KUOS.Architecture.DependentOriginationEtaV52 (rep)
open KUOS.Architecture.DependentOriginationEtaV114
set_option autoImplicit false
set_option warningAsError true
set_option backward.isDefEq.respectTransparency false
set_option maxRecDepth 32768
set_option maxHeartbeats 16000000
noncomputable section
universe u v w z
section General
variable {C : Type u} [Category.{u} C] (T : GrothendieckTopology C)
  (F : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})

abbrev compareCover {x : C} (S : Sieve x) :=
  F.toDescentData (fun i : S.arrows.category => i.obj.hom)

def effective : Prop :=
  ∀ (x : C) (S : Sieve x), S ∈ T x → S ≠ ⊤ → S ≠ ⊥ → (compareCover F S).EssSurj

def glue {A : Type v} {B : Type w} [Category.{u} A] [Category.{z} B] (G : A ⥤ B) : Prop :=
  ∀ (a b : A) (m : G.obj a ⟶ G.obj b), ∃! f : a ⟶ b, G.map f = m

def arrows : Prop :=
  ∀ (x : C) (S : Sieve x), S ∈ T x → S ≠ ⊤ → S ≠ ⊥ → glue (compareCover F S)

theorem comparisonIff {A : Type v} {B : Type w} [Category.{u} A] [Category.{z} B]
    (G : A ⥤ B) : G.IsEquivalence ↔ G.EssSurj ∧ glue G := by
  constructor
  · intro h
    letI : G.IsEquivalence := h
    exact ⟨inferInstance, fun _ _ m => ⟨G.preimage m, G.map_preimage m,
      fun _ e => G.map_injective (e.trans (G.map_preimage m).symm)⟩⟩
  · rintro ⟨e,h⟩
    letI : G.Full := ⟨fun {a b} m => (h a b m).exists⟩
    letI : G.Faithful := ⟨fun {a b f g} k => (h a b (G.map g)).unique k rfl⟩
    exact {}

theorem splitIntermediate : intermediateDescent T F ↔ effective T F ∧ arrows T F := by
  constructor
  · intro h
    exact ⟨fun x S k a b => ((comparisonIff (compareCover F S)).mp
      (h x S k a b).isEquivalence).1, fun x S k a b =>
        ((comparisonIff (compareCover F S)).mp (h x S k a b).isEquivalence).2⟩
  · rintro ⟨e,g⟩ x S k a b
    exact ⟨(comparisonIff (compareCover F S)).mpr ⟨e x S k a b,g x S k a b⟩⟩

theorem splitReflection : (reflectSystem T F).IsStack T ↔
    effective T (reflectSystem T F) ∧ arrows T (reflectSystem T F) :=
  (reflectionIff T F).trans (splitIntermediate T _)

theorem splitSite : sufficientSite T ↔ ∀ A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u},
    effective T (reflectSystem T A) ∧ arrows T (reflectSystem T A) :=
  forall_congr' fun _ => splitIntermediate T _

theorem stillUniversal (A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    (h : A.IsStack T) : (Bicategory.precomp A (diagonal T F)).IsEquivalence :=
  universal T F A h

/-- Modifications between extensions have unique lifts, even before stack membership. -/
theorem liftCells (A : Pseudofunctor (LocallyDiscrete Cᵒᵖ) Cat.{u,u})
    (h : A.IsStack T) : glue (Bicategory.precomp A (diagonal T F)) :=
  ((comparisonIff _).mp (stillUniversal T F A h)).2
end General

/- The walking arrow. A cover must contain every arrow out of false. -/
def point : GrothendieckTopology Bool where
  sieves x := {S | ∀ f : false ⟶ x, S f}
  top_mem' _ _ := trivial
  pullback_stable' _ _ _ f h g := h (g ≫ f)
  transitive' _ _ h R k f := by
    have a := @k false f (h f) (𝟙 false)
    change R (𝟙 false ≫ f) at a
    rwa [Category.id_comp] at a

def edge : false ⟶ true := homOfLE (by decide)

theorem noEmpty (x : Bool) : (⊥ : Sieve x) ∉ point x :=
  fun h => h (homOfLE (show false ≤ x by cases x <;> decide))

def patch : Sieve true where
  arrows := fun {y} _ => y = false
  downward_closed := by
    intro y z f e g
    subst y
    exact le_antisymm (leOfHom g) (by cases z <;> decide)

theorem properPatch : patch ∈ point true ∧ patch ≠ ⊤ ∧ patch ≠ ⊥ := by
  refine ⟨fun _ => rfl, fun h => ?_, fun h => ?_⟩
  · have a : patch (𝟙 true) := by rw [h]; trivial
    exact Bool.noConfusion (show true = false from a)
  · have a : patch edge := rfl
    rw [h] at a
    exact a

abbrev testSystem (b : Bool) := reflectSystem point (rep (op b))

theorem objThin (b y : Bool) : Subsingleton ((testSystem b).obj ⟨op y⟩) := by
  constructor
  intro a c
  funext i
  exact Discrete.ext (Subsingleton.elim _ _)

theorem homThin (b y : Bool) (a c : (testSystem b).obj ⟨op y⟩) :
    Subsingleton (a ⟶ c) := by
  constructor
  intro f g
  funext i
  have thin : ∀ (x z : Discrete (op b ⟶ op y)) (p q : x ⟶ z), p = q :=
    fun _ _ _ _ => Subsingleton.elim _ _
  exact thin (a i) (c i) (f i) (g i)

theorem dataThin (b x : Bool) (S : Sieve x) :
    Subsingleton ((testSystem b).DescentData (fun i : S.arrows.category => i.obj.hom)) := by
  constructor
  rintro ⟨a,f,_,_,_⟩ ⟨c,g,_,_,_⟩
  have e : a = c := funext fun i => (objThin b i.obj.left).elim _ _
  subst c
  have k : f = g := by
    funext y q i j p r h l
    exact (homThin b y _ _).elim _ _
  subst g
  rfl

theorem allGlue (b : Bool) : arrows point (testSystem b) := by
  intro x S _ _ _ a c m
  refine ⟨eqToHom ((objThin b x).elim a c), ?_, fun _ _ => (homThin b x a c).elim _ _⟩
  apply Pseudofunctor.DescentData.hom_ext
  intro i
  exact (homThin b i.obj.left _ _).elim _ _

theorem success : (testSystem true).IsStack point := by
  apply (splitReflection point (rep (op true))).mpr
  refine ⟨?_, allGlue true⟩
  intro x S _ _ _
  constructor
  intro D
  let a : (testSystem true).obj ⟨op x⟩ :=
    fun _ => Discrete.mk (homOfLE (show x ≤ true by cases x <;> decide)).op
  exact ⟨a, ⟨eqToIso ((dataThin true x S).elim _ D)⟩⟩

def localWitness : (testSystem false).DescentData
    (fun i : patch.arrows.category => i.obj.hom) where
  obj i := fun _ => Discrete.mk (homOfLE (show i.obj.left ≤ false from
    le_of_eq (show i.obj.left = false from i.property))).op
  hom := by
    intro y q i j p r _ _
    exact eqToHom ((objThin false y).elim _ _)
  pullHom_hom := by
    intro z y
    intros
    exact (homThin false z _ _).elim _ _
  hom_self := by
    intro y
    intros
    exact (homThin false y _ _).elim _ _
  hom_comp := by
    intro y
    intros
    exact (homThin false y _ _).elim _ _

theorem noGlobal (a : (testSystem false).obj ⟨op true⟩) : False := by
  have e : true ≤ false := leOfHom (a ⟨noEmpty true⟩).as.unop
  exact (by decide : ¬ true ≤ false) e

theorem failedObjects : ¬ effective point (testSystem false) := by
  intro h
  obtain ⟨p,q,r⟩ := properPatch
  have k := h true patch p q r
  obtain ⟨a,_⟩ := k.mem_essImage localWitness
  exact noGlobal a

theorem failedReflection : ¬ (testSystem false).IsStack point :=
  fun h => failedObjects ((splitReflection point (rep (op false))).mp h).1

theorem siteFailure : ¬ sufficientSite point :=
  fun h => failedReflection (allDescent point (rep (op false)) h)
end
#print axioms compareCover
#print axioms effective
#print axioms glue
#print axioms arrows
#print axioms comparisonIff
#print axioms splitIntermediate
#print axioms splitReflection
#print axioms splitSite
#print axioms stillUniversal
#print axioms liftCells
#print axioms point
#print axioms edge
#print axioms noEmpty
#print axioms patch
#print axioms properPatch
#print axioms testSystem
#print axioms objThin
#print axioms homThin
#print axioms dataThin
#print axioms allGlue
#print axioms success
#print axioms localWitness
#print axioms noGlobal
#print axioms failedObjects
#print axioms failedReflection
#print axioms siteFailure
end KUOS.Architecture.DependentOriginationEtaV115
