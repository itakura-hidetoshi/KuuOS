namespace Madhyamaka.Ch20V01

/-- A transition indexed by one aspect of one fixed candidate. -/
def NewAt {A : Type} (before after : A → Prop) (a : A) : Prop :=
  ¬ before a ∧ after a

theorem priorBlocksSameNovelty {A : Type} {before after : A → Prop} {a : A}
    (h : before a) : ¬ NewAt before after a :=
  fun n => n.1 h

theorem priorDoesNotBlockOtherAspect {A : Type} {before after : A → Prop}
    {identity visible : A} (h : before identity)
    (nv : ¬ before visible) (yes : after visible) :
    ¬ NewAt before after identity ∧ NewAt before after visible :=
  ⟨priorBlocksSameNovelty h, ⟨nv, yes⟩⟩

inductive Aspect where
  | determinate | manifest

def prior : Aspect → Prop
  | .determinate => True
  | .manifest => False

def later (_ : Aspect) : Prop := True

theorem manifestationWitness :
    prior .determinate ∧ NewAt prior later .manifest ∧
    ¬ NewAt prior later .determinate :=
  ⟨True.intro, ⟨fun h => h, True.intro⟩, priorBlocksSameNovelty True.intro⟩

structure Assembly where
  gathered : Prop
  capable : Prop
  preexisting : Prop
  observed : Prop

def poised : Assembly := ⟨True, True, False, False⟩

theorem readinessWithoutPreexistence :
    poised.gathered ∧ poised.capable ∧ ¬ poised.preexisting :=
  ⟨True.intro, True.intro, fun h => h⟩

theorem readinessWithoutObservation :
    poised.gathered ∧ poised.capable ∧ ¬ poised.observed :=
  ⟨True.intro, True.intro, fun h => h⟩

theorem laterFromReadinessNeedsBridge (x : Assembly) (result : Prop)
    (bridge : x.gathered → x.capable → result)
    (hg : x.gathered) (hc : x.capable) : result := bridge hg hc

/-- Prior status is indexed by both the assembly and the target. -/
theorem priorInSelectedAssemblyBlocks {C A : Type}
    {before after : C → A → Prop} {c : C} {a : A}
    (h : before c a) : ¬ NewAt (before c) (after c) a :=
  priorBlocksSameNovelty h

def assemblyPrior : Bool → Aspect → Prop
  | false => prior
  | true => fun _ => False

theorem priorElsewhereDoesNotBlock :
    assemblyPrior false .determinate ∧
    NewAt (assemblyPrior true) later .determinate :=
  ⟨True.intro, ⟨fun h => h, True.intro⟩⟩

/-- Location before the transition is not a witness of production by it. -/
def caused (_ : Bool) (_ : Aspect) : Prop := False

theorem locationWithoutProduction :
    assemblyPrior false .determinate ∧ ¬ caused false .determinate :=
  ⟨True.intro, fun h => h⟩

structure Trace where
  existsAt : Bool → Prop
  inAssembly : Bool → Bool → Prop
  manifest : Bool → Prop
  produces : Bool → Prop

def stableVisible : Trace :=
  ⟨fun _ => True, fun _ t => t = true, fun t => t = true, fun _ => False⟩

theorem manifestationAndPlacementWithoutProduction :
    stableVisible.existsAt false ∧ stableVisible.existsAt true ∧
    (¬ stableVisible.manifest false ∧ stableVisible.manifest true) ∧
    (¬ stableVisible.inAssembly false false ∧ stableVisible.inAssembly false true) ∧
    ¬ stableVisible.produces false :=
  ⟨True.intro, True.intro, ⟨Bool.noConfusion, rfl⟩,
    ⟨Bool.noConfusion, rfl⟩, fun h => h⟩

#print axioms priorBlocksSameNovelty
#print axioms priorDoesNotBlockOtherAspect
#print axioms manifestationWitness
#print axioms readinessWithoutPreexistence
#print axioms readinessWithoutObservation
#print axioms laterFromReadinessNeedsBridge

#print axioms priorInSelectedAssemblyBlocks
#print axioms priorElsewhereDoesNotBlock
#print axioms locationWithoutProduction

#print axioms manifestationAndPlacementWithoutProduction

end Madhyamaka.Ch20V01
