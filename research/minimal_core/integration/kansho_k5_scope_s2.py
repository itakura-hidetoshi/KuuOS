from pathlib import Path
import hashlib,json,re
base=Path('certified/formal')
def sha(s):return hashlib.sha256(s.encode()).hexdigest()
def uncomment(s):
    last=''
    while last!=s:
        last=s
        s=re.sub(r'/-((?!/-|-/)[\s\S])*?-/',' ',s)
    return re.sub(r'--[^\n]*','',s)
def closure(root):
    seen={};external=set();gray=[];imports=0;pending=[root]
    while pending:
        n=pending.pop()
        if n in seen:continue
        path=base/(n.replace('.','/')+'.lean')
        if not path.is_file():
            assert not n.startswith(('Kuu.','KUOS.')),n
            external.add(n);continue
        s=path.read_text()
        seen[n]=sha(s)
        t=uncomment(s)
        if 'GrayGrade' in t:gray.append(n)
        for m in re.findall(r'(?m)^\s*(?:(?:public|private|meta|all)\s+)*import\s+([^\n]+)',t):
            for q in m.strip().split():
                if q not in ('all','meta','public','private'):
                    pending.append(q);imports+=1
    return dict(root=root,modules=len(seen),links=imports,external=sorted(external),gray=gray,digest=sha(json.dumps(seen,sort_keys=True)))
for root in ('KUOS.Architecture.DependentOriginationEtaV126','Kuu.F112.PolygonNativeF55P94DK5PentagonatorThirteenCellNecessity'):
    row=closure(root)
    print('K5scope',json.dumps(row,sort_keys=True))
    if root.startswith('Kuu.'):assert not row['gray']
    else:assert sorted(row['gray'])==sorted(["KUOS.DependentOriginationC60NativeQuotientHorizontalTensorV5_234","KUOS.DependentOriginationGrayC60GrayThreeCategoryCoherenceV5_197","KUOS.DependentOriginationGrayC60GradedGrayThreeCategoryV5_197","KUOS.DependentOriginationGrayC60WangBiGlobalGrayDescentV5_174","KUOS.DependentOriginationGrayC60CyclicGlobalPastingV5_156","KUOS.DependentOriginationGrayNativeSymmetricPhaseV5_156","KUOS.DependentOriginationGrayNativeBraidedCategoryV5_156","KUOS.DependentOriginationGrayKernelHexagonSixCellPastingV5_157","KUOS.DependentOriginationGrayC60WangBiGaugeCollarSixQiCoherenceV5_173","KUOS.DependentOriginationGrayC60MixedBoundaryThreeHomV5_195","KUOS.DependentOriginationGrayC60CalibratedFaceF55BridgeV5_194","KUOS.DependentOriginationGrayC60OriginalF55ThreeHomV5_192","KUOS.DependentOriginationGrayC60ThreeHomCategoriesV5_192","KUOS.DependentOriginationGrayC60F55SourcePhaseLockedAtlasV5_175","KUOS.DependentOriginationGrayC60PresentedInterchangerV5_191","KUOS.DependentOriginationGrayC60WangBiNativeGrayTwoCellsV5_171","KUOS.DependentOriginationGrayC60NativePathFunctorV5_189","KUOS.DependentOriginationGrayC60BraidedThreeSectorV5_188","KUOS.DependentOriginationGrayC60WangBiCoherentHigherAtlasV5_171","KUOS.DependentOriginationGrayC60F55ParityMonoidalProjectionV5_179","KUOS.DependentOriginationGrayC60PhysicalFlagF55BridgeV5_194","KUOS.DependentOriginationGrayC60OriginalFaceDecoratedThreeHomV5_198","KUOS.DependentOriginationGrayC60GrayThreeCategoryCompositionFunctorsV5_197","KUOS.DependentOriginationC60NativeChargeQuotientEquivalenceV5_233","KUOS.DependentOriginationC60NativeExchangeCongruenceQuotientV5_231","KUOS.DependentOriginationC60StrictChargeHorizontalInterchangeV5_230","KUOS.DependentOriginationC60NativeGrayVertexFaceCollarV5_226","KUOS.DependentOriginationC60InterchangerStrictChargeQuotientV5_229","KUOS.DependentOriginationC60ExplicitChargeQuotientSectionV5_244","KUOS.DependentOriginationC60ObstructionFourGradeReductionV5_243"])
    assert all(n.startswith(('Mathlib','Init','Lean','Std','Batteries','Aesop','Qq')) for n in row['external'])
