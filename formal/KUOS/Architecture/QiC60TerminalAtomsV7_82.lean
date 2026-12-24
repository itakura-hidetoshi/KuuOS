import KUOS.Architecture.QiC60CoreCompetitionV7_81

/-! Greatest common right factors and terminal atomic competition.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV782
open KUOS.Architecture.QiC60SharedEdgeV781
open KUOS.Architecture.QiC60SharedEdgeV780
open KUOS.Architecture.QiC60SharedEdgeV779
open KUOS.Architecture.QiC60SharedEdgeV778
open KUOS.Architecture.QiC60SharedEdgeV773
open KUOS.Architecture.QiC60SharedEdgeV772
open KUOS.Architecture.QiC60SharedEdgeV707
open KUOS.Architecture.QiC60SharedEdgeV777
open KUOS.Architecture.QiC60SharedEdgeV776
open KUOS.Architecture.QiC60SharedEdgeV775
open KUOS.Architecture.QiC60SharedEdgeV774
open KUOS.Architecture.QiC60SharedEdgeV771
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV770
open KUOS.Architecture.QiC60SharedEdgeV769
open KUOS.Architecture.QiC60SharedEdgeV768
open KUOS.Architecture.QiC60SharedEdgeV767
open KUOS.Architecture.QiC60SharedEdgeV766
open KUOS.Architecture.QiC60SharedEdgeV765
open KUOS.Architecture.QiC60SharedEdgeV764
open KUOS.Architecture.QiC60SharedEdgeV664
open KUOS.Architecture.QiC60SharedEdgeV763
open KUOS.Architecture.QiC60SharedEdgeV762
open KUOS.Architecture.QiC60SharedEdgeV761
open KUOS.Architecture.QiC60SharedEdgeV760
open KUOS.Architecture.QiC60SharedEdgeV759
open KUOS.Architecture.QiC60SharedEdgeV758
open KUOS.Architecture.QiC60SharedEdgeV757
open KUOS.Architecture.QiC60SharedEdgeV753
open KUOS.Architecture.QiC60SharedEdgeV754
open KUOS.Architecture.QiC60SharedEdgeV756
open KUOS.Architecture.QiC60SharedEdgeV718
open KUOS.Architecture.QiC60SharedEdgeV755
open KUOS.Architecture.QiC60SharedEdgeV752
open KUOS.Architecture.QiC60SharedEdgeV751
open KUOS.Architecture.QiC60SharedEdgeV750
open KUOS.Architecture.QiC60SharedEdgeV723
open KUOS.Architecture.QiC60SharedEdgeV749
open KUOS.Architecture.QiC60SharedEdgeV748
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV695
open KUOS.Architecture.QiC60SharedEdgeV674
open KUOS.Architecture.QiC60SharedEdgeV677
open KUOS.Architecture.QiC60SharedEdgeV678
open KUOS.Architecture.QiC60SharedEdgeV747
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
set_option maxHeartbeats 96000000
noncomputable section

open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV675
open KUOS.Architecture.QiC60SharedEdgeV676
open KUOS.Architecture.QiC60SharedEdgeV679
open KUOS.Architecture.QiC60SharedEdgeV621

section Native

variable {D : Type} [Category.{0} D]
variable {E : Type} [Category.{0} E]
variable {a b : D} {x y : E} {p : Polygon} {n n' m m' : Nat}
variable {ma mb : KuuNativeBlocks a b} {pa pb : KuuNativeBlocks x y}
variable {first : KuuNativeF45Tree p n m ma pa mb pb}
variable {last : KuuNativeF45Tree p n' m' ma pa mb pb}
local notation "Rte" => KuuNativeF45Tree.DepthRotationRoute p first last
local notation "Tri" => NativeF55StructuralComparison p (first := first) (last := last)
local notation "Four" => NativeV621Four (p := p) (first := first) (last := last)
local notation "Five" => NativeV621Five (p := p) (first := first) (last := last)
local notation "S" => SelectedV675Space
local notation "step" => selectedV675Step

