package com.spring.dto;

import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class GradeCategoryDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassroomDto classroom;
    private String categoryName;
    private BigDecimal weightPercentage;
}
