package com.spring.repository;

import com.spring.model.GradeCategory;
import java.util.List;

public interface GradeCategoryRepository {
    void save(GradeCategory gradeCategory);
    void update(GradeCategory gradeCategory);
    GradeCategory findById(int id);
    List<GradeCategory> findByClassroomId(int classroomId);
    void delete(int id);
}
