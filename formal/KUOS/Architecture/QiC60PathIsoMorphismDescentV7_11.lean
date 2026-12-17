import KUOS.Architecture.QiC60PathIsoDescentV7_10

/-! Effective morphism descent for the face-supported total path diagram.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV711
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV621
open KUOS.Architecture.QiC60SharedEdgeV622
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV701
open KUOS.Architecture.QiC60SharedEdgeV702
open KUOS.Architecture.QiC60SharedEdgeV703
open KUOS.Architecture.QiC60SharedEdgeV690
open KUOS.Architecture.QiC60SharedEdgeV704
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

variable {a b : Fin 9}

theorem selectedV711Square {C D E : Type} [Category.{0} C] [Category.{0} D]
    [Category.{0} E] (P : C ⥤ D) (J : D ⥤ E) (G : C ⥤ E) (k : P ⋙ J = G)
    (x y : C) {u v : D} {w z : E} (e : P.obj x ≅ u) (r : P.obj y ≅ v)
    (i : J.obj u ≅ w) (j : J.obj v ≅ z) (l : G.obj x ≅ w) (m : G.obj y ≅ z)
    (hl : J.mapIso e ≪≫ i = eqToIso (congrArg (fun H : C ⥤ E => H.obj x) k) ≪≫ l)
    (hm : J.mapIso r ≪≫ j = eqToIso (congrArg (fun H : C ⥤ E => H.obj y) k) ≪≫ m)
    (f : u ⟶ v) (g : w ⟶ z) :
    J.map f ≫ j.hom = i.hom ≫ g ↔
      selectedV701Transport k x y (J.map (e.hom ≫ f ≫ r.inv)) =
        l.hom ≫ g ≫ m.inv := by
  subst G
  have h : J.map e.hom ≫ i.hom = l.hom := by
    simpa using congrArg CategoryTheory.Iso.hom hl
  have q : J.map r.hom ≫ j.hom = m.hom := by
    simpa using congrArg CategoryTheory.Iso.hom hm
  change _ ↔ J.map (e.hom ≫ f ≫ r.inv) = l.hom ≫ g ≫ m.inv
  rw [← cancel_mono m.hom, ← cancel_epi (J.map e.hom)]
  simp only [Functor.map_comp, Category.assoc, Iso.inv_hom_id, Category.comp_id]
  rw [← h, ← q]
  have hr : J.map r.inv ≫ J.map r.hom = 𝟙 _ := by
    rw [← J.map_comp, r.inv_hom_id, J.map_id]
  rw [← Category.assoc (J.map r.inv) (J.map r.hom), hr, Category.id_comp,
    Category.assoc (J.map e.hom) i.hom]

variable (A B : SelectedV688Vertex a b)

def selectedV711Family (X Y : selectedV707Family A B) :=
  ∀ s : Site, X s ⟶ Y s

