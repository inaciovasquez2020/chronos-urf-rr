import PhysicalFinalMotifs
import Mathlib.Tactic

namespace ChronosFinite

noncomputable section

set_option maxHeartbeats 8000000

theorem physical_four_event_probability_exact :
    physicalFourEventProbability =
      32*Real.pi^2/7-13239637/294000 := by

  rw [physical_probability_motif_decomposition]

  simp only [Fin.sum_univ_succ,Fin.sum_univ_zero]

  change
    (((finalMotifCoefficient (0 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (0 : Fin 13)) +
      (((finalMotifCoefficient (1 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (1 : Fin 13)) +
      (((finalMotifCoefficient (2 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (2 : Fin 13)) +
      (((finalMotifCoefficient (3 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (3 : Fin 13)) +
      (((finalMotifCoefficient (4 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (4 : Fin 13)) +
      (((finalMotifCoefficient (5 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (5 : Fin 13)) +
      (((finalMotifCoefficient (6 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (6 : Fin 13)) +
      (((finalMotifCoefficient (7 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (7 : Fin 13)) +
      (((finalMotifCoefficient (8 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (8 : Fin 13)) +
      (((finalMotifCoefficient (9 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (9 : Fin 13)) +
      (((finalMotifCoefficient (10 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (10 : Fin 13)) +
      (((finalMotifCoefficient (11 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (11 : Fin 13)) +
      (((finalMotifCoefficient (12 : Fin 13) : ℝ)/120) * physicalMotifExpectation (finalMotifEdges (12 : Fin 13)) +
      (0 : ℝ))))))))))))))
      = 32*Real.pi^2/7-13239637/294000

  have hc0 : finalMotifCoefficient (0 : Fin 13) = 240 := by
    decide

  have hc1 : finalMotifCoefficient (1 : Fin 13) = 240 := by
    decide

  have hc2 : finalMotifCoefficient (2 : Fin 13) = -480 := by
    decide

  have hc3 : finalMotifCoefficient (3 : Fin 13) = 480 := by
    decide

  have hc4 : finalMotifCoefficient (4 : Fin 13) = -384 := by
    decide

  have hc5 : finalMotifCoefficient (5 : Fin 13) = 240 := by
    decide

  have hc6 : finalMotifCoefficient (6 : Fin 13) = 384 := by
    decide

  have hc7 : finalMotifCoefficient (7 : Fin 13) = 144 := by
    decide

  have hc8 : finalMotifCoefficient (8 : Fin 13) = -96 := by
    decide

  have hc9 : finalMotifCoefficient (9 : Fin 13) = -144 := by
    decide

  have hc10 : finalMotifCoefficient (10 : Fin 13) = -144 := by
    decide

  have hc11 : finalMotifCoefficient (11 : Fin 13) = -384 := by
    decide

  have hc12 : finalMotifCoefficient (12 : Fin 13) = 384 := by
    decide

  rw [hc0,hc1,hc2,hc3,hc4,hc5,hc6,hc7,hc8,hc9,hc10,hc11,hc12]

  rw [
    physical_final_motif_0,
    physical_final_motif_1,
    physical_final_motif_2,
    physical_final_motif_3,
    physical_final_motif_4,
    physical_final_motif_5,
    physical_final_motif_6,
    physical_final_motif_7,
    physical_final_motif_8,
    physical_final_motif_9,
    physical_final_motif_10,
    physical_final_motif_11,
    physical_final_motif_12]

  norm_num <;> ring

end
end ChronosFinite

#print axioms ChronosFinite.physical_four_event_probability_exact
#check ChronosFinite.physical_four_event_probability_exact
