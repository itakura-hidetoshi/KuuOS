import KUOS.Architecture.QiC60TransportedPeaksV7_46

/-! Disjoint C60 supports give genuine commuting entrance peaks.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV747
open KUOS.Architecture.QiC60SharedEdgeV746
open KUOS.Architecture.QiC60SharedEdgeV700
open KUOS.Architecture.QiC60SharedEdgeV706
open KUOS.Architecture.QiC60SharedEdgeV713
open KUOS.Architecture.QiC60SharedEdgeV720
open KUOS.Architecture.QiC60SharedEdgeV727
open KUOS.Architecture.QiC60SharedEdgeV745
open KUOS.Architecture.QiC60SharedEdgeV711
open KUOS.Architecture.QiC60SharedEdgeV719
open CategoryTheory
open Kuu.F112.Physical
open KUOS.Architecture.QiC60SharedEdgeV623
open KUOS.Architecture.QiC60SharedEdgeV665
open KUOS.Architecture.QiC60SharedEdgeV671
open KUOS.Architecture.QiC60SharedEdgeV685
open KUOS.Architecture.QiC60SharedEdgeV688
open KUOS.Architecture.QiC60SharedEdgeV689
open KUOS.Architecture.QiC60SharedEdgeV699
open KUOS.Architecture.QiC60SharedEdgeV721
open KUOS.Architecture.QiC60SharedEdgeV722
open KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV744
set_option backward.isDefEq.respectTransparency false
set_option autoImplicit false
set_option warningAsError true
set_option maxRecDepth 32768
set_option maxHeartbeats 64000000
noncomputable section

section Universal
variable {C : Type} [Category.{0} C] {X Y Z W : C}

/-- The universal property of a commuting square, with its equation kept separately. -/
def selectedV747Desc (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ W) (j : Z ⟶ W) : Prop :=
  ∀ (T : C) (a : Y ⟶ T) (b : Z ⟶ T), f ≫ a = g ≫ b →
    ∃! r : W ⟶ T, i ≫ r = a ∧ j ≫ r = b

