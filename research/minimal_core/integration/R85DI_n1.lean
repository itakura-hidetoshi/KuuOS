import DILocal
open DHScale R85DD R85DF
namespace R85DI
def witness0 : State := ⟨408384024053153349305351544515676650284445178366882263819740145444764080813449258590636596410662594101,1515487852011658919369733862682535166882224441268440682487651792080712238263048886312196532051743051296,2389761797922654831517996739916451119659915814885038351916444784909951704997317097297753966848710669643,0⟩
def witness1 : State := ⟨197135353864686597192599272683604571796748658583989797255271986764783591379659193673242919393667110198925281223671337033216590266766647676356357502829,731557104042699913119774311412761538655640215513464305020454909897806287665765605153814943955802298496984082330412439141514358431148072170916372390648,1153587090123438605422943609595093779264859081045711374964684110632764318666997951365146416433525843345253565948451353421107821278518890124090132515579,0⟩
def witness2 : State := ⟨40534715484732472206087758029454078926614482972850783532648534483375867981240039574283394742350244573706255366968331549148931048183793592145770754622165664859326039719054957362107833,52556735222377618238796735377803204772260689210893075913015471265076726822961906871446638640683480560242984211742675497929129951859992815124139134544171673713430477601691703280897792,34946160709304620389858443876025301799029523226404741665456013761124695446693703508005459402430110267123822106492558335512830661353658924407000428003854199473647851874591103089493543,0⟩
def witness3 : State := ⟨19566939480531598221154476908316353376287805744580831167974992333926950497376017949857184234474958771185948738216546423859555226397025954462745098573467248898439749792306395527458202673620180389062127413495211648930306260828054545,25370215260974318446802359322645781698503001462011766217349508198310054821588734808624827459212949229562546553854420214235837713309465788349327495308142414966502137375324329800494852642534197790191901574239500934893670240299876408,16869229338333592882790491146086010898937822681362455191866809066024743581187136613157138969879054785479970783521726008823951430843745555350100989943541909898382089150607179090953570958451399513771508214638890444142316271276387415,0⟩

theorem nearStart : close 2895907162 witness0 witness1 := by
  refine ⟨rfl,mass witness1,mass witness0,by decide,by decide,?_,?_⟩ <;> unfold below <;> decide

theorem nearEnd : close 2508187270272 witness2 witness3 := by
  refine ⟨rfl,mass witness3,mass witness2,by decide,by decide,?_,?_⟩ <;> unfold below <;> decide

theorem longer (out : State → Bool) (x : State)
    (a : ∀ v : Query, margin out (v.foldl (step out) x)) (d : Nat) :
    ∃ n : Nat, ∀ i ≥ n, ∀ y z, close i x y → close i x z → ∀ w : Query,
      obs (step out) out y w ≠ obs (step out) out z w → d < w.length := by
  obtain ⟨n,h⟩ := localWindow out d x a
  refine ⟨n,?_⟩
  intro i k y z f g w ne
  exact Nat.lt_of_not_ge (fun b => ne ((h i k y f w b).symm.trans (h i k z g w b)))

-- Both sides live on the strict side of a linear gate, away from the omitted limit.
def strictEmbed (x : Toy) : State :=
  ⟨x.1+1+(if x.2 then 1 else 0),x.1+1+(if x.2 then 0 else 1),x.1+1,0⟩

theorem strictSide (x : Toy) :
    (strictEmbed x).a ≠ (strictEmbed x).b ∧ sign x = decide ((strictEmbed x).b < (strictEmbed x).a) := by
  rcases x with ⟨n,b⟩
  cases b <;> simp [sign,strictEmbed]

theorem strictCross (n : Nat) :
    ∃ x y, Here nextT origin x ∧ Here nextT origin y ∧
      close n (strictEmbed x) (strictEmbed y) ∧ sign x ≠ sign y := by
  refine ⟨_,_,visit n false,visit n true,⟨rfl,1,1,by decide,by decide,?_,?_⟩,Bool.false_ne_true⟩ <;>
    simp [below,strictEmbed,Nat.add_mul,Nat.mul_add] <;> omega
end R85DI

#print axioms R85DI.nearStart
#print axioms R85DI.nearEnd
#print axioms R85DI.longer
#print axioms R85DI.strictSide
#print axioms R85DI.strictCross
open Lean in
run_cmd do
  let env ← getEnv
  let mut seen : Std.HashSet Name := {}
  let mut todo : Array Name := #[``R85DI.nearStart, ``R85DI.nearEnd, ``R85DI.longer, ``R85DI.strictSide, ``R85DI.strictCross]
  let mut hits : Array String := #[]
  let mut rows : Array String := #[]
  while !todo.isEmpty do
    let n := todo.back!
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    let some ci := env.find? n | throwError "missing constant {n}"
    let m := match env.getModuleIdxFor? n with
      | some idx => env.header.moduleNames[idx.toNat]!.toString
      | none => "local"
    let label := m ++ " " ++ n.toString
    rows := rows.push label
    if label.contains "GrayGrade" || label.contains "GradedThreeCell" ||
        m.contains "DependentOriginationGray" || label.contains "sorryAx" then
      hits := hits.push label
    todo := todo ++ ci.type.getUsedConstants
    if let some v := ci.value? (allowOpaque := true) then
      todo := todo ++ v.getUsedConstants
    match ci with
    | .inductInfo i => todo := todo ++ i.ctors.toArray
    | _ => pure ()
  Lean.Elab.Command.liftIO do
    IO.FS.writeFile "dcg-names.txt" (String.intercalate "\n" rows.toList)
    IO.println s!"CX_DECLS {seen.size} HITS {hits.size}"
    for h in hits.take 20 do IO.println h
  unless hits.isEmpty do throwError "declaration dependency found"