import KUOS.Architecture.QiC60OmegaV7_102

/-! Endpoint-sensitive words, descent of operations and directional nerves.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7103
open KUOS.Architecture.QiC60SharedEdgeV7102
open KUOS.Architecture.QiC60SharedEdgeV7101
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV691
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV795
open KUOS.Architecture.QiC60SharedEdgeV796
open KUOS.Architecture.QiC60SharedEdgeV7100
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {n : Nat} {X Y : Type}
variable {a b : Fin 9}


abbrev SelectedV7103Pair := Fin 9 × Fin 9
def selectedV7103Raw : SelectedV7100Ops 1 SelectedV7103Pair where
  face _ c x := if c then (x.2,x.2) else (x.1,x.1)
  mul _ x y := (x.1,y.2)

theorem selectedV7103PairLaws : SelectedV7101Laws selectedV7103Raw := by
  constructor
  · intro i a b x
    cases a <;> cases b <;> rfl
  · intro i j h
    omega
  · intro i j h
    omega
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intros; rfl
  · intro i j h
    omega
  · intro i j h
    omega

def selectedV7103Pair := selectedV7102Pad (selectedV7101Norm selectedV7103Raw)
theorem selectedV7103PairStrict : SelectedV7102Strict selectedV7103Pair :=
  selectedV7102PadStrict _ (selectedV7101Normalize _ selectedV7103PairLaws)

structure SelectedV7103Cell where
  ends : SelectedV7103Pair
  word : SelectedV7102Word
  chain : selectedV7102Chain ends.1 ends.2 word

theorem selectedV7103Ext {x y : SelectedV7103Cell} (e : x.ends = y.ends) (f : x.word = y.word) :
    x = y := by
  rcases x with ⟨p,u,_⟩
  rcases y with ⟨q,v,_⟩
  change p = q at e
  change u = v at f
  subst q
  subst v
  rfl

theorem selectedV7103Chain {x y : SelectedV7102Word} (e : x.map Sigma.fst = y.map Sigma.fst)
    (k : selectedV7102Chain a b y) : selectedV7102Chain a b x := by
  let f := fun r : SelectedV7102Root => (⟨(r.start,r.stop),r.left⟩ : SelectedV795Letter)
  have p := congrArg (List.map f) e
  rw [List.map_map,List.map_map] at p
  exact (congrArg (selectedV795Chain a b) p).symm.mp k

def selectedV7103Id (a : Fin 9) : SelectedV7103Cell := ⟨(a,a),[],rfl⟩
def selectedV7103Face : Nat → Bool → SelectedV7103Cell → SelectedV7103Cell
  | 0,c,x => selectedV7103Id (if c then x.ends.2 else x.ends.1)
  | i+1,c,x => ⟨x.ends,selectedV7102Omega.face (i+1) c x.word,
    selectedV7103Chain (selectedV7102Roots i c x.word) x.chain⟩

def selectedV7103Join (i : Nat) (x y : SelectedV7103Cell)
    (k : selectedV7103Face i true x = selectedV7103Face i false y) : SelectedV7103Cell := by
  cases i with
  | zero =>
    have e : x.ends.2 = y.ends.1 := congrArg (fun z => z.ends.1) k
    have l := y.chain
    rw [← e] at l
    exact ⟨(x.ends.1,y.ends.2),selectedV7102Omega.mul 0 x.word y.word,selectedV7102Across x.chain l⟩
  | succ i =>
    exact ⟨x.ends,selectedV7102Omega.mul (i+1) x.word y.word,
      selectedV7103Chain (selectedV7102Aligned i _ _ (congrArg SelectedV7103Cell.word k)).1 x.chain⟩

def selectedV7103Omega : SelectedV7102Ops SelectedV7103Cell := by
  classical
  exact ⟨selectedV7103Face,fun i x y =>
    if k : selectedV7103Face i true x = selectedV7103Face i false y then selectedV7103Join i x y k else x⟩

theorem selectedV7103On (i : Nat) (x y : SelectedV7103Cell)
    (k : selectedV7103Face i true x = selectedV7103Face i false y) :
    selectedV7103Omega.mul i x y = selectedV7103Join i x y k := dif_pos k

theorem selectedV7103Ends : SelectedV7102Map selectedV7103Omega selectedV7103Pair SelectedV7103Cell.ends := by
  constructor
  · rintro (_|i) c x
    · cases c <;> rfl
    · simp [selectedV7103Omega,selectedV7103Face,selectedV7103Pair,selectedV7102Pad]
  · rintro (_|i) x y k
    · rw [selectedV7103On 0 x y k]
      have e : x.ends.2 = y.ends.1 := congrArg (fun z => z.ends.1) k
      have p : SelectedV7100Match selectedV7103Raw 0 x.ends y.ends := congrArg (fun z => (z,z)) e
      exact (selectedV7101On selectedV7103Raw 0 x.ends y.ends p).symm
    · rw [selectedV7103On (i+1) x y k]
      simp [selectedV7103Join,selectedV7103Pair,selectedV7102Pad]

