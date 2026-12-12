from pathlib import Path
import gzip, hashlib, json, re, zipfile

ROOT = Path('/workspace/scratch/3c92ca9d2561')
OUT = ROOT / 'v677_r2/scope_review'
HEAD = '0f1bc92f4460aec84d1265eb9a298633069d36a9'
TREE = 'd1f9303f564da69af3b3d9681952a47230fe4779'
sha = lambda b: hashlib.sha256(b).hexdigest()
canon = lambda d: json.dumps(d, ensure_ascii=False, sort_keys=True, separators=(',', ':')).encode()
def blob(b):
    return hashlib.sha1(b'blob ' + str(len(b)).encode() + b'\0' + b).hexdigest()
sources = json.loads((OUT/'mcp-sources.json').read_text())
by_path = {s['path']: s for s in sources}
for s in sources:
    b=s['text'].encode()
    assert blob(b)==s['blob'], s['path']
    s['sha256']=sha(b)

archive=ROOT/'v676_audit/codeai_index/v676-codeai-library-16614889137.zip'
assert sha(archive.read_bytes())=='fed44c843eb891864d2d0bd5380775ecee81bf4682dbb09674561242e25873ee'
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    crc_count=len(z.infolist())
    catalog=json.loads(gzip.decompress(z.read('catalog.json.gz')))
assert catalog['source_head_as_observed_by_caller']==HEAD
assert catalog['source_tree']==TREE
assert catalog['catalog_digest']=='ccf771dbb1d186ac9a6092583acf3c89db3bfafa25711f588516b7842906da30'
files={f['path']:f for f in catalog['files']}
for s in sources:
    if s['path'] in files:
        assert s['blob']==files[s['path']]['blob'],s['path']

queries={
 'observer_weight_quotient':[['observer','weight'],['quotient','descent','descend','replaceable','strictkuu']],
 'contextual_separation':[['separat','distinct','obstruction','noncollapse'],['context','whisker','transport','higher']],
 'product_composition':[['bifunctor','interchange'],['functor','comp','middlefour']],
}
searches={}
all_hits={}
for name,groups in queries.items():
    hits=[]
    for f in catalog['files']:
        for r in f['declarations']:
            hay=(f['path']+' '+r['signature_preview']).lower()
            if all(any(t in hay for t in g) for g in groups):
                hits.append(r)
                all_hits[r['id']]=r
    searches[name]={'term_groups_all_of_any':groups,'hits':hits,'total_hits':len(hits),'omitted_hits':0}
lexical_payload={'schema':'qi_v677_retrospective_subject_lexical_comparisons_v1','source_head':HEAD,'source_tree':TREE,'catalog_digest':catalog['catalog_digest'],'search_fields':['path','signature_preview'],'searches':searches,'semantic_search_complete':False,'proof_authority':False,'novelty_certified':False}
raw=canon(lexical_payload)
(OUT/'lexical-hits.json.gz').write_bytes(gzip.compress(raw,mtime=0))

def source_sig(path,name):
    text=by_path[path]['text']
    m=re.search(r'^(?:noncomputable )?(?:def|theorem|abbrev|structure|lemma) '+re.escape(name)+r'\b',text,re.M)
    assert m,(path,name)
    tail=text[m.start():]
    next_decl=re.search(r'\n(?:/--|theorem |def |abbrev |structure |lemma |#print)',tail)
    block=tail[:next_decl.start()] if next_decl else tail
    return {'name':name,'line':text[:m.start()].count('\n')+1,'signature':block.split(':=',1)[0].rstrip()}

