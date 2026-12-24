import KUOS.Architecture.QiC60ComparisonCoherenceV7_92

/-! Cutting directed entrances and strong horizontal coreflection.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV793
open KUOS.Architecture.QiC60SharedEdgeV792
open KUOS.Architecture.QiC60SharedEdgeV698
open KUOS.Architecture.QiC60SharedEdgeV791
open KUOS.Architecture.QiC60SharedEdgeV790
open KUOS.Architecture.QiC60SharedEdgeV789
open KUOS.Architecture.QiC60SharedEdgeV788
open KUOS.Architecture.QiC60SharedEdgeV735
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.DependentOriginationExactUniversalLabelledBiequivalenceV4_89
open KUOS.Architecture.QiC60SharedEdgeV787
open KUOS.Architecture.QiC60SharedEdgeV786
open KUOS.Architecture.QiC60SharedEdgeV785
open KUOS.Architecture.QiC60SharedEdgeV729
open KUOS.Architecture.QiC60SharedEdgeV784
open KUOS.Architecture.QiC60SharedEdgeV728
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV726
open KUOS.Architecture.QiC60SharedEdgeV725
open KUOS.Architecture.QiC60SharedEdgeV717
open KUOS.Architecture.QiC60SharedEdgeV724
open KUOS.Architecture.QiC60SharedEdgeV716
open KUOS.Architecture.QiC60SharedEdgeV715
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV667
open KUOS.Architecture.QiC60SharedEdgeV709
open KUOS.Architecture.QiC60SharedEdgeV710
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV712
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV714
open CategoryTheory
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV719
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV696
open KUOS.Architecture.QiC60SharedEdgeV718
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
open KUOS.Architecture.QiC60SharedEdgeV708
open KUOS.Architecture.QiC60SharedEdgeV656N
open CategoryTheory.Limits
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section
open scoped CategoryTheory.Bicategory


open scoped CategoryTheory.Prod

section Cut
variable {S : Type} [Quiver.{0} S] (H : S → S → Cat.{0,0}) {A B C : S}

theorem selectedV793Split (p : Quiver.Path A B) (q : Quiver.Path B C)
    (z : selectedV688Fibre H (p.comp q)) :
    ∃ (x : selectedV688Fibre H p) (y : selectedV688Fibre H q),
      (selectedV688Join H p q).obj (x,y) = z := by
  induction q with
  | nil => exact ⟨z,⟨PUnit.unit⟩,rfl⟩
  | cons q e ih =>
    obtain ⟨x,y,h⟩ := ih z.1
    exact ⟨x,(y,z.2),_root_.Prod.ext h rfl⟩

theorem selectedV793Object (p : Quiver.Path A B) (q : Quiver.Path B C)
    (Z : SelectedV688Space H A C) (h : Z.1 = p.comp q) :
    ∃ (U : SelectedV688Space H A B) (V : SelectedV688Space H B C),
      U.1 = p ∧ V.1 = q ∧ (selectedV688Compose H A B C).obj (U,V) = Z := by
  rcases Z with ⟨r,z⟩
  change r = p.comp q at h
  subst r
  obtain ⟨x,y,rfl⟩ := selectedV793Split H p q z
  exact ⟨⟨p,x⟩,⟨q,y⟩,rfl,rfl,rfl⟩

theorem selectedV793Cut {U X : SelectedV688Space H A B} {V Y : SelectedV688Space H B C}
    (h : U.1 = X.1) (k : V.1 = Y.1)
    (f : (selectedV688Compose H A B C).obj (U,V) ⟶ (selectedV688Compose H A B C).obj (X,Y)) :
    ∃ (l : U ⟶ X) (r : V ⟶ Y), selectedV689Horizontal H l r = f := by
  rcases U with ⟨p,u⟩
  rcases X with ⟨p',x⟩
  rcases V with ⟨q,v⟩
  rcases Y with ⟨q',y⟩
  change p = p' at h
  change q = q' at k
  subst p'
  subst q'
  let E := selectedV698Cut H p q u x v y
  exact ⟨selectedV689FibreMap H p (E.symm f).1, selectedV689FibreMap H q (E.symm f).2,
    (selectedV698Horizontal H p q (E.symm f).1 (E.symm f).2).symm.trans (E.apply_symm_apply f)⟩

