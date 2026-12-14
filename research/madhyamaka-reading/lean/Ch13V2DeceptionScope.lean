namespace Ch13V2DeceptionScope

inductive Case where
  | empty | appearanceOnly | intrinsic

def Appears : Case → Prop
  | .empty => False
  | .appearanceOnly => True
  | .intrinsic => True

def OwnGround : Case → Prop
  | .intrinsic => True
  | _ => False

def AppearanceWithoutGround (c : Case) : Prop := Appears c ∧ ¬ OwnGround c

theorem appearance_only_has_no_own_ground :
    AppearanceWithoutGround .appearanceOnly :=
  ⟨True.intro, fun h => h⟩

theorem absence_of_own_ground_does_not_determine_appearance :
    (¬ OwnGround .empty ∧ ¬ Appears .empty) ∧
    (¬ OwnGround .appearanceOnly ∧ Appears .appearanceOnly) :=
  ⟨⟨(fun h => h), (fun h => h)⟩, ⟨(fun h => h), True.intro⟩⟩

theorem appearance_without_ground_excludes_intrinsic : ¬ AppearanceWithoutGround .intrinsic :=
  fun h => h.2 True.intro

#print axioms appearance_only_has_no_own_ground
#print axioms absence_of_own_ground_does_not_determine_appearance
#print axioms appearance_without_ground_excludes_intrinsic

end Ch13V2DeceptionScope