def selectedV711Compatible {X Y : selectedV707Family A B}
    (d : selectedV710Data A B X) (b' : selectedV710Data A B Y)
    (f : selectedV711Family A B X Y) : Prop :=
  ∀ (s t : Site) (h : s ≤ t),
    (selectedV706Restrict A B h).map (f s) ≫ (b' s t h).hom = (d s t h).hom ≫ f t

variable {X Y : selectedV707Family A B}
    {U V : SelectedV688Space selectedV688GlobalH A B}
    {d : selectedV710Data A B X} {c : selectedV710Data A B Y}
    {e : selectedV710Frame A B X U} {r : selectedV710Frame A B Y V}

def selectedV711Conjugate (p : selectedV710Frame A B X U)
    (q : selectedV710Frame A B Y V) (f : selectedV711Family A B X Y) :
    selectedV708Family A B U V :=
  fun s => (p s).hom ≫ f s ≫ (q s).inv

theorem selectedV711Bridge (he : selectedV710Realizes A B X d U e)
    (hr : selectedV710Realizes A B Y c V r) (f : selectedV711Family A B X Y) :
    selectedV711Compatible A B d c f ↔
      selectedV708Compatible A B U V (selectedV711Conjugate A B e r f) := by
  have aux := fun (s t : Site) (h : s ≤ t) =>
    selectedV711Square (selectedV706Project A B s) (selectedV706Restrict A B h)
      (selectedV706Project A B t) (selectedV706Natural A B h) U V
      (e s) (r s) (d s t h) (c s t h) (e t) (r t) (he s t h) (hr s t h) (f s) (f t)
  exact ⟨fun H s t h => (aux s t h).mp (H s t h),
    fun H s t h => (aux s t h).mpr (H s t h)⟩

theorem selectedV711Recover (p : selectedV710Frame A B X U)
    (q : selectedV710Frame A B Y V) (f : selectedV711Family A B X Y) (F : U ⟶ V) :
    (∀ s, (selectedV706Project A B s).map F = selectedV711Conjugate A B p q f s) ↔
      ∀ s, (selectedV706Project A B s).map F ≫ (q s).hom = (p s).hom ≫ f s := by
  constructor
  · intro h s
    rw [h s]
    simp [selectedV711Conjugate]
  · intro h s
    rw [← cancel_mono (q s).hom, h s]
    simp [selectedV711Conjugate]

theorem selectedV711Unique (he : selectedV710Realizes A B X d U e)
    (hr : selectedV710Realizes A B Y c V r) (f : selectedV711Family A B X Y) :
    selectedV711Compatible A B d c f ↔ ∃! F : U ⟶ V,
      ∀ s, (selectedV706Project A B s).map F ≫ (r s).hom = (e s).hom ≫ f s := by
  rw [selectedV711Bridge A B he hr, selectedV708Unique]
  have H := selectedV711Recover A B e r f
  exact ⟨fun ⟨F,h,u⟩ => ⟨F,(H F).mp h,fun G k => u G ((H G).mpr k)⟩,
    fun ⟨F,h,u⟩ => ⟨F,(H F).mpr h,fun G k => u G ((H G).mp k)⟩⟩

def selectedV711Equiv (he : selectedV710Realizes A B X d U e)
    (hr : selectedV710Realizes A B Y c V r) :
    (U ⟶ V) ≃ {f : selectedV711Family A B X Y // selectedV711Compatible A B d c f} :=
  (selectedV708Equiv A B U V).trans
    { toFun := fun l => ⟨fun s => (e s).inv ≫ l.val s ≫ (r s).hom, by
        apply (selectedV711Bridge A B he hr _).mpr
        have h : selectedV711Conjugate A B e r
            (fun s => (e s).inv ≫ l.val s ≫ (r s).hom) = l.val := by
          funext s
          simp [selectedV711Conjugate]
        rw [h]
        exact l.property⟩
      invFun := fun f => ⟨selectedV711Conjugate A B e r f.val,
        (selectedV711Bridge A B he hr _).mp f.property⟩
      left_inv := by
        intro l
        apply Subtype.ext
        funext s
        simp [selectedV711Conjugate]
      right_inv := by
        intro f
        apply Subtype.ext
        funext s
        simp [selectedV711Conjugate] }

theorem selectedV711Iso (p : selectedV710Frame A B X U)
    (q : selectedV710Frame A B Y V) (f : selectedV711Family A B X Y) (F : U ⟶ V)
    (h : ∀ s, (selectedV706Project A B s).map F ≫ (q s).hom = (p s).hom ≫ f s) :
    IsIso F ↔ ∀ s, IsIso (f s) := by
  constructor
  · intro hF s
    have hs : f s = (p s).inv ≫ (selectedV706Project A B s).map F ≫ (q s).hom := by
      rw [h s]
      simp
    rw [hs]
    infer_instance
  · intro hf
    apply (selectedV706Faces A B F).mpr
    intro P
    rw [(selectedV711Recover A B p q f F).mpr h (Site.face P)]
    unfold selectedV711Conjugate
    have hi := hf (Site.face P)
    infer_instance

theorem selectedV711Obstruction (p : selectedV710Frame A B X U)
    (q : selectedV710Frame A B Y V) (f : selectedV711Family A B X Y) (F : U ⟶ V)
    (h : ∀ s, (selectedV706Project A B s).map F ≫ (q s).hom = (p s).hom ≫ f s) :
    (∀ t i, selectedV709Weight A B F t i = 0) ↔ ∀ s, IsIso (f s) :=
  (selectedV709Classification A B F).symm.trans (selectedV711Iso A B p q f F h)

theorem selectedV711Effective (α : selectedV710Data A B X) (β : selectedV710Data A B Y) :
    ∃ (M N : SelectedV688Space selectedV688GlobalH A B)
      (p : selectedV710Frame A B X M) (q : selectedV710Frame A B Y N),
      selectedV710Realizes A B X α M p ∧ selectedV710Realizes A B Y β N q ∧
      ∀ f : selectedV711Family A B X Y, selectedV711Compatible A B α β f ↔
        ∃! F : M ⟶ N, ∀ s, (selectedV706Project A B s).map F ≫ (q s).hom =
          (p s).hom ≫ f s := by
  obtain ⟨M,p,hp,_⟩ := selectedV710Exists A B X α
  obtain ⟨N,q,hq,_⟩ := selectedV710Exists A B Y β
  exact ⟨M,N,p,q,hp,hq,selectedV711Unique A B hp hq⟩

#print axioms selectedV711Square
#print axioms selectedV711Family
#print axioms selectedV711Compatible
#print axioms selectedV711Conjugate
#print axioms selectedV711Bridge
#print axioms selectedV711Recover
#print axioms selectedV711Unique
#print axioms selectedV711Equiv
#print axioms selectedV711Iso
#print axioms selectedV711Obstruction
#print axioms selectedV711Effective
end
end KUOS.Architecture.QiC60SharedEdgeV711
