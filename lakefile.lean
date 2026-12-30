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
    `UnifiedClosure,
    `DimensionIntegrated,
    `FiniteObservableEquivalence,
    `FinitePushforward,
    `WeightedObservableTransport,
    `GeneralTimeReversal,
    `PhysicalFourEvent,
    `PhysicalExpectation,
    `PhysicalEventExpectation,
    `Chronos.Analytic.LogPrimitive,
    `Chronos.Analytic.LogDefiniteIntegral,
    `Chronos.Analytic.FiniteRemainder,
    `Chronos.Analytic.BaselClosure,
    `Chronos.Analytic.GeneralMomentIntegrability,
    `Chronos.Analytic.GeneralMomentDecomposition,
    `Chronos.Analytic.GeneralMomentExact,
    `Chronos.Analytic.DiagonalMomentAlgebra,
    `Chronos.Analytic.OffDiagonalFractions,
    `Chronos.Analytic.MonomialTelescoping,
    `Chronos.Analytic.HarmonicTailLimit,
    `Chronos.Analytic.OffDiagonalSeries,
    `Chronos.Analytic.DiagonalSeries,
    `Chronos.Analytic.UnitPowerIntegral,
    `Chronos.Analytic.ProductMonomialIntegral,
    `Chronos.Analytic.PointwiseKernelSeries,
    `Chronos.Analytic.KernelDomain,
    `Chronos.Analytic.OpenSquareAE,
    `Chronos.Analytic.SquarePowerIntegrable,
    `Chronos.Analytic.KernelSeriesAE,
    `Chronos.Analytic.MonomialLIntegral,
    `Chronos.Analytic.KernelTonelli,
    `Chronos.Analytic.KernelIntegrability,
    `Chronos.Analytic.KernelExactIntegral,
    `Chronos.Analytic.RationalKernelArithmetic,
    `Chronos.Analytic.RationalKernelIntegrability,
    `Chronos.Analytic.RationalKernelExact,
    `Chronos.Analytic.ProbabilityAssemblyAlgebra,
    `Chronos.Analytic.PhysicalKernelIdentity,
    `Chronos.Analytic.PhysicalSubstitutionDomain,
    `Chronos.Analytic.PhysicalPolynomialFTC,
    `Chronos.Analytic.PhysicalSubstitutionDerivatives,
    `Chronos.Analytic.PhysicalWeightedTransformation,
    `Chronos.Analytic.PhysicalMeasureSubstitution,
    `SingleEventMeasure,
    `CoordinateBridge,
    `ProductTransport,
    `RelationTransport,
    `ObservableTransport,
    `EncodingClosure,
    `UnifiedExactPhysical,
    `FiniteFourEventEncoding,
    `FinalExactClosure]

/-- Explicit finite-cycle production scope; not a general graph library. -/
@[default_target]
lean_lib ChronosUrf where
  srcDir := "lean"
  roots := #[`Oblivion.URFChronosHolonomyDecoder, `Oblivion.CycleGraphWindowBridge,
    `Oblivion.LocalityHolonomySeparation, `Oblivion.CycleArcBallWindowBridge,
    `Oblivion.CycleGraphReachabilityBridge, `Oblivion.CycleWalkReachabilityBridge]

/-- Historical incomplete library; explicitly build to diagnose outstanding defects. -/
lean_lib ChronosUrfLegacy where
  srcDir := "lean"
  roots := #[`Chronos.XorReduce, `Chronos.EP2Bundle, `Oblivion]

-- Verified continuum prefix-statistic separation.
@[default_target]
lean_lib ChronosPrefixSeparation where
  srcDir := "lean"
  roots := #[
    `PrefixSeparation,
    `PrefixPolynomial,
    `PrefixIntegrated,
    `PrefixBounded,
    `PrefixPhysical,
    `PrefixDensity,
    `PrefixAffine,
    `PrefixPhysicalDensity,
    `PrefixResponse,
    `PrefixNoncancellation,
    `PrefixReversal,
    `PrefixOddNormalization,
    `PrefixInfluenceSquare,
    `PrefixMarginal,
    `PrefixResponseBridge,
    `PrefixStrictPositivity,
    `PrefixAnchorCertificate,
    `PrefixAnchorRealization,
    `PrefixGeometricRegions,
    `PrefixSpacelikeRegions,
    `PrefixMeasureExhaustion,
    `PrefixDirectAnchor,
    `PrefixGeometricClosure,
    `PrefixUnconditionalSeparation,
    `PrefixFinalComparability
  ]

-- Verified global physical dimension identification.
@[default_target]
lean_lib ChronosDimensionIdentification where
  srcDir := "lean"
  roots := #[
    `DimensionAggregateMoments,
    `DimensionContraction,
    `DimensionIdentification,
    `DimensionMarginals,
    `DimensionMotifExpectations,
    `DimensionPhysicalOne,
    `DimensionPhysicalReversal,
    `DimensionPhysicalTail,
    `DimensionStarAggregate,
    `DimensionStarBound,
    `DimensionStarExpectations,
    `DimensionStarIntegrals,
    `DimensionStability,
    `DimensionAbsoluteRecovery,
    `DimensionScoreBounds,
    `DimensionRareEvent
  ]
