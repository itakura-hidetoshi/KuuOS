import KUOS.Architecture.QiC60SharedEdgeTypedWhiskeringV6_17

/-!
Qi v6.18 R2 candidate: typed four-cell whiskering in a relative strict presentation.
The original SelectedV613Four terms and their two genuine native realizations
remain intact. Distinct raw horizontal pastings are proved distinct below.
A new, explicit coherence relation declares the two whiskering functor laws
and the Peiffer square, closed under both typed whiskerings. Its compositional
path quotient is a relative presentation, NOT an assertion of a preexisting
geometric five-cell. No equality of raw proofs or global hyperdescent follows.
-/
namespace KUOS.Architecture.QiC60SharedEdgeV618
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV613
open KUOS.Architecture.QiC60SharedEdgeV615
open KUOS.Architecture.QiC60SharedEdgeV616
open KUOS.Architecture.QiC60SharedEdgeV617
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 8192
set_option maxHeartbeats 12000000
noncomputable section
universe v w

/-- The raw non-equality is inherited without identifying proof terms. -/
theorem selectedV618RawPeiffer_ne {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV613HorizontalTarget alpha beta ≠ selectedV613HorizontalSource alpha beta :=
  selectedV617Horizontal_distinct alpha beta

/-- The genuine local whiskerings retain every original boundary. -/
theorem selectedV618Pre_realize (e : Edge) (i j : Bool) {a b c : Fin 9}
    (p : SelectedV613Three a b) {f g : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) :
    selectedV613RealizeFour e i j (.precompose p alpha) =
      .precompose (selectedV613Realize e i j p) (selectedV613RealizeFour e i j alpha) := rfl

theorem selectedV618Post_realize (e : Edge) (i j : Bool) {a b c : Fin 9}
    {f g : SelectedV613Three a b} (alpha : SelectedV613Four f g)
    (p : SelectedV613Three b c) :
    selectedV613RealizeFour e i j (.postcompose alpha p) =
      .postcompose (selectedV613RealizeFour e i j alpha) (selectedV613Realize e i j p) := rfl

theorem selectedV618PeifferImage_both (e : Edge) (i : Bool) {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    ∀ j : Bool,
      (selectedV613RealizeFour e i j (selectedV613HorizontalTarget alpha beta)).toUniversalPeifferRelator =
      (selectedV613RealizeFour e i j (selectedV613HorizontalSource alpha beta)).toUniversalPeifferRelator :=
  fun j => selectedV613HorizontalPeiffer e i j alpha beta

/-- Independently declared, typed presentation relations. No scalar kernel. -/
inductive SelectedV618Coherence : {a b : Fin 9} → {f g : SelectedV613Three a b} →
    SelectedV613Four f g → SelectedV613Four f g → Prop where
  | preIdent {a b c : Fin 9} (p : SelectedV613Three a b) (f : SelectedV613Three b c) :
      SelectedV618Coherence (.precompose p (.ident f)) (.ident (.trans p f))
  | postIdent {a b c : Fin 9} (f : SelectedV613Three a b) (p : SelectedV613Three b c) :
      SelectedV618Coherence (.postcompose (.ident f) p) (.ident (.trans f p))
  | preVert {a b c : Fin 9} (p : SelectedV613Three a b)
      {f g h : SelectedV613Three b c} (alpha : SelectedV613Four f g) (beta : SelectedV613Four g h) :
      SelectedV618Coherence (.precompose p (.trans alpha beta))
        (.trans (.precompose p alpha) (.precompose p beta))
  | postVert {a b c : Fin 9} {f g h : SelectedV613Three a b}
      (alpha : SelectedV613Four f g) (beta : SelectedV613Four g h) (p : SelectedV613Three b c) :
      SelectedV618Coherence (.postcompose (.trans alpha beta) p)
        (.trans (.postcompose alpha p) (.postcompose beta p))
  | peiffer {a b c : Fin 9} {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
      (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
      SelectedV618Coherence (selectedV613HorizontalTarget alpha beta)
        (selectedV613HorizontalSource alpha beta)
  | pre {a b c : Fin 9} (p : SelectedV613Three a b) {f g : SelectedV613Three b c}
      {alpha beta : SelectedV613Four f g} (h : SelectedV618Coherence alpha beta) :
      SelectedV618Coherence (.precompose p alpha) (.precompose p beta)
  | post {a b c : Fin 9} {f g : SelectedV613Three a b}
      {alpha beta : SelectedV613Four f g} (h : SelectedV618Coherence alpha beta)
      (p : SelectedV613Three b c) :
      SelectedV618Coherence (.postcompose alpha p) (.postcompose beta p)

/-- The raw quiver and singleton path are exactly those of certified v6.17. -/
inductive SelectedV618Rel (a b : Fin 9) : {x y : SelectedV617Obj a b} →
    Quiver.Path x y → Quiver.Path x y → Prop where
  | ident (f : SelectedV613Three a b) : SelectedV618Rel a b
      (selectedV617Arrow (.ident f))
      (Quiver.Path.nil : Quiver.Path (⟨f⟩ : SelectedV617Obj a b) ⟨f⟩)
  | compose {f g h : SelectedV613Three a b} (alpha : SelectedV613Four f g)
      (beta : SelectedV613Four g h) :
      SelectedV618Rel a b (selectedV617Arrow (.trans alpha beta))
        ((selectedV617Arrow alpha).comp (selectedV617Arrow beta))
  | coherent {f g : SelectedV613Three a b} {alpha beta : SelectedV613Four f g}
      (h : SelectedV618Coherence alpha beta) :
      SelectedV618Rel a b (selectedV617Arrow alpha) (selectedV617Arrow beta)

def selectedV618Relations (a b : Fin 9) : Kuu.Relations (SelectedV617Obj a b) :=
  fun {_ _} f g => SelectedV618Rel a b f g

abbrev SelectedV618Space (a b : Fin 9) :=
  Kuu.Space (SelectedV617Obj a b) (selectedV618Relations a b)

def selectedV618Project (a b : Fin 9) :
    Kuu.Raw (SelectedV617Obj a b) ⥤ SelectedV618Space a b :=
  Kuu.project (SelectedV617Obj a b) (selectedV618Relations a b)

def selectedV618Object {a b : Fin 9} (f : SelectedV613Three a b) :
    SelectedV618Space a b :=
  (selectedV618Project a b).obj ⟨f⟩

def selectedV618Step {a b : Fin 9} {f g : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) : selectedV618Object f ⟶ selectedV618Object g :=
  (selectedV618Project a b).map (selectedV617Arrow alpha)

theorem selectedV618Step_ident {a b : Fin 9} (f : SelectedV613Three a b) :
    selectedV618Step (.ident f) = 𝟙 (selectedV618Object f) := by
  calc
    _ = (selectedV618Project a b).map
      (Quiver.Path.nil : Quiver.Path (⟨f⟩ : SelectedV617Obj a b) ⟨f⟩) :=
        Kuu.declared_replacement (selectedV618Relations a b) (.ident f)
    _ = _ := (selectedV618Project a b).map_id ⟨f⟩

theorem selectedV618Step_comp {a b : Fin 9} {f g h : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four g h) :
    selectedV618Step (.trans alpha beta) = selectedV618Step alpha ≫ selectedV618Step beta := by
  calc
    _ = (selectedV618Project a b).map
        ((selectedV617Arrow alpha).comp (selectedV617Arrow beta)) :=
      Kuu.declared_replacement (selectedV618Relations a b) (.compose alpha beta)
    _ = _ := (selectedV618Project a b).map_comp _ _

theorem selectedV618Step_coherent {a b : Fin 9} {f g : SelectedV613Three a b}
    {alpha beta : SelectedV613Four f g} (h : SelectedV618Coherence alpha beta) :
    selectedV618Step alpha = selectedV618Step beta :=
  Kuu.declared_replacement (selectedV618Relations a b) (.coherent h)

theorem selectedV618Step_exact {a b : Fin 9} {f g : SelectedV613Three a b}
    (alpha beta : SelectedV613Four f g) :
    selectedV618Step alpha = selectedV618Step beta ↔
      Kuu.Replaceable (selectedV618Relations a b)
        (selectedV617Arrow alpha) (selectedV617Arrow beta) :=
  Kuu.project_exact (selectedV618Relations a b) _ _

def selectedV618Fold {a b : Fin 9} {x : SelectedV617Obj a b} :
    {y : SelectedV617Obj a b} → Quiver.Path x y → SelectedV613Four x.val y.val
  | _, .nil => .ident x.val
  | _, .cons p f => .trans (selectedV618Fold p) f

theorem selectedV618Fold_spec {a b : Fin 9} {x y : SelectedV617Obj a b}
    (p : Quiver.Path x y) :
    selectedV618Step (selectedV618Fold p) = (selectedV618Project a b).map p := by
  induction p with
  | nil => exact selectedV618Step_ident _
  | cons p f ih =>
    calc
      _ = selectedV618Step (selectedV618Fold p) ≫ selectedV618Step f :=
        selectedV618Step_comp _ _
      _ = (selectedV618Project a b).map p ≫
          (selectedV618Project a b).map (selectedV617Arrow f) :=
        congrArg (fun k => k ≫ selectedV618Step f) ih
      _ = _ := ((selectedV618Project a b).map_comp p (selectedV617Arrow f)).symm

theorem selectedV618Step_surjective {a b : Fin 9} (f g : SelectedV613Three a b) :
    Function.Surjective (fun alpha : SelectedV613Four f g => selectedV618Step alpha) := by
  intro q
  refine Quot.inductionOn q ?_
  intro p
  exact ⟨selectedV618Fold p, selectedV618Fold_spec p⟩

/-- The universal receiver must respect the explicitly declared relations. -/
structure SelectedV618Receiver (a b : Fin 9) (C : Type v) [Category.{w} C] where
  obj : SelectedV613Three a b → C
  map : ∀ {f g : SelectedV613Three a b}, SelectedV613Four f g → (obj f ⟶ obj g)
  map_ident : ∀ f, map (.ident f) = 𝟙 (obj f)
  map_comp : ∀ {f g h : SelectedV613Three a b} (alpha : SelectedV613Four f g)
    (beta : SelectedV613Four g h), map (.trans alpha beta) = map alpha ≫ map beta
  map_coherent : ∀ {f g : SelectedV613Three a b} {alpha beta : SelectedV613Four f g},
    SelectedV618Coherence alpha beta → map alpha = map beta

def selectedV618Prefunctor {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) : SelectedV617Obj a b ⥤q C where
  obj x := R.obj x.val
  map f := R.map f

def selectedV618RawReceiver {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) : Kuu.Raw (SelectedV617Obj a b) ⥤ C :=
  Paths.lift (selectedV618Prefunctor R)

theorem selectedV618RawReceiver_arrow {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) {f g : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) :
    (selectedV618RawReceiver R).map (selectedV617Arrow alpha) = R.map alpha :=
  Paths.lift_toPath (selectedV618Prefunctor R) alpha

theorem selectedV618Receiver_respects {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) :
    Kuu.Respects (selectedV618Relations a b) (selectedV618RawReceiver R) := by
  intro x y f g he
  cases he with
  | ident f =>
    change (selectedV618RawReceiver R).map (selectedV617Arrow (.ident f)) =
      𝟙 (R.obj f)
    exact (selectedV618RawReceiver_arrow R (.ident f)).trans (R.map_ident f)
  | compose alpha beta =>
    calc
      _ = R.map alpha ≫ R.map beta :=
        (selectedV618RawReceiver_arrow R _).trans (R.map_comp alpha beta)
      _ = (selectedV618RawReceiver R).map (selectedV617Arrow alpha) ≫
          (selectedV618RawReceiver R).map (selectedV617Arrow beta) := by
        rw [selectedV618RawReceiver_arrow R alpha, selectedV618RawReceiver_arrow R beta]; rfl
      _ = _ := ((selectedV618RawReceiver R).map_comp
        (selectedV617Arrow alpha) (selectedV617Arrow beta)).symm
  | coherent h =>
    simpa only [selectedV618RawReceiver_arrow] using R.map_coherent h

def selectedV618StrictReceiver {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) : SelectedV618Space a b ⥤ C :=
  Kuu.descend (selectedV618Relations a b) (selectedV618RawReceiver R)
    (selectedV618Receiver_respects R)

theorem selectedV618StrictReceiver_step {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) {f g : SelectedV613Three a b}
    (alpha : SelectedV613Four f g) :
    (selectedV618StrictReceiver R).map (selectedV618Step alpha) = R.map alpha :=
  selectedV618RawReceiver_arrow R alpha

theorem selectedV618Receiver_unique {a b : Fin 9} {C : Type v} [Category.{w} C]
    (R : SelectedV618Receiver a b C) : ∃! F : SelectedV618Space a b ⥤ C,
      selectedV618Project a b ⋙ F = selectedV618RawReceiver R :=
  Kuu.observer_existsUnique (selectedV618Relations a b) _ (selectedV618Receiver_respects R)

/-- The typed left and right whiskerings are genuine pre/post composition. -/
def selectedV618LeftReceiver {a b c : Fin 9} (p : SelectedV613Three a b) :
    SelectedV618Receiver b c (SelectedV618Space a c) where
  obj f := selectedV618Object (.trans p f)
  map alpha := selectedV618Step (.precompose p alpha)
  map_ident f := (selectedV618Step_coherent (.preIdent p f)).trans (selectedV618Step_ident _)
  map_comp alpha beta :=
    (selectedV618Step_coherent (.preVert p alpha beta)).trans (selectedV618Step_comp _ _)
  map_coherent h := selectedV618Step_coherent (.pre p h)

def selectedV618RightReceiver {a b c : Fin 9} (p : SelectedV613Three b c) :
    SelectedV618Receiver a b (SelectedV618Space a c) where
  obj f := selectedV618Object (.trans f p)
  map alpha := selectedV618Step (.postcompose alpha p)
  map_ident f := (selectedV618Step_coherent (.postIdent f p)).trans (selectedV618Step_ident _)
  map_comp alpha beta :=
    (selectedV618Step_coherent (.postVert alpha beta p)).trans (selectedV618Step_comp _ _)
  map_coherent h := selectedV618Step_coherent (.post h p)

def selectedV618LeftFunctor {a b c : Fin 9} (p : SelectedV613Three a b) :=
  selectedV618StrictReceiver (selectedV618LeftReceiver (c := c) p)

def selectedV618RightFunctor {a b c : Fin 9} (p : SelectedV613Three b c) :=
  selectedV618StrictReceiver (selectedV618RightReceiver (a := a) p)

theorem selectedV618Left_step {a b c : Fin 9} (p : SelectedV613Three a b)
    {f g : SelectedV613Three b c} (alpha : SelectedV613Four f g) :
    (selectedV618LeftFunctor p).map (selectedV618Step alpha) =
      selectedV618Step (.precompose p alpha) :=
  selectedV618StrictReceiver_step (selectedV618LeftReceiver p) alpha

theorem selectedV618Right_step {a b c : Fin 9} (p : SelectedV613Three b c)
    {f g : SelectedV613Three a b} (alpha : SelectedV613Four f g) :
    (selectedV618RightFunctor p).map (selectedV618Step alpha) =
      selectedV618Step (.postcompose alpha p) :=
  selectedV618StrictReceiver_step (selectedV618RightReceiver p) alpha


/-- Agreement on genuine singleton paths identifies the new receiver with the
certified v6.17 raw left whiskering followed by the new projection. -/
theorem selectedV618Left_raw_factor {a b c : Fin 9} (p : SelectedV613Three a b) :
    selectedV618RawReceiver (selectedV618LeftReceiver (c := c) p) =
      selectedV617Left p ⋙ selectedV618Project a c := by
  refine Paths.ext_functor
    (F := selectedV618RawReceiver (selectedV618LeftReceiver (c := c) p))
    (G := selectedV617Left p ⋙ selectedV618Project a c) rfl ?_
  intro x y alpha
  have he :
      (selectedV618RawReceiver (selectedV618LeftReceiver (c := c) p)).map
        (selectedV617Arrow alpha) =
      (selectedV617Left p ⋙ selectedV618Project a c).map
        (selectedV617Arrow alpha) := by
    change (selectedV618RawReceiver (selectedV618LeftReceiver (c := c) p)).map
        (selectedV617Arrow alpha) =
      (selectedV618Project a c).map ((selectedV617Left p).map (selectedV617Arrow alpha))
    calc
      _ = selectedV618Step (.precompose p alpha) :=
        selectedV618RawReceiver_arrow (selectedV618LeftReceiver (c := c) p) alpha
      _ = _ := (congrArg (fun k => (selectedV618Project a c).map k)
        (selectedV617Left_arrow p alpha)).symm
  simpa only [eqToHom_refl, Category.id_comp, Category.comp_id] using he

theorem selectedV618Right_raw_factor {a b c : Fin 9} (p : SelectedV613Three b c) :
    selectedV618RawReceiver (selectedV618RightReceiver (a := a) p) =
      selectedV617Right p ⋙ selectedV618Project a c := by
  refine Paths.ext_functor
    (F := selectedV618RawReceiver (selectedV618RightReceiver (a := a) p))
    (G := selectedV617Right p ⋙ selectedV618Project a c) rfl ?_
  intro x y alpha
  have he :
      (selectedV618RawReceiver (selectedV618RightReceiver (a := a) p)).map
        (selectedV617Arrow alpha) =
      (selectedV617Right p ⋙ selectedV618Project a c).map
        (selectedV617Arrow alpha) := by
    change (selectedV618RawReceiver (selectedV618RightReceiver (a := a) p)).map
        (selectedV617Arrow alpha) =
      (selectedV618Project a c).map ((selectedV617Right p).map (selectedV617Arrow alpha))
    calc
      _ = selectedV618Step (.postcompose alpha p) :=
        selectedV618RawReceiver_arrow (selectedV618RightReceiver (a := a) p) alpha
      _ = _ := (congrArg (fun k => (selectedV618Project a c).map k)
        (selectedV617Right_arrow p alpha)).symm
  simpa only [eqToHom_refl, Category.id_comp, Category.comp_id] using he

theorem selectedV618Left_factor {a b c : Fin 9} (p : SelectedV613Three a b) :
    selectedV618Project b c ⋙ selectedV618LeftFunctor (c := c) p =
      selectedV617Left p ⋙ selectedV618Project a c :=
  (Kuu.descend_spec (selectedV618Relations b c) _
    (selectedV618Receiver_respects (selectedV618LeftReceiver (c := c) p))).trans
    (selectedV618Left_raw_factor p)

theorem selectedV618Right_factor {a b c : Fin 9} (p : SelectedV613Three b c) :
    selectedV618Project a b ⋙ selectedV618RightFunctor (a := a) p =
      selectedV617Right p ⋙ selectedV618Project a c :=
  (Kuu.descend_spec (selectedV618Relations a b) _
    (selectedV618Receiver_respects (selectedV618RightReceiver (a := a) p))).trans
    (selectedV618Right_raw_factor p)

theorem selectedV618Left_unique {a b c : Fin 9} (p : SelectedV613Three a b) :
    ∃! G : SelectedV618Space b c ⥤ SelectedV618Space a c,
      selectedV618Project b c ⋙ G = selectedV617Left p ⋙ selectedV618Project a c := by
  rw [← selectedV618Left_raw_factor p]
  exact selectedV618Receiver_unique (selectedV618LeftReceiver (c := c) p)

theorem selectedV618Right_unique {a b c : Fin 9} (p : SelectedV613Three b c) :
    ∃! G : SelectedV618Space a b ⥤ SelectedV618Space a c,
      selectedV618Project a b ⋙ G = selectedV617Right p ⋙ selectedV618Project a c := by
  rw [← selectedV618Right_raw_factor p]
  exact selectedV618Receiver_unique (selectedV618RightReceiver (a := a) p)

theorem selectedV618Left_replaceable {a b c : Fin 9} (p : SelectedV613Three a b)
    {x y : Kuu.Raw (SelectedV617Obj b c)} {f g : x ⟶ y}
    (h : Kuu.Replaceable (selectedV618Relations b c) f g) :
    Kuu.Replaceable (selectedV618Relations a c)
      ((selectedV617Left p).map f) ((selectedV617Left p).map g) := by
  apply (Kuu.project_exact (selectedV618Relations a c) _ _).mp
  change (selectedV617Left p ⋙ selectedV618Project a c).map f =
    (selectedV617Left p ⋙ selectedV618Project a c).map g
  rw [← selectedV618Left_factor p]
  exact congrArg (fun k => (selectedV618LeftFunctor (c := c) p).map k)
    ((Kuu.project_exact (selectedV618Relations b c) f g).mpr h)

theorem selectedV618Right_replaceable {a b c : Fin 9} (p : SelectedV613Three b c)
    {x y : Kuu.Raw (SelectedV617Obj a b)} {f g : x ⟶ y}
    (h : Kuu.Replaceable (selectedV618Relations a b) f g) :
    Kuu.Replaceable (selectedV618Relations a c)
      ((selectedV617Right p).map f) ((selectedV617Right p).map g) := by
  apply (Kuu.project_exact (selectedV618Relations a c) _ _).mp
  change (selectedV617Right p ⋙ selectedV618Project a c).map f =
    (selectedV617Right p ⋙ selectedV618Project a c).map g
  rw [← selectedV618Right_factor p]
  exact congrArg (fun k => (selectedV618RightFunctor (a := a) p).map k)
    ((Kuu.project_exact (selectedV618Relations a b) f g).mpr h)

def selectedV618HorizontalTarget {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    selectedV618Object (.trans f h) ⟶ selectedV618Object (.trans g k) :=
  (selectedV618RightFunctor h).map alpha ≫ (selectedV618LeftFunctor g).map beta

def selectedV618HorizontalSource {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    selectedV618Object (.trans f h) ⟶ selectedV618Object (.trans g k) :=
  (selectedV618LeftFunctor f).map beta ≫ (selectedV618RightFunctor k).map alpha

theorem selectedV618HorizontalTarget_raw {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV618HorizontalTarget (selectedV618Step alpha) (selectedV618Step beta) =
      selectedV618Step (selectedV613HorizontalTarget alpha beta) := by
  simp only [selectedV618HorizontalTarget, selectedV618Right_step, selectedV618Left_step,
    selectedV613HorizontalTarget, selectedV618Step_comp] <;> rfl

theorem selectedV618HorizontalSource_raw {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    selectedV618HorizontalSource (selectedV618Step alpha) (selectedV618Step beta) =
      selectedV618Step (selectedV613HorizontalSource alpha beta) := by
  simp only [selectedV618HorizontalSource, selectedV618Right_step, selectedV618Left_step,
    selectedV613HorizontalSource, selectedV618Step_comp] <;> rfl

theorem selectedV618Peiffer_replaceable {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : SelectedV613Four f g) (beta : SelectedV613Four h k) :
    Kuu.Replaceable (selectedV618Relations a c)
      (selectedV617Arrow (selectedV613HorizontalTarget alpha beta))
      (selectedV617Arrow (selectedV613HorizontalSource alpha beta)) :=
  (selectedV618Step_exact _ _).mp (selectedV618Step_coherent (.peiffer alpha beta))

/-- Interchange holds in the DECLARED relative strict quotient, not raw syntax. -/
theorem selectedV618Interchange {a b c : Fin 9}
    {f g : SelectedV613Three a b} {h k : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (beta : selectedV618Object h ⟶ selectedV618Object k) :
    selectedV618HorizontalTarget alpha beta = selectedV618HorizontalSource alpha beta := by
  obtain ⟨u, hu⟩ := selectedV618Step_surjective f g alpha
  obtain ⟨v, hv⟩ := selectedV618Step_surjective h k beta
  subst alpha
  subst beta
  rw [selectedV618HorizontalTarget_raw, selectedV618HorizontalSource_raw]
  exact selectedV618Step_coherent (.peiffer u v)

theorem selectedV618MiddleFour {a b c : Fin 9}
    {f g r : SelectedV613Three a b} {h k s : SelectedV613Three b c}
    (alpha : selectedV618Object f ⟶ selectedV618Object g)
    (alpha' : selectedV618Object g ⟶ selectedV618Object r)
    (beta : selectedV618Object h ⟶ selectedV618Object k)
    (beta' : selectedV618Object k ⟶ selectedV618Object s) :
    selectedV618HorizontalTarget (alpha ≫ alpha') (beta ≫ beta') =
      selectedV618HorizontalTarget alpha beta ≫ selectedV618HorizontalTarget alpha' beta' := by
  have hp := selectedV618Interchange alpha' beta
  change (selectedV618RightFunctor h).map alpha' ≫ (selectedV618LeftFunctor r).map beta =
    (selectedV618LeftFunctor g).map beta ≫ (selectedV618RightFunctor k).map alpha' at hp
  calc
    _ = ((selectedV618RightFunctor h).map alpha ≫ (selectedV618RightFunctor h).map alpha') ≫
        ((selectedV618LeftFunctor r).map beta ≫ (selectedV618LeftFunctor r).map beta') := by
      simp only [selectedV618HorizontalTarget, Functor.map_comp] <;> rfl
    _ = (selectedV618RightFunctor h).map alpha ≫
        (((selectedV618RightFunctor h).map alpha' ≫ (selectedV618LeftFunctor r).map beta) ≫
          (selectedV618LeftFunctor r).map beta') := by
      simp only [Category.assoc]
    _ = (selectedV618RightFunctor h).map alpha ≫
        (((selectedV618LeftFunctor g).map beta ≫ (selectedV618RightFunctor k).map alpha') ≫
          (selectedV618LeftFunctor r).map beta') := by rw [hp] <;> rfl
    _ = _ := by simp only [selectedV618HorizontalTarget, Category.assoc] <;> rfl

theorem selectedV618Horizontal_id {a b c : Fin 9}
    (f : SelectedV613Three a b) (h : SelectedV613Three b c) :
    selectedV618HorizontalTarget (𝟙 (selectedV618Object f)) (𝟙 (selectedV618Object h)) =
      𝟙 (selectedV618Object (.trans f h)) := by
  change (selectedV618RightFunctor (a := a) h).map (𝟙 (selectedV618Object f)) ≫
      (selectedV618LeftFunctor (c := c) f).map (𝟙 (selectedV618Object h)) =
      𝟙 (selectedV618Object (.trans f h))
  calc
    _ = 𝟙 (selectedV618Object (.trans f h)) ≫
        𝟙 (selectedV618Object (.trans f h)) :=
      congrArg₂ (fun (u v : selectedV618Object (.trans f h) ⟶
          selectedV618Object (.trans f h)) => u ≫ v)
        ((selectedV618RightFunctor (a := a) h).map_id (selectedV618Object f))
        ((selectedV618LeftFunctor (c := c) f).map_id (selectedV618Object h))
    _ = _ := Category.id_comp _

/-- Retain the v6.16 boundary projection to the genuine joint strict space. -/
theorem selectedV618JointBoundary_sound (e : Edge) (i : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b}
    (alpha : selectedV618Object f ⟶ selectedV618Object g) :
    selectedV615Step (selectedV615JointData e i) f =
      selectedV615Step (selectedV615JointData e i) g := by
  obtain ⟨u, _⟩ := selectedV618Step_surjective f g alpha
  exact selectedV616GenuineFour_sound e i u

theorem selectedV618BothBoundary_sound (e : Edge) (i : Bool) {a b : Fin 9}
    {f g : SelectedV613Three a b}
    (alpha : selectedV618Object f ⟶ selectedV618Object g) :
    selectedV616BothRaw e i f = selectedV616BothRaw e i g := by
  exact (selectedV616Both_step e i f).symm.trans
    ((congrArg (fun q => selectedV616BothMap e i q) (selectedV618JointBoundary_sound e i alpha)).trans
      (selectedV616Both_step e i g))

#print axioms selectedV618RawPeiffer_ne
#print axioms selectedV618Pre_realize
#print axioms selectedV618Post_realize
#print axioms selectedV618PeifferImage_both
#print axioms SelectedV618Coherence
#print axioms SelectedV618Rel
#print axioms selectedV618Relations
#print axioms SelectedV618Space
#print axioms selectedV618Project
#print axioms selectedV618Object
#print axioms selectedV618Step
#print axioms selectedV618Step_ident
#print axioms selectedV618Step_comp
#print axioms selectedV618Step_coherent
#print axioms selectedV618Step_exact
#print axioms selectedV618Fold
#print axioms selectedV618Fold_spec
#print axioms selectedV618Step_surjective
#print axioms SelectedV618Receiver
#print axioms selectedV618Prefunctor
#print axioms selectedV618RawReceiver
#print axioms selectedV618RawReceiver_arrow
#print axioms selectedV618Receiver_respects
#print axioms selectedV618StrictReceiver
#print axioms selectedV618StrictReceiver_step
#print axioms selectedV618Receiver_unique
#print axioms selectedV618LeftReceiver
#print axioms selectedV618RightReceiver
#print axioms selectedV618LeftFunctor
#print axioms selectedV618RightFunctor
#print axioms selectedV618Left_step
#print axioms selectedV618Right_step
#print axioms selectedV618Left_raw_factor
#print axioms selectedV618Right_raw_factor
#print axioms selectedV618Left_factor
#print axioms selectedV618Right_factor
#print axioms selectedV618Left_unique
#print axioms selectedV618Right_unique
#print axioms selectedV618Left_replaceable
#print axioms selectedV618Right_replaceable
#print axioms selectedV618HorizontalTarget
#print axioms selectedV618HorizontalSource
#print axioms selectedV618HorizontalTarget_raw
#print axioms selectedV618HorizontalSource_raw
#print axioms selectedV618Peiffer_replaceable
#print axioms selectedV618Interchange
#print axioms selectedV618MiddleFour
#print axioms selectedV618Horizontal_id
#print axioms selectedV618JointBoundary_sound
#print axioms selectedV618BothBoundary_sound

end
end KUOS.Architecture.QiC60SharedEdgeV618
