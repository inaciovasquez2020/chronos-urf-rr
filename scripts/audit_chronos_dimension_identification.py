"""Source integrity and kernel axiom audit for dimension identification."""
import collections
import hashlib
import pathlib
import re
import subprocess
import sys
import tempfile

SOURCES = {'DimensionAggregateMoments.lean': '04874a89af7f6c39bbbe1b35d1cd1d3e81a62b199decce4998509dee07390faf', 'DimensionContraction.lean': 'b3cce6f0f7518c28c5a2ad9f5f894c63ac0d6920a83242aa3f4a13a0fce65fa2', 'DimensionIdentification.lean': 'e71146c7d1604d75141560fef380cc9bcc954bbdb009ab47f1d973ac7030a7ea', 'DimensionMarginals.lean': '0575d7dd90ec7b68fa442d11c513ae2c9310c02c53b668b255a027b9b072bb05', 'DimensionMotifExpectations.lean': 'f36ed1c50e26e723515754819ba4039ac0abfc425ece65ed635ba036097a74c1', 'DimensionPhysicalOne.lean': '51ff907a86665c9e60f8d9fa663bcedfb4715f23e938b54afddc9be3e4f2ceed', 'DimensionPhysicalReversal.lean': 'd8c6ead6be69342badda25e58a412cc14eae9b85a01a6af889e794d7c5deb120', 'DimensionPhysicalTail.lean': '2959bd754f66f70ac4d7e5d8bce97a1e2fdf3044e03825776200571a715b2ace', 'DimensionStarAggregate.lean': '27767586e4c098a162bc8b9957a0eef9e0a584909f3f5aaa41aa7eab85e6fcb0', 'DimensionStarBound.lean': 'aba29233c58ab4eeba0949a3ee1ca3b66bd83e843d5a53d578ab8948f1b84d0a', 'DimensionStarExpectations.lean': 'f85814ab93fb752881d63139af91c695343ff4d34222bf6c33c1a95d80e2fd4f', 'DimensionStarIntegrals.lean': '6821a7b1a1ad773da3b798fcc6e9e33ee7103dbcd7e6087e4db9f0f44f40a737', 'DimensionStability.lean': '138cff61a8e817b6cc837d1f4ba8f0626527ba3d11b723451ef324ed8ed4f233', 'DimensionAbsoluteRecovery.lean': '94abbdbdb1cfb7ab3b1027cb7f6d00467e1f0d56ca85f13cc31ffba1a954ee2c', 'DimensionScoreBounds.lean': 'f91423c735d8d655e2b50057151c4b0c2798aaab218cf01bfa88cb0fafa83576', 'DimensionRareEvent.lean': '7a13cb7017aecd0c5b3386265d008cf59dd20493932facdeadaa3165f10c15c2', 'DimensionTenMotifs.lean': '8b40f63ccd0f22a50cd1733dfc41f44a803843faff0c1c3d839dce646959fd51', 'DimensionSampleComplexity.lean': 'b7426ed7ab3fb084ba6115372700ef0c37c37f9ee766bbef3628e28165a8fa7d', 'DimensionExponential.lean': '82a2fdff92b11a903c008fa65689c6ae74e973a95da414c9bf2b8005839252b5', 'DimensionDecoder.lean': '83c11e27b1db2f78d45424808d63623022469b290d05243e9c7ffbceef187d13', 'DimensionSampleLowerBound.lean': '06c1157800c992a702aefd47fb3f8ee5541bca868cb079e2791445672e277134'}

