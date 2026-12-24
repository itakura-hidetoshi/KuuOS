import KUOS.Architecture.QiC60HistoryDescentV7_100

/-! Iterated strings of genuine path arrows at fixed C60 endpoints.
Lower compositions concatenate; higher ones are positionwise.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV7101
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
structure SelectedV7101Laws (D : SelectedV7100Ops n X) : Prop where
  parallel : ∀ i a b x, D.face i a (D.face i b x) = D.face i b x
  lower : ∀ i j, i < j → ∀ a b x, D.face i a (D.face j b x) = D.face i a x
  upper : ∀ i j, i < j → ∀ a b x, D.face j a (D.face i b x) = D.face i b x
  src : ∀ i x y, SelectedV7100Match D i x y → D.face i false (D.mul i x y) = D.face i false x
  tgt : ∀ i x y, SelectedV7100Match D i x y → D.face i true (D.mul i x y) = D.face i true y
  left : ∀ i x, D.mul i (D.face i false x) x = x
  right : ∀ i x, D.mul i x (D.face i true x) = x
  assoc : ∀ i x y z, SelectedV7100Match D i x y → SelectedV7100Match D i y z →
    D.mul i (D.mul i x y) z = D.mul i x (D.mul i y z)
  boundary : ∀ i j, i < j → ∀ a x y, SelectedV7100Match D i x y →
    D.face j a (D.mul i x y) = D.mul i (D.face j a x) (D.face j a y)
  exchange : ∀ i j, i < j → ∀ x y z w, SelectedV7100Match D i x y →
    SelectedV7100Match D i z w → SelectedV7100Match D j x z → SelectedV7100Match D j y w →
    D.mul j (D.mul i x y) (D.mul i z w) = D.mul i (D.mul j x z) (D.mul j y w)


section Normalize
variable (D : SelectedV7100Ops n X)

def selectedV7101Norm : SelectedV7100Ops n X := by
  classical
  exact ⟨D.face,fun i x y => if SelectedV7100Match D i x y then D.mul i x y else x⟩

theorem selectedV7101On (i : Fin n) (x y : X) (p : SelectedV7100Match D i x y) :
    (selectedV7101Norm D).mul i x y = D.mul i x y := if_pos p

theorem selectedV7101Normalize (h : SelectedV7101Laws D) :
    SelectedV7100Strict (selectedV7101Norm D) := by
  have pair (i j : Fin n) (e : i < j) (a : Bool) (x y : X) (k : SelectedV7100Match D i x y) :
      SelectedV7100Match D i (D.face j a x) (D.face j a y) := by
    unfold SelectedV7100Match
    rw [h.lower i j e,h.lower i j e]
    exact k
  have step := selectedV7101On D
  refine ⟨h.parallel,h.lower,h.upper,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · intro i x y k
    exact if_neg (show ¬ SelectedV7100Match D i x y from k)
  · intro i x y k
    rw [step i x y k]
    exact h.src i x y k
  · intro i x y k
    rw [step i x y k]
    exact h.tgt i x y k
  · intro i x
    change (selectedV7101Norm D).mul i (D.face i false x) x = x
    rw [step i _ _ (h.parallel i true false x)]
    exact h.left i x
  · intro i x
    change (selectedV7101Norm D).mul i x (D.face i true x) = x
    rw [step i _ _ (h.parallel i false true x).symm]
    exact h.right i x
  · intro i x y z k l
    have p : SelectedV7100Match D i (D.mul i x y) z := (h.tgt i x y k).trans l
    have q : SelectedV7100Match D i x (D.mul i y z) := Eq.trans k (h.src i y z l).symm
    rw [step i x y k,step i y z l,step i _ _ p,step i _ _ q]
    exact h.assoc i x y z k l
  · intro i j e a x y k
    change D.face j a ((selectedV7101Norm D).mul i x y) = (selectedV7101Norm D).mul i (D.face j a x) (D.face j a y)
    rw [step i x y k,step i _ _ (pair i j e a x y k)]
    exact h.boundary i j e a x y k
  · intro i j e x y z w k l m o
    have p : SelectedV7100Match D j (D.mul i x y) (D.mul i z w) := by
      change D.face j true x = D.face j false z at m
      change D.face j true y = D.face j false w at o
      unfold SelectedV7100Match
      rw [h.boundary i j e true x y k,h.boundary i j e false z w l,m,o]
    have q : SelectedV7100Match D i (D.mul j x z) (D.mul j y w) := by
      have a (u v : X) (r : SelectedV7100Match D j u v) (b : Bool) :
          D.face i b (D.mul j u v) = D.face i b u := by
        rw [← h.lower i j e b false (D.mul j u v),h.src j u v r,h.lower i j e]
      unfold SelectedV7100Match
      rw [a x z m,a y w o]
      exact k
    rw [step i x y k,step i z w l,step j x z m,step j y w o,step j _ _ p,step i _ _ q]
    exact h.exchange i j e x y z w k l m o