P676='formal/KUOS/Architecture/QiC60StrictKuuHigherBifunctorObstructionV6_76.lean'
P675='formal/KUOS/Architecture/QiC60StrictKuuHigherWhiskeringCompositionDescentV6_75.lean'
P674='formal/KUOS/Architecture/QiC60StrictKuuHigherReplacementDescentV6_74.lean'
selected={
 P676:['selectedV676Induction','selectedV676Bifunctor','selectedV676Interchange','selectedV676Weight','selectedV676RawInvariant','selectedV676PreInvariant','selectedV676PostInvariant','selectedV676LeftInvariant','selectedV676RightInvariant','selectedV676Observer','selectedV676ObserverStep','selectedV676WeightSound','selectedV676RetainsLoop','selectedV676InterchangeStillDistinct'],
 P675:['selectedV675Relations','selectedV675Pre','selectedV675Post','selectedV675Left','selectedV675Right','selectedV675PreStep','selectedV675PostStep','selectedV675LeftStep','selectedV675RightStep'],
 P674:['selectedV674Weight','selectedV674WeightObserver','selectedV674Weight_sound','selectedV674InterchangeStillDistinct'],
 'formal/Kuu/Presentation.lean':['project_exact','replacement_context','replacement_comp','Respects','descend','observer_existsUnique','identity_projection_reflects'],
 'formal/Kuu/F112/PolygonNativeC60FiniteStrictKuu.lean':['nativeC60AZStrictObserver_iff','nativeC60AZStrictObserver_unique','NativeC60AZWeightsRespect','nativeC60AZRawHolonomy_respects_iff','nativeC60AZStrictHolonomy','nativeC60AZStrictHolonomy_iff','nativeC60AZHigherHolonomy_iff'],
 'formal/Kuu/F112/PolygonNativeC60AQFullPentagonPhysicalNativeGK5BFDoubleInversionWeightObstruction.lean':['nativeGK5BFNorthSameFiber_quotient_gate_not_sufficient'],
 'formal/KUOS/Architecture/QiWuxingGK5CHP77ContextActionLengthObstructionV5_26.lean':['contextTraceLength','contextClosed_preservesTraceLength','contextClosedTraceLength','contextLeftAction_traceLength','contextRightAction_traceLength','contextLeftReflexive_notIdentity','contextLeftAction_noUniversalUnit'],
 'formal/KUOS/Architecture/QiWuxingGK5CHP77EqualTraceNineteenNonfaithfulnessV5_42.lean':['selectedMixedLeftStrictPrepend_trace','selectedMixedLeftStrictPrepend_classDistinct','selectedMixedLengthDescend_eq_iff_traceLength','selectedMixedLengthDescend_notInjective'],
 'formal/Kuu/F112/PolygonNativeUniversalDescentCalibration.lean':['nativeInjectiveValue_descends_iff_observerInjective','nativeF41Split_noDescent_forAnyHistoricalObserver'],
 'formal/Kuu/F112/PolygonNativeC60ContextualPeifferMiddleFour.lean':['nativeC60BIStrictInterchange_iff_context','nativeC60BIContextFailure_no_interchange'],
 'formal/Kuu/F112/PolygonNativeF55P94DK5GaugeHolonomyUniversalDescent.lean':['nativeK5ARGaugeHistory','nativeK5ARGaugeHistory_whiskerLeft','nativeK5ARGaugeHistory_whiskerRight','nativeK5ARCombinedObserver','nativeK5ARCombinedObserver_mk'],
}
selected_sigs=[{'path':p,'blob':by_path[p]['blob'],'sha256':by_path[p]['sha256'],'declarations':[source_sig(p,n) for n in names]} for p,names in selected.items()]
(OUT/'reviewed-signatures.json').write_text(json.dumps(selected_sigs,ensure_ascii=False,indent=2)+'\n')
reviewed_keys={(p,n) for p,ns in selected.items() for n in ns}
unreviewed=[{'id':i,'path':r['path'],'name':r['name_lexical']} for i,r in sorted(all_hits.items()) if (r['path'],r['name_lexical']) not in reviewed_keys]
(OUT/'unreviewed-lexical-hits.json.gz').write_bytes(gzip.compress(canon(unreviewed),mtime=0))

