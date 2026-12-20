import KUOS.Architecture.QiC60FilteredEntrancesV7_42

/-! Atomic factorizations and commuting local peaks of genuine entrances.
Copyright Hidetoshi Itakura / 板倉英俊. Apache-2.0. -/
namespace KUOS.Architecture.QiC60SharedEdgeV743
open KUOS.Architecture.QiC60SharedEdgeV742
open KUOS.Architecture.QiC60SharedEdgeV741
open KUOS.Architecture.QiC60SharedEdgeV740
open KUOS.Architecture.QiC60SharedEdgeV739
open KUOS.Architecture.QiC60SharedEdgeV738
open KUOS.Architecture.QiC60SharedEdgeV658
open KUOS.Architecture.QiC60SharedEdgeV737
open KUOS.Architecture.QiC60SharedEdgeV736
open KUOS.Architecture.QiC60SharedEdgeV734
open KUOS.Architecture.QiC60SharedEdgeV733
open KUOS.Architecture.QiC60SharedEdgeV732
open KUOS.Architecture.QiC60SharedEdgeV731
open KUOS.Architecture.QiC60SharedEdgeV730
open KUOS.Architecture.QiC60SharedEdgeV729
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

variable {a b : Fin 9}
variable (A B : SelectedV688Vertex a b) (D : SelectedV721Object A B)
local notation "R₂" => selectedV722Comparison A B
local notation "E₂" => CostructuredArrow (selectedV722Comparison A B) D
local notation "ρ" => selectedV742Rank A B D

def selectedV743Normal (X : E₂) : Prop :=
  ∀ (Y : E₂) (f : X ⟶ Y), IsIso f

def selectedV743Atom {X Y : E₂} (f : X ⟶ Y) : Prop :=
  ¬ IsIso f ∧ ∀ (Z : E₂) (u : X ⟶ Z) (v : Z ⟶ Y), u ≫ v = f → IsIso u ∨ IsIso v

def selectedV743Local : Prop :=
  ∀ (X Y Z : E₂) (f : X ⟶ Y) (g : X ⟶ Z),
    selectedV743Atom A B D f → selectedV743Atom A B D g →
    ∃ W : E₂, ∃ u : Y ⟶ W, ∃ v : Z ⟶ W, f ≫ u = g ≫ v

def selectedV743Single : Prop :=
  ∀ (X Y : E₂), selectedV743Normal A B D X → selectedV743Normal A B D Y →
    Nonempty (X ≅ Y)

theorem selectedV743Drop {X Y : E₂} (f : X ⟶ Y) (h : ¬ IsIso f) :
    ρ Y < ρ X :=
  lt_of_le_of_ne (selectedV742Decrease A B D f)
    (fun e => h ((selectedV742Rigid A B D f).mpr e.symm))