end Normalize

section Arrow
structure SelectedV7101Arrow (C : Cat.{0,0}) where
  src : C
  tgt : C
  hom : src ⟶ tgt

variable {C E : Cat.{0,0}}
def selectedV7101Id (C : Cat.{0,0}) (x : C) : SelectedV7101Arrow C := ⟨x,x,𝟙 x⟩

def selectedV7101Comp (x y : SelectedV7101Arrow C) : SelectedV7101Arrow C := by
  classical
  exact if e : x.tgt = y.src then ⟨x.src,y.tgt,x.hom ≫ eqToHom e ≫ y.hom⟩ else x

def selectedV7101Base (C : Cat.{0,0}) : SelectedV7100Ops 1 (SelectedV7101Arrow C) where
  face _ b x := selectedV7101Id C (if b then x.tgt else x.src)
  mul _ := selectedV7101Comp

theorem selectedV7101CompEq {x y z : C} (f : x ⟶ y) (g : y ⟶ z) :
    selectedV7101Comp (⟨x,y,f⟩ : SelectedV7101Arrow C) ⟨y,z,g⟩ = ⟨x,z,f ≫ g⟩ := by
  simp [selectedV7101Comp]

theorem selectedV7101Endpoint (i : Fin 1) {x y : SelectedV7101Arrow C} :
    SelectedV7100Match (selectedV7101Base C) i x y ↔ x.tgt = y.src := by
  change selectedV7101Id C x.tgt = selectedV7101Id C y.src ↔ _
  exact ⟨fun e => congrArg SelectedV7101Arrow.src e,congrArg (selectedV7101Id C)⟩

theorem selectedV7101BaseLaws (C : Cat.{0,0}) : SelectedV7101Laws (selectedV7101Base C) := by
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · intro i a b x
    cases a <;> rfl
  · intro i j h
    omega
  · intro i j h
    omega
  · rintro i ⟨x,y,f⟩ ⟨u,z,g⟩ h
    have e : y = u := (selectedV7101Endpoint i).mp h
    subst u
    change selectedV7101Id C (selectedV7101Comp (⟨x,y,f⟩ : SelectedV7101Arrow C) ⟨y,z,g⟩).src = _
    rw [selectedV7101CompEq]
    rfl
  · rintro i ⟨x,y,f⟩ ⟨u,z,g⟩ h
    have e : y = u := (selectedV7101Endpoint i).mp h
    subst u
    change selectedV7101Id C (selectedV7101Comp (⟨x,y,f⟩ : SelectedV7101Arrow C) ⟨y,z,g⟩).tgt = _
    rw [selectedV7101CompEq]
    rfl
  · rintro i ⟨x,y,f⟩
    exact (selectedV7101CompEq (C := C) (𝟙 x) f).trans (by rw [Category.id_comp])
  · rintro i ⟨x,y,f⟩
    exact (selectedV7101CompEq (C := C) f (𝟙 y)).trans (by rw [Category.comp_id])
  · rintro i ⟨x,y,f⟩ ⟨u,z,g⟩ ⟨v,w,k⟩ h l
    have e : y = u := (selectedV7101Endpoint i).mp h
    have d : z = v := (selectedV7101Endpoint i).mp l
    subst u v
    change selectedV7101Comp (selectedV7101Comp (⟨x,y,f⟩ : SelectedV7101Arrow C) ⟨y,z,g⟩) ⟨z,w,k⟩ =
      selectedV7101Comp ⟨x,y,f⟩ (selectedV7101Comp ⟨y,z,g⟩ ⟨z,w,k⟩)
    rw [selectedV7101CompEq,selectedV7101CompEq,selectedV7101CompEq,selectedV7101CompEq,Category.assoc]
  · intro i j h
    omega
  · intro i j h
    omega
end Arrow

section Strings
variable (D : SelectedV7100Ops n X)

def selectedV7101List : SelectedV7100Ops (n+1) (List X) where
  face := Fin.cases (fun _ _ => []) (fun i b => List.map (D.face i b))
  mul := Fin.cases (fun x y => x ++ y) (fun i => List.zipWith (D.mul i))

theorem selectedV7101Append (i : Fin n) (x y z w : List X) (p : x.length = z.length) :
    List.zipWith (D.mul i) (x ++ y) (z ++ w) =
      List.zipWith (D.mul i) x z ++ List.zipWith (D.mul i) y w := by
  induction x generalizing z with
  | nil => cases z <;> simp_all
  | cons a x ih =>
    cases z with
    | nil => simp at p
    | cons c z =>
      simp only [List.length_cons,Nat.succ.injEq] at p
      simp only [List.cons_append,List.zipWith,ih z p]