candidate=ROOT/'v677_r2/proof_agent/QiC60StrictKuuContextualObstructionTransportV6_77.lean'
r1=ROOT/'v677_r2/proof_agent/r1.lean'
assert sha(candidate.read_bytes())=='9149553405491f7ace2d1870dd9f001e447eedd01fb32181de54f9aec5edd9d0'
get_headers=lambda s:re.findall(r'^(?:def|theorem) (selectedV677\w+)([\s\S]*?)(?::= by|:=)',s,re.M)
assert get_headers(candidate.read_text())==get_headers(r1.read_text())
assert len(get_headers(candidate.read_text()))==12

comparisons=[
 ('selectedV677Weight','NECESSARY_TYPED_BRIDGE',['selectedV676Observer'],'Unwrap the already descended SingleObj (Multiplicative Nat) opposite-valued map into Nat on arbitrary quotient arrows; no new relation or observer kernel.'),
 ('selectedV677WeightId','REUSE_EXISTING',['selectedV676Observer','Functor.map_id'],'Existing functor identity law transported through the Nat wrapper.'),
 ('selectedV677WeightComp','REUSE_EXISTING',['selectedV676Observer','Functor.map_comp'],'Existing functor composition law transported through the Nat wrapper.'),
 ('selectedV677WeightStep','REUSE_EXISTING',['selectedV676ObserverStep'],'Existing generator computation transported through the Nat wrapper.'),
 ('selectedV677Transport','NECESSARY_TYPED_BRIDGE',['selectedV676Induction'],'Specialize the existing quotient-arrow induction principle to preservation of this observer. Generator compatibility is an explicit hypothesis.'),
 ('selectedV677PreWeight','NECESSARY_TYPED_BRIDGE',['selectedV675PreStep','selectedV676PreInvariant','selectedV676Induction'],'Lift the established raw pre-context invariant to all morphisms of the existing quotient functor.'),
 ('selectedV677PostWeight','NECESSARY_TYPED_BRIDGE',['selectedV675PostStep','selectedV676PostInvariant','selectedV676Induction'],'Lift the established raw post-context invariant to all morphisms of the existing quotient functor.'),
 ('selectedV677LeftWeight','NECESSARY_TYPED_BRIDGE',['selectedV675LeftStep','selectedV676LeftInvariant','selectedV676Induction'],'Lift established left-context raw weight invariance using the existing quotient-arrow induction.'),
 ('selectedV677RightWeight','NECESSARY_TYPED_BRIDGE',['selectedV675RightStep','selectedV676RightInvariant','selectedV676Induction'],'Lift established right-context raw weight invariance using the existing quotient-arrow induction.'),
 ('selectedV677BifunctorWeight','NECESSARY_TYPED_BRIDGE',['selectedV676Bifunctor','selectedV677WeightComp','selectedV677LeftWeight','selectedV677RightWeight'],'Additivity for the already existing bifunctor map; does not construct another bifunctor or add interchange equations.'),
 ('selectedV677ContextSeparated','REUSE_EXISTING',['congrArg','Eq.trans'],'Elementary equality transport under an explicitly weight-preserving functor and an explicit unequal-weight hypothesis. Does not claim general faithfulness.'),
 ('selectedV677BifunctorSeparated','NECESSARY_TYPED_BRIDGE',['selectedV677BifunctorWeight','congrArg'],'Specialization of observational separation to unequal sums of the existing weights; equal sums give no equality or inequality conclusion.'),
]

packets={v:json.loads(by_path[f'memoryos/research_prior_proof_kernel_observation_{v}.json']['text']) for v in ['v0_4','v0_5']}
packet_rows=[r for p in packets.values() for r in p['observations']]
matched_packet_rows=[r['name'] for r in packet_rows if (r['path'],r['name'].rsplit('.',1)[-1]) in {(h['path'],h['name_lexical']) for h in all_hits.values()}]
assert len(packet_rows)==13
family_counts={
 'KUOS/Architecture':sum(r['path'].startswith('formal/KUOS/Architecture/') for r in all_hits.values()),
 'Kuu/F112':sum(r['path'].startswith('formal/Kuu/F112/') for r in all_hits.values()),
 'GK5_path':sum('GK5' in r['path'] for r in all_hits.values()),
}
original=by_path['scripts/qi_v677_r1_sandbox.py']['text']
assert 'synth.build_codeai_autonomous_structured_edit_synthesis(' in original
assert not any(x in original for x in ['build_kernel_memory_research_synthesis','build_library_research_synthesis','build_research_structured_edit_synthesis'])