local notation "π₅" => selectedV675Project






theorem selectedV782Last {r s : Rte} (f g : Tri r s) {X Y : S f g} (a₀ : X ⟶ Y) :
    IsIso a₀ ∨ ∃ (M : S f g) (b₀ : X ⟶ M) (c : M ⟶ Y),
      b₀ ≫ c = a₀ ∧ selectedV677Weight f g c = 1 := by
  refine selectedV753Induction f g a₀ (fun {U V} h =>
    IsIso h ∨ ∃ (M : S f g) (i : U ⟶ M) (j : M ⟶ V),
      i ≫ j = h ∧ selectedV677Weight f g j = 1) ?_ ?_ ?_
  · intro U
    exact Or.inl inferInstance
  · intro U V W h k ih ik
    rcases ik with ki | ⟨M,i,j,e,w⟩
    · rcases ih with hi | ⟨M,i,j,e,w⟩
      · exact Or.inl inferInstance
      · refine Or.inr ⟨M,i,j ≫ k,by rw [← Category.assoc,e],?_⟩
        rw [selectedV677WeightComp,(selectedV679IsIso_iff_weight_zero f g k).mp ki,w]
    · exact Or.inr ⟨M,h ≫ i,j,by rw [Category.assoc,e],w⟩
  · intro U V h w
    exact Or.inr ⟨U,𝟙 U,h,Category.id_comp h,w⟩

def selectedV782Greatest {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) : Prop :=
  ∃ W, ∃ w : W ⟶ H, selectedV778Right x y w ∧
    ∀ V, ∀ t : V ⟶ H, selectedV778Right x y t → selectedV778Contains w t

def selectedV782Local {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) : Prop :=
  ∀ U V, ∀ u : U ⟶ H, ∀ v : V ⟶ H,
    selectedV763Genuine f g u → selectedV763Genuine f g v →
    selectedV778Right x y u → selectedV778Right x y v →
    ∃ W, ∃ w : W ⟶ H, selectedV778Right x y w ∧
      selectedV778Contains w u ∧ selectedV778Contains w v

def selectedV782Residual {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) : Prop :=
  ∀ T, ∀ t : T ⟶ H, ∀ i : A ⟶ T, ∀ j : B ⟶ T,
    i ≫ t = x → j ≫ t = y → selectedV782Local i j

theorem selectedV782Trans {r s : Rte} {f g : Tri r s} {A B C H : S f g}
    {u : A ⟶ H} {v : B ⟶ H} {w : C ⟶ H}
    (h : selectedV778Contains u v) (k : selectedV778Contains v w) :
    selectedV778Contains u w := by
  obtain ⟨i,hi⟩ := h
  obtain ⟨j,hj⟩ := k
  exact ⟨i ≫ j,by rw [Category.assoc,hj,hi]⟩

theorem selectedV782Cancel {r s : Rte} {f g : Tri r s} {A B T H : S f g}
    (t : T ⟶ H) (i : A ⟶ T) (j : B ⟶ T) :
    selectedV778Contains (i ≫ t) (j ≫ t) ↔ selectedV778Contains i j := by
  constructor
  · rintro ⟨k,hk⟩
    exact ⟨k,(selectedV777Cancel t _ _).mp (by rw [Category.assoc,hk])⟩
  · rintro ⟨k,hk⟩
    exact ⟨k,by rw [← Category.assoc,hk]⟩