theorem selectedV7101ListLaws (h : SelectedV7101Laws D) :
    SelectedV7101Laws (selectedV7101List D) := by
  refine ⟨?_,?_,?_,?_,?_,?_,?_,?_,?_,?_⟩
  · intro i a b x
    cases i using Fin.cases with
    | zero => rfl
    | succ i =>
      induction x with
      | nil => rfl
      | cons u x ih =>
        exact congrArg₂ List.cons (h.parallel i a b u) ih
  · intro i j e a b x
    cases j using Fin.cases with
    | zero => exact False.elim (Nat.not_lt_zero i.val e)
    | succ j =>
      cases i using Fin.cases with
      | zero => rfl
      | succ i =>
        have k := Fin.succ_lt_succ_iff.mp e
        induction x with
        | nil => rfl
        | cons u x ih => exact congrArg₂ List.cons (h.lower i j k a b u) ih
  · intro i j e a b x
    cases j using Fin.cases with
    | zero => exact False.elim (Nat.not_lt_zero i.val e)
    | succ j =>
      cases i using Fin.cases with
      | zero => rfl
      | succ i =>
        have k := Fin.succ_lt_succ_iff.mp e
        induction x with
        | nil => rfl
        | cons u x ih => exact congrArg₂ List.cons (h.upper i j k a b u) ih
  · intro i x y k
    cases i using Fin.cases with
    | zero => rfl
    | succ i =>
      change List.map (D.face i true) x = List.map (D.face i false) y at k
      induction x generalizing y with
      | nil => cases y <;> rfl
      | cons a x ih =>
        cases y with
        | nil => simp at k
        | cons b y =>
          obtain ⟨p,q⟩ := List.cons.inj k
          exact congrArg₂ List.cons (h.src i a b p) (ih y q)
  · intro i x y k
    cases i using Fin.cases with
    | zero => rfl
    | succ i =>
      change List.map (D.face i true) x = List.map (D.face i false) y at k
      induction x generalizing y with
      | nil =>
        cases y with
        | nil => rfl
        | cons => simp at k
      | cons a x ih =>
        cases y with
        | nil => simp at k
        | cons b y =>
          obtain ⟨p,q⟩ := List.cons.inj k
          exact congrArg₂ List.cons (h.tgt i a b p) (ih y q)
  · intro i x
    cases i using Fin.cases with
    | zero => exact List.nil_append _
    | succ i =>
      induction x with
      | nil => rfl
      | cons a x ih => exact congrArg₂ List.cons (h.left i a) ih
  · intro i x
    cases i using Fin.cases with
    | zero => exact List.append_nil _
    | succ i =>
      induction x with
      | nil => rfl
      | cons a x ih => exact congrArg₂ List.cons (h.right i a) ih
  · intro i x y z p q
    cases i using Fin.cases with
    | zero => exact List.append_assoc _ _ _
    | succ i =>
      change List.map (D.face i true) x = List.map (D.face i false) y at p
      change List.map (D.face i true) y = List.map (D.face i false) z at q
      induction x generalizing y z with
      | nil => rfl
      | cons a x ih =>
        cases y with
        | nil => simp at p
        | cons b y =>
          cases z with
          | nil => simp at q
          | cons c z =>
            obtain ⟨p₁,p₂⟩ := List.cons.inj p
            obtain ⟨q₁,q₂⟩ := List.cons.inj q
            exact congrArg₂ List.cons (h.assoc i a b c p₁ q₁) (ih y z p₂ q₂)
  · intro i j e a x y k
    cases j using Fin.cases with
    | zero => exact False.elim (Nat.not_lt_zero i.val e)
    | succ j =>
      cases i using Fin.cases with
      | zero => exact List.map_append
      | succ i =>
        have l := Fin.succ_lt_succ_iff.mp e
        change List.map (D.face i true) x = List.map (D.face i false) y at k
        induction x generalizing y with
        | nil => rfl
        | cons u x ih =>
          cases y with
          | nil => simp at k
          | cons v y =>
            obtain ⟨p,q⟩ := List.cons.inj k
            exact congrArg₂ List.cons (h.boundary i j l a u v p) (ih y q)
  · intro i j e x y z w k l m o
    cases j using Fin.cases with
    | zero => exact False.elim (Nat.not_lt_zero i.val e)
    | succ j =>
      change List.map (D.face j true) x = List.map (D.face j false) z at m
      change List.map (D.face j true) y = List.map (D.face j false) w at o
      cases i using Fin.cases with
      | zero =>
        apply selectedV7101Append D j x y z w
        simpa only [List.length_map] using congrArg List.length m
      | succ i =>
        have t := Fin.succ_lt_succ_iff.mp e
        change List.map (D.face i true) x = List.map (D.face i false) y at k
        change List.map (D.face i true) z = List.map (D.face i false) w at l
        induction x generalizing y z w with
        | nil => rfl
        | cons a x ih =>
          cases y with
          | nil => simp at k
          | cons b y =>
            cases z with
            | nil => simp at m
            | cons c z =>
              cases w with
              | nil => simp at o
              | cons d w =>
                obtain ⟨k₁,k₂⟩ := List.cons.inj k
                obtain ⟨l₁,l₂⟩ := List.cons.inj l
                obtain ⟨m₁,m₂⟩ := List.cons.inj m
                obtain ⟨o₁,o₂⟩ := List.cons.inj o
                exact congrArg₂ List.cons (h.exchange i j t a b c d k₁ l₁ m₁ o₁)
                  (by apply ih y z w <;> assumption)
