package com.spring.service;

import com.spring.dto.GradeCategoryDto;
import java.util.List;

public interface GradeCategoryService {
    void createGradeCategory(GradeCategoryDto dto);
    void updateGradeCategory(GradeCategoryDto dto);
    GradeCategoryDto getGradeCategoryById(int id);
    List<GradeCategoryDto> getGradeCategoriesByClassroom(int classroomId);
    void deleteGradeCategory(int id);
    /** Returns the sum of all weight_percentages for the classroom (excluding the given excludeId, or -1 to include all). */
    java.math.BigDecimal getTotalWeight(int classroomId, Integer excludeId);
}