theorem selectedV7103Words : SelectedV7102Map selectedV7103Omega selectedV7102Omega SelectedV7103Cell.word := by
  constructor
  · rintro (_|i) c x <;> rfl
  · intro i x y k
    rw [selectedV7103On _ _ _ k]
    cases i <;> rfl

def SelectedV7103Coord : Bool → Type
  | false => SelectedV7103Pair
  | true => SelectedV7102Word
def selectedV7103Proj : ∀ s, SelectedV7103Cell → SelectedV7103Coord s
  | false => SelectedV7103Cell.ends
  | true => SelectedV7103Cell.word
def selectedV7103Factor : ∀ s, SelectedV7102Ops (SelectedV7103Coord s)
  | false => selectedV7103Pair
  | true => selectedV7102Omega

theorem selectedV7103Global : SelectedV7102Strict selectedV7103Omega := by
  constructor
  · intro m
    have h : ∀ s, SelectedV7102Map selectedV7103Omega (selectedV7103Factor s) (selectedV7103Proj s)
      | false => selectedV7103Ends
      | true => selectedV7103Words
    apply selectedV7100Reflect selectedV7103Proj (fun s => selectedV7102Part (selectedV7103Factor s) m)
      (fun _ _ k => selectedV7103Ext (k false) (k true))
    · intro s
      cases s
      · exact selectedV7103PairStrict.laws m
      · exact selectedV7102Global.laws m
    · exact ⟨fun s i => (h s).face i.val,fun s i => (h s).mul i.val⟩
    · intro i x y k
      exact dif_neg (show ¬ selectedV7103Face i.val true x = selectedV7103Face i.val false y from k)
  · intro x
    obtain ⟨m,p⟩ := selectedV7102Global.finite x.word
    refine ⟨m+1,?_⟩
    rintro (_|i) e c
    · omega
    · exact selectedV7103Ext rfl (p (i+1) (by omega) c)

theorem selectedV7103Objects : Function.Bijective
    (fun j : Fin 9 => (⟨selectedV7103Id j,rfl⟩ : SelectedV7102Stage selectedV7103Omega 0)) := by
  constructor
  · exact fun _ _ e => congrArg (fun z : SelectedV7102Stage selectedV7103Omega 0 => z.val.ends.1) e
  · exact fun x => ⟨x.val.ends.1,Subtype.ext x.property⟩

theorem selectedV7103Composable (x y : SelectedV7103Cell) :
    selectedV7103Omega.face 0 true x = selectedV7103Omega.face 0 false y ↔ x.ends.2 = y.ends.1 :=
  ⟨fun e => congrArg (fun z => z.ends.1) e,congrArg selectedV7103Id⟩

section Descent
theorem selectedV7103PadMap {P : SelectedV7100Ops n X} {Q : SelectedV7100Ops n Y}
    {f : X → Y} (h : SelectedV7101Respects P Q f) :
    SelectedV7102Map (selectedV7102Pad P) (selectedV7102Pad Q) f := by
  constructor
  · intro i c x
    by_cases e : i < n
    · simpa only [selectedV7102Pad,dif_pos e] using h.face ⟨i,e⟩ c x
    · simp [selectedV7102Pad,e]
  · intro i x y
    by_cases e : i < n
    · simpa only [SelectedV7100Match,selectedV7102Pad,dif_pos e] using h.mul ⟨i,e⟩ x y
    · simp [selectedV7102Pad,e]

theorem selectedV7103NormMap {P : SelectedV7100Ops n X} {Q : SelectedV7100Ops n Y}
    {f : X → Y} (h : SelectedV7101Respects P Q f) :
    SelectedV7101Respects (selectedV7101Norm P) (selectedV7101Norm Q) f := by
  refine ⟨h.face,?_⟩
  intro i x y k
  change SelectedV7100Match P i x y at k
  have e : SelectedV7100Match Q i (f x) (f y) := by
    unfold SelectedV7100Match
    rw [← h.face,← h.face,k]
  rw [selectedV7101On P i x y k,selectedV7101On Q _ _ _ e]
  exact h.mul i x y k

variable (s : Site)
def selectedV7103Local (r : SelectedV7102Root) : SelectedV7102Ops (SelectedV7102Site s r) :=
  selectedV7102Pad (selectedV7101Local r.left r.right r.depth s)

def selectedV7103At (r : SelectedV7102Root) : SelectedV7102Fiber r → SelectedV7102Site s r :=
  selectedV7101Observe r.left r.right r.depth s