end Strings

section Towers
variable {C E : Cat.{0,0}}
def selectedV7101Map (F : C ⥤ E) (x : SelectedV7101Arrow C) :
    SelectedV7101Arrow E := ⟨F.obj x.src,F.obj x.tgt,F.map x.hom⟩

structure SelectedV7101Respects (D : SelectedV7100Ops n X) (H : SelectedV7100Ops n Y)
    (p : X → Y) : Prop where
  face : ∀ i a x, p (D.face i a x) = H.face i a (p x)
  mul : ∀ i x y, SelectedV7100Match D i x y → p (D.mul i x y) = H.mul i (p x) (p y)

theorem selectedV7101MapRespects (F : C ⥤ E) :
    SelectedV7101Respects (selectedV7101Base C) (selectedV7101Base E) (selectedV7101Map F) := by
  constructor
  · intro i a x
    cases a <;> simp [selectedV7101Map,selectedV7101Base,selectedV7101Id]
  · rintro i ⟨x,y,f⟩ ⟨u,z,g⟩ k
    have e : y = u := (selectedV7101Endpoint i).mp k
    subst u
    change selectedV7101Map F (selectedV7101Comp (⟨x,y,f⟩ : SelectedV7101Arrow C) ⟨y,z,g⟩) =
      selectedV7101Comp ⟨F.obj x,F.obj y,F.map f⟩ ⟨F.obj y,F.obj z,F.map g⟩
    rw [selectedV7101CompEq,selectedV7101CompEq]
    simp only [selectedV7101Map,Functor.map_comp]

theorem selectedV7101Strings {D : SelectedV7100Ops n X} {H : SelectedV7100Ops n Y}
    {p : X → Y} (k : SelectedV7101Respects D H p) :
    SelectedV7101Respects (selectedV7101List D) (selectedV7101List H) (List.map p) := by
  constructor
  · intro i a x
    cases i using Fin.cases with
    | zero => rfl
    | succ i =>
      induction x with
      | nil => rfl
      | cons u x ih => exact congrArg₂ List.cons (k.face i a u) ih
  · intro i x y e
    cases i using Fin.cases with
    | zero => exact List.map_append
    | succ i =>
      change List.map (D.face i true) x = List.map (D.face i false) y at e
      induction x generalizing y with
      | nil => rfl
      | cons u x ih =>
        cases y with
        | nil => simp at e
        | cons v y =>
          obtain ⟨h,l⟩ := List.cons.inj e
          exact congrArg₂ List.cons (k.mul i u v h) (ih y l)

def SelectedV7101Cell (C : Cat.{0,0}) : Nat → Type
  | 0 => SelectedV7101Arrow C
  | d+1 => List (SelectedV7101Cell C d)

def selectedV7101Raw (C : Cat.{0,0}) : (d : Nat) → SelectedV7100Ops (d+1) (SelectedV7101Cell C d)
  | 0 => selectedV7101Base C
  | d+1 => selectedV7101List (selectedV7101Raw C d)

def selectedV7101Ops (C : Cat.{0,0}) (d : Nat) := selectedV7101Norm (selectedV7101Raw C d)

def selectedV7101Push (F : C ⥤ E) : (d : Nat) → SelectedV7101Cell C d → SelectedV7101Cell E d
  | 0 => selectedV7101Map F
  | d+1 => List.map (selectedV7101Push F d)

theorem selectedV7101Finite (C : Cat.{0,0}) (d : Nat) :
    SelectedV7100Strict (selectedV7101Ops C d) := by
  apply selectedV7101Normalize
  induction d with
  | zero => exact selectedV7101BaseLaws C
  | succ d ih => exact selectedV7101ListLaws _ ih

theorem selectedV7101RawMap (F : C ⥤ E) (d : Nat) :
    SelectedV7101Respects (selectedV7101Raw C d) (selectedV7101Raw E d) (selectedV7101Push F d) := by
  induction d with
  | zero => exact selectedV7101MapRespects F
  | succ d ih => exact selectedV7101Strings ih

