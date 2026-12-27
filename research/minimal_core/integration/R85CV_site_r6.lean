import R85CV
import R85CUSite
open CategoryTheory R85CU R85CM R85CN R85CO R85CI R85CL
namespace R85CV
structure Level where
  n : Nat

instance : Category.{0} Level where
  Hom x y := PLift (x.n ≤ y.n)
  id _ := ⟨Nat.le_refl _⟩
  comp f g := ⟨Nat.le_trans f.down g.down⟩
  id_comp := by intros; rfl
  comp_id := by intros; rfl
  assoc := by intros; rfl

def minimalSite : GrothendieckTopology Level := ⊥

theorem siteTop (x : Level) : (⊤ : Sieve x) ∈ minimalSite x :=
  minimalSite.top_mem x

def close : Level ⥤ Level where
  obj x := ⟨max x.n 1⟩
  map f := ⟨max_le_max f.down le_rfl⟩
  map_id _ := rfl
  map_comp _ _ := rfl

def W {x y : Level} (_ : x ⟶ y) := max x.n 1 = max y.n 1

theorem inverts : Inverts (fun {_ _} f => W f) close := by
  intro x y f h
  exact ⟨⟨⟨Nat.le_of_eq (Eq.symm h)⟩,rfl,rfl⟩⟩

def unitMap (x : Level) : x ⟶ close.obj x := ⟨le_max_left _ _⟩

theorem factors : Factors close (fun {_ _} f => W f) := by
  intro F h
  refine ⟨F,⟨NatIso.ofComponents (fun x => ?_) ?_⟩⟩
  · have a : W (unitMap x) := by change max x.n 1 = max (max x.n 1) 1; omega
    letI : IsIso (F.map (unitMap x)) := h (unitMap x) a
    let k := asIso (F.map (unitMap x))
    exact k
  · intro x y f
    change F.map f ≫ F.map (unitMap y) = F.map (unitMap x) ≫ F.map (close.map f)
    rw [← F.map_comp, ← F.map_comp]
    rfl

def advance : (⟨0⟩ : Level) ⟶ (⟨2⟩ : Level) := ⟨by decide⟩

theorem irreversible : ¬ IsIso (close.map advance) := by
  apply (protectedIff close (fun {_ _} f => W f) inverts factors advance).mpr
  refine ⟨close,inverts,?_⟩
  intro h
  letI := h
  have e : 2 ≤ (1 : Nat) := (inv (close.map advance)).down
  exact (by decide : ¬ (2 : Nat) ≤ 1) e

theorem lost : IsIso (close.map (unitMap ⟨0⟩)) ∧ ¬ IsIso (unitMap ⟨0⟩) := by
  refine ⟨inverts (unitMap ⟨0⟩) rfl,?_⟩
  intro h
  letI := h
  exact Nat.not_succ_le_zero 0 (inv (unitMap ⟨0⟩)).down

variable {X A Y I : Type}
theorem minimum [DecidableEq A] (f : X → Y) (a : X → A) (z : A)
    (cost : (A → Prop) → Nat) :
    ∃ B : A → Prop, (∀ i, B i → alert f a i) ∧
      (∃ d : Y × (Subtype B → Bool) → A, ∀ x, d (f x,R85CU.extra (sensor a) B x) = a x) ∧
      ∀ C : A → Prop, (∀ i, C i → alert f a i) →
        (∀ x y, f x = f y → a x ≠ a y → ∃ i, C i ∧ sensor a i x ≠ sensor a i y) →
        cost B ≤ cost C := by
  let valid := fun B : A → Prop => (∀ i, B i → alert f a i) ∧
    (∀ x y, f x = f y → a x ≠ a y → ∃ i, B i ∧ sensor a i x ≠ sensor a i y)
  obtain ⟨B,v,m⟩ := R85CU.leastCost valid cost
    ⟨alert f a,⟨fun _ e => e,(R85CU.hitIff f a (sensor a) _ z).mp (generate f a z)⟩⟩
  exact ⟨B,v.1,(R85CU.hitIff f a (sensor a) B z).mpr v.2,fun C r s => m C ⟨r,s⟩⟩