theorem selectedV782Strip {r s : Rte} {f g : Tri r s} {A B T H : S f g}
    (t : T ⟶ H) (i : A ⟶ T) (j : B ⟶ T)
    (h : selectedV782Greatest (i ≫ t) (j ≫ t)) : selectedV782Greatest i j := by
  obtain ⟨W,w,hw,top⟩ := h
  obtain ⟨k,hk⟩ := top T t ⟨⟨i,rfl⟩,⟨j,rfl⟩⟩
  subst w
  refine ⟨W,k,⟨(selectedV782Cancel t i k).mp hw.1,(selectedV782Cancel t j k).mp hw.2⟩,?_⟩
  intro V v hv
  exact (selectedV782Cancel t k v).mp (top V (v ≫ t)
    ⟨(selectedV782Cancel t i v).mpr hv.1,(selectedV782Cancel t j v).mpr hv.2⟩)

theorem selectedV782Lift {r s : Rte} {f g : Tri r s} {A B T H : S f g}
    (t : T ⟶ H) (i : A ⟶ T) (j : B ⟶ T) (h : selectedV782Greatest i j) :
    ∃ W, ∃ w : W ⟶ H, selectedV778Right (i ≫ t) (j ≫ t) w ∧ selectedV778Contains w t ∧
      ∀ V, ∀ v : V ⟶ H, selectedV778Right (i ≫ t) (j ≫ t) v →
        selectedV778Contains v t → selectedV778Contains w v := by
  obtain ⟨W,w,hw,top⟩ := h
  refine ⟨W,w ≫ t,⟨(selectedV782Cancel t i w).mpr hw.1,
    (selectedV782Cancel t j w).mpr hw.2⟩,⟨w,rfl⟩,?_⟩
  rintro V v hv ⟨k,hk⟩
  subst v
  exact (selectedV782Cancel t w k).mpr (top V k
    ⟨(selectedV782Cancel t i k).mp hv.1,(selectedV782Cancel t j k).mp hv.2⟩)

theorem selectedV782Criterion {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) :
    selectedV782Greatest x y ↔ selectedV782Residual x y := by
  constructor
  · rintro h T t i j rfl rfl U V u v _ _ hu hv
    exact (selectedV778GreatestRight i j).mp (selectedV782Strip t i j h) U V u v hu hv
  · suffices aux : ∀ N : Nat, ∀ T : S f g, ∀ i : A ⟶ T, ∀ j : B ⟶ T,
        selectedV677Weight f g i < N → selectedV782Residual i j → selectedV782Greatest i j from
      aux _ H x y (Nat.lt_succ_self _)
    intro N
    induction N with
    | zero =>
      intro T i j lt
      exact (Nat.not_lt_zero _ lt).elim
    | succ N ih =>
      intro T i j lt h
      have localTest : selectedV782Local i j :=
        h T (𝟙 T) i j (Category.comp_id _) (Category.comp_id _)
      have lift (M : S f g) (a₀ : M ⟶ T) (ha : selectedV677Weight f g a₀ = 1)
          (da : selectedV778Right i j a₀) :
          ∃ W, ∃ w : W ⟶ T, selectedV778Right i j w ∧ selectedV778Contains w a₀ ∧
            ∀ V, ∀ v : V ⟶ T, selectedV778Right i j v →
              selectedV778Contains v a₀ → selectedV778Contains w v := by
        obtain ⟨⟨k,hk⟩,⟨l,hl⟩⟩ := da
        subst i
        subst j
        apply selectedV782Lift a₀ k l
        apply ih M k l
        · rw [selectedV677WeightComp,ha] at lt
          omega
        · intro U t u v hu hv
          exact h U (t ≫ a₀) u v (by rw [← Category.assoc,hu])
            (by rw [← Category.assoc,hv])
      apply (selectedV778GreatestRight i j).mpr
      intro U V u v hu hv
      rcases selectedV782Last f g u with iso | ⟨M,k,a₀,hk,ha⟩
      · exact ⟨V,v,hv,⟨v ≫ inv u,by rw [Category.assoc,IsIso.inv_hom_id,Category.comp_id]⟩,
          ⟨𝟙 V,Category.id_comp _⟩⟩
      rcases selectedV782Last f g v with iso | ⟨L,l,b₀,hl,hb⟩
      · exact ⟨U,u,hu,⟨𝟙 U,Category.id_comp _⟩,
          ⟨u ≫ inv v,by rw [Category.assoc,IsIso.inv_hom_id,Category.comp_id]⟩⟩
      have da : selectedV778Right i j a₀ :=
        ⟨selectedV782Trans hu.1 ⟨k,hk⟩,selectedV782Trans hu.2 ⟨k,hk⟩⟩
      have db : selectedV778Right i j b₀ :=
        ⟨selectedV782Trans hv.1 ⟨l,hl⟩,selectedV782Trans hv.2 ⟨l,hl⟩⟩
      obtain ⟨W,w,hw,wa,wb⟩ := localTest M L a₀ b₀
        ((selectedV763One f g _).mpr ha) ((selectedV763One f g _).mpr hb) da db
      obtain ⟨P,p₀,hp,_,top⟩ := lift M a₀ ha da
      obtain ⟨Q,q₀,hq,_,other⟩ := lift L b₀ hb db
      have pb := selectedV782Trans (top W w hw wa) wb
      exact ⟨Q,q₀,hq,selectedV782Trans (other P p₀ hp pb) (top U u hu ⟨k,hk⟩),
        other V v hv ⟨l,hl⟩⟩

