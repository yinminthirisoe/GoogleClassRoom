package com.spring.dto;

import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class StudentGradeSummaryDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private BigDecimal totalEarnedPoints;
    private BigDecimal totalMaxPoints;
    private BigDecimal finalPercentage;
    private boolean weightedApplied;
    private boolean hasGradeableWork;
}