theorem selectedV7103AtMap (r : SelectedV7102Root) :
    SelectedV7102Map (selectedV7102Local r) (selectedV7103Local s r) (selectedV7103At s r) :=
  selectedV7103PadMap (selectedV7101PushLaws (selectedV7101Project r.left r.right s) r.depth)

def selectedV7103Letter (x : Σ r, SelectedV7102Fiber r) : Σ r, SelectedV7102Site s r :=
  ⟨x.1,selectedV7103At s x.1 x.2⟩

theorem selectedV7103LetterMap (m : Nat) :
    SelectedV7101Respects (selectedV7102Part (selectedV7102Sum selectedV7102Local) m)
      (selectedV7102Part (selectedV7102Sum (selectedV7103Local s)) m) (selectedV7103Letter s) := by
  constructor
  · rintro i c ⟨r,x⟩
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, SelectedV7102Site s t)) ((selectedV7103AtMap s r).face i.val c x)
  · rintro i ⟨r,x⟩ ⟨t,y⟩ k
    have e : r = t := congrArg Sigma.fst k
    subst t
    change selectedV7103Letter s ((selectedV7102Sum selectedV7102Local).mul i.val ⟨r,x⟩ ⟨r,y⟩) =
      (selectedV7102Sum (selectedV7103Local s)).mul i.val ⟨r,selectedV7103At s r x⟩ ⟨r,selectedV7103At s r y⟩
    rw [selectedV7102Same selectedV7102Local,selectedV7102Same (selectedV7103Local s)]
    exact congrArg (fun z => (⟨r,z⟩ : Σ t, SelectedV7102Site s t))
      ((selectedV7103AtMap s r).mul i.val x y (selectedV7102Inj r k))

def selectedV7103Site := selectedV7102Horizontal (selectedV7103Local s)
theorem selectedV7103SiteStrict : SelectedV7102Strict (selectedV7103Site s) :=
  selectedV7102HorizontalStrict _ (fun _ => selectedV7102PadStrict _ (selectedV7101Finite _ _))

theorem selectedV7103ObserveMap :
    SelectedV7102Map selectedV7102Omega (selectedV7103Site s) (selectedV7102Observe s) := by
  have p (m : Nat) : SelectedV7101Respects (selectedV7102Part selectedV7102Omega (m+1))
      (selectedV7102Part (selectedV7103Site s) (m+1)) (selectedV7102Observe s) := by
    unfold selectedV7102Omega selectedV7103Site
    rw [selectedV7102PartEq,selectedV7102PartEq]
    exact selectedV7103NormMap (selectedV7101Strings (selectedV7103LetterMap s m))
  exact ⟨fun i => (p i).face (Fin.last i),fun i => (p i).mul (Fin.last i)⟩

def SelectedV7103View : Option Site → Type
  | none => SelectedV7103Pair
  | some t => List (Σ r, SelectedV7102Site t r)
def selectedV7103View : ∀ t, SelectedV7103Cell → SelectedV7103View t
  | none => SelectedV7103Cell.ends
  | some t => fun x => selectedV7102Observe t x.word
def selectedV7103Diagram : ∀ t, SelectedV7102Ops (SelectedV7103View t)
  | none => selectedV7103Pair
  | some t => selectedV7103Site t

theorem selectedV7103Joint (x y : SelectedV7103Cell)
    (h : ∀ t, selectedV7103View t x = selectedV7103View t y) : x = y :=
  selectedV7103Ext (h none) (selectedV7102Joint _ _ (fun t => h (some t)))

theorem selectedV7103Preserve (m : Nat) :
    SelectedV7100Preserves selectedV7103View (fun t => selectedV7102Part (selectedV7103Diagram t) m)
      (selectedV7102Part selectedV7103Omega m) := by
  constructor
  · rintro (_|t) i c x
    · exact selectedV7103Ends.face i.val c x
    · exact (congrArg (selectedV7102Observe t) (selectedV7103Words.face i.val c x)).trans
        ((selectedV7103ObserveMap t).face i.val c x.word)
  · rintro (_|t) i x y k
    · exact selectedV7103Ends.mul i.val x y k
    · have e := (selectedV7103Words.face i.val true x).symm.trans
        ((congrArg SelectedV7103Cell.word k).trans (selectedV7103Words.face i.val false y))
      exact (congrArg (selectedV7102Observe t) (selectedV7103Words.mul i.val x y k)).trans
        ((selectedV7103ObserveMap t).mul i.val x.word y.word e)

theorem selectedV7103Match (i : Nat) (x y : SelectedV7103Cell) :
    selectedV7103Omega.face i true x = selectedV7103Omega.face i false y ↔
    ∀ t, (selectedV7103Diagram t).face i true (selectedV7103View t x) =
      (selectedV7103Diagram t).face i false (selectedV7103View t y) :=
  selectedV7100MatchIff _ _ selectedV7103Joint (selectedV7103Preserve (i+1)) (Fin.last i) x y