NAMES = ['Chronos.DimensionAggregateMoments.count_checked_block', 'Chronos.DimensionAggregateMoments.count_exact', 'Chronos.DimensionAggregateMoments.disjoint_identity', 'Chronos.DimensionAggregateMoments.disjoint_score', 'Chronos.DimensionAggregateMoments.fork_identity', 'Chronos.DimensionAggregateMoments.forks_score', 'Chronos.DimensionAggregateMoments.relCount_score', 'Chronos.DimensionAggregateMoments.relation_identity', 'Chronos.DimensionAggregateMoments.unit_score', 'Chronos.DimensionContraction.contraction_four_fifths', 'Chronos.DimensionContraction.exact_four_value_upper', 'Chronos.DimensionContraction.physical_four_probability_upper', 'Chronos.DimensionContraction.physical_geometry_contraction', 'Chronos.DimensionIdentification.physical_contraction_all', 'Chronos.DimensionIdentification.physical_dimension_identification', 'Chronos.DimensionIdentification.physical_positive_all', 'Chronos.DimensionIdentification.physical_strictAnti_shifted', 'Chronos.DimensionIdentification.physical_strict_step_all', 'Chronos.DimensionIdentification.physical_two_contraction', 'Chronos.DimensionIdentification.physical_two_lower', 'Chronos.DimensionMarginals.pair_marginal', 'Chronos.DimensionMarginals.paired_quadruple_marginal', 'Chronos.DimensionMarginals.preserving_lintegral', 'Chronos.DimensionMarginals.quadruple_marginal', 'Chronos.DimensionMarginals.triple_marginal', 'Chronos.DimensionMotifExpectations.disjoint_expectation', 'Chronos.DimensionMotifExpectations.edge_expectation', 'Chronos.DimensionMotifExpectations.edge_mark', 'Chronos.DimensionMotifExpectations.infork_expectation', 'Chronos.DimensionMotifExpectations.mark_and', 'Chronos.DimensionMotifExpectations.mark_marginal', 'Chronos.DimensionMotifExpectations.mark_transport', 'Chronos.DimensionMotifExpectations.outfork_expectation', 'Chronos.DimensionMotifExpectations.pair_mark', 'Chronos.DimensionMotifExpectations.slot_coe', 'Chronos.DimensionPhysicalOne.one_all_comparable', 'Chronos.DimensionPhysicalOne.one_precedes_iff', 'Chronos.DimensionPhysicalOne.one_relation_count', 'Chronos.DimensionPhysicalOne.one_sample_distinct', 'Chronos.DimensionPhysicalOne.physical_one_contraction', 'Chronos.DimensionPhysicalOne.physical_one_exact', 'Chronos.DimensionPhysicalOne.physical_two_upper', 'Chronos.DimensionPhysicalOne.spatial_one_eq', 'Chronos.DimensionPhysicalOne.total_checked_block', 'Chronos.DimensionPhysicalOne.total_front_one', 'Chronos.DimensionPhysicalReversal.dual_checked_block', 'Chronos.DimensionPhysicalReversal.dual_counts', 'Chronos.DimensionPhysicalReversal.front_dual', 'Chronos.DimensionPhysicalReversal.physical_code_reverse', 'Chronos.DimensionPhysicalReversal.physical_finite_time_symmetric', 'Chronos.DimensionPhysicalReversal.physical_rel_reverse', 'Chronos.DimensionPhysicalReversal.reverse_sample_preserving', 'Chronos.DimensionPhysicalTail.physical_contraction_ge_three', 'Chronos.DimensionPhysicalTail.physical_dimension_identification_ge_three', 'Chronos.DimensionPhysicalTail.physical_disjoint', 'Chronos.DimensionPhysicalTail.physical_envelope', 'Chronos.DimensionPhysicalTail.physical_forks', 'Chronos.DimensionPhysicalTail.physical_four_exact', 'Chronos.DimensionPhysicalTail.physical_four_upper', 'Chronos.DimensionPhysicalTail.physical_positive_ge_three', 'Chronos.DimensionPhysicalTail.physical_r_tail_bound', 'Chronos.DimensionPhysicalTail.physical_relation', 'Chronos.DimensionPhysicalTail.physical_strict_ge_three', 'Chronos.DimensionPhysicalTail.physical_tail_separation', 'Chronos.DimensionPhysicalTail.physical_three_bounds', 'Chronos.DimensionPhysicalTail.spatial_rank', 'Chronos.DimensionStarAggregate.physical_stars_two', 'Chronos.DimensionStarAggregate.stars_score', 'Chronos.DimensionStarBound.encoded_star_bound', 'Chronos.DimensionStarBound.expected_star_lower', 'Chronos.DimensionStarBound.normalized_third_moment_two', 'Chronos.DimensionStarBound.physical_third_moment_two', 'Chronos.DimensionStarBound.pointwise_star_lower', 'Chronos.DimensionStarBound.star_checked_block', 'Chronos.DimensionStarBound.two_second_moment', 'Chronos.DimensionStarBound.two_star_lower', 'Chronos.DimensionStarBound.two_three_contraction_from_bounds', 'Chronos.DimensionStarExpectations.inStar_measurable', 'Chronos.DimensionStarExpectations.instar_expectation_two', 'Chronos.DimensionStarExpectations.instar_mark', 'Chronos.DimensionStarExpectations.outstar_expectation_two', 'Chronos.DimensionStarExpectations.outstar_mark', 'Chronos.DimensionStarIntegrals.directed_instar_two', 'Chronos.DimensionStarIntegrals.directed_outstar_two', 'Chronos.DimensionStarIntegrals.outStar_measurable', 'Chronos.DimensionStability.physical_ordered_contraction', 'Chronos.DimensionStability.physical_relative_separation', 'Chronos.DimensionStability.physical_interval_identification', 'Chronos.DimensionStability.physical_relative_error_identification', 'Chronos.DimensionAbsoluteRecovery.physical_exponential_upper', 'Chronos.DimensionAbsoluteRecovery.physical_positive_arbitrarily_small', 'Chronos.DimensionAbsoluteRecovery.physical_absolute_error_obstruction', 'Chronos.DimensionAbsoluteRecovery.physical_bounded_monotonicity', 'Chronos.DimensionAbsoluteRecovery.physical_finite_range_gap', 'Chronos.DimensionAbsoluteRecovery.physical_finite_range_identification', 'Chronos.DimensionScoreBounds.finite_count_bounds', 'Chronos.DimensionScoreBounds.front_nonnegative', 'Chronos.DimensionScoreBounds.front_upper', 'Chronos.DimensionScoreBounds.front_positive_floor', 'Chronos.DimensionScoreBounds.front_range', 'Chronos.DimensionScoreBounds.front_zero_or_floor', 'Chronos.DimensionScoreBounds.expectation_front_nonnegative', 'Chronos.DimensionScoreBounds.expectation_front_upper', 'Chronos.DimensionScoreBounds.physical_score_range', 'Chronos.DimensionRareEvent.front_le_indicator', 'Chronos.DimensionRareEvent.indicator_le_scaled_front', 'Chronos.DimensionRareEvent.expectation_le_positiveMass', 'Chronos.DimensionRareEvent.positiveMass_le_scaled_expectation', 'Chronos.DimensionRareEvent.positiveMass_bounds', 'Chronos.DimensionRareEvent.physical_positiveMass_bounds', 'Chronos.DimensionRareEvent.physical_positiveMass_exponential', 'Chronos.DimensionTenMotifs.checked_block', 'Chronos.DimensionTenMotifs.certificate', 'Chronos.DimensionTenMotifs.pointwise_ten', 'Chronos.DimensionTenMotifs.expected_ten', 'Chronos.DimensionTenMotifs.physical_ten', 'Chronos.DimensionTenMotifs.valid_positive_floor', 'Chronos.DimensionTenMotifs.positive_mass_six', 'Chronos.DimensionSampleComplexity.expect_const', 'Chronos.DimensionSampleComplexity.expect_scale', 'Chronos.DimensionSampleComplexity.expect_mono', 'Chronos.DimensionSampleComplexity.iid_const', 'Chronos.DimensionSampleComplexity.iid_add', 'Chronos.DimensionSampleComplexity.iid_scale', 'Chronos.DimensionSampleComplexity.iid_mono', 'Chronos.DimensionSampleComplexity.centered_succ', 'Chronos.DimensionSampleComplexity.one_centered_mean', 'Chronos.DimensionSampleComplexity.one_variance', 'Chronos.DimensionSampleComplexity.iid_centered_mean', 'Chronos.DimensionSampleComplexity.iid_variance', 'Chronos.DimensionSampleComplexity.failure_probability', 'Chronos.DimensionSampleComplexity.nonfailure_relative', 'Chronos.DimensionSampleComplexity.physical_failure', 'Chronos.DimensionSampleComplexity.physical_unique_recovery', 'Chronos.DimensionSampleComplexity.physical_uniform_failure', 'Chronos.DimensionExponential.positive_tilt_bound', 'Chronos.DimensionExponential.negative_tilt_bound', 'Chronos.DimensionExponential.exp_chord', 'Chronos.DimensionExponential.one_mgf', 'Chronos.DimensionExponential.total_mgf_succ', 'Chronos.DimensionExponential.total_mgf', 'Chronos.DimensionExponential.tilted_expectation', 'Chronos.DimensionExponential.failure_exponential', 'Chronos.DimensionExponential.physical_exponential_failure', 'Chronos.DimensionDecoder.recoverDimension_correct', 'Chronos.DimensionDecoder.recoverDimension_sound', 'Chronos.DimensionDecoder.recoverDimension_empty', 'Chronos.DimensionDecoder.decoder_error_pointwise', 'Chronos.DimensionDecoder.decoder_error_exponential', 'Chronos.DimensionDecoder.decoder_uniform_exponential', 'Chronos.DimensionDecoder.decoder_confidence', 'Chronos.DimensionDecoder.decoder_error_success', 'Chronos.DimensionDecoder.decoder_success_confidence', 'Chronos.DimensionSampleLowerBound.zero_mass', 'Chronos.DimensionSampleLowerBound.zeroBlock_succ', 'Chronos.DimensionSampleLowerBound.zeroBlock_expectation', 'Chronos.DimensionSampleLowerBound.zeroBlock_error_lower', 'Chronos.DimensionSampleLowerBound.real_power_mono', 'Chronos.DimensionSampleLowerBound.physical_pair_lower', 'Chronos.DimensionSampleLowerBound.bernoulli_lower', 'Chronos.DimensionSampleLowerBound.physical_pair_linear_lower', 'Chronos.DimensionSampleLowerBound.exponential_minorant', 'Chronos.DimensionSampleLowerBound.exponential_power', 'Chronos.DimensionSampleLowerBound.physical_pair_exponential_lower', 'Chronos.DimensionSampleLowerBound.necessary_log_budget', 'Chronos.DimensionSampleLowerBound.fixed_budget_obstruction']