theorem selectedV782Iso {r s : Rte} {f g : Tri r s} {A B U V H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) (u : U ⟶ H) (v : V ⟶ H)
    (hu : selectedV778Right x y u) (hv : selectedV778Right x y v)
    (p₀ : ∀ W, ∀ w : W ⟶ H, selectedV778Right x y w → selectedV778Contains u w)
    (q₀ : ∀ W, ∀ w : W ⟶ H, selectedV778Right x y w → selectedV778Contains v w) :
    ∃! e : U ≅ V, e.hom ≫ v = u := by
  obtain ⟨i,hi⟩ := p₀ V v hv
  obtain ⟨j,hj⟩ := q₀ U u hu
  have ij : i ≫ j = 𝟙 U := (selectedV777Cancel u _ _).mp (by
    rw [Category.assoc,hj,hi,Category.id_comp])
  have ji : j ≫ i = 𝟙 V := (selectedV777Cancel v _ _).mp (by
    rw [Category.assoc,hi,hj,Category.id_comp])
  refine ⟨⟨i,j,ij,ji⟩,hi,?_⟩
  intro e he
  exact CategoryTheory.Iso.ext ((selectedV777Cancel v e.hom i).mp (he.trans hi.symm))

theorem selectedV782Failure {r s : Rte} {f g : Tri r s} {A B H : S f g}
    (x : A ⟶ H) (y : B ⟶ H) :
    ¬ selectedV782Greatest x y ↔
      ∃ T, ∃ t : T ⟶ H, ∃ i : A ⟶ T, ∃ j : B ⟶ T, i ≫ t = x ∧ j ≫ t = y ∧
      ∃ U V, ∃ u : U ⟶ T, ∃ v : V ⟶ T, selectedV763Genuine f g u ∧
        selectedV763Genuine f g v ∧ selectedV778Right i j u ∧ selectedV778Right i j v ∧
        ¬ ∃ W, ∃ w : W ⟶ T, selectedV778Right i j w ∧
          selectedV778Contains w u ∧ selectedV778Contains w v := by
  rw [selectedV782Criterion]
  simp only [selectedV782Residual,selectedV782Local,not_forall,_root_.not_imp,exists_prop]

theorem selectedV782Universal {r s : Rte} (f g : Tri r s) :
    (∀ H : S f g, ∀ (R : Bool → S f g) (d : ∀ i, R i ⟶ H), selectedV781Unique d) ↔
    ∀ A B H : S f g, ∀ x : A ⟶ H, ∀ y : B ⟶ H, selectedV782Local x y := by
  constructor
  · intro h A B H x y
    have a₀ := (selectedV781Binary H).mp (h H) A B x y
    exact (selectedV782Criterion x y).mp a₀ H (𝟙 H) x y
      (Category.comp_id _) (Category.comp_id _)
  · intro h H
    apply (selectedV781Binary H).mpr
    intro A B x y
    exact (selectedV782Criterion x y).mpr (fun T _ i j _ _ => h A B T i j)

