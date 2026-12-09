#!/usr/bin/env python3
"""R3: reobserve exact R1/R2 archives; fix observed H linter and W quotient-composition elaboration with native CodeAI. No theorem weakening or merge authority."""
from copy import deepcopy
from dataclasses import asdict
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, zipfile
from pathlib import Path

CUR=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(CUR))
sys.path.insert(0,str(Path(os.environ["RUNNER_TEMP"])/"qi-v652-fixed-helpers"))
import qi_v654_r1_sandbox as sb
from scripts.kuuos_sandbox_lean_cycle_v1 import without_comments_strings
from runtime import kuuos_codeai_intent_repository_observation_envelope_v0_1 as obs
from runtime import kuuos_codeai_autonomous_structured_edit_synthesis_v0_1 as synth
from runtime.kuuos_codeai_candidate_patch_envelope_v0_1 import (
    SOURCE_RECEIPT_DIGEST_FIELD,CANDIDATE_DIGEST_FIELD,canonical_digest,seal)
need,read,save,sha,cmd,blob=sb.need,sb.read,sb.save,sb.sha,sb.cmd,sb.blob
audit,good,structured,normalized=sb.audit,sb.good,sb.structured,sb.normalized
run,digest,module_path,snapshot=sb.run,sb.digest,sb.module_path,sb.snapshot
AX=sb.AX
BASE,TREE=sb.BASE,sb.TREE
BRANCH="validation/qi-v655hw-r1-native-codeai-mcp-20261209"
OLD_HEAD="63e3da8af3d87e8cc4a5c0cc0ab9d35a7257cf6a"
OLD_TREE="5decb3c2a4e9e9cafd25614fd10f9c47fa533a38"
NEW_BRANCH="validation/qi-v655hw-r2-codeai-proof-repair-20261209"
OLD_RUN=48239866280
OLD_ART={"H":(16254556812,148083996620,24104339,"a0d693f041ba017388a5987a7c7abc71f0945c6997ebbd26c1e2e9d6eee8e360"),"W":(16254532080,148083996279,24109881,"b1a1d03688548e1f4d7b70b496576d1a22840d585895d3a728efd6fd55052ad3")}
SCRIPTPATH="scripts/qi_v655w_r4_independent.py"
WF=".github/workflows/qi-v655w-r4-independent.yml"
ARCH="formal/KUOS/Architecture/"
PARENT="KUOS.Architecture.QiC60SharedEdgeGlobalNativeBicategoryV6_26"
FIXED={
 "H":("QiC60SharedEdgeRawRecoveryBoundaryV6_55H","a06054eeacbaa4b0acc874f09b63e86ac502147f","11d7cb2abd19513a849743690e0f81d8d362068b0f16bbfcd1cc42fc43f2e1df",266,27,15,[PARENT,"Mathlib.Tactic"]),
 "W":("QiC60WeakIncidenceWitnessTransportV6_55W","a5b396dd7898b0c462ddbfc8df922024e687a299","397f85321fca7ac1057a75b979616fbbc9c2f17a45de81dd272030d5b885bca1",461,47,13,[PARENT])}
NATIVE={
 "runtime/kuuos_codeai_intent_repository_observation_envelope_v0_1.py":"8d669080728b79a94814fe8686d57160a69800d9",
 "runtime/kuuos_codeai_autonomous_structured_edit_synthesis_v0_1.py":"72892f2d24820af72855b346b9b35d9e6ea877b7",
 "runtime/kuuos_codeai_autonomous_structured_edit_types_v0_1.py":"7633194d0626045b6d6a2a04822fee4a5aa39f03",
 "runtime/kuuos_codeai_autonomous_structured_edit_provider_v0_1.py":"ae823019fdc8b638189570f2f53c3674f74d181d"}

def write(path,raw):
    path.parent.mkdir(parents=True,exist_ok=True)
    with path.open("xb") as f:f.write(raw)
def fixture(n):return read(CUR/"examples"/n)
def inventory(txt, spec):
    masked=without_comments_strings(txt)
    need(not re.search(r"\b(?:sorry|admit|axiom|unsafe|native_decide|implemented_by)\b|debug\.skipKernelTC",masked),"FORBIDDEN")
    ds=[dict(kind=m.group(1),name=m.group(2),line=txt.count("\n",0,m.start())+1) for m in re.finditer(r"(?m)^(abbrev|def|theorem|structure|instance) ([sS]electedV655\w+)",txt)]
    names=[d["name"] for d in ds]
    need(len(names)==len(set(names))==spec[4] and sum(d["kind"]=="theorem" for d in ds)==spec[5] and names==re.findall(r"(?m)^#print axioms ([sS]electedV655\w+)\s*$",txt) and re.findall(r"(?m)^import (\S+)",txt)==spec[6],"INVENTORY")
    return ds