theorem selectedV793Injective {U X : SelectedV688Space H A B} {V Y : SelectedV688Space H B C}
    {l l' : U ⟶ X} {r r' : V ⟶ Y}
    (h : selectedV689Horizontal H l r = selectedV689Horizontal H l' r') :
    l = l' ∧ r = r' := by
  have hp := selectedV688ShapeHom H l
  have hq := selectedV688ShapeHom H r
  rcases U with ⟨p,u⟩
  rcases X with ⟨p',x⟩
  rcases V with ⟨q,v⟩
  rcases Y with ⟨q',y⟩
  change p = p' at hp
  change q = q' at hq
  subst p'
  subst q'
  let L := CategoryTheory.Sigma.incl (C := fun s : Quiver.Path A B =>
    (selectedV688Fibre H s : Type)) p
  let R := CategoryTheory.Sigma.incl (C := fun s : Quiver.Path B C =>
    (selectedV688Fibre H s : Type)) q
  obtain ⟨i,rfl⟩ := L.map_surjective (X := u) (Y := x) l
  obtain ⟨j,rfl⟩ := L.map_surjective (X := u) (Y := x) l'
  obtain ⟨a,rfl⟩ := R.map_surjective (X := v) (Y := y) r
  obtain ⟨b,rfl⟩ := R.map_surjective (X := v) (Y := y) r'
  have w : (i,a) = (j,b) := (selectedV698Cut H p q u x v y).injective h
  exact ⟨congrArg L.map (congrArg _root_.Prod.fst w),congrArg R.map (congrArg _root_.Prod.snd w)⟩
end Cut

variable {a b : Fin 9} (A B C : SelectedV688Vertex a b)
variable (X : SelectedV721Object A B) (Y : SelectedV721Object B C)

theorem selectedV793Descent {U : SelectedV721Object A B} {V : SelectedV721Object B C}
    (p : ∀ s, (U.family s).1 = (X.family s).1)
    (q : ∀ s, (V.family s).1 = (Y.family s).1)
    (f : selectedV724Object A B C U V ⟶ selectedV724Object A B C X Y) :
    ∃ (l : U ⟶ X) (r : V ⟶ Y), (selectedV724Compose A B C).map (l ×ₘ r) = f := by
  choose l r e using fun s => selectedV793Cut (selectedV700Site s) (p s) (q s) (f.val s)
  have w (s t : Site) (h : s ≤ t) :
      ((selectedV706Restrict A B h).map (l s) ≫ X.glue s t h = U.glue s t h ≫ l t) ∧
      ((selectedV706Restrict B C h).map (r s) ≫ Y.glue s t h = V.glue s t h ≫ r t) := by
    have d := f.property s t h
    change (selectedV706Restrict A C h).map (f.val s) ≫ selectedV724Glue A B C X Y s t h =
      selectedV724Glue A B C U V s t h ≫ f.val t at d
    unfold selectedV724Glue at d
    rw [← e s,← e t,selectedV724Slide,Category.assoc,← selectedV689Interchange] at d
    exact selectedV793Injective (selectedV700Site t)
      ((cancel_epi (selectedV724Align A B C h (U.family s) (V.family s)).hom).mp d)
  exact ⟨⟨l,fun s t h => (w s t h).1⟩,⟨r,fun s t h => (w s t h).2⟩,
    Subtype.ext (funext e)⟩

def selectedV793Align (U : SelectedV688Space selectedV688GlobalH A B)
    (V : SelectedV688Space selectedV688GlobalH B C) :
    (selectedV722Comparison A C).obj ((selectedV688Compose selectedV688GlobalH A B C).obj (U,V)) ≅
      selectedV724Object A B C ((selectedV722Comparison A B).obj U) ((selectedV722Comparison B C).obj V) :=
  (selectedV721Include A C).mapIso ((selectedV714Comparison A B C).app (U,V)) ≪≫
    (selectedV724Include A B C).app ((selectedV713Comparison A B).obj U,
      (selectedV713Comparison B C).obj V)

theorem selectedV793Entrance (W : SelectedV688Space selectedV688GlobalH A C)
    (f : (selectedV722Comparison A C).obj W ⟶ selectedV724Object A B C X Y) :
    ∃ (U : SelectedV688Space selectedV688GlobalH A B) (V : SelectedV688Space selectedV688GlobalH B C)
      (i : (selectedV722Comparison A C).obj W ≅
        selectedV724Object A B C ((selectedV722Comparison A B).obj U) ((selectedV722Comparison B C).obj V))
      (l : (selectedV722Comparison A B).obj U ⟶ X) (r : (selectedV722Comparison B C).obj V ⟶ Y),
      i.hom ≫ (selectedV724Compose A B C).map (l ×ₘ r) = f := by
  obtain ⟨p,hp,_⟩ := selectedV707Comparison A B X.family (fun s t h => Or.inl ⟨X.glue s t h⟩)
  obtain ⟨q,hq,_⟩ := selectedV707Comparison B C Y.family (fun s t h => Or.inl ⟨Y.glue s t h⟩)
  have shape (s : Site) : W.1 = p.comp q := by
    have k := selectedV688ShapeHom (selectedV700Site s) (f.val s)
    change W.1 = (X.family s).1.comp (Y.family s).1 at k
    rw [hp s,hq s] at k
    exact k
  obtain ⟨U,V,hu,hv,rfl⟩ := selectedV793Object selectedV688GlobalH p q W
    (shape (.face (.pentagon .north)))
  let i := selectedV793Align A B C U V
  obtain ⟨l,r,k⟩ := selectedV793Descent A B C X Y
    (U := (selectedV722Comparison A B).obj U) (V := (selectedV722Comparison B C).obj V)
    (fun s => hu.trans (hp s).symm) (fun s => hv.trans (hq s).symm) (i.inv ≫ f)
  exact ⟨U,V,i,l,r,by rw [k,← Category.assoc,i.hom_inv_id,Category.id_comp]⟩