ALLOWED = {"propext", "Classical.choice", "Quot.sound"}

def require(condition, message):
    if not condition:
        raise SystemExit(message)

def main():
    root = pathlib.Path(__file__).resolve().parents[1]

    require(len(SOURCES) == 21, "SOURCE_COUNT_FAIL")
    require(len(NAMES) == len(set(NAMES)) == 166,
            "DECLARATION_MANIFEST_FAIL")

    for name, digest in SOURCES.items():
        source = root / "lean" / name
        data = source.read_bytes()
        require(hashlib.sha256(data).hexdigest() == digest,
                "SOURCE_IDENTITY_FAIL: " + name)
        require(not re.search(
            r"\b(?:sorry|admit|axiom|opaque|native_decide)\b",
            data.decode()
        ), "SOURCE_SAFETY_FAIL: " + name)

    print("DIMENSION_SOURCE_IDENTITY := PASS 21/21")

    if sys.argv[1:] == ["--sources-only"]:
        return

    require(not sys.argv[1:], "INVALID_ARGUMENTS")

    with tempfile.TemporaryDirectory() as directory:
        proof = pathlib.Path(directory) / "Audit.lean"

        proof.write_text(
            "".join("import " + pathlib.Path(s).stem + "\n"
                    for s in sorted(SOURCES))
            + "".join("#print axioms " + n + "\n"
                      for n in NAMES)
        )

        result = subprocess.run(
            ["lake", "env", "lean", str(proof)],
            cwd=root,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            text=True,
            timeout=600
        )

        output = result.stdout
        print(output)

        require(result.returncode == 0, "AUDIT_BUILD_FAIL")
        require("sorryAx" not in output, "SORRY_AXIOM_FAIL")

        records = re.findall(
            r"'([^']+)' (?:does not depend on any axioms|"
            r"depends on axioms:\s*\[([^\]]*)\])",
            output
        )

        require(
            collections.Counter(n for n, _ in records)
            == collections.Counter(NAMES),
            "AUDIT_MISSING_OR_DUPLICATE_DECLARATION"
        )

        for name, ax in records:
            used = {a.strip() for a in ax.split(",") if a.strip()}
            require(used <= ALLOWED, "UNAUTHORIZED_AXIOM: " + name)
            print(name, "PASS")

    print("DIMENSION_AXIOM_AUDIT := PASS 166/166")

if __name__ == "__main__":
    main()