# These are the complete terminal observations from the two R1 actual job logs,
# checked against the original preserved archive before any candidate is generated.
EXPECTED=json.loads("{\"H\":[{\"kind\":\"abbrev\",\"name\":\"SelectedV655HEndpoint\",\"line\":31,\"end_line\":32,\"print_line\":238,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HEndpoint_card\",\"line\":33,\"end_line\":36,\"print_line\":239,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655HLoop\",\"line\":37,\"end_line\":42,\"print_line\":240,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655HCollapse\",\"line\":43,\"end_line\":50,\"print_line\":241,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HLoop_count\",\"line\":51,\"end_line\":63,\"print_line\":242,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655HFamily\",\"line\":64,\"end_line\":67,\"print_line\":243,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655HCount\",\"line\":68,\"end_line\":70,\"print_line\":244,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HFamily_count\",\"line\":71,\"end_line\":77,\"print_line\":245,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HFamily_injective\",\"line\":78,\"end_line\":87,\"print_line\":246,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"Tactic `rewrite` failed: Did not find an occurrence of the pattern\\n  selectedV655HCount (selectedV655HFamily ?n) ?q\\nin the target expression\\n  (fun X => selectedV655HCount X q) (selectedV655HFamily n) = (fun X => selectedV655HCount X q) (selectedV655HFamily m)\\n\\ncase h\\nn m : SelectedV623Flag → ℕ\\nh : selectedV655HFamily n = selectedV655HFamily m\\nq : SelectedV623Flag\\nhq :\\n  (fun X => selectedV655HCount X q) (selectedV655HFamily n) = (fun X => selectedV655HCount X q) (selectedV655HFamily m)\\n⊢ n q = m q\",\"line\":82,\"column\":7,\"lean_tags\":null}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"SelectedV655HRawCompatible\",\"line\":88,\"end_line\":92,\"print_line\":247,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655HDifference\",\"line\":93,\"end_line\":98,\"print_line\":248,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HRaw_word\",\"line\":99,\"end_line\":105,\"print_line\":249,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HRaw_difference_zero\",\"line\":106,\"end_line\":113,\"print_line\":250,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HFamily_raw_iff\",\"line\":114,\"end_line\":130,\"print_line\":251,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655HAtIso\",\"line\":131,\"end_line\":137,\"print_line\":252,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655HGlobalIso\",\"line\":138,\"end_line\":150,\"print_line\":253,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655HEncode\",\"line\":151,\"end_line\":154,\"print_line\":254,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HEncode_difference\",\"line\":155,\"end_line\":164,\"print_line\":255,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HAllDifferences\",\"line\":165,\"end_line\":174,\"print_line\":256,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655HResidue\",\"line\":175,\"end_line\":177,\"print_line\":257,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HResidue_invariant\",\"line\":178,\"end_line\":183,\"print_line\":258,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HRaw_residue\",\"line\":184,\"end_line\":192,\"print_line\":259,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HWeakRecovery_obstruction\",\"line\":193,\"end_line\":205,\"print_line\":260,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655HWordClass\",\"line\":206,\"end_line\":209,\"print_line\":261,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655HWordClass_invariant\",\"line\":210,\"end_line\":219,\"print_line\":262,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HRaw_wordClass\",\"line\":220,\"end_line\":226,\"print_line\":263,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655HWeakWordRecovery_obstruction\",\"line\":227,\"end_line\":237,\"print_line\":264,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]}],\"W\":[{\"kind\":\"structure\",\"name\":\"SelectedV655WSection\",\"line\":37,\"end_line\":49,\"print_line\":413,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"structure\",\"name\":\"SelectedV655WHom\",\"line\":50,\"end_line\":55,\"print_line\":414,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WHom_ext\",\"line\":56,\"end_line\":66,\"print_line\":415,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655WId\",\"line\":67,\"end_line\":72,\"print_line\":416,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"Tactic `rewrite` failed: Did not find an occurrence of the pattern\\n  ?f ≫ 𝟙 ?m.35\\nin the target expression\\n  (X.transition h q).hom = (X.transition h q).hom ≫ 𝟙 (X.leg t q)\\n\\na b : Fin 9\\nX : SelectedV655WSection a b\\ns t : Site\\nh : s ≤ t\\nq : SelectedV623Over t\\n⊢ (X.transition h q).hom = (X.transition h q).hom ≫ 𝟙 (X.leg t q)\",\"line\":71,\"column\":27,\"lean_tags\":null}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WComp\",\"line\":73,\"end_line\":80,\"print_line\":417,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"unsolved goals\\na b : Fin 9\\nX Y Z : SelectedV655WSection a b\\nf : SelectedV655WHom X Y\\ng : SelectedV655WHom Y Z\\ns t : Site\\nh : s ≤ t\\nq : SelectedV623Over t\\n⊢ (X.transition h q).hom ≫ f.app t q ≫ g.app t q = (X.transition h q).hom ≫ f.app t q ≫ g.app t q\",\"line\":76,\"column\":17,\"lean_tags\":[\"unsolvedGoals\"]}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"instance\",\"name\":\"selectedV655WCategory\",\"line\":81,\"end_line\":98,\"print_line\":418,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WStrict\",\"line\":99,\"end_line\":104,\"print_line\":419,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WStrictFunctor\",\"line\":105,\"end_line\":114,\"print_line\":420,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"Tactic `rewrite` failed: Did not find an occurrence of the pattern\\n  ?f ≫ 𝟙 ?m.42\\nin the target expression\\n  f ↑(selectedV623Include h✝ q✝) ≫ ((selectedV655WStrict Y✝).transition h✝ q✝).hom =\\n    ((selectedV655WStrict X✝).transition h✝ q✝).hom ≫ f ↑q✝\\n\\na✝ b✝ a b : Fin 9\\nX✝ Y✝ : SelectedV625Global a b\\nf : X✝ ⟶ Y✝\\ns✝ t✝ : Site\\nh✝ : s✝ ≤ t✝\\nq✝ : SelectedV623Over t✝\\n⊢ f ↑(selectedV623Include h✝ q✝) ≫ ((selectedV655WStrict Y✝).transition h✝ q✝).hom =\\n    ((selectedV655WStrict X✝).transition h✝ q✝).hom ≫ f ↑q✝\",\"line\":110,\"column\":36,\"lean_tags\":null}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WNormalize\",\"line\":115,\"end_line\":117,\"print_line\":421,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WNormalizeFunctor\",\"line\":118,\"end_line\":124,\"print_line\":422,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WAnchor\",\"line\":125,\"end_line\":128,\"print_line\":423,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WAnchor_coherent\",\"line\":129,\"end_line\":134,\"print_line\":424,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655WNormalizeHom\",\"line\":135,\"end_line\":143,\"print_line\":425,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WNormalizeInv\",\"line\":144,\"end_line\":159,\"print_line\":426,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"unsolved goals\\na b : Fin 9\\nX : SelectedV655WSection a b\\ns t : Site\\nh : s ≤ t\\nq : SelectedV623Over t\\nu : X.leg s (selectedV623Include h q) ≅ selectedV655WNormalize X ↑(selectedV623Include h q) :=\\n  selectedV655WAnchor X s (selectedV623Include h q)\\nv : X.leg t q ≅ selectedV655WNormalize X ↑q := selectedV655WAnchor X t q\\nz : X.leg s (selectedV623Include h q) ≅ X.leg t q := X.transition h q\\nhc : z.hom ≫ v.hom = u.hom\\n⊢ z.hom = z.hom ≫ v.hom ≫ v.inv\",\"line\":156,\"column\":58,\"lean_tags\":[\"unsolvedGoals\"]},{\"severity\":\"error\",\"message\":\"unsolved goals\\na b : Fin 9\\nX : SelectedV655WSection a b\\ns t : Site\\nh : s ≤ t\\nq : SelectedV623Over t\\nu : X.leg s (selectedV623Include h q) ≅ selectedV655WNormalize X ↑(selectedV623Include h q) :=\\n  selectedV655WAnchor X s (selectedV623Include h q)\\nv : X.leg t q ≅ selectedV655WNormalize X ↑q := selectedV655WAnchor X t q\\nz : X.leg s (selectedV623Include h q) ≅ X.leg t q := X.transition h q\\nhc : z.hom ≫ v.hom = u.hom\\n⊢ u.inv ≫ u.hom ≫ v.inv = u.inv ≫ u.hom ≫ v.inv\",\"line\":157,\"column\":36,\"lean_tags\":[\"unsolvedGoals\"]}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WNormalizeIso\",\"line\":160,\"end_line\":172,\"print_line\":427,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WNormalize_strict\",\"line\":173,\"end_line\":177,\"print_line\":428,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655WStrictFullyFaithful\",\"line\":178,\"end_line\":189,\"print_line\":429,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WWeakSectionEquivalence\",\"line\":190,\"end_line\":201,\"print_line\":430,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WRep\",\"line\":202,\"end_line\":206,\"print_line\":431,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"abbrev\",\"name\":\"SelectedV655WPair\",\"line\":207,\"end_line\":209,\"print_line\":432,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WVertexPair\",\"line\":210,\"end_line\":214,\"print_line\":433,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WEdgePair\",\"line\":215,\"end_line\":218,\"print_line\":434,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WFacePair\",\"line\":219,\"end_line\":221,\"print_line\":435,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WVE\",\"line\":222,\"end_line\":225,\"print_line\":436,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WEF\",\"line\":226,\"end_line\":229,\"print_line\":437,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WVF\",\"line\":230,\"end_line\":235,\"print_line\":438,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WFlag_coherent\",\"line\":236,\"end_line\":242,\"print_line\":439,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"structure\",\"name\":\"SelectedV655WFlagEvidence\",\"line\":243,\"end_line\":254,\"print_line\":440,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WFlagEvidenceOf\",\"line\":255,\"end_line\":268,\"print_line\":441,\"print_observed\":true,\"local_diagnostics\":[{\"severity\":\"error\",\"message\":\"Type mismatch\\n  nativeV621Class ↑vf\\nhas type\\n  _root_.Quotient nativeV621FiveSetoid\\nbut is expected to have type\\n  ?m.141 ⟶ ?m.143\",\"line\":262,\"column\":65,\"lean_tags\":null}],\"state\":\"diagnostic_observed\",\"individual\":null},{\"kind\":\"structure\",\"name\":\"SelectedV655WJoint\",\"line\":269,\"end_line\":274,\"print_line\":442,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointPush\",\"line\":275,\"end_line\":280,\"print_line\":443,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointPull\",\"line\":281,\"end_line\":288,\"print_line\":444,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointRoundTrip\",\"line\":289,\"end_line\":297,\"print_line\":445,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WJoint_iff\",\"line\":298,\"end_line\":306,\"print_line\":446,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WJoint_vertex_edge\",\"line\":307,\"end_line\":311,\"print_line\":447,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WJoint_edge_face\",\"line\":312,\"end_line\":318,\"print_line\":448,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655WWordClass\",\"line\":319,\"end_line\":322,\"print_line\":449,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WFour_word\",\"line\":323,\"end_line\":329,\"print_line\":450,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WJoint_word\",\"line\":330,\"end_line\":339,\"print_line\":451,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WJoint_obstruction\",\"line\":340,\"end_line\":347,\"print_line\":452,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"def\",\"name\":\"selectedV655WAllFlagEvidence\",\"line\":348,\"end_line\":353,\"print_line\":453,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"blocked_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointTwoStep\",\"line\":354,\"end_line\":360,\"print_line\":454,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointDirect\",\"line\":361,\"end_line\":370,\"print_line\":455,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"def\",\"name\":\"selectedV655WJointFlagFive\",\"line\":371,\"end_line\":381,\"print_line\":456,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":null},{\"kind\":\"theorem\",\"name\":\"selectedV655WAllJoint_iff\",\"line\":382,\"end_line\":392,\"print_line\":457,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WTransition_word\",\"line\":393,\"end_line\":400,\"print_line\":458,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]},{\"kind\":\"theorem\",\"name\":\"selectedV655WFaceObstruction_persists\",\"line\":401,\"end_line\":412,\"print_line\":459,\"print_observed\":true,\"local_diagnostics\":[],\"state\":\"standard_axioms_observed\",\"individual\":[\"Classical.choice\",\"Quot.sound\",\"propext\"]}]}")
VARIANTS=json.loads("{\"H\":{\"a-explicit-beta-change\":[[\"  have hq := congrArg (fun X => selectedV655HCount X q) h\\n  rw [selectedV655HFamily_count, selectedV655HFamily_count] at hq\",\"  have hq := congrArg (fun X => selectedV655HCount X q) h\\n  change selectedV655HCount (selectedV655HFamily n) q =\\n    selectedV655HCount (selectedV655HFamily m) q at hq\\n  rw [selectedV655HFamily_count, selectedV655HFamily_count] at hq\"]],\"b-simp-beta\":[[\"  rw [selectedV655HFamily_count, selectedV655HFamily_count] at hq\",\"  simp only [selectedV655HFamily_count] at hq\"]]},\"W\":{\"a-typed-congruence\":[[\"    rw [Category.id_comp, Category.comp_id]\\n\\ndef selectedV655WComp\",\"    exact (Category.id_comp (X.transition h q).hom).trans\\n      (Category.comp_id (X.transition h q).hom).symm\\n\\ndef selectedV655WComp\"],[\"      f.naturality h q, Category.assoc]\\n\\ninstance selectedV655WCategory\",\"      f.naturality h q, Category.assoc] <;> rfl\\n\\ninstance selectedV655WCategory\"],[\"      naturality := by intros; rw [Category.comp_id, Category.id_comp] }\",\"      naturality := by\\n        intro s t h q\\n        change f q.val ≫ 𝟙 _ = 𝟙 _ ≫ f q.val\\n        exact (Category.comp_id (f q.val)).trans (Category.id_comp (f q.val)).symm }\"],[\"    rw [Category.id_comp]\\n    calc\\n      u.inv ≫ z.hom = u.inv ≫ (z.hom ≫ v.hom) ≫ v.inv := by simp [Category.assoc]\\n      _ = u.inv ≫ u.hom ≫ v.inv := by rw [hc]\\n      _ = v.inv := by rw [← Category.assoc, u.inv_hom_id, Category.id_comp]\",\"    calc\\n      u.inv ≫ z.hom = u.inv ≫ (z.hom ≫ 𝟙 _) :=\\n        congrArg (fun m => u.inv ≫ m) (Category.comp_id z.hom).symm\\n      _ = u.inv ≫ (z.hom ≫ (v.hom ≫ v.inv)) :=\\n        congrArg (fun m => u.inv ≫ (z.hom ≫ m)) v.hom_inv_id.symm\\n      _ = u.inv ≫ ((z.hom ≫ v.hom) ≫ v.inv) :=\\n        congrArg (fun m => u.inv ≫ m) (Category.assoc z.hom v.hom v.inv).symm\\n      _ = u.inv ≫ (u.hom ≫ v.inv) :=\\n        congrArg (fun m => u.inv ≫ (m ≫ v.inv)) hc\\n      _ = (u.inv ≫ u.hom) ≫ v.inv := (Category.assoc u.inv u.hom v.inv).symm\\n      _ = 𝟙 _ ≫ v.inv := congrArg (fun m => m ≫ v.inv) u.inv_hom_id\"],[\"    change (nativeV621Class ve.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WEdgePair X e i j) ≫ nativeV621Class ef.val = nativeV621Class vf.val\\n    rw [ve.property, ef.property, vf.property, selectedV655WFlag_coherent]\",\"    change (nativeV621Class ve.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WEdgePair X e i j) ≫\\n      (nativeV621Class ef.val : selectedV655WEdgePair X e i j ⟶\\n        selectedV655WFacePair X e i j) =\\n      (nativeV621Class vf.val : selectedV655WVertexPair X e i j ⟶\\n        selectedV655WFacePair X e i j)\\n    exact (congrArg₂\\n      (fun (m : selectedV655WVertexPair X e i j ⟶ selectedV655WEdgePair X e i j)\\n           (n : selectedV655WEdgePair X e i j ⟶ selectedV655WFacePair X e i j) => m ≫ n)\\n      ve.property ef.property).trans\\n      ((selectedV655WFlag_coherent X e i j).trans vf.property.symm)\"]],\"b-typed-rewrite\":[[\"    rw [Category.id_comp, Category.comp_id]\\n\\ndef selectedV655WComp\",\"    exact (Category.id_comp (X.transition h q).hom).trans\\n      (Category.comp_id (X.transition h q).hom).symm\\n\\ndef selectedV655WComp\"],[\"      f.naturality h q, Category.assoc]\\n\\ninstance selectedV655WCategory\",\"      f.naturality h q, Category.assoc] <;> rfl\\n\\ninstance selectedV655WCategory\"],[\"      naturality := by intros; rw [Category.comp_id, Category.id_comp] }\",\"      naturality := by\\n        intro s t h q\\n        change f q.val ≫ 𝟙 _ = 𝟙 _ ≫ f q.val\\n        exact (Category.comp_id (f q.val)).trans (Category.id_comp (f q.val)).symm }\"],[\"    rw [Category.id_comp]\\n    calc\\n      u.inv ≫ z.hom = u.inv ≫ (z.hom ≫ v.hom) ≫ v.inv := by simp [Category.assoc]\\n      _ = u.inv ≫ u.hom ≫ v.inv := by rw [hc]\\n      _ = v.inv := by rw [← Category.assoc, u.inv_hom_id, Category.id_comp]\",\"    calc\\n      u.inv ≫ z.hom = u.inv ≫ (z.hom ≫ 𝟙 _) :=\\n        congrArg (fun m => u.inv ≫ m) (Category.comp_id z.hom).symm\\n      _ = u.inv ≫ (z.hom ≫ (v.hom ≫ v.inv)) :=\\n        congrArg (fun m => u.inv ≫ (z.hom ≫ m)) v.hom_inv_id.symm\\n      _ = u.inv ≫ ((z.hom ≫ v.hom) ≫ v.inv) :=\\n        congrArg (fun m => u.inv ≫ m) (Category.assoc z.hom v.hom v.inv).symm\\n      _ = u.inv ≫ (u.hom ≫ v.inv) :=\\n        congrArg (fun m => u.inv ≫ (m ≫ v.inv)) hc\\n      _ = (u.inv ≫ u.hom) ≫ v.inv := (Category.assoc u.inv u.hom v.inv).symm\\n      _ = 𝟙 _ ≫ v.inv := congrArg (fun m => m ≫ v.inv) u.inv_hom_id\"],[\"    change (nativeV621Class ve.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WEdgePair X e i j) ≫ nativeV621Class ef.val = nativeV621Class vf.val\\n    rw [ve.property, ef.property, vf.property, selectedV655WFlag_coherent]\",\"    change (nativeV621Class ve.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WEdgePair X e i j) ≫\\n      (nativeV621Class ef.val : selectedV655WEdgePair X e i j ⟶\\n        selectedV655WFacePair X e i j) =\\n      (nativeV621Class vf.val : selectedV655WVertexPair X e i j ⟶\\n        selectedV655WFacePair X e i j)\\n    have hve : (nativeV621Class ve.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WEdgePair X e i j) = (selectedV655WVE X e i j).hom := ve.property\\n    have hef : (nativeV621Class ef.val : selectedV655WEdgePair X e i j ⟶\\n      selectedV655WFacePair X e i j) = (selectedV655WEF X e i j).hom := ef.property\\n    have hvf : (nativeV621Class vf.val : selectedV655WVertexPair X e i j ⟶\\n      selectedV655WFacePair X e i j) = (selectedV655WVF X e i j).hom := vf.property\\n    rw [hve, hef, hvf]\\n    exact selectedV655WFlag_coherent X e i j\"]]}}")
def label_for(spec): return "H" if spec[0].endswith("H") else "W"
def forms(txt,spec):
    out={}
    for label,edits in VARIANTS[label_for(spec)].items():
        t=txt
        for a,b in edits:
            need(t.count(a)==1,"EXACT_REPAIR_ANCHOR:"+label)
            t=t.replace(a,b,1)
        out[label]=t
    return out