theorem selectedV743Reach (X : E₂) :
    ∃ T : E₂, Nonempty (X ⟶ T) ∧ selectedV743Normal A B D T := by
  classical
  have ex : ∃ n : Nat, ∃ T : E₂, Nonempty (X ⟶ T) ∧ ρ T = n :=
    ⟨_,X,⟨𝟙 X⟩,rfl⟩
  obtain ⟨T,⟨g⟩,ht⟩ := Nat.find_spec ex
  refine ⟨T,⟨g⟩,?_⟩
  intro Y f
  exact (selectedV742Rigid A B D f).mpr (Nat.le_antisymm
    (ht.le.trans (Nat.find_min' ex ⟨Y,⟨g ≫ f⟩,rfl⟩)) (selectedV742Decrease A B D f))

/-- Minimize the drop of a noninvertible prefix of this specific arrow. -/
theorem selectedV743First {X T : E₂} (f : X ⟶ T) (hf : ¬ IsIso f) :
    ∃ Y : E₂, ∃ a : X ⟶ Y, ∃ b : Y ⟶ T, selectedV743Atom A B D a ∧ a ≫ b = f := by
  classical
  have ex : ∃ n : Nat, ∃ Y : E₂, ∃ a : X ⟶ Y, ∃ b : Y ⟶ T,
      ¬ IsIso a ∧ a ≫ b = f ∧ ρ X - ρ Y = n :=
    ⟨_,T,f,𝟙 T,hf,Category.comp_id f,rfl⟩
  obtain ⟨Y,a,b,ha,hab,hn⟩ := Nat.find_spec ex
  refine ⟨Y,a,b,⟨ha,?_⟩,hab⟩
  intro Z u v huv
  by_cases hu : IsIso u
  · exact Or.inl hu
  right
  by_contra hv
  have hmin : Nat.find ex ≤ ρ X - ρ Z :=
    Nat.find_min' ex ⟨Z,u,v ≫ b,hu,by rw [← Category.assoc, huv, hab],rfl⟩
  have h₁ := selectedV743Drop A B D u hu
  have h₂ := selectedV743Drop A B D v hv
  omega

theorem selectedV743Thin {X Y : E₂} (f g : X ⟶ Y) (h : ρ X = ρ Y) : f = g := by
  letI := (selectedV742Rigid A B D f).mpr h
  letI := (selectedV742Rigid A B D g).mpr h
  let P := CostructuredArrow.proj R₂ D
  exact CostructuredArrow.hom_ext f g (congrArg CategoryTheory.Iso.hom
    (selectedV717Thin A B (P.mapIso (asIso f)) (P.mapIso (asIso g))))

theorem selectedV743To {T : E₂} (ht : selectedV743Normal A B D T)
    (hs : selectedV743Single A B D) (X : E₂) : Nonempty (X ⟶ T) := by
  obtain ⟨Y,⟨f⟩,hy⟩ := selectedV743Reach A B D X
  obtain ⟨i⟩ := hs Y T hy ht
  exact ⟨f ≫ i.hom⟩

/-- Equalize actual composites, with no cancellation of noninvertible arrows. -/
theorem selectedV743Unique {T : E₂} (lift : ∀ Y : E₂, Nonempty (Y ⟶ T))
    (hl : selectedV743Local A B D) (n : Nat) :
    ∀ X : E₂, ρ X < n → ∀ f g : X ⟶ T, f = g := by
  induction n with
  | zero =>
    intro X hx
    exact False.elim (Nat.not_lt_zero _ hx)
  | succ n ih =>
    intro X hx f g
    by_cases he : ρ X = ρ T
    · exact selectedV743Thin A B D f g he
    obtain ⟨Y,a,b,ha,hf⟩ := selectedV743First A B D f
      (fun h => he ((selectedV742Rigid A B D f).mp h))
    obtain ⟨Z,c,d,hc,hg⟩ := selectedV743First A B D g
      (fun h => he ((selectedV742Rigid A B D g).mp h))
    obtain ⟨W,u,v,huv⟩ := hl X Y Z a c ha hc
    obtain ⟨w⟩ := lift W
    have hy := lt_of_lt_of_le (selectedV743Drop A B D a ha.1) (Nat.le_of_lt_succ hx)
    have hz := lt_of_lt_of_le (selectedV743Drop A B D c hc.1) (Nat.le_of_lt_succ hx)
    rw [← hf, ← hg, ih Y hy b (u ≫ w), ih Z hz d (v ≫ w),
      ← Category.assoc, huv, Category.assoc]

theorem selectedV743Terminal (T : E₂) (ht : selectedV743Normal A B D T)
    (hs : selectedV743Single A B D) (hl : selectedV743Local A B D) :
    Nonempty (IsTerminal T) := by
  have lift := selectedV743To A B D ht hs
  refine ⟨IsTerminal.ofUniqueHom (fun X => Classical.choice (lift X)) ?_⟩
  intro X f
  exact selectedV743Unique A B D lift hl (ρ X + 1) X (Nat.lt_succ_self _) f _

theorem selectedV743Filtered :
    IsFiltered E₂ ↔ Nonempty E₂ ∧ selectedV743Single A B D ∧ selectedV743Local A B D := by
  rw [← selectedV742Filtered A B D]
  constructor
  · rintro ⟨T,⟨ht⟩⟩
    refine ⟨⟨T⟩,?_,?_⟩
    · intro X Y hx hy
      letI := hx T (ht.from X)
      letI := hy T (ht.from Y)
      exact ⟨asIso (ht.from X) ≪≫ (asIso (ht.from Y)).symm⟩
    · intro X Y Z f g _ _
      exact ⟨T,ht.from Y,ht.from Z,ht.hom_ext _ _⟩
  · rintro ⟨⟨X⟩,hs,hl⟩
    obtain ⟨T,_,ht⟩ := selectedV743Reach A B D X
    exact ⟨T,selectedV743Terminal A B D T ht hs hl⟩

theorem selectedV743Universal :
    (∃ G, ∃ r : (R₂).obj G ⟶ D, ∀ U, ∀ f : (R₂).obj U ⟶ D,
      ∃! g : U ⟶ G, (R₂).map g ≫ r = f) ↔
    Nonempty E₂ ∧ selectedV743Single A B D ∧ selectedV743Local A B D :=
  (selectedV742Universal A B D).trans (selectedV743Filtered A B D)

theorem selectedV743Faces :
    (∀ P : Polygon, ∃ V, ∃ c : selectedV738Cone A B D P V,
      selectedV738Terminal A B D P c) ↔
    Nonempty E₂ ∧ selectedV743Single A B D ∧ selectedV743Local A B D :=
  (selectedV742Faces A B D).trans (selectedV743Filtered A B D)

theorem selectedV743Adjunction :
    (∃ G, Nonempty ((R₂) ⊣ G)) ↔ ∀ Y : SelectedV721Object A B,
      Nonempty (CostructuredArrow R₂ Y) ∧ selectedV743Single A B Y ∧ selectedV743Local A B Y :=
  (selectedV742Adjunction A B).trans (forall_congr' fun Y => selectedV743Filtered A B Y)

#print axioms selectedV743Normal
#print axioms selectedV743Atom
#print axioms selectedV743Local
#print axioms selectedV743Single
#print axioms selectedV743Drop
#print axioms selectedV743Reach
#print axioms selectedV743First
#print axioms selectedV743Thin
#print axioms selectedV743To
#print axioms selectedV743Unique
#print axioms selectedV743Terminal
#print axioms selectedV743Filtered
#print axioms selectedV743Universal
#print axioms selectedV743Faces
#print axioms selectedV743Adjunction
end
end KUOS.Architecture.QiC60SharedEdgeV743