review={
 'schema':'qi_v677_r2_retrospective_exact_source_scope_review_v1',
 'status':'EXISTING_STATEMENT_REPAIR_AND_NECESSARY_TYPED_BRIDGE_REVIEW_ONLY',
 'repository':'itakura-hidetoshi/KuuOS','source_head':HEAD,'source_tree':TREE,
 'review_observed_at_utc':'2026-12-12T16:12:09Z',
 'timing':'Performed after R1 candidate generation/failure and after R2 Sandbox 48995602163 was started. It is not a pre-generation admission receipt.',
 'novelty_certified':False,'proof_authority':False,'merge_authority':False,
 'candidate':{'r1_head':'e74f28407ccc29e15291129056918694af1bf17e','r1_sha256':sha(r1.read_bytes()),'r2_sha256':sha(candidate.read_bytes()),'r2_blob':blob(candidate.read_bytes()),'declaration_count':12,'theorem_count':11,'all_statement_headers_unchanged':True},
 'catalog':{'artifact_id':16614889137,'zip_sha256':sha(archive.read_bytes()),'crc_entries':crc_count,'catalog_digest':catalog['catalog_digest'],'source_tree':catalog['source_tree'],'source_subtrees':catalog['source_subtrees'],'files':catalog['lean_source_file_count'],'declaration_previews':catalog['named_declaration_preview_count'],'reported_parse_gaps':catalog['parse_gap_count'],'semantic_search_complete':False},
 'subject_search':{'mode':'All 2893 catalog files scanned by concept groups; no path-family exclusion. Literal substring AND-of-OR groups on path/signature previews; not the repository research-gate runtime.','query_counts':{n:r['total_hits'] for n,r in searches.items()},'unique_hit_count':len(all_hits),'family_counts_overlap':family_counts,'full_hits_file':'lexical-hits.json.gz','full_hits_uncompressed_sha256':sha(raw),'reviewed_actual_source_files':len(selected),'reviewed_declarations':len(reviewed_keys),'unreviewed_hits':len(unreviewed),'unreviewed_status':'HOLD_NO_DATA_FOR_NOVELTY_OR_GLOBAL_EQUIVALENCE','unreviewed_file':'unreviewed-lexical-hits.json.gz'},
 'comparison':[dict(declaration=n,classification=c,uses=uses,scope=scope) for n,c,uses,scope in comparisons],
 'prior_scope_distinctions':[
  'v6.74 counts non-sequential constructors as atoms in its earlier quotient. v6.76 separately proves compatibility of its additive vcomp/pre/post weight with the larger v6.75 context-closed relation. These weight functions and quotient spaces are not identified.',
  'Kuu.Presentation already gives observer existence/uniqueness only under Respects. No observer equality is used to enlarge declared replacement.',
  'FiniteStrictKuu already proves holonomy descent under explicit weight compatibility, with a group-valued receiver and declared inverse relations. v6.77 uses the different existing NativeV621/v6.75 relation and Nat monoid observer, so the old group-inverse hypotheses cannot be silently imported.',
  'v5.26 context actions increase a descended trace length by one and need not satisfy a unit law. They are different carriers and relations; v6.77 cannot claim arbitrary contexts preserve any observer.',
  'v5.42 constructs distinct quotient classes with the same complete trace and a noninjective length boundary. It directly cautions against interpreting equal v6.77 weights as equal arrows.',
  'GK5BF count/signed criteria hold for both compared classes while seam existence differs. Observer-qualified conditions do not certify arbitrary replacement or existence.',
  'ContextualPeifferMiddleFour requires specified congruence/equivariance and an all-context replacement condition for strict interchange. v6.77 inherits the already proved v6.76 bifunctor; it does not prove arbitrary higher interchange.',
  'GaugeHolonomyUniversalDescent already descends corrected history observations and computes whiskering on every quotient class. Its 13/14/15-cell group-valued carriers are distinct from the NativeV621 five-cell arrow category; no cross-carrier equality is inferred.',
  'UniversalDescentCalibration requires observer injectivity to descend an injective value, and records historical-observer no-descent. No such injectivity is established by v6.77.'
 ],
 'kernel_memory':{'packets':{v:{'blob':by_path[f'memoryos/research_prior_proof_kernel_observation_{v}.json']['blob'],'canonical_json_digest':sha(canon(p)),'source_head':p['source_head'],'source_tree':p['source_tree'],'source_subtrees':p['source_subtrees'],'observations':len(p['observations'])} for v,p in packets.items()},'total_observations':13,'matched_names_in_broad_search':matched_packet_rows,'current_formal_scope_matches_packets':False,'status':'HOLD_REOBSERVE_KERNEL_FOR_HISTORICAL_PACKET_REUSE','v677_kernel_observation_from_packets':False,'runtime_gate_executed_by_this_review':False},
 'provenance_gap':{'r1_script_blob':by_path['scripts/qi_v677_r1_sandbox.py']['blob'],'observed_entry':'synth.build_codeai_autonomous_structured_edit_synthesis','producer':'bounded authored strategy; not a live external model','combined_research_gate_called_in_r1_script':False,'pre_generation_gate_receipt_verified':False,'retrospective_review_repairs_chronology':False,'assessment':'R1 generic provider path did not execute the mandatory combined research admission entry. This post-generation review records that gap; it cannot be relabeled as satisfying a pre-generation gate. R2 is confined to unchanged failed statements and proof repair. Future new mathematical generation must use the required source-reviewed gates.'},
 'history':{'canonical_research_tree':'20a5ffce9df5079cd5ae844b19be911448657368','canonical_research_tree_entries':208,'canonical_research_listing_truncated':False,'canonical_research_qi_history_found':False,'records_read':['memoryos/research_prior_proof_kernel_observation_v0_4.json','memoryos/research_prior_proof_kernel_observation_v0_5.json','memoryos/research_prior_proof_subject_index_v0_2.json','v677 R1 archived codeai/synthesis-input.json','research/qi/v676-r6-integration-evidence/canonical-publication-receipt.json at 8fa712df69f25664a637e6e6f08e0add578603f4'],'additional_external_workbench_history':'NO_DATA_NOT_RETRIEVED'},
 'remaining_limits':['No actual Lean execution in this review. R2 live Sandbox and any later independent certification are separate.','Unreviewed lexical hits remain explicit, so no repository-wide semantic uniqueness or novelty claim.','Source comparisons are exact at the fixed head only; any main/source-scope drift requires reobservation.','The v0.5 packets are historical selected observations, not a complete dependency closure or substitute for v6.76/v6.77 certification.','No geometric six-cell existence, unlimited higher interchange, general faithfulness, or equality-from-weight-equality is established.'],
 'mcp_source_bindings':[{k:s[k] for k in ['path','ref','blob','sha256']} for s in sources],
 'reviewed_signatures_file':'reviewed-signatures.json',
}
(OUT/'scope-review.json').write_text(json.dumps(review,ensure_ascii=False,indent=2)+'\n')
print(json.dumps({'status':review['status'],'queries':review['subject_search']['query_counts'],'unique_hits':len(all_hits),'unreviewed_hits':len(unreviewed),'actual_source_files':len(selected),'actual_declarations':len(reviewed_keys),'packet_matches':matched_packet_rows,'review_sha256':sha((OUT/'scope-review.json').read_bytes())},indent=2))