theorem selectedV782Incidence {r s : Rte} {f g : Tri r s} {I : Type} {R : I → S f g}
    {H A B : S f g} (d : ∀ i, R i ⟶ H) (u : A ⟶ H) (v : B ⟶ H)
    (hu : selectedV780Core d u) (hv : selectedV780Core d v) :
    selectedV782Greatest u v ↔ selectedV781Meet u v := by
  constructor
  · rintro ⟨W,w,⟨⟨i,hi⟩,⟨j,hj⟩⟩,hw⟩
    obtain ⟨T,t,⟨k,hk⟩,ht⟩ := selectedV780Reduce d w
      (fun a₀ => hw _ _ ⟨hu.1 a₀,hv.1 a₀⟩)
    exact (selectedV781Iso d u v hu hv).mpr ((selectedV780Collision d u v hu hv).mp
      ⟨T,t,ht,⟨i ≫ k,by rw [Category.assoc,hk,hi]⟩,
        ⟨j ≫ k,by rw [Category.assoc,hk,hj]⟩⟩)
  · intro h
    obtain ⟨e,he,_⟩ := (selectedV781Iso d u v hu hv).mp h
    exact ⟨B,v,⟨⟨e.hom,he⟩,⟨𝟙 B,Category.id_comp _⟩⟩,fun _ _ hw => hw.2⟩
end Native





variable {a b : Fin 9}
section Flag
variable {F G : SelectedV665Receiver a b} {L : SelectedV671Steps F} {M : SelectedV671Steps G}
variable {q : SelectedV623Flag} {U V : SelectedV685Local L M q}
variable (P : Polygon)
local notation "S₈" => Site.face P
local notation "I₈" => {s : Site // s ≤ Site.face P}



theorem selectedV782Flag {X : ∀ s : Site, s ≤ Site.face P → SelectedV685Local L M q}
    {d : SelectedV739Arrows P X} (x : selectedV739Cone P X d U)
    (y : selectedV739Cone P X d V) (h : ¬ selectedV774Common P x y) :
    ∃ e : Edge, ∃ A B : SelectedV685At F G q e,
      ∃ u : A ⟶ selectedV685Object (X S₈ le_rfl) e,
      ∃ v : B ⟶ selectedV685Object (X S₈ le_rfl) e,
        selectedV778Contains ((x.val S₈ le_rfl).app e) u ∧
        selectedV778Contains ((y.val S₈ le_rfl).app e) v ∧
        ¬ selectedV782Residual u v := by
  obtain ⟨e,he⟩ := (selectedV780Obstruction P x y).mp h
  obtain ⟨A,B,u,v,hu,hv,i,j,hc⟩ := selectedV781Edge P x y e
  exact ⟨e,A,B,u,v,i,j,fun a₀ => he (hc.mpr
    ((selectedV782Incidence _ u v hu hv).mp ((selectedV782Criterion u v).mpr a₀)))⟩
end Flag

#print axioms selectedV782Last
#print axioms selectedV782Greatest
#print axioms selectedV782Local
#print axioms selectedV782Residual
#print axioms selectedV782Trans
#print axioms selectedV782Cancel
#print axioms selectedV782Strip
#print axioms selectedV782Lift
#print axioms selectedV782Criterion
#print axioms selectedV782Iso
#print axioms selectedV782Failure
#print axioms selectedV782Universal
#print axioms selectedV782Incidence
#print axioms selectedV782Flag
end
end KUOS.Architecture.QiC60SharedEdgeV782