theorem selectedV747Joint {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    (eq : f ≫ i = g ≫ j) (d : selectedV747Desc f g i j)
    {T : C} (r t : W ⟶ T) (hi : i ≫ r = i ≫ t) (hj : j ≫ r = j ≫ t) : r = t := by
  have e : f ≫ (i ≫ t) = g ≫ (j ≫ t) := by rw [← Category.assoc, eq, Category.assoc]
  exact (d T _ _ e).unique ⟨hi,hj⟩ ⟨rfl,rfl⟩

theorem selectedV747One (f : X ⟶ Y) (g : X ⟶ Z) (h : IsIso f ∨ IsIso g) :
    ∃ T : C, ∃ i : Y ⟶ T, ∃ j : Z ⟶ T, f ≫ i = g ≫ j ∧ selectedV747Desc f g i j := by
  rcases h with hf | hg
  · refine ⟨Z,inv f ≫ g,𝟙 Z,by simp,?_⟩
    intro T a b e
    refine ⟨b,⟨?_,Category.id_comp _⟩,?_⟩
    · rw [Category.assoc, ← e, IsIso.inv_hom_id_assoc]
    · intro r hr
      exact (Category.id_comp r).symm.trans hr.2
  · refine ⟨Y,𝟙 Y,inv g ≫ f,by simp,?_⟩
    intro T a b e
    refine ⟨a,⟨Category.id_comp _,?_⟩,?_⟩
    · rw [Category.assoc, e, IsIso.inv_hom_id_assoc]
    · intro r hr
      exact (Category.id_comp r).symm.trans hr.1

theorem selectedV747Product {E : Type} [Category.{0} E] {U V S T : E}
    {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    {a : U ⟶ V} {b : U ⟶ S} {c : V ⟶ T} {d : S ⟶ T}
    (l : selectedV747Desc f g i j) (r : selectedV747Desc a b c d) :
    selectedV747Desc (C := C × E) (X := (X,U)) (Y := (Y,V)) (Z := (Z,S))
      (W := (W,T)) (f,a) (g,b) (i,c) (j,d) := by
  intro M u v e
  obtain ⟨p,⟨pi,pj⟩,up⟩ := l M.1 u.1 v.1 (congrArg _root_.Prod.fst e)
  obtain ⟨q,⟨qc,qd⟩,uq⟩ := r M.2 u.2 v.2 (congrArg _root_.Prod.snd e)
  refine ⟨(p,q),⟨_root_.Prod.ext pi qc,_root_.Prod.ext pj qd⟩,?_⟩
  rintro k ⟨hk,hl⟩
  exact _root_.Prod.ext (up k.1 ⟨congrArg _root_.Prod.fst hk,congrArg _root_.Prod.fst hl⟩)
    (uq k.2 ⟨congrArg _root_.Prod.snd hk,congrArg _root_.Prod.snd hl⟩)

theorem selectedV747Image {E : Type} [Category.{0} E] (J : C ⥤ E) (h : J.FullyFaithful)
    {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    (d : selectedV747Desc f g i j) (T : C) (a : J.obj Y ⟶ J.obj T)
    (b : J.obj Z ⟶ J.obj T) (e : J.map f ≫ a = J.map g ≫ b) :
    ∃! r : J.obj W ⟶ J.obj T, J.map i ≫ r = a ∧ J.map j ≫ r = b := by
  have lift {L M : C} (u : L ⟶ M) (v : J.obj M ⟶ J.obj T) :
      J.map (u ≫ h.preimage v) = J.map u ≫ v := by rw [J.map_comp,h.map_preimage]
  have he : f ≫ h.preimage a = g ≫ h.preimage b := by
    apply (h.homEquiv (X := X) (Y := T)).injective
    exact (lift f a).trans (e.trans (lift g b).symm)
  obtain ⟨r,⟨hr,hs⟩,hu⟩ := d T _ _ he
  refine ⟨J.map r,⟨by rw [← J.map_comp,hr,h.map_preimage],
    by rw [← J.map_comp,hs,h.map_preimage]⟩,?_⟩
  rintro t ⟨ht,hk⟩
  have eq : h.preimage t = r := by
    apply hu
    constructor
    · apply (h.homEquiv (X := Y) (Y := T)).injective
      exact (lift i t).trans (ht.trans (h.map_preimage a).symm)
    · apply (h.homEquiv (X := Z) (Y := T)).injective
      exact (lift j t).trans (hk.trans (h.map_preimage b).symm)
  exact (h.map_preimage t).symm.trans (congrArg J.map eq)
end Universal

variable {a b : Fin 9} {A B : SelectedV688Vertex a b}
local notation "H₂" => selectedV688GlobalH
local notation "P₂" => SelectedV688Space selectedV688GlobalH A B
local notation "R₂" => selectedV722Comparison A B
local notation "K₂" => Nat × SelectedV623Flag


section Flags
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {X Y Z : SelectedV685Global L M}

theorem selectedV747Flags (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ q, IsIso (f q) ∨ IsIso (g q)) :
    ∃ W : SelectedV685Global L M, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV685Project L M s).map f)
          ((selectedV685Project L M s).map g) ((selectedV685Project L M s).map i)
          ((selectedV685Project L M s).map j) := by
  classical
  choose W i j spec using fun q => selectedV747One (f q) (g q) (h q)
  refine ⟨W,i,j,funext (fun q => (spec q).1),?_⟩
  intro s T u v e
  have aux (q : SelectedV623Over s) := (spec q.val).2 (T q) (u q) (v q) (congrFun e q)
  choose r hr using fun q => (aux q).exists
  refine ⟨r,⟨funext (fun q => (hr q).1),funext (fun q => (hr q).2)⟩,?_⟩
  rintro k ⟨hk,hl⟩
  funext q
  exact (aux q).unique ⟨congrFun hk q,congrFun hl q⟩ (hr q)
end Flags

theorem selectedV747Path (p : Quiver.Path A B) (X Y Z : selectedV688Fibre H₂ p)
    (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ n q, selectedV745Support p f n q → selectedV745Support p g n q → False) :
    ∃ W : selectedV688Fibre H₂ p, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV700Project s p).map f) ((selectedV700Project s p).map g)
          ((selectedV700Project s p).map i) ((selectedV700Project s p).map j) := by
  classical
  induction p with
  | nil =>
    obtain ⟨W,i,j,e,d⟩ := selectedV747One f g
      (Or.inl ((selectedV699Factors H₂ Quiver.Path.nil X Y f).mpr trivial))
    exact ⟨W,i,j,e,fun _ => d⟩
  | @cons U V p a ih =>
    rcases X with ⟨x,x'⟩
    rcases Y with ⟨y,y'⟩
    rcases Z with ⟨z,z'⟩
    rcases f with ⟨f,f'⟩
    rcases g with ⟨g,g'⟩
    obtain ⟨w,i,j,e,d⟩ := ih x y z f g (fun n q => h (n+1) q)
    have hh : ∀ q, IsIso (f' q) ∨ IsIso (g' q) := by
      intro q
      by_cases k : IsIso (f' q)
      · exact Or.inl k
      · exact Or.inr (by by_contra m; exact h 0 q k m)
    obtain ⟨w',i',j',e',d'⟩ := selectedV747Flags (L := U.steps) (M := V.steps) f' g' hh
    exact ⟨(w,w'),(i,i'),(j,j'),_root_.Prod.ext e e',fun s => selectedV747Product (d s) (d' s)⟩

theorem selectedV747Sigma {H : SelectedV688Vertex a b → SelectedV688Vertex a b → Cat.{0,0}}
    (p : Quiver.Path A B) {X Y Z W : selectedV688Fibre H p}
    {f : X ⟶ Y} {g : X ⟶ Z} {i : Y ⟶ W} {j : Z ⟶ W}
    (d : selectedV747Desc f g i j) :
    selectedV747Desc (selectedV689FibreMap H p f) (selectedV689FibreMap H p g)
      (selectedV689FibreMap H p i) (selectedV689FibreMap H p j) := by
  intro T u v e
  rcases T with ⟨q,t⟩
  have eq : p = q := selectedV688ShapeHom H u
  subst q
  let J := CategoryTheory.Sigma.incl (C := fun r : Quiver.Path A B =>
    (selectedV688Fibre H r : Type)) p
  exact selectedV747Image J (Functor.FullyFaithful.ofFullyFaithful J) d t u v e

theorem selectedV747Sites {X Y Z : P₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k, selectedV746Support f k → selectedV746Support g k → False) :
    ∃ W : P₂, ∃ i : Y ⟶ W, ∃ j : Z ⟶ W,
      f ≫ i = g ≫ j ∧ ∀ s : Site,
        selectedV747Desc ((selectedV706Project A B s).map f) ((selectedV706Project A B s).map g)
          ((selectedV706Project A B s).map i) ((selectedV706Project A B s).map j) := by
  rcases X with ⟨p,x⟩
  rcases Y with ⟨q,y⟩
  rcases Z with ⟨r,z⟩
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨q,y⟩ at f
  change Sigma.SigmaHom (C := fun t : Quiver.Path A B =>
    (selectedV688Fibre H₂ t : Type)) ⟨p,x⟩ ⟨r,z⟩ at g
  cases f with
  | mk f =>
    cases g with
    | mk g =>
      obtain ⟨w,i,j,e,d⟩ := selectedV747Path p x _ _ f g (fun n t => h (n,t))
      let J := CategoryTheory.Sigma.incl (C := fun t : Quiver.Path A B =>
        (selectedV688Fibre H₂ t : Type)) p
      refine ⟨⟨p,w⟩,J.map i,J.map j,?_,fun s => selectedV747Sigma (H := selectedV700Site s) p (d s)⟩
      change J.map f ≫ J.map i = J.map g ≫ J.map j
      rw [← J.map_comp,← J.map_comp,e]

section Glue
variable {X Y Z W D : SelectedV721Object A B}

theorem selectedV747Leg (i : Y ⟶ W) (a : Y ⟶ D)
    (r : selectedV711Family A B W.family D.family)
    (fac : ∀ s, i.val s ≫ r s = a.val s)
    (hy : selectedV720Zero A B Y.family Y.glue)
    (s t : Site) (h : s ≤ t) [IsIso (W.glue s t h)] :
    i.val t ≫ inv (W.glue s t h) ≫ (selectedV706Restrict A B h).map (r s) ≫ D.glue s t h =
      i.val t ≫ r t := by
  letI := (selectedV720Iso A B Y.family Y.glue).mp hy s t h
  apply (cancel_epi (Y.glue s t h)).mp
  rw [← Category.assoc, ← i.property s t h, Category.assoc, IsIso.hom_inv_id_assoc,
    ← Category.assoc, ← Functor.map_comp, fac, a.property s t h, fac]

theorem selectedV747Glue (f : X ⟶ Y) (g : X ⟶ Z) (i : Y ⟶ W) (j : Z ⟶ W)
    (eq : f ≫ i = g ≫ j)
    (d : ∀ s, selectedV747Desc (f.val s) (g.val s) (i.val s) (j.val s))
    (hy : selectedV720Zero A B Y.family Y.glue)
    (hz : selectedV720Zero A B Z.family Z.glue)
    (hw : selectedV720Zero A B W.family W.glue)
    (a : Y ⟶ D) (b : Z ⟶ D) (e : f ≫ a = g ≫ b) :
    ∃ u : W ⟶ D, i ≫ u = a ∧ j ≫ u = b := by
  classical
  have aux (s : Site) := d s (D.family s) (a.val s) (b.val s)
    (congrArg (fun k : X ⟶ D => k.val s) e)
  choose r hr using fun s => (aux s).exists
  have comp : selectedV719Compatible A B W.glue D.glue r := by
    intro s t h
    letI := (selectedV720Iso A B W.family W.glue).mp hw s t h
    have he : f.val t ≫ i.val t = g.val t ≫ j.val t :=
      congrArg (fun k : X ⟶ W => k.val t) eq
    apply (cancel_epi (inv (W.glue s t h))).mp
    rw [IsIso.inv_hom_id_assoc]
    exact selectedV747Joint he (d t) _ _
      (selectedV747Leg i a r (fun q => (hr q).1) hy s t h)
      (selectedV747Leg j b r (fun q => (hr q).2) hz s t h)
  exact ⟨⟨r,comp⟩,Subtype.ext (funext (fun s => (hr s).1)),
    Subtype.ext (funext (fun s => (hr s).2))⟩
end Glue

variable (D : SelectedV721Object A B)
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D

theorem selectedV747Disjoint {X Y Z : E₂} (f : X ⟶ Y) (g : X ⟶ Z)
    (h : ∀ k, selectedV746Support f.left k → selectedV746Support g.left k → False) :
    selectedV746Lift D f g := by
  obtain ⟨W,i,j,eq,d⟩ := selectedV747Sites f.left g.left h
  refine ⟨W,i,j,eq,?_⟩
  have he : (R₂).map f.left ≫ Y.hom = (R₂).map g.left ≫ Z.hom :=
    (CostructuredArrow.w f).trans (CostructuredArrow.w g).symm
  have sq : (R₂).map f.left ≫ (R₂).map i = (R₂).map g.left ≫ (R₂).map j := by
    rw [← Functor.map_comp,← Functor.map_comp,eq]
  refine selectedV747Glue _ _ _ _ sq ?_ (selectedV727Zero A B Y.left)
    (selectedV727Zero A B Z.left) (selectedV727Zero A B W) Y.hom Z.hom he
  intro s
  have component {U V : P₂} (u : U ⟶ V) :
      ((R₂).map u).val s = (selectedV706Project A B s).map u :=
    selectedV713Component A B u s
  rw [component,component,component,component]
  exact d s

theorem selectedV747Different :
    selectedV746Peaks D (fun k l => k ≠ l) := by
  intro X Y Z f g hf hg k l hk hl ne
  apply selectedV747Disjoint D f g
  intro m hm hn
  exact ne (((selectedV746Entrance D f hf).2.unique hk hm).trans
    ((selectedV746Entrance D g hg).2.unique hn hl))

theorem selectedV747Local :
    selectedV743Local A B D ↔ selectedV746Peaks D Eq :=
  (selectedV746Local D).trans ⟨And.left,fun h => ⟨h,selectedV747Different D⟩⟩

theorem selectedV747Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ T : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ T) ∧ selectedV743Single A B T ∧ selectedV746Peaks T Eq :=
  (selectedV743Adjunction A B).trans (forall_congr' fun T =>
    and_congr Iff.rfl (and_congr Iff.rfl (selectedV747Local T)))

#print axioms selectedV747Desc
#print axioms selectedV747Joint
#print axioms selectedV747One
#print axioms selectedV747Product
#print axioms selectedV747Image
#print axioms selectedV747Flags
#print axioms selectedV747Path
#print axioms selectedV747Sigma
#print axioms selectedV747Sites
#print axioms selectedV747Leg
#print axioms selectedV747Glue
#print axioms selectedV747Disjoint
#print axioms selectedV747Different
#print axioms selectedV747Local
#print axioms selectedV747Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV747