theorem cycle {G : Type} [AddGroup G] (w : List G) :
    (∃ x : G, x + w.sum = x) ↔ w.sum = 0 := by
  constructor
  · rintro ⟨x,h⟩
    exact add_left_cancel (h.trans (add_zero x).symm)
  · exact fun h => ⟨0,by rw [h,add_zero]⟩

theorem extendHistory {G : Type} [AddGroup G] (a b : List G)
    (eq : a.sum = b.sum) (ne : a ≠ b) (k : G → Y) :
    ¬ ∃ d : Y → List G, ∀ w, d (k w.sum) = w :=
  R85CT.noGo List.sum id a b eq ne k

def Split (step : X → A → X) (out : X → Bool) (n : Nat) (x y : X) :=
  Agree step out n x y ∧ ¬ Agree step out (n+1) x y

theorem iterateSibling (step : X → A → X) (out : X → Bool)
    (P : Nat → X → X → Prop)
    (liftP : ∀ n x y, P n x y → Split step out n x y →
      ∃ u v b, P (n+1) u v ∧ step u b = x ∧ step v b = y ∧ out u = out v ∧
        ∀ a, Agree step out n (step u a) (step v a))
    (d : Nat) (seed : ∃ x y, P d x y ∧ Split step out d x y) (k : Nat) :
    ∃ x y, P (d+k) x y ∧ Split step out (d+k) x y := by
  induction k with
  | zero => exact seed
  | succ k ih =>
    obtain ⟨x,y,p,s⟩ := ih
    obtain ⟨u,v,b,q,e,f,h,g⟩ := liftP _ x y p s
    refine ⟨u,v,q,(R85CU.siblingIff step out u v (d+k)).mpr ⟨h,g,b,?_⟩⟩
    rw [e,f]
    exact s.2

theorem noReturn (R : Level ⥤ Level) : ¬ Nonempty (close ⋙ R ≅ 𝟭 Level) := by
  letI : IsIso (close.map (unitMap ⟨0⟩)) := lost.1
  exact R85CT.Extension.noGlobalReturn close R (unitMap ⟨0⟩) lost.2

-- Different reconstruction functors on the same C. Certified comparison only
-- where the corresponding component is invertible.
theorem localComparison {C : Type} [Category C] (T : I → C ⥤ C)
    (c : ∀ i, T i ⟶ 𝟭 C) (i j : I) (x : C)
    [IsIso ((c i).app x)] [IsIso ((c j).app x)] :
    ∃! f : (T i).obj x ⟶ (T j).obj x, f ≫ (c j).app x = (c i).app x := by
  refine ⟨(c i).app x ≫ inv ((c j).app x),by simp,?_⟩
  intro f h
  rw [← h,Category.assoc,IsIso.hom_inv_id,Category.comp_id]

theorem triple {C : Type} [Category C] {a b c x : C}
    (u : a ⟶ x) (v : b ⟶ x) (w : c ⟶ x) [IsIso v] [IsIso w] :
    (u ≫ inv v) ≫ (v ≫ inv w) = u ≫ inv w := by simp

theorem sectionSensor {U V : X → A → Y} (p : Stage U I) (q : Stage V I)
    (h : Link p q) (H : Sections p → Type) (x y : Sections p)
    (e : ship p q h x = ship p q h y) (n : IsEmpty (H x) ≠ IsEmpty (H y))
    (sensorData : Sections p → A)
    (dec : ∃ d : Sections q × A → Prop,
       ∀ z, d (ship p q h z,sensorData z) = IsEmpty (H z)) :
    sensorData x ≠ sensorData y :=
  (R85CU.sectionRecovery p q h H sensorData).mp dec x y e n

theorem relative {Core Extended : Type} (h : Nonempty Extended ∧ ¬ Nonempty Core)
    (f : Bool → Y) (same : f false = f true) (g : Y → A) :
    ¬ ∃ d : A → Prop, ∀ b, d (g (f b)) = (if b then Nonempty Extended else Nonempty Core) := by
  apply R85CT.noGo f (fun b : Bool => if b then Nonempty Extended else Nonempty Core)
    false true same _ g
  change Nonempty Core ≠ Nonempty Extended
  exact fun e => h.2 (e.mpr h.1)

