import Lake
open Lake DSL

package chronos_urf_rr where

require urf_core from git
  "https://github.com/inaciovasquez2020/urf-core.git" @ "main"

require mathlib from git
  "https://github.com/leanprover-community/mathlib4" @ "69cbc416b3f58ba11e331db067644d0508e78341"

@[default_target]
lean_lib Chronos where
  srcDir := "lean"
  roots := #[`Chronos,
    `AngularDensityAssembly,
    `AngularMeasure,
    `AxialDiskSlicing,
    `AxialVolumeExact,
    `CommonFutureVolume,
    `EncodingCompleteness,
    `EncodingDigits,
    `ExplicitSpacelikeIntegral,
    `FiniteProbabilityIdentity,
    `FourEventCount,
    `FourEventEncoding,
    `InvariantVolume,
    `JointRapidityMeasure,
    `LensTransport,
    `LorentzBase,
    `MinkowskiMotif,
    `NullRapidityMeasure,
    `ObjectiveStatistics,
    `PhysicalAffineAngularAssembly,
    `PhysicalAnchoredMotifs,
    `PhysicalAngularIntegral,
    `PhysicalAngularRapidity,
    `PhysicalAngularTransport,
    `PhysicalBipartiteExact,
    `PhysicalBipartiteMoment,
    `PhysicalComparableAssembly,
    `PhysicalComparableExact,
    `PhysicalComparableSplit,
    `PhysicalDomainClosure,
    `PhysicalElementaryMoments,
    `PhysicalElementaryMotifs,
    `PhysicalExchangeSymmetry,
    `PhysicalExchangeability,
    `PhysicalFinalAngularDomain,
    `PhysicalFinalMotifs,
    `PhysicalFinalProbability,
    `PhysicalFinalScalar,
    `PhysicalHomogeneity,
    `PhysicalIntegralTransport,
    `PhysicalInverseRapidity,
    `PhysicalJointAssembly,
    `PhysicalLensMass,
    `PhysicalMixedMoments,
    `PhysicalMomentsBase,
    `PhysicalMotifDecomposition,
    `PhysicalMotifMeasure,
    `PhysicalNAngularExact,
    `PhysicalNDomainAssembly,
    `PhysicalNExact,
    `PhysicalNJointTransport,
    `PhysicalNMotif,
    `PhysicalNPartialDomain,
    `PhysicalNestedMoments,
    `PhysicalNestedMotifExact,
    `PhysicalNormalization,
    `PhysicalNormalizedNullMoment,
    `PhysicalNullBoundary,
    `PhysicalOrderedDomain,
    `PhysicalPastMomentClosure,
    `PhysicalPositiveTransport,
    `PhysicalProbabilityAssembly,
    `PhysicalRadialAssembly,
    `PhysicalRadialScaleClosure,
    `PhysicalRapidityKernel,
    `PhysicalRapidityMeasure,
    `PhysicalReducedMass,
    `PhysicalSubdiamondTransport,
    `PhysicalSymmetryScale,
    `PhysicalTonelliSeparation,
    `PhysicalTriangularAssembly,
    `PhysicalTriangularExact,
    `PhysicalVolumeClosure,
    `PhysicalWeightedIntegral,
    `PosetBlocks,
    `ProbabilityExpectation,
    `RelationEncoding,
    `RelativeRapidityMeasure,
    `SpacelikeFrame,
    `SpacelikeMomentReduction,
    `UnifiedClosure]

@[default_target]
lean_lib ChronosUrf where
  srcDir := "lean"
  roots := #[`Chronos.XorReduce, `Chronos.EP2Bundle, `Oblivion]