theorem selectedV7101PushLaws (F : C ⥤ E) (d : Nat) :
    SelectedV7101Respects (selectedV7101Ops C d) (selectedV7101Ops E d) (selectedV7101Push F d) := by
  have h := selectedV7101RawMap F d
  refine ⟨h.face,?_⟩
  intro i x y k
  have m : SelectedV7100Match (selectedV7101Raw E d) i (selectedV7101Push F d x)
      (selectedV7101Push F d y) := by
    change (selectedV7101Raw C d).face i true x = (selectedV7101Raw C d).face i false y at k
    unfold SelectedV7100Match
    rw [← h.face,← h.face,k]
  unfold selectedV7101Ops
  rw [selectedV7101On (selectedV7101Raw C d) i x y k,selectedV7101On _ _ _ _ m]
  exact h.mul i x y k

theorem selectedV7101PushComp {U : Cat.{0,0}} (F : C ⥤ E) (G : E ⥤ U) (d : Nat)
    (x : SelectedV7101Cell C d) :
    selectedV7101Push G d (selectedV7101Push F d x) = selectedV7101Push (F ⋙ G) d x := by
  induction d with
  | zero => rfl
  | succ d ih =>
    change List.map (selectedV7101Push G d) (List.map (selectedV7101Push F d) x) = List.map (selectedV7101Push (F ⋙ G) d) x
    rw [List.map_map]
    exact congrArg (fun f => List.map f x) (funext ih)

theorem selectedV7101Join (C : Cat.{0,0}) (d : Nat) (x y : List (SelectedV7101Cell C d)) :
    (selectedV7101Ops C (d+1)).mul 0 x y = x ++ y :=
  selectedV7101On (selectedV7101Raw C (d+1)) 0 x y rfl

theorem selectedV7101Inside (C : Cat.{0,0}) (d : Nat) (i : Fin (d+1))
    (x y : SelectedV7101Cell C d) (k : SelectedV7100Match (selectedV7101Ops C d) i x y) :
    (selectedV7101Ops C (d+1)).mul i.succ [x] [y] = [(selectedV7101Ops C d).mul i x y] := by
  have m : SelectedV7100Match (selectedV7101Raw C (d+1)) i.succ [x] [y] :=
    congrArg (fun a => [a]) (show (selectedV7101Raw C d).face i true x =
      (selectedV7101Raw C d).face i false y from k)
  unfold selectedV7101Ops
  rw [selectedV7101On _ _ _ _ m,selectedV7101On (selectedV7101Raw C d) i x y k]
  rfl
end Towers

section Incidence
variable {a b : Fin 9} (A B : SelectedV688Vertex a b)
abbrev selectedV7101Global := Cat.of (SelectedV688Space selectedV688GlobalH A B)
abbrev selectedV7101Site (s : Site) := Cat.of (SelectedV688Space (selectedV700Site s) A B)
local notation "G₁" => selectedV7101Global A B
local notation "L₁" => selectedV7101Site A B

def selectedV7101Project (s : Site) : G₁ ⥤ L₁ s := selectedV706Project A B s

theorem selectedV7101Objects (x y : G₁)
    (h : ∀ s, (selectedV7101Project A B s).obj x = (selectedV7101Project A B s).obj y) : x = y := by
  let l := fun s => (selectedV706Project A B s).obj y
  have p : selectedV707Compatible A B l :=
    fun _ _ e => congrArg (fun F => F.obj y) (selectedV706Natural A B e)
  exact ((selectedV707Descent A B l).mp p).unique h (fun _ => rfl)

theorem selectedV7101Arrows (x y : SelectedV7101Arrow G₁)
    (h : ∀ s, selectedV7101Map (selectedV7101Project A B s) x =
      selectedV7101Map (selectedV7101Project A B s) y) : x = y := by
  rcases y with ⟨u,v,g⟩
  rcases x with ⟨x,y,f⟩
  have e : x = u := selectedV7101Objects A B x u
    (fun s => congrArg SelectedV7101Arrow.src (h s))
  have k : y = v := selectedV7101Objects A B y v
    (fun s => congrArg SelectedV7101Arrow.tgt (h s))
  subst u v
  have w : f = g := by
    apply (selectedV796Joint x y f g).mpr
    intro s
    exact eq_of_heq (SelectedV7101Arrow.mk.inj (h s)).2.2
  subst g
  rfl

def selectedV7101Observe (d : Nat) (s : Site) :=
  selectedV7101Push (selectedV7101Project A B s) d