theorem selectedV7103Descent (m : Nat) :
    ∃! P : SelectedV7100Ops m SelectedV7103Cell, SelectedV7100Strict P ∧
      SelectedV7100Preserves selectedV7103View (fun t => selectedV7102Part (selectedV7103Diagram t) m) P := by
  have l : ∀ t, SelectedV7100Strict (selectedV7102Part (selectedV7103Diagram t) m)
    | none => selectedV7103PairStrict.laws m
    | some t => (selectedV7103SiteStrict t).laws m
  apply (selectedV7100Lift _ _ selectedV7103Joint l).mpr
  exact ⟨fun i c x => ⟨selectedV7103Omega.face i.val c x,fun t => (selectedV7103Preserve m).face t i c x⟩,
    fun i x y k => ⟨selectedV7103Omega.mul i.val x y,fun t =>
      (selectedV7103Preserve m).mul t i x y ((selectedV7103Match i.val x y).mpr k)⟩⟩

theorem selectedV7103Unique (D : SelectedV7102Ops SelectedV7103Cell) (h : SelectedV7102Strict D)
    (p : ∀ m, SelectedV7100Preserves selectedV7103View
      (fun t => selectedV7102Part (selectedV7103Diagram t) m) (selectedV7102Part D m)) :
    D = selectedV7103Omega := by
  have e (i : Nat) := (selectedV7103Descent (i+1)).unique ⟨h.laws _,p _⟩
    ⟨selectedV7103Global.laws _,selectedV7103Preserve _⟩
  cases D with
  | mk f g =>
    change SelectedV7102Ops.mk f g = SelectedV7102Ops.mk selectedV7103Omega.face selectedV7103Omega.mul
    congr 1
    · funext i
      exact congrArg (fun P => P.face (Fin.last i)) (e i)
    · funext i
      exact congrArg (fun P => P.mul (Fin.last i)) (e i)
end Descent

section Directions
structure SelectedV7103Object (i : Nat) where
  cell : SelectedV7103Cell
  fixed : selectedV7103Omega.face i false cell = cell

def SelectedV7103Hom {i : Nat} (x y : SelectedV7103Object i) :=
  {z : SelectedV7103Cell // selectedV7103Omega.face i false z = x.cell ∧
    selectedV7103Omega.face i true z = y.cell}

variable {i : Nat}
theorem selectedV7103Fixed (x : SelectedV7103Object i) :
    selectedV7103Omega.face i true x.cell = x.cell :=
  (congrArg (selectedV7103Omega.face i true) x.fixed.symm).trans
    (((selectedV7103Global.laws (i+1)).parallel (Fin.last i) true false x.cell).trans x.fixed)

def selectedV7103Comp {x y z : SelectedV7103Object i}
    (f : SelectedV7103Hom x y) (g : SelectedV7103Hom y z) : SelectedV7103Hom x z :=
  let h := selectedV7103Global.laws (i+1)
  let e := f.property.2.trans g.property.1.symm
  ⟨selectedV7103Omega.mul i f.val g.val,(h.src (Fin.last i) _ _ e).trans f.property.1,
    (h.tgt (Fin.last i) _ _ e).trans g.property.2⟩

instance selectedV7103Category (d : Nat) : Category.{0} (SelectedV7103Object d) where
  Hom := SelectedV7103Hom
  id x := ⟨x.cell,x.fixed,selectedV7103Fixed x⟩
  comp := selectedV7103Comp
  id_comp := by
    intro x y f
    apply Subtype.ext
    change selectedV7103Omega.mul d x.cell f.val = f.val
    exact (congrArg (fun z => selectedV7103Omega.mul d z f.val) f.property.1.symm).trans
      ((selectedV7103Global.laws (d+1)).left (Fin.last d) f.val)
  comp_id := by
    intro x y f
    apply Subtype.ext
    change selectedV7103Omega.mul d f.val y.cell = f.val
    exact (congrArg (selectedV7103Omega.mul d f.val) f.property.2.symm).trans
      ((selectedV7103Global.laws (d+1)).right (Fin.last d) f.val)
  assoc := by
    intro x y z w f g k
    exact Subtype.ext ((selectedV7103Global.laws (d+1)).assoc (Fin.last d) f.val g.val k.val
      (f.property.2.trans g.property.1.symm) (g.property.2.trans k.property.1.symm))

def selectedV7103Boundary (i : Nat) (c : Bool) (x : SelectedV7103Cell) : SelectedV7103Object i :=
  ⟨selectedV7103Omega.face i c x,(selectedV7103Global.laws (i+1)).parallel (Fin.last i) false c x⟩