theorem selectedV793Reverse :
    Nonempty ((selectedV786Comonad A C).obj (selectedV724Object A B C X Y) ⟶
      selectedV724Object A B C ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B C).obj Y)) := by
  obtain ⟨U,V,i,l,r,_⟩ := selectedV793Entrance A B C X Y
    ((selectedV784Right A C).obj (selectedV724Object A B C X Y))
    ((selectedV784Adj A C).counit.app (selectedV724Object A B C X Y))
  exact ⟨i.hom ≫ (selectedV724Compose A B C).map
    (selectedV791In A B (selectedV727Zero A B U) l ×ₘ selectedV791In B C (selectedV727Zero B C V) r)⟩

theorem selectedV793Strong : IsIso (selectedV791C A B C X Y) :=
  (selectedV791Reverse A C (selectedV791C A B C X Y)).mp (selectedV793Reverse A B C X Y)

def selectedV793Iso :
    selectedV724Object A B C ((selectedV786Comonad A B).obj X) ((selectedV786Comonad B C).obj Y) ≅
    (selectedV786Comonad A C).obj (selectedV724Object A B C X Y) :=
  letI := selectedV793Strong A B C X Y
  asIso (selectedV791C A B C X Y)

theorem selectedV793Weight :
    ∀ s q e, selectedV792Weight A C (selectedV791C A B C X Y) s q e = 0 :=
  (selectedV792Iso A C _).mp (selectedV793Strong A B C X Y)

theorem selectedV793Add :
    ∀ s q e, selectedV792Weight A C ((selectedV786Comonad A C).ε.app (selectedV724Object A B C X Y)) s q e =
      selectedV792Weight A B ((selectedV786Comonad A B).ε.app X) s q e +
      selectedV792Weight B C ((selectedV786Comonad B C).ε.app Y) s q e :=
  (selectedV792Exact A B C X Y).mp (selectedV793Strong A B C X Y)

theorem selectedV793NoDrop :
    ¬ ∃ s q e, selectedV792Weight A C ((selectedV786Comonad A C).ε.app (selectedV724Object A B C X Y)) s q e <
      selectedV792Weight A B ((selectedV786Comonad A B).ε.app X) s q e +
      selectedV792Weight B C ((selectedV786Comonad B C).ε.app Y) s q e := by
  rintro ⟨s,q,e,h⟩
  exact (ne_of_lt h) (selectedV793Add A B C X Y s q e)

theorem selectedV793Universal (Z : SelectedV721Object A C)
    (z : selectedV720Zero A C Z.family Z.glue) (f : Z ⟶ selectedV724Object A B C X Y) :
    ∃! u : Z ⟶ selectedV724Object A B C ((selectedV786Comonad A B).obj X)
        ((selectedV786Comonad B C).obj Y),
      u ≫ (selectedV724Compose A B C).map
        ((selectedV786Comonad A B).ε.app X ×ₘ (selectedV786Comonad B C).ε.app Y) = f := by
  let i := selectedV793Iso A B C X Y
  let d := (selectedV786Comonad A C).ε.app (selectedV724Object A B C X Y)
  have e : i.hom ≫ d = (selectedV724Compose A B C).map
      ((selectedV786Comonad A B).ε.app X ×ₘ (selectedV786Comonad B C).ε.app Y) :=
    selectedV792Eps A B C X Y
  rw [← e]
  refine ⟨selectedV791In A C z f ≫ i.inv, ?_, ?_⟩
  · change (selectedV791In A C z f ≫ i.inv) ≫ i.hom ≫ d = f
    rw [Category.assoc,← Category.assoc i.inv,i.inv_hom_id,Category.id_comp]
    exact selectedV791InEq A C z f
  · intro u hu
    apply (cancel_mono i.hom).mp
    rw [Category.assoc,i.inv_hom_id,Category.comp_id]
    apply selectedV792In A C z
    rw [Category.assoc]
    exact hu.trans (selectedV791InEq A C z f).symm

#print axioms selectedV793Split
#print axioms selectedV793Object
#print axioms selectedV793Cut
#print axioms selectedV793Injective
#print axioms selectedV793Descent
#print axioms selectedV793Align
#print axioms selectedV793Entrance
#print axioms selectedV793Reverse
#print axioms selectedV793Strong
#print axioms selectedV793Iso
#print axioms selectedV793Weight
#print axioms selectedV793Add
#print axioms selectedV793NoDrop
#print axioms selectedV793Universal
end
end KUOS.Architecture.QiC60SharedEdgeV793