theorem selectedV7101Joint (d : Nat) (x y : SelectedV7101Cell G₁ d)
    (h : ∀ s, selectedV7101Observe A B d s x = selectedV7101Observe A B d s y) : x = y := by
  induction d with
  | zero => exact selectedV7101Arrows A B x y h
  | succ d ih =>
    change List (SelectedV7101Cell G₁ d) at x y
    change ∀ s, List.map (selectedV7101Observe A B d s) x =
      List.map (selectedV7101Observe A B d s) y at h
    induction x generalizing y with
    | nil =>
      cases y with
      | nil => rfl
      | cons => have k := h (.face (.pentagon .north)); simp at k
    | cons a x jh =>
      cases y with
      | nil => have k := h (.face (.pentagon .north)); simp at k
      | cons b y =>
        exact congrArg₂ List.cons (ih a b (fun s => (List.cons.inj (h s)).1))
          (jh y (fun s => (List.cons.inj (h s)).2))

def selectedV7101Local (d : Nat) (s : Site) := selectedV7101Ops (L₁ s) d

theorem selectedV7101Preserve (d : Nat) :
    SelectedV7100Preserves (selectedV7101Observe A B d) (selectedV7101Local A B d)
      (selectedV7101Ops G₁ d) :=
  ⟨fun s => (selectedV7101PushLaws (selectedV7101Project A B s) d).face,
   fun s => (selectedV7101PushLaws (selectedV7101Project A B s) d).mul⟩

theorem selectedV7101Closed (d : Nat) :
    SelectedV7100Closed (selectedV7101Observe A B d) (selectedV7101Local A B d) := by
  have h := selectedV7101Preserve A B d
  exact ⟨fun i a x => ⟨(selectedV7101Ops G₁ d).face i a x,fun s => h.face s i a x⟩,
    fun i x y k => ⟨(selectedV7101Ops G₁ d).mul i x y,fun s => h.mul s i x y
      ((selectedV7100MatchIff _ _ (selectedV7101Joint A B d) h i x y).mpr k)⟩⟩

theorem selectedV7101Lift (d : Nat) :
    ∃! P : SelectedV7100Ops (d+1) (SelectedV7101Cell G₁ d), SelectedV7100Strict P ∧
      SelectedV7100Preserves (selectedV7101Observe A B d) (selectedV7101Local A B d) P :=
  (selectedV7100Lift _ _ (selectedV7101Joint A B d)
    (fun s => selectedV7101Finite (L₁ s) d)).mpr (selectedV7101Closed A B d)

def selectedV7101Four : SelectedV7100Ops 4 (SelectedV7101Cell G₁ 3) :=
  selectedV7101Ops G₁ 3

theorem selectedV7101FourExact :
    SelectedV7100Strict (selectedV7101Four A B) ∧
    ∀ P : SelectedV7100Ops 4 (SelectedV7101Cell G₁ 3), SelectedV7100Strict P →
      SelectedV7100Preserves (selectedV7101Observe A B 3) (selectedV7101Local A B 3) P →
      P = selectedV7101Four A B :=
  ⟨selectedV7101Finite G₁ 3,fun _ h k => (selectedV7101Lift A B 3).unique
    ⟨h,k⟩ ⟨selectedV7101Finite G₁ 3,selectedV7101Preserve A B 3⟩⟩

theorem selectedV7101Restriction {s t : Site} (e : s ≤ t) (d : Nat) (x : SelectedV7101Cell G₁ d) :
    selectedV7101Push (C := L₁ s) (E := L₁ t) (selectedV706Restrict A B e) d
      (selectedV7101Observe A B d s x) = selectedV7101Observe A B d t x := by
  unfold selectedV7101Observe
  rw [selectedV7101PushComp]
  exact congrArg (fun F : G₁ ⥤ L₁ t => selectedV7101Push F d x) (selectedV706Natural A B e)
end Incidence

