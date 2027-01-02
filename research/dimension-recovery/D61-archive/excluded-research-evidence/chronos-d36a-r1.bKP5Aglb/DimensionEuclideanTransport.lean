import Mathlib
import DimensionBallOverlap

open Set MeasureTheory

namespace Chronos.DimensionEuclideanTransport

open Chronos.DimensionBallOverlap
open Chronos.DimensionReflection

abbrev Space (n : ℕ) :=
  WithLp 2 (ℝ × EuclideanSpace ℝ (Fin n))

abbrev ProductSpace (n : ℕ) :=
  ℝ × EuclideanSpace ℝ (Fin n)

def coordinates (n : ℕ) :
    Space n → ProductSpace n :=
  WithLp.ofLp

def euclideanOverlap (n : ℕ) (c r s : ℝ) :
    Set (Space n) :=
  coordinates n ⁻¹' overlap c r s

theorem coordinates_preserving (n : ℕ) :
    MeasurePreserving (coordinates n)
      (volume : Measure (Space n))
      ((volume : Measure ℝ).prod
        (volume : Measure (EuclideanSpace ℝ (Fin n)))) := by
  exact WithLp.volume_preserving_ofLp
    ℝ (EuclideanSpace ℝ (Fin n))

theorem coordinates_norm_sq (n : ℕ) (x : Space n) :
    ‖x‖ ^ 2 =
      (coordinates n x).1 ^ 2 +
      ‖(coordinates n x).2‖ ^ 2 := by
  simpa [coordinates, Real.norm_eq_abs, sq_abs] using
    (WithLp.prod_norm_sq_eq_of_L2 x)

theorem central_axial_norm_sq (n : ℕ) (x : Space n) :
    axialSq 0 (coordinates n x) = ‖x‖ ^ 2 := by
  rw [coordinates_norm_sq]
  simp [axialSq, distanceSq]

theorem euclideanOverlap_volume
    (n : ℕ) (c r s : ℝ) :
    (volume : Measure (Space n))
      (euclideanOverlap n c r s) =
    ((volume : Measure ℝ).prod
      (volume : Measure (EuclideanSpace ℝ (Fin n))))
      (overlap c r s) := by
  unfold euclideanOverlap
  exact (coordinates_preserving n).measure_preimage
    (overlap_measurable c r s).nullMeasurableSet

theorem euclideanOverlap_antitone
    (n : ℕ) (a b r s : ℝ)
    (ha : 0 ≤ a) (hab : a ≤ b) :
    (volume : Measure (Space n))
      (euclideanOverlap n b r s) ≤
    (volume : Measure (Space n))
      (euclideanOverlap n a r s) := by
  rw [euclideanOverlap_volume, euclideanOverlap_volume]
  exact axial_overlap_antitone
    (volume : Measure (EuclideanSpace ℝ (Fin n)))
    a b r s ha hab

end Chronos.DimensionEuclideanTransport

#print axioms Chronos.DimensionEuclideanTransport.coordinates_preserving
#print axioms Chronos.DimensionEuclideanTransport.coordinates_norm_sq
#print axioms Chronos.DimensionEuclideanTransport.central_axial_norm_sq
#print axioms Chronos.DimensionEuclideanTransport.euclideanOverlap_volume
#print axioms Chronos.DimensionEuclideanTransport.euclideanOverlap_antitone
