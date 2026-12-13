package com.spring.service;

import com.spring.dto.ClassworkDto;
import com.spring.dto.GradeCategoryDto;
import com.spring.dto.StudentGradeSummaryDto;
import com.spring.dto.SubmissionDto;

import java.util.List;
import java.util.Map;

public interface GradeCalculationService {

    /**
     * Calculates a student's overall/weighted final grade summary for a classroom.
     * Uses weighted category averaging when gradeable classworks are assigned to GradeCategories,
     * falling back to unweighted total points percentage otherwise.
     */
    StudentGradeSummaryDto calculateStudentGrade(int classroomId, int studentId);

    /**
     * Preloaded variant for Gradebook / PDF / TXT report loops to avoid redundant DB queries.
     */
    StudentGradeSummaryDto calculateStudentGrade(List<GradeCategoryDto> categories,
                                                 List<ClassworkDto> gradeableClassworks,
                                                 Map<Integer, SubmissionDto> submissionByClassworkId);

    /**
     * Returns POSTED, non-MATERIAL classworks with positive points in the classroom.
     */
    List<ClassworkDto> getGradeableClassworks(int classroomId);
}