theorem atMaximal {C : Type} [Category C] (T : I → C ⥤ C)
    (c : ∀ i, T i ⟶ 𝟭 C) (i j : I)
    (x : Domain (c i)) (y : Domain (c j)) (e : x.obj = y.obj) :
    Nonempty ((T i).obj x.obj ≅ (T j).obj y.obj) := by
  letI : IsIso ((c i).app x.obj) := x.good
  letI : IsIso ((c j).app y.obj) := y.good
  exact ⟨(asIso ((c i).app x.obj)).trans
    ((eqToIso e).trans (asIso ((c j).app y.obj)).symm)⟩


abbrev Fibre (f : X → Y) (a : X → A) (y : Y) :=
  {b : A // ∃ x, f x = y ∧ a x = b}

-- Arbitrary side channel. This criterion does not restrict tests to equality predicates.
theorem exactAlphabet (f : X → Y) (a : X → A) (z : A)
    (B : Type) [Fintype B] [∀ y, Fintype (Fibre f a y)] :
    (∃ e : X → B, ∃ d : Y × B → A, ∀ x, d (f x,e x) = a x) ↔
      ∀ y, Fintype.card (Fibre f a y) ≤ Fintype.card B := by
  classical
  constructor
  · rintro ⟨e,d,h⟩ y
    have rep : ∀ t : Fibre f a y, ∃ x, f x = y ∧ a x = t.val := fun t => t.property
    let pick := fun t => Classical.choose (rep t)
    have val : ∀ t, d (y,e (pick t)) = t.val := by
      intro t
      have H : f (pick t) = y ∧ a (pick t) = t.val := Classical.choose_spec (rep t)
      exact (congrArg (fun u => d (u,e (pick t))) H.1.symm).trans ((h (pick t)).trans H.2)
    apply Fintype.card_le_of_injective (fun t => e (pick t))
    intro t u eq
    exact Subtype.ext ((val t).symm.trans ((congrArg (fun b => d (y,b)) eq).trans (val u)))
  · intro h
    let code : ∀ y, Fibre f a y ↪ B := fun y =>
      (Fintype.equivFin (Fibre f a y)).toEmbedding.trans
        ((Fin.castLEEmb (h y)).trans (Fintype.equivFin B).symm.toEmbedding)
    let e := fun x => code (f x) ⟨a x,x,rfl,rfl⟩
    refine ⟨e,(R85CT.sideInfo f a e z).mpr ?_⟩
    intro x t same diff eq
    have separate : ∀ y (p : f x = y) (q : f t = y),
        code y ⟨a x,x,p,rfl⟩ ≠ code y ⟨a t,t,q,rfl⟩ := by
      intro y p q r
      exact diff (congrArg Subtype.val ((code y).injective r))
    have cast : ∀ x y (p : f x = y), e x = code y ⟨a x,x,p,rfl⟩ := by
      intro u y p
      cases p
      rfl
    exact separate (f t) same rfl ((cast x _ same).symm.trans eq)

theorem compareNatural {C : Type} [Category C] {T S : C ⥤ C}
    (c : T ⟶ 𝟭 C) (d : S ⟶ 𝟭 C) {x y : C} (f : x ⟶ y)
    [IsIso (d.app x)] [IsIso (d.app y)] :
    T.map f ≫ (c.app y ≫ inv (d.app y)) = (c.app x ≫ inv (d.app x)) ≫ S.map f := by
  apply (cancel_mono (d.app y)).mp
  simp only [Category.assoc,IsIso.inv_hom_id,Category.comp_id,d.naturality]
  rw [← Category.assoc (inv (d.app x)),IsIso.inv_hom_id,Category.id_comp]
  exact c.naturality f

#print axioms siteTop
#print axioms inverts
#print axioms factors
#print axioms irreversible
#print axioms lost
#print axioms minimum
#print axioms cycle
#print axioms extendHistory
#print axioms iterateSibling
#print axioms noReturn
#print axioms localComparison
#print axioms triple
#print axioms sectionSensor
#print axioms relative
#print axioms atMaximal
#print axioms exactAlphabet
#print axioms compareNatural
end R85CV