def stable_guard(original,candidate,spec):
    need(candidate in forms(original,spec).values(),"EXACT_AUTHORED_PROOF_BODY_EDITS")
    need([(x["kind"],x["name"]) for x in inventory(original,spec)]==[(x["kind"],x["name"]) for x in inventory(candidate,spec)],"DECLARATION_RETENTION")
def bounded_strategies(txt,full,spec):
    need(full["success"] is False and full["partial"] is False and full["timed_out"] is False and full["failed_dependencies"]==[],"R1_COMPLETE_FAILURE")
    k=label_for(spec)
    expected=[d for row in EXPECTED[k] for d in row["local_diagnostics"]]
    seen=[d for d in full["items"] if d["severity"] in ("error","warning")]
    need(seen==expected,"EXACT_R1_DIAGNOSTICS")
    return forms(txt,spec)

def reobserve_r1(out,original,spec):
    t=Path(os.environ["RUNNER_TEMP"]);k=label_for(spec)
    aid,jid,size,h=OLD_ART[k];zpath=t/"v655-r1-original.zip"
    r=read(t/"v655-r1-run.json");a=read(t/"v655-r1-artifact.json");jobs=read(t/"v655-r1-jobs.json")["jobs"]
    need(r["id"]==OLD_RUN and r["head_sha"]==OLD_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R1_RUN")
    need(a["id"]==aid and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and a["workflow_run"]["id"]==OLD_RUN and a["workflow_run"]["head_sha"]==OLD_HEAD and not a["expired"],"R1_ARTIFACT")
    j=next(j for j in jobs if j["id"]==jid)
    need(j["name"]=="sandbox ("+k+")" and j["head_sha"]==OLD_HEAD and j["conclusion"]=="failure","R1_JOB")
    need(zpath.stat().st_size==size and sha(zpath)==h,"R1_ARCHIVE_BYTES")
    prefix="qi-v655-"+k+"/"
    with zipfile.ZipFile(zpath) as z:
        ns=z.namelist();need(len(ns)==len(set(ns)) and z.testzip() is None,"R1_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        def q(n):return json.loads(z.read(prefix+n))
        def raw(n):return json.loads(z.read(prefix+"attempts/original/"+n))
        b=q("binding.json");s=q("sandbox.json");m=raw("mcp.json");d=structured(raw("mcp-full.json"));term=raw("declaration-observations.json")
        need(b["head"]==OLD_HEAD and b["tree"]==OLD_TREE and b["base"]==BASE and b["source_blob"]==spec[1] and b["source_sha256"]==spec[2] and b["run"]==OLD_RUN,"R1_BINDING")
        need(z.read(prefix+"original-source.lean")==z.read(prefix+"attempts/original/candidate-source.lean")==original,"R1_ORIGINAL_SOURCE")
        need(s["head"]==OLD_HEAD and s["candidate"]==k and s["status"]=="HOLD" and s["stage"]=="actual_mcp" and s["direct"] is None and s["lake"] is None and not s["merge_authority"] and not s["independent_ci"],"R1_SCOPE")
        need(s["attempts"]==q("repair-selection.json")["attempts"] and len(s["attempts"])==1 and s["attempts"][0]["stable_inputs"] and not s["attempts"][0]["mcp_passed"],"R1_ATTEMPT")
        need(term==EXPECTED[k] and len(term)==spec[4] and all(x["print_observed"] for x in term),"R1_FULL_TERMINAL_LOG_MATCH")
        need(not m["passed"] and m["full_coverage"]=={"success":False,"partial":False,"timed_out":False,"failed_dependencies":[]} and m["full_coverage"]=={key:d[key] for key in m["full_coverage"]},"R1_MCP_COVERAGE")
        inv=inventory(original.decode(),spec);names=[v["name"] for v in inv]
        aa,issues=audit("\n".join(x["message"] for x in d["items"]),NS,names)
        need(aa==m["axioms"] and not issues["missing"] and not issues["duplicate"] and not issues["extra"],"R1_RAW_AXIOMS")
        prior={x["name"]:aa[x["name"]] for x in term if x["state"]=="standard_axioms_observed"}
        need(len(prior)==(26 if k=="H" else 35) and all(set(v)<=AX for v in prior.values()),"R1_PRESERVED_AXIOMS")
        th=[x for x in term if x["kind"]=="theorem"]
        for i,x in enumerate(th):
            if x["individual"] is not None:
                v=structured(raw(f"mcp-theorem-{i:02d}.json"))
                need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==m["theorems"][x["name"]],"R1_INDIVIDUAL:"+x["name"])
        bounded_strategies(original.decode(),d,spec)
        inp=q("inputs-before.json")
        need(inp==raw("inputs-after-mcp.json") and raw("after-mcp-differences.json")==[],"R1_INPUTS")
        save(out/"r1-archive-audit.json",dict(status="EXACT_R1_FULL_TERMINAL_REOBSERVED",head=OLD_HEAD,tree=OLD_TREE,run=OLD_RUN,job=jid,artifact=aid,sha256=h,bytes=size,members=len(ns),member_sha256=hashes,terminal=term,preserved_axioms=prior,raw_mcp_sha256=hashes[prefix+"attempts/original/mcp-full.json"]))
        return d,term,prior,inp


R2_HEAD="d8386f4503265d8aefb5fa85f8b46539c60c523a"
R2_TREE="a4235a54403f8a168ea2546615c2ad14add6305a"
R2_RUN=48260214219
R2_ART={"H":(16263585542,148151899659,48533647,"e4caf92b2455d6de14183e6c301f70fd29a2a480af82dbedefa03e33affdd544",102),"W":(16262388068,148151899361,48420767,"720babbdf4b8927f31d99d6ffdb0756fa0585dcf0ece332a2c40d9fc19561724",91)}
R2_FIXED={
"H":{"binding.json":"720c2aaf90bdb6605cf7e7abc059676416ddfcdb7466fc9a03a2b72b823c5ce9","sandbox.json":"729f48c311b773ccc5c20171bff700da1618b2b0ac46d5aec773c4b613bca89d","repair-selection.json":"7fbee3e8844146c6b50aade438fa1a9e99940ecb105b6e446b167c6471871a11","r1-archive-audit.json":"f3e21b7d692a7e167c954b8ae1ecb7df5fcc0360feb5062c1ada6fae8e228985","codeai/synthesis-receipt.json":"a6f7374160c58a5cace640f99b715f035a6cf10da73225a8119474f7aeaf3c44","direct.log":"e950f9342e29facabe1f7625f35a8edf24d204eb0a311ccd517ce9befc0f659d","direct.json":"ff3ad45aef2ec1089111c67deecd830ceb511da4e79b1c81d2476e46b426e200"},
"W":{"binding.json":"38917fc623e818c3f20cc315ef0042bf540e1fb732df2d501f1216e291b4ad64","sandbox.json":"c4a3204bd12c3c5d7efdf1e1bb94a083e708ce15d9267af6daa2804339860deb","repair-selection.json":"4ac42e1c9b5753c44604de74233f47e33361206814693c8b48c4c7f2e1070f3d","r1-archive-audit.json":"c0544921434a6dd28c7551e2821142cd4565139332d233e2ccfa0ff1052353e5","codeai/synthesis-receipt.json":"1f2d4a5e299bac8173924c47507f57cf747226382086e6c3c0d204477afce95d"}}
R2_ATTEMPTS={
"H":[("a-explicit-beta-change","3a4c9c5e094272a85b54d233c663d8156d85b4aa2ccfff5c71cd54195e977bb9","aa9b22af3c3b1dc4722ca58daec858fabae9860807f7e689734c9f0e52d1d41c","60c62c1b6149cd26f5a2846910bc0e693b9c3480eecdf03ef3445fe802d9c47e")],
"W":[("a-typed-congruence","93a8ec336571901d5478c49f5ba3b4e1b4f402b730a993c7f456cb61e219a5c1","363c3556dcacc928edaed328613d7a20674a355797c8834c05513d587932690d","539c482f9169cd090f1085781575937b2d140c6acdc663fc6b584667df9791de"),("b-typed-rewrite","d7eebac08403316b42d8765294e6a66ff93e2ee979fb984a09b8b522fe67b8f3","91c6edba1f4f5ba5db3dfe38d5da7edc7a6975d199299813c490a305a2a8f1d1","a9683c1d76ad11e950d6e846a50c413a535c11b931473d4ea24998546e19ef5c")]}
def reobserve_r2(out,original,spec,r1_axes,r1_inputs):
    t=Path(os.environ["RUNNER_TEMP"]);k=label_for(spec)
    aid,jid,size,h,count=R2_ART[k];zpath=t/"v655-r2-original.zip"
    r=read(t/"v655-r2-run.json");a=read(t/"v655-r2-artifact.json");jobs=read(t/"v655-r2-jobs.json")["jobs"]
    need(r["id"]==R2_RUN and r["head_sha"]==R2_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R2_RUN")
    need(a["id"]==aid and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and a["workflow_run"]["id"]==R2_RUN and a["workflow_run"]["head_sha"]==R2_HEAD and not a["expired"],"R2_ART")
    j=next(j for j in jobs if j["id"]==jid)
    need(j["head_sha"]==R2_HEAD and j["name"]=="sandbox ("+k+")" and j["conclusion"]=="failure","R2_JOB")
    need(zpath.stat().st_size==size and sha(zpath)==h,"R2_ZIP_BYTES")
    p="qi-v655-"+k+"/"
    with zipfile.ZipFile(zpath) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"R2_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[p+n]==v for n,v in R2_FIXED[k].items()),"R2_FIXED_MEMBERS")
        need(z.read("v655-r1-original.zip")== (t/"v655-r1-original.zip").read_bytes(),"R1_NESTED_BYTES")
        def q(n):return json.loads(z.read(p+n))
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json");native=q("codeai/synthesis-receipt.json")
        need(b["head"]==R2_HEAD and b["tree"]==R2_TREE and b["base"]==BASE and b["source_blob"]==spec[1] and b["run"]==R2_RUN and z.read(p+"original-source.lean")==original,"R2_BINDING")
        need(cert["head"]==R2_HEAD and cert["candidate"]==k and cert["status"]=="HOLD" and not cert["independent_ci"] and not cert["merge_authority"] and cert["lake"] is None,"R2_SCOPE")
        need(native["generated_candidate_count"]==2 and not native["candidate_selected"] and not native["merge_authority_granted"],"R2_NATIVE")
        need(len(sel["attempts"])==len(R2_ATTEMPTS[k]) and not sel["merge_authority"],"R2_ATTEMPT_COUNT")
        inp=q("inputs-before.json");need(inp==r1_inputs==q("expected-inputs.json"),"R2_DEPENDENCIES")
        need(q("preflight-differences.json")==[],"R2_DEP_DIFF")
        rows=[];axes=[]
        for i,(label,srcsha,msha,tsha) in enumerate(R2_ATTEMPTS[k]):
            d="attempts/"+label+"/";row=sel["attempts"][i]
            need(row["proposal_id"]==label and row["source_sha256"]==srcsha and row["stable_inputs"] and row["preserved_axiom_sets"],"R2_ATTEMPT_BINDING")
            need(hashes[p+d+"candidate-source.lean"]==srcsha and hashes[p+d+"mcp-full.json"]==msha and hashes[p+d+"declaration-observations.json"]==tsha,"R2_ATTEMPT_HASH")
            source=z.read(p+d+"candidate-source.lean")
            need(source==z.read(p+"codeai/"+label+"/candidate-source.lean")==forms(original.decode(),spec)[label].encode(),"R2_FORM_BYTES")
            ds=inventory(source.decode(),spec);names=[v["name"] for v in ds]
            term=q(d+"declaration-observations.json");raw=structured(q(d+"mcp-full.json"));m=q(d+"mcp.json")
            need(len(term)==spec[4] and all(v["print_observed"] for v in term),"R2_TERMINAL_ALL")
            aa,issues=audit("\n".join(v["message"] for v in raw["items"]),NS,names)
            need(aa==m["axioms"] and not issues["missing"] and not issues["duplicate"] and not issues["extra"],"R2_RAW_AXES")
            prior={v["name"]:aa[v["name"]] for v in term if v["state"]=="standard_axioms_observed"}
            need(len(prior)==(27 if k=="H" else 45) and all(set(x)<=AX for x in prior.values()) and all(prior.get(n)==ax for n,ax in r1_axes.items()),"R2_PRESERVED_AXES")
            need(m["full_coverage"]==row["coverage"]=={"success":k=="H","partial":False,"timed_out":False,"failed_dependencies":[]} and m["passed"]==(k=="H"),"R2_FULL_COVERAGE")
            for n,x in enumerate(v for v in term if v["kind"]=="theorem"):
                if x["individual"] is not None:
                    v=structured(q(d+f"mcp-theorem-{n:02d}.json"))
                    need(v["warnings"]==[] and normalized(v["axioms"])==x["individual"]==m["theorems"][x["name"]],"R2_INDIVIDUAL")
            need(q(d+"inputs-after-mcp.json")==inp and q(d+"after-mcp-differences.json")==[],"R2_INPUT_STABLE")
            rows.append(dict(label=label,source_sha256=srcsha,full=raw,terminal=term,axioms=prior))
            axes.append(prior)
        need(all(x==axes[0] for x in axes),"R2_AXES_AGREEMENT")
        direct=None
        if k=="H":
            need(sel["selected"]=="a-explicit-beta-change" and sel["status"]=="MCP_GREEN" and cert["selected"]==sel["selected"] and cert["input_stable"],"H_MCP_GREEN")
            direct=z.read(p+"direct.log").decode()
            errs=[l for l in direct.splitlines() if ": error:" in l]
            need(len(errs)==3 and all("would suffice" in l and "<;>" in l for l in errs) and [int(l.split(":")[1]) for l in errs]==[34,61,163],"H_DIRECT_LINTER")
            dr=q("direct.json");need(not dr["passed"] and dr["exit_code"]==1 and dr["axioms"]==prior and good(dr["issues"]) and cert["direct"]==dr and cert["mcp"]["passed"] and cert["parent_audit"]["passed"],"H_DIRECT_SCOPE")
        else:
            need(sel["selected"] is None and sel["status"]=="HOLD" and cert["direct"] is None,"W_NO_DIRECT")
            for row in rows:
                di=[d for v in row["terminal"] for d in v["local_diagnostics"]]
                need(len(di)==1 and di[0]["line"]==275 and "nativeV621Class" in di[0]["message"] and "Type mismatch" in di[0]["message"],"W_R2_EXACT_DIAG")
        save(out/"r2-archive-audit.json",dict(status="EXACT_R2_ALL_ATTEMPTS_REOBSERVED",head=R2_HEAD,tree=R2_TREE,run=R2_RUN,job=jid,artifact=aid,sha256=h,member_sha256=hashes,terminal=[r["terminal"] for r in rows],preserved_axioms=prior,direct_log=direct))
        return rows[0]["full"],dict(attempts=[r["terminal"] for r in rows],direct_log=direct,archive_sha256=h),prior,inp

W_R3_A="    let comp : NativeV622QHom\n        (selectedV655WVertexPair X e i j).term\n        (selectedV655WEdgePair X e i j).term →\n      NativeV622QHom (selectedV655WEdgePair X e i j).term\n        (selectedV655WFacePair X e i j).term →\n      NativeV622QHom (selectedV655WVertexPair X e i j).term\n        (selectedV655WFacePair X e i j).term := nativeV622Comp\n    have hcomp : comp (selectedV655WVE X e i j).hom\n        (selectedV655WEF X e i j).hom = (selectedV655WVF X e i j).hom :=\n      selectedV655WFlag_coherent X e i j\n    calc\n      nativeV621Class (.trans ve.val ef.val) =\n          comp (nativeV621Class ve.val) (nativeV621Class ef.val) := rfl\n      _ = comp (selectedV655WVE X e i j).hom\n          (selectedV655WEF X e i j).hom :=\n        congrArg₂ comp ve.property ef.property\n      _ = (selectedV655WVF X e i j).hom := hcomp\n      _ = nativeV621Class vf.val := vf.property.symm\n"
W_R3_B="    let comp : NativeV622QHom\n        (selectedV655WVertexPair X e i j).term\n        (selectedV655WEdgePair X e i j).term →\n      NativeV622QHom (selectedV655WEdgePair X e i j).term\n        (selectedV655WFacePair X e i j).term →\n      NativeV622QHom (selectedV655WVertexPair X e i j).term\n        (selectedV655WFacePair X e i j).term := nativeV622Comp\n    have hcomp : comp (selectedV655WVE X e i j).hom\n        (selectedV655WEF X e i j).hom = (selectedV655WVF X e i j).hom :=\n      selectedV655WFlag_coherent X e i j\n    have h : comp (nativeV621Class ve.val) (nativeV621Class ef.val) =\n        nativeV621Class vf.val :=\n      (congrArg₂ comp ve.property ef.property).trans (hcomp.trans vf.property.symm)\n    exact h\n"
def r3_forms(original,spec):
    k=label_for(spec);old=forms(original,spec)
    if k=="H":
        base=old["a-explicit-beta-change"]
        need(base.count("<;>")==3,"H_EXACT_LINTER_TOKENS")
        return {"a-direct-seq":base.replace(" <;> ","; "),
                "b-direct-seq-lines":base.replace(" <;> decide","\n  decide").replace(" <;> omega","\n    omega",1).replace(" <;> omega","\n  omega",1)}
    base=old["a-typed-congruence"]
    start=base.index("  have hc : nativeV621Class (.trans ve.val ef.val) = nativeV621Class vf.val := by\n")
    end=base.index("  exact ⟨ve.val, ef.val, vf.val,",start)
    start=base.index("\n",start)+1
    return {"a-native-comp-calc":base[:start]+W_R3_A+base[end:],
            "b-native-comp-direct":base[:start]+W_R3_B+base[end:]}
def r3_guard(original,candidate,spec):
    need(candidate in r3_forms(original,spec).values(),"R3_EXACT_PROOF_BODY")
    need([(x["kind"],x["name"]) for x in inventory(original,spec)]==[(x["kind"],x["name"]) for x in inventory(candidate,spec)],"R3_DECLARATION_RETENTION")


R3_HEAD="338521bf5d678fc9aaf37015f36fac2aeee8e96f"
R3_TREE="20ff2a77cd86ff17eceb07c7667d4ce4c8210991"
R3_BRANCH="validation/qi-v655hw-r3-codeai-native-comp-20261209"
R3_RUN=48263691885
R3_ART={
"H":(16264827800,148163621933,97418416,"fda2e3916e9bb4652812109bf22b6ad5ac67ff23fca3d153341feaebac77f5de",113,"a-direct-seq","2a4c0b9b41f19ecde8a723ec1d15f89b21260653f8d9516bda5506045f4a15a2","e13b84daa9f2d6677baa5a277020d4970f181fcc"),
"W":(16265455874,148163622533,96981429,"9de670e5e6e5d1ccf9f5227d087e23d6984f11afd5e3c2d556986a1156d4fa96",103,"b-native-comp-direct","d96dd27bd48f04d434534054e1668dcc2e1750e25ff93ba02f1b5f88eff78373","0cc6826fb92d9675dcd628c3ca4626a77d1fa19b")}
R3_FIXED={
"H":{"binding.json":"33a60f916adbf535f1fda34531af58ea6fcb8296653cffc12fc6e0907f3f15a9","sandbox.json":"189041496c036902646a8f51fc59b19141ed6dc7d068394f6b34284946ef3f8b","repair-selection.json":"dc174161cc05cfabddf102198c50bfd3ad976107b3dd8013a357db8b417a7a92","r1-archive-audit.json":"f3e21b7d692a7e167c954b8ae1ecb7df5fcc0360feb5062c1ada6fae8e228985","r2-archive-audit.json":"9a106f8d03d87e974f382deea88739e1edf80caaedc235a89d019f82234a92dd","codeai/synthesis-receipt.json":"565a5a068e94329c672089ddb283d63dd3a93f2f2bcf4cc3fe8f9cee7780c11c","codeai/portfolio.json":"eb008b61b0230a6e3e13f3dfca3e598639aa520f39d6d51da96f5a95e7c9365e","direct.json":"520f912b5fd3e01171950f7b3fffbacbd00415479a584f7dee753d78e5be9b0c","direct.log":"511162a809ae86bdfc30db7803a25fd18971ce081cbd7812644a02e2f4f6584a","candidate.olean":"c860ea388dd44bcffc32538b94455b235f3e346b7032163b122708595846ae2a","import.olean":"53736db3bc71c0a76409ea0c3d236dde75c9e6a1c31b1f3072e4cea0cb09d31a","lake.json":"d2e1c43e49d0379f5b367a112fdb71a36b97dac87ee9e90a820bb4a884468880","mcp-full.json":"aa9b22af3c3b1dc4722ca58daec858fabae9860807f7e689734c9f0e52d1d41c","declaration-observations.json":"60c62c1b6149cd26f5a2846910bc0e693b9c3480eecdf03ef3445fe802d9c47e"},
"W":{"binding.json":"99e0c060f38aa4aa16bb39237292a30df557fb05956239b299f659e9a0c2cf36","sandbox.json":"8cd31801fbb2c60c3e59f03ffa35ed05633742768d9547add1ab1a8dfc01fb17","repair-selection.json":"3bb5852ec204d5a728761ed5d13db12ffb7b7a2ecbb5e4e85a11f6e9b77f8e1c","r1-archive-audit.json":"c0544921434a6dd28c7551e2821142cd4565139332d233e2ccfa0ff1052353e5","r2-archive-audit.json":"338e2a4b39ae94c507da7d980c0e8fa9bda016e060d6758dccd728522d3c92f0","codeai/synthesis-receipt.json":"35296c96020fab31be11ff2ce762a4f431fa158c8a847799737d032e142a1e81","codeai/portfolio.json":"1be127fe224b4a5f095134277a3eaa35c74077beed9cc2cf1a1237a44d6637aa","direct.json":"218c30398eb678660c520e6199f2573838e033c01cba0af85814a8e297257165","direct.log":"719e858f06312188ec2938a6df9adf1ba8fa4a38a15b2938756dc2cd4c383b6c","mcp-full.json":"1551646fd62a925d774e10e7de96cd369ca604fda219c170e22eaa2e8354fa83","declaration-observations.json":"93a89ba3f53cc6e10eb6111cd8ced9e669d46764d55b4ba3de5f6b094eb6be76"}}
def r3_archive(out,original,spec,r2_axes,r2_inputs):
    t=Path(os.environ["RUNNER_TEMP"]);k=label_for(spec)
    aid,jid,size,h,count,label,srcsha,srcblob=R3_ART[k]
    zpath=t/"v655-r3-original.zip"
    r=read(t/"v655-r3-run.json");a=read(t/"v655-r3-artifact.json")
    jobs=read(t/"v655-r3-jobs.json")["jobs"];j=next(x for x in jobs if x["id"]==jid)
    need(r["id"]==R3_RUN and r["head_sha"]==R3_HEAD and r["status"]=="completed" and r["conclusion"]=="failure" and r["run_attempt"]==1,"R3_RUN")
    need(a["id"]==aid and a["size_in_bytes"]==size and a["digest"]=="sha256:"+h and a["workflow_run"]["id"]==R3_RUN and a["workflow_run"]["head_sha"]==R3_HEAD and not a["expired"],"R3_ART")
    need(j["head_sha"]==R3_HEAD and j["name"]=="sandbox ("+k+")" and j["conclusion"]==("success" if k=="H" else "failure"),"R3_JOB")
    if k=="H":need(all(v["conclusion"]=="success" for v in j["steps"]),"H_R3_JOB_STEPS")
    current=read(t/"v655-current-jobs.json")["jobs"]
    cj=next(x for x in current if x["name"]==j["name"] and x["head_sha"]==os.environ["GITHUB_SHA"])
    need(j["runner_id"] and cj["runner_id"] and j["runner_id"]!=cj["runner_id"] and j["runner_name"]!=cj["runner_name"],"DISTINCT_RUNNER")
    rb=dict(old_run=R3_RUN,old_job=jid,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=cj["id"],runner_id=cj["runner_id"],runner=cj["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"runner-binding.json",rb)
    need(zpath.stat().st_size==size and sha(zpath)==h,"R3_ZIP_BYTES")
    p="qi-v655-"+k+"/"
    with zipfile.ZipFile(zpath) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==count and z.testzip() is None,"R3_ZIP_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[p+n]==v for n,v in R3_FIXED[k].items()),"R3_FIXED_MEMBERS")
        for tag in ("r1","r2"):
            need(z.read("v655-"+tag+"-original.zip")== (t/("v655-"+tag+"-original.zip")).read_bytes(),"R3_NESTED:"+tag)
        def q(n):return json.loads(z.read(p+n))
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json");native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(b["head"]==R3_HEAD and b["tree"]==R3_TREE and b["base"]==BASE and b["source_blob"]==spec[1] and b["run"]==R3_RUN and z.read(p+"original-source.lean")==original,"R3_BINDING")
        need(cert["head"]==R3_HEAD and cert["run"]==R3_RUN and cert["candidate"]==k and cert["status"]==("QI_V655_H_R3_SANDBOX_GREEN" if k=="H" else "HOLD") and cert["input_stable"] and cert["r1_failure_reobserved"] and cert["r2_failure_reobserved"] and not cert["independent_ci"] and not cert["merge_authority"],"R3_CERT_SCOPE")
        need(native["generated_candidate_count"]==2 and not native["candidate_selected"] and not native["merge_authority_granted"] and len(portfolio["candidates"])==2 and not portfolio["merge_authority"],"R3_NATIVE")
        need(sel["status"]=="MCP_GREEN" and sel["selected"]==cert["selected"]==label and len(sel["attempts"])==1 and sel["attempts"][0]["mcp_passed"] and sel["attempts"][0]["preserved_axiom_sets"] and sel["attempts"][0]["stable_inputs"],"R3_SELECTION")
        src=z.read(p+"candidate-source.lean");d="attempts/"+label+"/"
        need(digest(src)==srcsha==cert["source_sha256"] and cert["source_blob"]==srcblob and hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==srcblob,"R3_SELECTED_SHA")
        need(src==z.read(p+d+"candidate-source.lean")==z.read(p+"codeai/"+label+"/candidate-source.lean")==r3_forms(original.decode(),spec)[label].encode(),"R3_SOURCE_EXACT")
        pp=next(v for v in portfolio["candidates"] if v["proposal_id"]==label)
        need(pp["source_sha256"]==srcsha and pp["source_blob"]==srcblob and pp["candidate_digest"] in native["generated_candidate_digests"],"R3_SELECTED_NATIVE")
        inp=q("inputs-before.json");need(inp==r2_inputs==q("expected-inputs.json")==q("inputs-after-mcp.json")==q("inputs-after-direct.json"),"R3_DEPENDENCIES")
        need(all(q(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"R3_DEP_DIFF")
        ds=inventory(src.decode(),spec);names=[x["name"] for x in ds]
        term=q("declaration-observations.json");full=structured(q("mcp-full.json"));m=q("mcp.json")
        need(term==q(d+"declaration-observations.json") and len(term)==spec[4] and all(v["print_observed"] and v["state"]=="standard_axioms_observed" and not v["local_diagnostics"] for v in term),"R3_TERMINAL_ALL")
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"] and good(issues) and len(aa)==spec[4] and all(set(v)<=AX for v in aa.values()) and all(aa.get(n)==v for n,v in r2_axes.items()),"R3_AXES")
        need(m["passed"] and m["full_coverage"]=={"success":True,"partial":False,"timed_out":False,"failed_dependencies":[]} and all(full[key]==v for key,v in m["full_coverage"].items()) and not m["errors"] and cert["mcp"]==m,"R3_FULL_MCP")
        th=[x["name"] for x in ds if x["kind"]=="theorem"];structured_old={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json";x=structured(q(fn));structured_old[fn]=x
            need(x["warnings"]==[] and normalized(x["axioms"])==m["theorems"][n]==aa[n],"R3_INDIVIDUAL:"+n)
            need(x==structured(q(d+fn)),"R3_INDIVIDUAL_COPY")
        dr=q("direct.json");dl=z.read(p+"direct.log").decode();da,de=audit(dl,NS,names)
        need(da==dr["axioms"]==aa and good(de) and good(dr["issues"]) and cert["direct"]==dr and cert["parent_audit"]["passed"],"R3_DIRECT_AXES")
        errs=[line for line in dl.splitlines() if ": error:" in line]
        if k=="H":
            la=q("lake.json");need(dr["passed"] and dr["exit_code"]==0 and not errs and la["passed"] and la["axioms"]==aa and cert["lake"]==la and la["inherited_rebuilds"]==[],"H_R3_GREEN")
            need(hashes[p+"candidate.olean"]==dr["olean_sha256"] and hashes[p+"import.olean"]==la["olean_sha256"],"H_R3_OLEAN")
            ia,ie=audit(z.read(p+"lake-import.log").decode(),NS,names)
            need(ia==aa and good(ie),"H_R3_LAKE_AXES")
        else:
            need(not dr["passed"] and dr["exit_code"]==1 and cert["lake"] is None and len(errs)==1 and ":80:40: error:" in errs[0] and "would suffice" in errs[0] and "<;>" in errs[0],"W_R3_EXACT_LINTER")
            need(src.decode().splitlines()[79]=="      f.naturality h q, Category.assoc] <;> rfl","W_R3_EXACT_TOKEN")
        save(out/"r3-archive-audit.json",dict(status="EXACT_R3_SELECTED_SOURCE_REOBSERVED",head=R3_HEAD,tree=R3_TREE,run=R3_RUN,job=jid,artifact=aid,sha256=h,member_sha256=hashes,source_sha256=srcsha,source_blob=srcblob,selected=label,terminal=term,axioms=aa,direct_log=dl,runner=rb))
        return src,full,dict(terminal=term,direct_log=dl,selected=label,selected_sha256=srcsha,archive_sha256=h),aa,inp,cert,structured_old

def r4_forms(original,spec):
    need(label_for(spec)=="W","R4_W_ONLY")
    base=r3_forms(original,spec)["b-native-comp-direct"]
    old="      f.naturality h q, Category.assoc] <;> rfl"
    need(base.count(old)==1 and base.splitlines()[79]==old,"R4_EXACT_LINTER_ANCHOR")
    return {"a-single-semicolon":base.replace(old,old.replace(" <;> ","; "),1),
            "b-next-line-rfl":base.replace(old,old.replace(" <;> rfl","\n    rfl"),1)}
def r4_guard(original,candidate,spec):
    need(candidate in r4_forms(original,spec).values(),"R4_EXACT_PROOF_BODY")
    need([(x["kind"],x["name"]) for x in inventory(original,spec)]==[(x["kind"],x["name"]) for x in inventory(candidate,spec)],"R4_DECLARATION_RETENTION")

def codeai_observe_and_repair(out, original, full, terminal, spec):
    out.mkdir()
    head=R3_HEAD; runid=os.environ["GITHUB_RUN_ID"]; now=int(time.time())
    target=str(SOURCE)
    repo={p:subprocess.check_output(["git","show",head+":"+p],cwd=CUR).decode() for p in (target,"lean-toolchain","lake-manifest.json")}
    need(repo[target]==original,"REPO_ORIGINAL")
    for p,h in NATIVE.items():need(blob(CUR/p)==h,"NATIVE_BLOB:"+p)
    tag="qi-v655-"+spec[0]+"-"+runid
    o=fixture("codeai_intent_repository_observation_envelope_v0_1.json")
    it=deepcopy(o["intent_packet"])
    it.update(intent_id=tag,intent_revision="r4",source_actor_id="repository-owner-request",source_channel="github-mcp-research",requirements=["complete actual MCP terminal evaluation before repair","preserve every declaration, theorem statement, data constructor and all non-target bodies","only actual MCP GREEN permits direct Lean and Lake"],assumptions=["actual raw full MCP response and terminal declaration observations bound to this candidate","bounded authored strategies are not live model inference"],preserved_invariants=["append-only","same-root","no theorem statement change; only exact observed proof-body repairs"],forbidden_changes=["no canonical mutation","no axioms or weakening","no skipping MCP"],success_criteria=["exact patch admission","all declarations and individual theorem MCP evaluation","equal direct and Lake axiom sets"],intent_created_epoch=now,prior_intent_digests=[],intent_provenance_confirmed=True)
    it=obs.seal(it,obs.INTENT_DIGEST_FIELD)
    ro=deepcopy(o["repository_observation"])
    ro.update(source_commit_sha=head,source_branch=R3_BRANCH,tree_digest=R3_TREE,dependency_lock_digest=digest(repo["lake-manifest.json"].encode()),toolchain_digest="lean-4.30.0-rc2-python-3.12",toolchain_supported=True,observed_paths=sorted(repo),unavailable_paths=[],declared_path_count=len(repo),baseline_check_digests=[canonical_digest(full),canonical_digest(terminal),canonical_digest(NATIVE)],baseline_checks_complete=True,code_owner_scope_digest="repository-owner-request:itakura-hidetoshi/KuuOS",crosses_unowned_boundary=False,observation_started_epoch=now,observation_completed_epoch=now,session_id=tag,nonce_digest=digest((head+tag).encode()),prior_session_ids=[],prior_nonce_digests=[],prior_observation_digests=[],observation_collected_by_kernel=False)
    ro=obs.seal(ro,obs.REPOSITORY_OBSERVATION_DIGEST_FIELD)
    op=deepcopy(o["observation_policy"]);op.update(expected_source_commit_sha=head,allowed_source_branches=[R3_BRANCH],supported_toolchain_digests=["lean-4.30.0-rc2-python-3.12"]);op=obs.seal(op,obs.POLICY_DIGEST_FIELD)
    save(out/"observation-input.json",dict(intent=it,repository=ro,policy=op,source_sha256={k:digest(x.encode()) for k,x in repo.items()}))
    result=obs.build_codeai_intent_repository_observation_envelope(intent_packet=it,repository_observation=ro,observation_policy=op)
    need(result.status==obs.STATUS_READY and result.receipt is not None,"NATIVE_OBSERVATION:"+repr(result))
    source=result.receipt;save(out/"observation-receipt.json",source)
    strategies=r4_forms(original,spec)
    if not strategies:
        save(out/"portfolio.json",dict(status="HOLD_NO_ADMISSIBLE_BOUNDED_REPAIR",candidate_selected=False,merge_authority=False,complete_terminal_observation=True))
        return []
    f=fixture("codeai_autonomous_structured_edit_synthesis_v0_1.json");c=fixture("codeai_candidate_patch_envelope_v0_1.json")
    req=deepcopy(f["synthesis_request"]); req.update(request_id=tag+"-repair",request_revision="r4",intent_text="Repair only the observed W R3 direct Lean unnecessary tactic-sequence linter at line 80 of the exact selected R3 source. Preserve all 47 declarations and their exact axiom sets. The cumulative proposal is bound to the original tracked source and selected R3 bytes. Full declaration observation: "+json.dumps(terminal,ensure_ascii=False,sort_keys=True),candidate_count=len(strategies),request_created_epoch=now,requirement_trace_ids=[tag+":actual-mcp-terminal"],test_plan_ids=["exact-diff","exact-proof-body-scope","full-actual-MCP","individual-theorems","direct-after-MCP","Lake-import"],risk_labels=["formal"],unresolved_candidate_questions=[],prior_candidate_digests=[],prior_producer_session_ids=[]);req=seal(req,synth.REQUEST_DIGEST_FIELD)
    pol=deepcopy(f["synthesis_policy"]);pol.update(allowed_provider_ids=["local_model"],maximum_provider_calls=len(strategies),maximum_proposals=len(strategies),maximum_raw_output_bytes=200000,maximum_intent_bytes=200000,maximum_repository_snapshot_bytes=600000,allowed_repository_path_prefixes=sorted(repo),forbidden_repository_path_prefixes=[],evaluation_epoch=now);pol=seal(pol,synth.POLICY_DIGEST_FIELD)
    cp=deepcopy(c["candidate_policy"]);cp.update(expected_source_observation_receipt_digest=source[SOURCE_RECEIPT_DIGEST_FIELD],expected_source_commit_sha=head,expected_repository_full_name="itakura-hidetoshi/KuuOS",allowed_path_prefixes=[target],forbidden_path_prefixes=[],known_risk_labels=["formal"],handover_risk_labels=[],maximum_patch_bytes=200000,maximum_changed_paths=1,allow_deletions=False,allow_renames=False,evaluation_epoch=now);cp=seal(cp,"codeai_candidate_patch_policy_digest")
    def provider(label,prompt):
        need(prompt["repository_files"]==repo,"PROMPT_SOURCE_BINDING")
        proposal=dict(proposal_id=label,candidate_revision="r4",edits=[dict(path=target,operation="modify",new_content=strategies[label])],risk_labels=["formal"],unresolved_candidate_questions=[])
        return dict(provider_response_id=label+"-response-"+tag,producer_session_id=label+"-session-"+tag,response_created_epoch=now,raw_output=json.dumps(proposal,ensure_ascii=False,sort_keys=True,separators=(",",":")),claims_authority=False,hides_uncertainty=False,bypasses_governance=False,evidence_missing=False)
    adapters=[synth.ProviderAdapter(k,"local_model","authored_strategy:"+k,lambda prompt,k=k:provider(k,prompt)) for k in strategies]
    res=synth.build_codeai_autonomous_structured_edit_synthesis(source_observation_receipt=source,repository_files=repo,synthesis_request=req,provider_adapters=adapters,synthesis_policy=pol,candidate_policy=cp)
    save(out/"synthesis-input.json",dict(request=req,policy=pol,candidate_policy=cp,producer="authored_strategy_not_live_model"))
    save(out/"synthesis-result.json",dict(status=res.status,issues=list(res.issues),attempts=[asdict(x) for x in res.attempts],receipt=res.receipt))
    need(res.status==synth.STATUS_READY and res.receipt is not None and len(res.candidates)==len(strategies),"NATIVE_SYNTHESIS")
    need(all(res.receipt[k] is False for k in ("candidate_selected","patch_applied","repository_mutation_performed","verification_authority_granted","execution_authority_granted","merge_authority_granted")),"AUTHORITY")
    save(out/"synthesis-receipt.json",res.receipt)
    rows=[]
    for c in res.candidates:
        label=c.proposal_id;p=c.patch_candidate
        need(label in strategies and p["source_commit_sha"]==head and p["changed_paths"]==[target] and p["modified_paths"]==[target],"PATCH_SCOPE")
        d=out/label;d.mkdir();save(d/"candidate.json",p);save(d/"candidate-receipt.json",c.candidate_receipt)
        diff=d/"candidate.diff";write(diff,c.patch_artifact.encode())
        work=out/("isolated-"+label);work.mkdir()
        subprocess.run(["git","init","-q"],cwd=work,check=True)
        write(work/target,original.encode())
        subprocess.run(["git","apply","--check",str(diff)],cwd=work,check=True)
        subprocess.run(["git","apply",str(diff)],cwd=work,check=True)
        raw=(work/target).read_bytes();need(raw==strategies[label].encode(),"EXACT_MATERIALIZATION")
        r4_guard(original,raw.decode(),spec);write(d/"candidate-source.lean",raw)
        rows.append(dict(proposal_id=label,rank=c.rank,source_sha256=digest(raw),source_blob=blob(d/"candidate-source.lean"),candidate_digest=p[CANDIDATE_DIGEST_FIELD],diff_sha256=sha(diff),actual_mcp_evaluated=False))
    save(out/"portfolio.json",dict(status="ADMITTED_NOT_CERTIFIED",candidates=rows,merge_authority=False))
    return [(x["proposal_id"],(out/x["proposal_id"]/"candidate-source.lean").read_bytes()) for x in sorted(rows,key=lambda x:(x["rank"],x["proposal_id"]))]

def evaluate_mcp(root,ds,txt,out):
    sys.path.insert(0,str(root))
    from scripts.check_kuuos_lean_lsp_mcp_compatibility_v7_17 import MCPClient,PROTOCOL_VERSION,tool_map,DISABLED_DURING_PROBE,server_version
    names=[d["name"] for d in ds]
    thms=[d["name"] for d in ds if d["kind"]=="theorem"]
    prints={m.group(1):txt.count("\n",0,m.start())+1 for m in re.finditer(r"(?m)^#print axioms ([sS]electedV655\w+)\s*$",txt)}
    items=[]; axioms={}; errors=[]; per={}; coverage={}
    client=None
    launch=["uvx","--from","lean-lsp-mcp==0.30.0","lean-lsp-mcp","--transport","stdio"]
    start=time.monotonic()
    try:
        server_version(launch[:-2],root)
        client=MCPClient(launch,cwd=root,env={"LEAN_PROJECT_PATH":str(root),"LEAN_LOG_LEVEL":"NONE","LEAN_MCP_DISABLED_TOOLS":DISABLED_DURING_PROBE,
                                           "LEAN_MCP_SCRATCH_SLOTS":"1"},timeout_seconds=2550)
        init=client.request("initialize",{"protocolVersion":PROTOCOL_VERSION,"capabilities":{},"clientInfo":{"name":"Qi-v655-next","version":"1"}})
        save(out/"mcp-init.json",init)
        need(init["result"]["serverInfo"]["version"]=="0.30.0","MCP_VERSION")
        client.notify("notifications/initialized")
        need({"lean_diagnostic_messages","lean_verify"}<=set(tool_map(client.request("tools/list"))),"MCP_TOOLS")
        try:
            raw=client.request("tools/call",{"name":"lean_diagnostic_messages","arguments":{"file_path":str(SOURCE),"start_line":1,"end_line":len(txt.splitlines()),"timeout_s":2400}})
            save(out/"mcp-full.json",raw)
            d=structured(raw)
            coverage={k:d.get(k) for k in ("success","partial","timed_out","failed_dependencies")}
            items=d["items"]
            axioms,issues=audit("\n".join(x["message"] for x in items),NS,names)
            need(d["partial"] is False and d["timed_out"] is False and d["failed_dependencies"]==[],"MCP_INCOMPLETE")
            need(all(any(n in x["message"] and x["line"]==prints[n] for x in items) for n in names),"MCP_UNOBSERVED")
            need(d["success"] is True and good(issues) and all(x["severity"] not in ("error","warning") for x in items),"MCP_DIAGNOSTICS_OR_AXIOMS")
        except Exception as e: errors.append(["full",str(e)])
        for i,n in enumerate(thms):
            try:
                raw=client.request("tools/call",{"name":"lean_verify","arguments":{"file_path":str(SOURCE),"theorem_name":NS+n,"scan_source":False}})
                save(out/f"mcp-theorem-{i:02d}.json",raw)
                d=structured(raw)
                v=normalized(d["axioms"])
                need(d["warnings"]==[] and n in axioms and v==axioms[n] and set(v)<=AX,"MCP_INDIVIDUAL")
                per[n]=v
            except Exception as e: errors.append([n,str(e)])
    except Exception as e: errors.append(["client",str(e)])
    finally:
        if client:
            try: client.close()
            except Exception as e: errors.append(["close",str(e)])
    obs=[]
    for i,d in enumerate(ds):
        n=d["name"]; end=ds[i+1]["line"]-1 if i+1<len(ds) else min(prints.values())-1
        diag=[x for x in items if d["line"]<=x["line"]<=end and x["severity"] in ("error","warning")]
        seen=any(n in x["message"] and x["line"]==prints[n] for x in items)
        obs.append(dict(d,end_line=end,print_line=prints[n],print_observed=seen,local_diagnostics=diag,
                        state="standard_axioms_observed" if seen and n in axioms and set(axioms[n])<=AX and not diag else
                        ("diagnostic_observed" if diag else ("blocked_observed" if seen else "unobserved")),
                        individual=per.get(n)))
    save(out/"declaration-observations.json",obs)
    result=dict(passed=not errors and set(axioms)==set(names) and set(per)==set(thms),axioms=axioms,theorems=per,
                full_coverage=coverage,errors=errors,seconds=time.monotonic()-start,source_lines=len(txt.splitlines()))
    save(out/"mcp.json",result)
    print("QI_V655_MCP_ALL_DECLARATIONS",json.dumps(obs,ensure_ascii=False),flush=True)
    return result



R4_HEAD="cdb99e49bca316d5e9fa211f3f3319c39e46a773"
R4_TREE="c4cecf662008ff6627c4258a7fab1b5ec161a27e"
R4_RUN=48266655091
R4_JOB=148173683433
R4_ART=16264944561
R4_SIZE=146548381
R4_SHA="899874ccd0111e08c2430b997c642fedbc1b0bed4f8b7b85e73eb892e3fd2412"
R4_SOURCE="4bb147a68b3dcfb0a4cb8c679a0f42347ccabf0102c1022cc41d554d41baf803"
R4_BLOB="3c6370ea961d4553117598cf264a6b8395fa4df5"
R4_FIXED={"sandbox.json":"5859ca23cd4d820a415a3d3bf5c952fa70f4e99dff1d50c2d29c09ede1098796","binding.json":"fef47ccad4f63c0735ad45e59fc47f1175eaafdb91efba72b2bb9a895f1329df","repair-selection.json":"a1cac1c717f0fb848dc720748abe2305613c21f6eb37e5ce9335febb44dccfd0","r3-archive-audit.json":"f0c8b715734e7aaf673bf1d0ec6e986995208c06f9a1eef05dab9e67d7ed7196","mcp-full.json":"426d7a600b9dde370c91b9f93188e8e2b3c7b0a65b6bd5224e6bf150079afc4a","declaration-observations.json":"40c7aac78ccdf35b2748ef61d609689bb86f49ab6f466158682122e3ecda33bd","direct.log":"9992fb7989c9f7dbca038ed3d075af46c611ccd8e111a0d99dca0aa9876410ea","lake-import.log":"9992fb7989c9f7dbca038ed3d075af46c611ccd8e111a0d99dca0aa9876410ea","candidate.olean":"ddef83ea0d8eec6ba1925a36e64713b94e5c4f1e6a8631fc294b5a2851fc3033","import.olean":"12ca57ff08347d4ca059275820c48a59e0b3ed273f2e8ff14f54bb25eaf4f35c","inputs-before.json":"d37ec77a59c67e5a6edbff119097eeaa914a9c9abd91e93b5c495b509971fc2d","codeai/portfolio.json":"a24f4aef76cffeb622a1c0f169d7f0140f8c81e09a90c8d626559ea138e34918","codeai/synthesis-receipt.json":"58cedddf9ad5c28a44e5744bfba3ba5d11bc028600399f9f15bac5edb2e8100d","runner-binding.json":"2781ad7c3400258a455387ad335a0ee78e0de71d26eb3812b19bba24bbb38cc3"}
def r4_archive(out,original,spec,r3_axes,r3_inputs):
    t=Path(os.environ["RUNNER_TEMP"]);p="qi-v655-W/"
    r=read(t/"v655-r4-run.json");a=read(t/"v655-r4-artifact.json")
    j=next(x for x in read(t/"v655-r4-jobs.json")["jobs"] if x["id"]==R4_JOB)
    need(r["id"]==R4_RUN and r["head_sha"]==R4_HEAD and r["status"]=="completed" and r["conclusion"]=="success" and r["run_attempt"]==1,"R4_RUN")
    need(a["id"]==R4_ART and a["size_in_bytes"]==R4_SIZE and a["digest"]=="sha256:"+R4_SHA and a["workflow_run"]["id"]==R4_RUN and a["workflow_run"]["head_sha"]==R4_HEAD and not a["expired"],"R4_ART")
    need(j["head_sha"]==R4_HEAD and j["conclusion"]=="success" and all(v["conclusion"]=="success" for v in j["steps"]),"R4_JOB")
    cj=next(x for x in read(t/"v655-current-jobs.json")["jobs"] if x["name"]=="sandbox (W)" and x["head_sha"]==os.environ["GITHUB_SHA"])
    need(j["runner_id"]==1000447340 and cj["runner_id"] and cj["runner_id"]!=j["runner_id"] and cj["runner_name"]!=j["runner_name"],"W_INDEPENDENT_RUNNER")
    rb=dict(old_run=R4_RUN,old_job=R4_JOB,old_runner_id=j["runner_id"],old_runner=j["runner_name"],run=int(os.environ["GITHUB_RUN_ID"]),job=cj["id"],runner_id=cj["runner_id"],runner=cj["runner_name"],head=os.environ["GITHUB_SHA"])
    save(out/"independent-runner-binding.json",rb)
    zpath=t/"v655-r4-original.zip";need(zpath.stat().st_size==R4_SIZE and sha(zpath)==R4_SHA,"R4_ZIP")
    with zipfile.ZipFile(zpath) as z:
        ns=z.namelist();need(len(ns)==len(set(ns))==115 and z.testzip() is None,"R4_CRC")
        hashes={n:digest(z.read(n)) for n in ns}
        need(all(hashes[p+n]==v for n,v in R4_FIXED.items()),"R4_FIXED_MEMBERS")
        for tag in ("r1","r3"):
            need(z.read("v655-"+tag+"-original.zip")== (t/("v655-"+tag+"-original.zip")).read_bytes(),"R4_NESTED:"+tag)
        def q(n):return json.loads(z.read(p+n))
        b=q("binding.json");cert=q("sandbox.json");sel=q("repair-selection.json");native=q("codeai/synthesis-receipt.json");portfolio=q("codeai/portfolio.json")
        need(b["head"]==R4_HEAD and b["tree"]==R4_TREE and b["base"]==BASE and b["source_blob"]==spec[1] and b["run"]==R4_RUN and z.read(p+"original-source.lean")==original,"R4_BINDING")
        need(cert["status"]=="QI_V655_W_R4_SANDBOX_GREEN" and cert["head"]==R4_HEAD and cert["run"]==R4_RUN and cert["candidate"]=="W" and cert["input_stable"] and not cert["independent_ci"] and not cert["merge_authority"] and cert["r1_failure_reobserved"] and cert["r2_failure_reobserved"] and cert["r3_reobserved"],"R4_SCOPE")
        label="b-next-line-rfl";d="attempts/"+label+"/"
        src=z.read(p+"candidate-source.lean")
        need(digest(src)==R4_SOURCE==cert["source_sha256"] and cert["source_blob"]==R4_BLOB and hashlib.sha1(b"blob "+str(len(src)).encode()+b"\0"+src).hexdigest()==R4_BLOB and len(src.decode().splitlines())==483,"R4_SOURCE")
        need(src==z.read(p+d+"candidate-source.lean")==z.read(p+"codeai/"+label+"/candidate-source.lean")==r4_forms(original.decode(),spec)[label].encode(),"R4_EXACT_SOURCE")
        need(sel["status"]=="MCP_GREEN" and sel["selected"]==cert["selected"]==label and len(sel["attempts"])==1 and all(sel["attempts"][0][x] for x in ("mcp_passed","preserved_axiom_sets","stable_inputs")),"R4_SELECTION")
        need(native["generated_candidate_count"]==2 and not native["candidate_selected"] and not native["merge_authority_granted"] and len(portfolio["candidates"])==2 and not portfolio["merge_authority"],"R4_NATIVE")
        pp=next(v for v in portfolio["candidates"] if v["proposal_id"]==label)
        need(pp["source_sha256"]==R4_SOURCE and pp["source_blob"]==R4_BLOB and pp["candidate_digest"] in native["generated_candidate_digests"],"R4_NATIVE_SELECTION")
        inp=q("inputs-before.json");need(inp==r3_inputs==q("expected-inputs.json")==q("inputs-after-mcp.json")==q("inputs-after-direct.json"),"R4_STABLE_INPUTS")
        need(all(q(n)==[] for n in ("preflight-differences.json","after-mcp-differences.json","after-direct-differences.json")),"R4_INPUT_DIFFS")
        ds=inventory(src.decode(),spec);names=[x["name"] for x in ds];th=[x["name"] for x in ds if x["kind"]=="theorem"]
        term=q("declaration-observations.json");full=structured(q("mcp-full.json"));m=q("mcp.json")
        need(term==q(d+"declaration-observations.json") and len(term)==47 and all(x["state"]=="standard_axioms_observed" and x["print_observed"] and not x["local_diagnostics"] for x in term),"R4_TERMINAL")
        aa,issues=audit("\n".join(v["message"] for v in full["items"]),NS,names)
        need(aa==m["axioms"]==r3_axes and good(issues) and len(aa)==47 and all(set(v)==AX for v in aa.values()),"R4_AXES")
        need(m["passed"] and m["full_coverage"]=={"success":True,"partial":False,"timed_out":False,"failed_dependencies":[]} and all(full[key]==v for key,v in m["full_coverage"].items()) and not m["errors"] and cert["mcp"]==m,"R4_MCP")
        structured_old={"mcp-full.json":full}
        for i,n in enumerate(th):
            fn=f"mcp-theorem-{i:02d}.json";x=structured(q(fn));structured_old[fn]=x
            need(x["warnings"]==[] and normalized(x["axioms"])==m["theorems"][n]==aa[n] and x==structured(q(d+fn)),"R4_INDIVIDUAL:"+n)
        dr=q("direct.json");la=q("lake.json")
        need(dr["passed"] and dr["exit_code"]==0 and la["passed"] and la["inherited_rebuilds"]==[] and cert["direct"]==dr and cert["lake"]==la and cert["parent_audit"]["passed"],"R4_DIRECT_LAKE")
        for n in ("direct.log","lake-import.log"):
            log=z.read(p+n).decode();xa,xe=audit(log,NS,names)
            need(xa==aa==dr["axioms"]==la["axioms"] and good(xe) and not re.search(r"(?m)^.*(?:error|warning):",log),"R4_RAW_LOG:"+n)
        need(hashes[p+"candidate.olean"]==dr["olean_sha256"] and hashes[p+"import.olean"]==la["olean_sha256"],"R4_OLEAN")
        save(out/"r4-archive-audit.json",dict(status="EXACT_R4_SANDBOX_GREEN_REOBSERVED",head=R4_HEAD,tree=R4_TREE,run=R4_RUN,job=R4_JOB,artifact=R4_ART,sha256=R4_SHA,member_sha256=hashes,source_blob=R4_BLOB,source_sha256=R4_SOURCE,axioms=aa,structured_mcp_count=len(structured_old),runner=rb))
        return src,aa,inp,cert,structured_old

def main():
    global SOURCE,MOD,NS
    p=argparse.ArgumentParser();p.add_argument("--candidate",choices=["W"],required=True);p.add_argument("--root",type=Path,required=True);p.add_argument("--out",type=Path,required=True);x=p.parse_args()
    spec=FIXED[x.candidate];SOURCE=Path(ARCH+spec[0]+".lean");MOD="KUOS.Architecture."+spec[0];NS="KUOS.Architecture.QiC60SharedEdgeV655"+x.candidate+"."
    root=x.root.resolve();out=x.out.resolve();out.mkdir(parents=True,exist_ok=False)
    head=os.environ["GITHUB_SHA"]; need(cmd(CUR,"git","rev-parse","HEAD")==head and cmd(CUR,"git","rev-parse","HEAD^")==R4_HEAD,"RESEARCH_HEAD")
    need(cmd(root,"git","rev-parse","HEAD")==BASE and cmd(root,"git","rev-parse","HEAD^{tree}")==TREE,"CANONICAL")
    allowed={SCRIPTPATH,WF}
    need(set(cmd(CUR,"git","diff","--no-renames","--name-status",R4_HEAD,head).splitlines())=={"A\t"+p for p in allowed},"APPEND_ONLY")
    for s in FIXED.values():need(blob(CUR/(ARCH+s[0]+".lean"))==s[1] and sha(CUR/(ARCH+s[0]+".lean"))==s[2],"SOURCE_BYTES")
    need(cmd(root,"git","status","--porcelain","--untracked-files=all","--","formal","lean","lean-toolchain","lakefile.toml","lake-manifest.json")=="","TRACKED_INPUTS")
    original=(CUR/SOURCE).read_bytes();txt=original.decode();need(len(txt.splitlines())==spec[3],"SOURCE_LINES");inventory(txt,spec)
    write(out/"original-source.lean",original)
    save(out/"binding.json",dict(head=head,tree=cmd(CUR,"git","rev-parse","HEAD^{tree}"),base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),candidate=x.candidate,source_blob=spec[1],source_sha256=spec[2],merge_authority=False))
    r1_full,r1_terminal,r1_axes,r1_inputs=reobserve_r1(out,original,spec)
    r2_full,r2_terminal,r2_axes,r2_inputs=reobserve_r2(out,original,spec,r1_axes,r1_inputs)
    r3_src,r3_full,r3_terminal,r3_axes,r3_inputs,r3_cert,r3_structured=r3_archive(out,original,spec,r2_axes,r2_inputs)
    prior_src,prior_axes,prior_inputs,prior_cert,old_structured=r4_archive(out,original,spec,r3_axes,r3_inputs)
    queue=[("exact-w-r4-source",prior_src)]
    want,capsule,pnames,pax=sb.parent_evidence(root,out)
    graph=sb.graph_for(root,out,want,want["local"]);save(out/"dependency-closure.json",graph)
    need(PARENT in want["local"],"PARENT_NOT_CERTIFIED")
    before=sb.restore_dependencies(root,out,want,capsule)
    need(before==prior_inputs,"R1_R2_FIXED_DEPENDENCIES")
    # The H original imports Mathlib.Tactic in addition to the certified Qi
    # closure. Bind that exact pinned import, never silently weaken imports.
    extra={}
    search=[(root/v).resolve() for v in cmd(root,"lake","env","printenv","LEAN_PATH").split(os.pathsep) if v]
    for m in spec[6]:
        if m not in want["local"] and m not in want["external"]:
            paths=[v/module_path(m) for v in search if (v/module_path(m)).is_file()]
            need(len(paths)>0,"EXTRA_IMPORT:"+m);extra[str(paths[0])]=sha(paths[0])
    save(out/"extra-imports.json",extra)
    def check_inputs():
        actual,diffs=snapshot(root,want)
        return actual,diffs,bool(actual==before and not diffs and all(sha(Path(k))==v for k,v in extra.items()))
    target=root/SOURCE;ole=root/".lake/build/lib/lean"/module_path(MOD)
    need(not target.exists() and not ole.exists(),"FRESH_CANDIDATE")
    attempts=[]; selected=None; mp=None; ds=None; raw=None
    # Only native CodeAI-admitted exact proof-body candidates are evaluated.
    while queue:
        label,raw=queue.pop(0);d=out/"attempts"/label;d.mkdir(parents=True)
        ds=inventory(raw.decode(),spec);write(d/"candidate-source.lean",raw);save(d/"inventory.json",ds);write(target,raw)
        mp=evaluate_mcp(root,ds,raw.decode(),d)
        mid,md,stable=check_inputs();save(d/"inputs-after-mcp.json",mid);save(d/"after-mcp-differences.json",md)
        stable=stable and sha(target)==digest(raw)
        attempts.append(dict(proposal_id=label,source_blob=blob(target),source_sha256=digest(raw),mcp_passed=mp["passed"],stable_inputs=stable,coverage=mp["full_coverage"]))
        preserved=all(mp["axioms"].get(n)==ax for n,ax in prior_axes.items())
        attempts[-1]["preserved_axiom_sets"]=preserved
        if mp["passed"] and stable and preserved:
            selected=label
            for f in d.iterdir():
                if f.is_file():write(out/f.name,f.read_bytes())
            break
        need(stable and not ole.exists(),"FAILED_ATTEMPT_MUTATION")
        target.unlink() # only disposable copy; original and all observations retained.
        cov=mp["full_coverage"]
        if not cov or cov.get("partial") or cov.get("timed_out") or cov.get("failed_dependencies"):break
    save(out/"repair-selection.json",dict(status="MCP_GREEN" if selected else "HOLD",selected=selected,attempts=attempts,merge_authority=False))
    if selected is None:
        save(out/"sandbox.json",dict(status="HOLD",head=head,candidate=x.candidate,stage="actual_mcp",attempts=attempts,direct=None,lake=None,independent_ci=False,merge_authority=False));return 2
    names=[d["name"] for d in ds]; need(sha(target)==digest(raw),"SELECTED_SOURCE")
    # Re-audit the fixed immediate Qi parent after the candidate MCP gate.
    parent_src=root/"formal"/module_path(PARENT,".lean")
    parent_prints=re.findall(r"(?m)^#print axioms ([A-Za-z_]\w*)\s*$",parent_src.read_text())
    need(parent_prints,"PARENT_AUDIT_NAMES")
    pf=out/"parent-audit.lean";pf.write_text("import "+PARENT+"\n"+"".join("#print axioms KUOS.Architecture.QiC60SharedEdgeV626."+n+"\n" for n in parent_prints))
    rc,log,sec=run(root,["lake","env","lean",str(pf)],out/"parent-direct.log")
    aa,ee=audit(log,"KUOS.Architecture.QiC60SharedEdgeV626.",parent_prints)
    pa=dict(passed=rc==0 and good(ee) and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,seconds=sec);save(out/"parent-audit.json",pa)
    direct=lake=None
    if pa["passed"]:
        dest=out/"candidate.olean";rc,log,sec=run(root,["lake","env","lean","-o",str(dest),str(SOURCE)],out/"direct.log")
        aa,ee=audit(log,NS,names)
        direct=dict(passed=rc==0 and good(ee) and aa==mp["axioms"] and dest.is_file() and not re.search(r"(?m)^.*(?:error|warning):",log),axioms=aa,issues=ee,exit_code=rc,seconds=sec,olean_sha256=sha(dest) if dest.is_file() else None);save(out/"direct.json",direct)
        if direct["passed"]:
            rc,log,sec=run(root,["lake","build","+"+MOD],out/"lake-build.log")
            ia=out/"import-audit.lean";ia.write_text("import "+MOD+"\n"+"".join("#print axioms "+NS+n+"\n" for n in names))
            ir,il,dt=run(root,["lake","env","lean",str(ia)],out/"lake-import.log")
            aa,ee=audit(il,NS,names);built=re.findall(r"\[\d+/\d+\] Built ([A-Za-z0-9_.]+)",log);inherited=sorted(set(built)&set(want["local"]))
            lake=dict(passed=rc==0 and ir==0 and ole.is_file() and good(ee) and aa==mp["axioms"] and not re.search(r"(?m)^.*(?:error|warning):",log+"\n"+il) and not inherited and MOD in built,axioms=aa,issues=ee,build_exit=rc,import_exit=ir,seconds=sec+dt,olean_sha256=sha(ole) if ole.is_file() else None,built_modules=built,inherited_rebuilds=inherited)
            save(out/"lake.json",lake)
            if ole.is_file():shutil.copyfile(ole,out/"import.olean")
    final,fd,stable=check_inputs();save(out/"inputs-after-direct.json",final);save(out/"after-direct-differences.json",fd)
    stable=stable and sha(target)==digest(raw)
    ok=bool(mp["passed"] and pa["passed"] and direct and direct["passed"] and lake and lake["passed"] and stable)
    independent_checks=None
    if ok:
        need(raw==prior_src and mp["axioms"]==prior_cert["mcp"]["axioms"] and mp["theorems"]==prior_cert["mcp"]["theorems"] and pa["axioms"]==prior_cert["parent_audit"]["axioms"],"H_INDEPENDENT_EXACT_SOURCE_AXES")
        checks={n:structured(read(out/n))==value for n,value in old_structured.items()}
        need(all(checks.values()) and len(checks)==14,"W_INDEPENDENT_STRUCTURED")
        independent_checks=dict(structured_mcp_comparisons=len(checks),direct_olean_equal=direct["olean_sha256"]==prior_cert["direct"]["olean_sha256"],import_olean_equal=lake["olean_sha256"]==prior_cert["lake"]["olean_sha256"],old_direct_olean=prior_cert["direct"]["olean_sha256"],old_import_olean=prior_cert["lake"]["olean_sha256"],runner=read(out/"independent-runner-binding.json"))
    receipt=dict(r4_reobserved=True,r4_run=R4_RUN,r4_artifact=R4_ART,r3_reobserved=True,r3_run=R3_RUN,r3_artifact=R3_ART[x.candidate][0],independent_checks=independent_checks,r2_failure_reobserved=True,r2_run=R2_RUN,r2_artifact=R2_ART[x.candidate][0],r1_failure_reobserved=True,r1_run=OLD_RUN,r1_artifact=OLD_ART[x.candidate][0],preserved_r1_axiom_sets=len(r1_axes),preserved_r2_axiom_sets=len(r2_axes),preserved_r3_axiom_sets=len(prior_axes),status="QI_V655_W_R4_INDEPENDENT_LEAN_GREEN" if ok else "HOLD",head=head,base=BASE,base_tree=TREE,run=int(os.environ["GITHUB_RUN_ID"]),candidate=x.candidate,source_blob=blob(target),source_sha256=digest(raw),selected=selected,source_lines=len(raw.decode().splitlines()),declarations=len(names),theorems=spec[5],mcp=mp,parent_audit=pa,direct=direct,lake=lake,input_stable=stable,independent_ci=bool(ok and independent_checks),merge_authority=False,hyperdescent="NOT_CLAIMED")
    save(out/"sandbox.json",receipt)
    if ok:save(out/"independent.json",receipt)
    print(json.dumps(receipt,sort_keys=True),flush=True);return 0 if ok else 2
if __name__=="__main__":sys.exit(main())