theorem selectedV7103Directed (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y : SelectedV7103Object (d+1), Nonempty (x ⟶ y) ∧ ¬ Nonempty (y ⟶ x) := by
  let r := SelectedV7102Root.mk a b A A d
  obtain ⟨z,h⟩ := selectedV7101Directed A d
  let u : SelectedV7103Cell := ⟨(a,b),selectedV7102One r z,⟨rfl,rfl⟩⟩
  refine ⟨selectedV7103Boundary (d+1) false u,selectedV7103Boundary (d+1) true u,
    ⟨(⟨u,rfl,rfl⟩ : SelectedV7103Hom _ _)⟩,?_⟩
  intro k
  obtain ⟨w⟩ := k
  change SelectedV7103Hom (selectedV7103Boundary (d+1) true u) (selectedV7103Boundary (d+1) false u) at w
  have p := (congrArg SelectedV7103Cell.word w.property.1).trans (selectedV7102OneFace r z true)
  have q := (congrArg SelectedV7103Cell.word w.property.2).trans (selectedV7102OneFace r z false)
  obtain ⟨v,_,l,m⟩ := selectedV7102Pull r _ _ w.val.word p q
  exact h ⟨v,l.symm,m⟩
end Directions

-- Ordinary nerves in each direction, with the vertex family made explicit.
section Nerve
variable {C E H : Cat.{0,0}}
structure SelectedV7103Simplex (C : Cat.{0,0}) {n : Nat} (v : Fin (n+1) → C) where
  edge : ∀ i j, i ≤ j → (v i ⟶ v j)
  diag : ∀ i, edge i i le_rfl = 𝟙 (v i)
  triangle : ∀ i j k (p : i ≤ j) (q : j ≤ k), edge i j p ≫ edge j k q = edge i k (p.trans q)

variable {m l : Nat} {v : Fin (n+1) → C}
def selectedV7103Restrict (f : Fin (m+1) → Fin (n+1)) (hf : Monotone f)
    (x : SelectedV7103Simplex C v) : SelectedV7103Simplex C (v ∘ f) where
  edge i j e := x.edge (f i) (f j) (hf e)
  diag i := x.diag (f i)
  triangle i j k p q := x.triangle (f i) (f j) (f k) (hf p) (hf q)

theorem selectedV7103Simplicial (f : Fin (m+1) → Fin (n+1)) (hf : Monotone f)
    (g : Fin (l+1) → Fin (m+1)) (hg : Monotone g) (x : SelectedV7103Simplex C v) :
    selectedV7103Restrict g hg (selectedV7103Restrict f hf x) =
      selectedV7103Restrict (f ∘ g) (hf.comp hg) x := rfl

def selectedV7103Nerve (F : C ⥤ E) (x : SelectedV7103Simplex C v) :
    SelectedV7103Simplex E (F.obj ∘ v) where
  edge i j e := F.map (x.edge i j e)
  diag i := by exact (congrArg (fun f => F.map f) (x.diag i)).trans (F.map_id _)
  triangle i j k p q := by rw [← F.map_comp,x.triangle]

theorem selectedV7103Natural (F : C ⥤ E) (f : Fin (m+1) → Fin (n+1)) (hf : Monotone f)
    (x : SelectedV7103Simplex C v) :
    selectedV7103Restrict f hf (selectedV7103Nerve F x) =
      selectedV7103Nerve F (selectedV7103Restrict f hf x) := rfl

theorem selectedV7103Functorial (F : C ⥤ E) (G : E ⥤ H) (x : SelectedV7103Simplex C v) :
    selectedV7103Nerve G (selectedV7103Nerve F x) = selectedV7103Nerve (F ⋙ G) x := rfl

theorem selectedV7103Identity (x : SelectedV7103Simplex C v) :
    selectedV7103Nerve (𝟭 C) x = x ∧
      selectedV7103Restrict (fun i : Fin (n+1) => i) monotone_id x = x := ⟨rfl,rfl⟩

def selectedV7103Vertices (C : Cat.{0,0}) (x y : C) : Fin 2 → C :=
  fun i => if i = 0 then x else y

abbrev SelectedV7103Edge (C : Cat.{0,0}) (x y : C) :=
  SelectedV7103Simplex C (n := 1) (selectedV7103Vertices C x y)

def selectedV7103Line (C : Cat.{0,0}) (x y : C) (f : x ⟶ y) : SelectedV7103Edge C x y where
  edge i j p := by
    by_cases h : i = j
    · exact eqToHom (congrArg (selectedV7103Vertices C x y) h)
    · have e : i = 0 := by apply Fin.ext; change i.val = 0; omega
      have k : j = 1 := by apply Fin.ext; change j.val = 1; omega
      subst i
      subst j
      exact f
  diag i := by simp
  triangle i j k p q := by
    by_cases e : i = j
    · subst j
      simp
    · have h : j = k := by omega
      subst k
      simp

def selectedV7103Recover (C : Cat.{0,0}) (x y : C) : (x ⟶ y) ≃ SelectedV7103Edge C x y where
  toFun := selectedV7103Line C x y
  invFun z := z.edge 0 1 (by decide)
  left_inv _ := rfl
  right_inv z := by
    have e : (selectedV7103Line C x y (z.edge 0 1 (by decide))).edge = z.edge := by
      funext i j p
      by_cases h : i = j
      · subst j
        rw [SelectedV7103Simplex.diag,z.diag]
      · have u : i = 0 := by apply Fin.ext; change i.val = 0; omega
        have w : j = 1 := by apply Fin.ext; change j.val = 1; omega
        subst i
        subst j
        rfl
    have extn (u w : SelectedV7103Edge C x y) (h : u.edge = w.edge) : u = w := by
      rcases u with ⟨a,_,_⟩
      rcases w with ⟨b,_,_⟩
      change a = b at h
      subst b
      rfl
    exact extn _ _ e

abbrev SelectedV7103Direction (d : Nat) := Cat.of (SelectedV7103Object d)

theorem selectedV7103NerveDirected (A : SelectedV688Vertex a b) (d : Nat) :
    ∃ x y : SelectedV7103Direction (d+1),
      Nonempty (SelectedV7103Edge (SelectedV7103Direction (d+1)) x y) ∧
      ¬ Nonempty (SelectedV7103Edge (SelectedV7103Direction (d+1)) y x) := by
  obtain ⟨x,y,⟨f⟩,k⟩ := selectedV7103Directed A d
  exact ⟨x,y,⟨selectedV7103Recover (SelectedV7103Direction (d+1)) x y f⟩,
    fun ⟨z⟩ => k ⟨(selectedV7103Recover (SelectedV7103Direction (d+1)) y x).symm z⟩⟩
end Nerve

section Reconstruction
variable {P Q R : SelectedV795Point}
abbrev SelectedV7103Block (f g : P ⟶ Q) := (selectedV795Each selectedV795Letters P Q).hom f g

def selectedV7103Tower (f g : P ⟶ Q) :=
  selectedV7102Pad (selectedV7101Ops (SelectedV7103Block f g) 0)

theorem selectedV7103TowerStrict (f g : P ⟶ Q) :
    SelectedV7102Strict (selectedV7103Tower f g) :=
  selectedV7102PadStrict _ (selectedV7101Finite _ _)

theorem selectedV7103HigherId (f g : P ⟶ Q) (d : Nat) (c : Bool)
    (x : SelectedV7101Arrow (SelectedV7103Block f g)) :
    (selectedV7103Tower f g).face (d+1) c x = x := by
  simp [selectedV7103Tower,selectedV7102Pad]

theorem selectedV7103BlockMap {C E : Cat.{0,0}} (F : C ⥤ E) :
    SelectedV7102Map (selectedV7102Pad (selectedV7101Ops C 0))
      (selectedV7102Pad (selectedV7101Ops E 0)) (selectedV7101Map F) :=
  selectedV7103PadMap (selectedV7101PushLaws F 0)

theorem selectedV7103Vertical (f g h : P ⟶ Q) :
    let F := (selectedV795Each selectedV795Letters P Q).comp f g h
    SelectedV7102Map
      (selectedV7102Pad (selectedV7101Ops (Cat.of (SelectedV7103Block f g × SelectedV7103Block g h)) 0))
      (selectedV7103Tower f h) (selectedV7101Map F) :=
  selectedV7103BlockMap _

theorem selectedV7103Horizontal (f g : P ⟶ Q) (u v : Q ⟶ R) :
    let F := selectedV795Outer selectedV795Letters f g u v
    SelectedV7102Map
      (selectedV7102Pad (selectedV7101Ops (Cat.of (SelectedV7103Block f g × SelectedV7103Block u v)) 0))
      (selectedV7103Tower (f ≫ u) (g ≫ v)) (selectedV7101Map F) :=
  selectedV7103BlockMap _

theorem selectedV7103Fill (f g : P ⟶ Q) (u v : Q ⟶ R)
    (x y : SelectedV7103Block f g) (z w : SelectedV7103Block u v) :
    let F := selectedV795Outer selectedV795Letters f g u v
    Nonempty (SelectedV7103Edge (SelectedV7103Block (f ≫ u) (g ≫ v)) (F.obj (x,z)) (F.obj (y,w))) ↔
      Nonempty (SelectedV7103Edge (SelectedV7103Block f g) x y) ∧
      Nonempty (SelectedV7103Edge (SelectedV7103Block u v) z w) := by
  intro F
  rw [← (selectedV7103Recover _ _ _).nonempty_congr,← (selectedV7103Recover _ _ _).nonempty_congr,
    ← (selectedV7103Recover _ _ _).nonempty_congr]
  exact selectedV795Fill selectedV795Letters f.val g.val u.val v.val x y z w

theorem selectedV7103Five (A B : SelectedV688Vertex a b) (U V : SelectedV685Global A.steps B.steps) :
    let C := SelectedV7103Block (selectedV795Single A) (selectedV795Single B)
    ∃ x y : C, Nonempty ((U ⟶ V) ≃ SelectedV7103Edge C x y) := by
  obtain ⟨x,y,⟨e⟩⟩ := selectedV795Five A B U V
  exact ⟨x,y,⟨e.trans (selectedV7103Recover _ x y)⟩⟩

theorem selectedV7103NoFill (A : SelectedV688Vertex a b) :
    let C := SelectedV7103Block (selectedV795Single A) (selectedV795Single A)
    ∃ x y : C, (¬ Nonempty (SelectedV7103Edge C x y)) ∧ (¬ Nonempty (SelectedV7103Edge C y x)) := by
  intro C
  obtain ⟨x,y,h,k⟩ := selectedV795NoFill A
  exact ⟨x,y,fun ⟨z⟩ => h ⟨(selectedV7103Recover C x y).symm z⟩,
    fun ⟨z⟩ => k ⟨(selectedV7103Recover C y x).symm z⟩⟩
end Reconstruction

section Third
variable (A B : SelectedV688Vertex a b)
local notation "G₃" => selectedV7101Global A B
local notation "r₃" => (SelectedV7102Root.mk a b A B 1)

def selectedV7103Token (z : SelectedV7101Arrow G₃) : SelectedV7103Cell :=
  ⟨(a,b),selectedV7102One r₃ [z],⟨rfl,rfl⟩⟩

theorem selectedV7103TokenFace (z : SelectedV7101Arrow G₃) (c : Bool) :
    selectedV7103Omega.face 2 c (selectedV7103Token A B z) =
      selectedV7103Token A B ((selectedV7101Base G₃).face 0 c z) :=
  selectedV7103Ext rfl (selectedV7102OneFace r₃ [z] c)

def selectedV7103Point (u : G₃) : SelectedV7103Object 2 :=
  ⟨selectedV7103Token A B (selectedV7101Id G₃ u),selectedV7103TokenFace A B _ false⟩

def selectedV7103Witness (u v : G₃) (f : u ⟶ v) :
    SelectedV7103Hom (selectedV7103Point A B u) (selectedV7103Point A B v) :=
  ⟨selectedV7103Token A B ⟨u,v,f⟩,selectedV7103TokenFace A B ⟨u,v,f⟩ false,
    selectedV7103TokenFace A B ⟨u,v,f⟩ true⟩

theorem selectedV7103Full (u v : G₃) : Function.Bijective (selectedV7103Witness A B u v) := by
  constructor
  · intro f g e
    have p := congrArg (fun w : SelectedV7103Hom (selectedV7103Point A B u)
      (selectedV7103Point A B v) => w.val.word) e
    have q : [(⟨u,v,f⟩ : SelectedV7101Arrow G₃)] = [⟨u,v,g⟩] :=
      selectedV7102Inj (Z := SelectedV7102Fiber) r₃ (List.cons.inj p).1
    have k := (List.cons.inj q).1
    injection k
  · rintro ⟨w,p,q⟩
    obtain ⟨z,e,l,k⟩ := selectedV7102Pull r₃ [selectedV7101Id G₃ u] [selectedV7101Id G₃ v]
      w.word (congrArg SelectedV7103Cell.word p) (congrArg SelectedV7103Cell.word q)
    change List (SelectedV7101Arrow G₃) at z
    change List.map ((selectedV7101Base G₃).face 0 false) z = [selectedV7101Id G₃ u] at l
    change List.map ((selectedV7101Base G₃).face 0 true) z = [selectedV7101Id G₃ v] at k
    rcases z with _ | ⟨⟨s,t,f⟩,zs⟩
    · contradiction
    have es : s = u := congrArg (SelectedV7101Arrow.src (C := G₃)) (List.cons.inj l).1
    have et : t = v := congrArg (SelectedV7101Arrow.src (C := G₃)) (List.cons.inj k).1
    have ez : zs = [] := List.map_eq_nil_iff.mp (List.cons.inj l).2
    subst zs
    subst u
    subst v
    exact ⟨f,Subtype.ext (selectedV7103Ext (congrArg SelectedV7103Cell.ends p).symm e.symm)⟩

def selectedV7103Third (u v : G₃) :
    (u ⟶ v) ≃ SelectedV7103Edge (SelectedV7103Direction 2)
      (selectedV7103Point A B u) (selectedV7103Point A B v) :=
  (Equiv.ofBijective _ (selectedV7103Full A B u v)).trans
    (selectedV7103Recover (SelectedV7103Direction 2) (selectedV7103Point A B u) (selectedV7103Point A B v))

theorem selectedV7103OmegaFive (U V : SelectedV685Global A.steps B.steps) :
    ∃ x y : SelectedV7103Direction 2,
      Nonempty ((U ⟶ V) ≃ SelectedV7103Edge (SelectedV7103Direction 2) x y) := by
  obtain ⟨e⟩ := selectedV691GlobalRecovery (A := A) (B := B) U V
  let F := selectedV688GlobalSingle A B
  exact ⟨selectedV7103Point A B (F.obj U),selectedV7103Point A B (F.obj V),
    ⟨e.trans (selectedV7103Third A B (F.obj U) (F.obj V))⟩⟩

include A in
theorem selectedV7103OmegaNoFill :
    ∃ x y : SelectedV7103Direction 2,
      (¬ Nonempty (SelectedV7103Edge (SelectedV7103Direction 2) x y)) ∧
      (¬ Nonempty (SelectedV7103Edge (SelectedV7103Direction 2) y x)) := by
  have h := selectedV795NoFill A
  rw [selectedV795Recover] at h
  obtain ⟨u,v,l,k⟩ := h
  have e : u.2 = v.2 := Subsingleton.elim _ _
  exact ⟨selectedV7103Point A A u.1,selectedV7103Point A A v.1,
    fun ⟨w⟩ => l ⟨((selectedV7103Third A A u.1 v.1).symm w,eqToHom e)⟩,
    fun ⟨w⟩ => k ⟨((selectedV7103Third A A v.1 u.1).symm w,eqToHom e.symm)⟩⟩
end Third

#print axioms SelectedV7103Pair
#print axioms selectedV7103Raw
#print axioms selectedV7103PairLaws
#print axioms selectedV7103Pair
#print axioms selectedV7103PairStrict
#print axioms SelectedV7103Cell
#print axioms selectedV7103Ext
#print axioms selectedV7103Chain
#print axioms selectedV7103Id
#print axioms selectedV7103Face
#print axioms selectedV7103Join
#print axioms selectedV7103Omega
#print axioms selectedV7103On
#print axioms selectedV7103Ends
#print axioms selectedV7103Words
#print axioms SelectedV7103Coord
#print axioms selectedV7103Proj
#print axioms selectedV7103Factor
#print axioms selectedV7103Global
#print axioms selectedV7103Objects
#print axioms selectedV7103Composable
#print axioms selectedV7103PadMap
#print axioms selectedV7103NormMap
#print axioms selectedV7103Local
#print axioms selectedV7103At
#print axioms selectedV7103AtMap
#print axioms selectedV7103Letter
#print axioms selectedV7103LetterMap
#print axioms selectedV7103Site
#print axioms selectedV7103SiteStrict
#print axioms selectedV7103ObserveMap
#print axioms SelectedV7103View
#print axioms selectedV7103View
#print axioms selectedV7103Diagram
#print axioms selectedV7103Joint
#print axioms selectedV7103Preserve
#print axioms selectedV7103Match
#print axioms selectedV7103Descent
#print axioms selectedV7103Unique
#print axioms SelectedV7103Object
#print axioms SelectedV7103Hom
#print axioms selectedV7103Fixed
#print axioms selectedV7103Comp
#print axioms selectedV7103Category
#print axioms selectedV7103Boundary
#print axioms selectedV7103Directed
#print axioms SelectedV7103Simplex
#print axioms selectedV7103Restrict
#print axioms selectedV7103Simplicial
#print axioms selectedV7103Nerve
#print axioms selectedV7103Natural
#print axioms selectedV7103Functorial
#print axioms selectedV7103Identity
#print axioms selectedV7103Vertices
#print axioms SelectedV7103Edge
#print axioms selectedV7103Line
#print axioms selectedV7103Recover
#print axioms SelectedV7103Direction
#print axioms selectedV7103NerveDirected
#print axioms SelectedV7103Block
#print axioms selectedV7103Tower
#print axioms selectedV7103TowerStrict
#print axioms selectedV7103HigherId
#print axioms selectedV7103BlockMap
#print axioms selectedV7103Vertical
#print axioms selectedV7103Horizontal
#print axioms selectedV7103Fill
#print axioms selectedV7103Five
#print axioms selectedV7103NoFill
#print axioms selectedV7103Token
#print axioms selectedV7103TokenFace
#print axioms selectedV7103Point
#print axioms selectedV7103Witness
#print axioms selectedV7103Full
#print axioms selectedV7103Third
#print axioms selectedV7103OmegaFive
#print axioms selectedV7103OmegaNoFill
end
end KUOS.Architecture.QiC60SharedEdgeV7103