section Truncation
variable (D : SelectedV7100Ops n X)
def SelectedV7101Skel (i : Fin n) := {x : X // D.face i false x = x}
def selectedV7101Cut (h : SelectedV7100Strict D) (i : Fin n) (b : Bool) (x : X) :
    SelectedV7101Skel D i := ⟨D.face i b x,h.parallel i false b x⟩

theorem selectedV7101Retract (h : SelectedV7100Strict D) (i : Fin n) (b : Bool)
    (x : SelectedV7101Skel D i) : selectedV7101Cut D h i b x.val = x := by
  apply Subtype.ext
  change D.face i b x.val = x.val
  exact (congrArg (D.face i b) x.property.symm).trans
    ((h.parallel i b false x.val).trans x.property)

def selectedV7101Incl (h : SelectedV7100Strict D) {i j : Fin n} (e : i < j)
    (x : SelectedV7101Skel D i) : SelectedV7101Skel D j :=
  ⟨x.val,(congrArg (D.face j false) x.property.symm).trans
    ((h.upper i j e false false x.val).trans x.property)⟩

theorem selectedV7101Nested (h : SelectedV7100Strict D) {i j k : Fin n}
    (e : i < j) (f : j < k) (x : SelectedV7101Skel D i) :
    selectedV7101Incl D h f (selectedV7101Incl D h e x) =
      selectedV7101Incl D h (lt_trans e f) x := rfl

theorem selectedV7101CutCut (h : SelectedV7100Strict D) {i j : Fin n}
    (e : i < j) (a b : Bool) (x : X) :
    selectedV7101Cut D h i a (selectedV7101Cut D h j b x).val =
      selectedV7101Cut D h i a x := Subtype.ext (h.lower i j e a b x)

def selectedV7101Level (i : Fin n) (k : Fin i.val) : Fin n :=
  ⟨k.val,lt_trans k.isLt i.isLt⟩

def selectedV7101Below (i : Fin n) : SelectedV7100Ops i.val X where
  face k := D.face (selectedV7101Level i k)
  mul k := D.mul (selectedV7101Level i k)

theorem selectedV7101BelowLaws (h : SelectedV7100Strict D) (i : Fin n) :
    SelectedV7100Strict (selectedV7101Below D i) :=
  ⟨fun k => h.parallel (selectedV7101Level i k),
   fun k l e => h.lower (selectedV7101Level i k) (selectedV7101Level i l) e,
   fun k l e => h.upper (selectedV7101Level i k) (selectedV7101Level i l) e,
   fun k => h.off (selectedV7101Level i k),fun k => h.src (selectedV7101Level i k),
   fun k => h.tgt (selectedV7101Level i k),fun k => h.left (selectedV7101Level i k),
   fun k => h.right (selectedV7101Level i k),fun k => h.assoc (selectedV7101Level i k),
   fun k l e => h.boundary (selectedV7101Level i k) (selectedV7101Level i l) e,
   fun k l e => h.exchange (selectedV7101Level i k) (selectedV7101Level i l) e⟩

theorem selectedV7101Skeleton (h : SelectedV7100Strict D) (i : Fin n) :
    ∃! P : SelectedV7100Ops i.val (SelectedV7101Skel D i), SelectedV7100Strict P ∧
      SelectedV7100Preserves (fun (_ : Unit) (x : SelectedV7101Skel D i) => x.val)
        (fun _ => selectedV7101Below D i) P := by
  apply (selectedV7100Lift _ _ (fun _ _ w => Subtype.ext (w ()))
    (fun _ => selectedV7101BelowLaws D h i)).mpr
  constructor
  · intro k b x
    exact ⟨⟨D.face (selectedV7101Level i k) b x.val,
      h.upper (selectedV7101Level i k) i k.isLt false b x.val⟩,fun _ => rfl⟩
  · intro k x y p
    refine ⟨⟨D.mul (selectedV7101Level i k) x.val y.val,?_⟩,fun _ => rfl⟩
    rw [h.boundary (selectedV7101Level i k) i k.isLt false x.val y.val (p ()),x.property,y.property]
end Truncation

section Directed
variable (C : Cat.{0,0})

def selectedV7101Single (x : SelectedV7101Arrow C) :
    (d : Nat) → SelectedV7101Cell C d
  | 0 => x
  | d+1 => [selectedV7101Single x d]

theorem selectedV7101SingleFace (x : SelectedV7101Arrow C) (d : Nat) (b : Bool) :
    (selectedV7101Ops C d).face (Fin.last d) b (selectedV7101Single C x d) =
      selectedV7101Single C ((selectedV7101Base C).face 0 b x) d := by
  induction d with
  | zero => rfl
  | succ d ih =>
    change [(selectedV7101Ops C d).face (Fin.last d) b (selectedV7101Single C x d)] =
      [selectedV7101Single C ((selectedV7101Base C).face 0 b x) d]
    rw [ih]

theorem selectedV7101Reverse (x : SelectedV7101Arrow C) (d : Nat) (y : SelectedV7101Cell C d)
    (k : SelectedV7100Match (selectedV7101Ops C d) (Fin.last d) (selectedV7101Single C x d) y)
    (l : SelectedV7100Match (selectedV7101Ops C d) (Fin.last d) y (selectedV7101Single C x d)) :
    Nonempty (x.tgt ⟶ x.src) := by
  induction d with
  | zero =>
    change SelectedV7101Arrow C at y
    have e : x.tgt = y.src := (selectedV7101Endpoint 0).mp k
    have f : y.tgt = x.src := (selectedV7101Endpoint 0).mp l
    exact ⟨eqToHom e ≫ y.hom ≫ eqToHom f⟩
  | succ d ih =>
    change List (SelectedV7101Cell C d) at y
    change [(selectedV7101Ops C d).face (Fin.last d) true (selectedV7101Single C x d)] =
      List.map ((selectedV7101Ops C d).face (Fin.last d) false) y at k
    change List.map ((selectedV7101Ops C d).face (Fin.last d) true) y =
      [(selectedV7101Ops C d).face (Fin.last d) false (selectedV7101Single C x d)] at l
    cases y with
    | nil => simp at k
    | cons z zs => exact ih z (List.cons.inj k).1 (List.cons.inj l).1

theorem selectedV7101Directed {a b : Fin 9} (A : SelectedV688Vertex a b) (d : Nat) :
    let D := selectedV7101Ops (selectedV7101Global A A) d
    ∃ x : SelectedV7101Cell (selectedV7101Global A A) d,
      ¬ ∃ y, SelectedV7100Match D (Fin.last d) x y ∧ SelectedV7100Match D (Fin.last d) y x := by
  have p := selectedV795Directed A
  rw [selectedV795Recover] at p
  obtain ⟨x,y,⟨f⟩,h⟩ := p
  let u : SelectedV7101Arrow (selectedV7101Global A A) := ⟨x.1,y.1,f.1⟩
  refine ⟨selectedV7101Single _ u d,?_⟩
  rintro ⟨z,k,l⟩
  obtain ⟨g⟩ := selectedV7101Reverse _ u d z k l
  have e : y.2 = x.2 := Subsingleton.elim _ _
  exact h ⟨(g,eqToHom e)⟩
end Directed

section Natural
variable {C E : Cat.{0,0}} (F : C ⥤ E) (d : Nat)
def selectedV7101SkelMap (i : Fin (d+1)) (x : SelectedV7101Skel (selectedV7101Ops C d) i) :
    SelectedV7101Skel (selectedV7101Ops E d) i :=
  ⟨selectedV7101Push F d x.val,((selectedV7101PushLaws F d).face i false x.val).symm.trans
    (congrArg (selectedV7101Push F d) x.property)⟩

theorem selectedV7101CutMap (i : Fin (d+1)) (b : Bool) (x : SelectedV7101Cell C d) :
    selectedV7101SkelMap F d i (selectedV7101Cut _ (selectedV7101Finite C d) i b x) =
      selectedV7101Cut _ (selectedV7101Finite E d) i b (selectedV7101Push F d x) :=
  Subtype.ext ((selectedV7101PushLaws F d).face i b x)

theorem selectedV7101InclMap {i j : Fin (d+1)} (e : i < j)
    (x : SelectedV7101Skel (selectedV7101Ops C d) i) :
    selectedV7101SkelMap F d j (selectedV7101Incl _ (selectedV7101Finite C d) e x) =
      selectedV7101Incl _ (selectedV7101Finite E d) e (selectedV7101SkelMap F d i x) := rfl
end Natural

#print axioms SelectedV7101Laws
#print axioms selectedV7101Norm
#print axioms selectedV7101On
#print axioms selectedV7101Normalize
#print axioms SelectedV7101Arrow
#print axioms selectedV7101Id
#print axioms selectedV7101Comp
#print axioms selectedV7101Base
#print axioms selectedV7101CompEq
#print axioms selectedV7101Endpoint
#print axioms selectedV7101BaseLaws
#print axioms selectedV7101List
#print axioms selectedV7101Append
#print axioms selectedV7101ListLaws
#print axioms selectedV7101Map
#print axioms SelectedV7101Respects
#print axioms selectedV7101MapRespects
#print axioms selectedV7101Strings
#print axioms SelectedV7101Cell
#print axioms selectedV7101Raw
#print axioms selectedV7101Ops
#print axioms selectedV7101Push
#print axioms selectedV7101Finite
#print axioms selectedV7101RawMap
#print axioms selectedV7101PushLaws
#print axioms selectedV7101PushComp
#print axioms selectedV7101Join
#print axioms selectedV7101Inside
#print axioms selectedV7101Global
#print axioms selectedV7101Site
#print axioms selectedV7101Project
#print axioms selectedV7101Objects
#print axioms selectedV7101Arrows
#print axioms selectedV7101Observe
#print axioms selectedV7101Joint
#print axioms selectedV7101Local
#print axioms selectedV7101Preserve
#print axioms selectedV7101Closed
#print axioms selectedV7101Lift
#print axioms selectedV7101Four
#print axioms selectedV7101FourExact
#print axioms selectedV7101Restriction
#print axioms SelectedV7101Skel
#print axioms selectedV7101Cut
#print axioms selectedV7101Retract
#print axioms selectedV7101Incl
#print axioms selectedV7101Nested
#print axioms selectedV7101CutCut
#print axioms selectedV7101Level
#print axioms selectedV7101Below
#print axioms selectedV7101BelowLaws
#print axioms selectedV7101Skeleton
#print axioms selectedV7101Single
#print axioms selectedV7101SingleFace
#print axioms selectedV7101Reverse
#print axioms selectedV7101Directed
#print axioms selectedV7101SkelMap
#print axioms selectedV7101CutMap
#print axioms selectedV7101InclMap
end
end KUOS.Architecture.QiC60SharedEdgeV7101
