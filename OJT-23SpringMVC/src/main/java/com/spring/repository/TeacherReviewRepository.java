package com.spring.repository;

import com.spring.model.TeacherReview;
import java.util.List;

public interface TeacherReviewRepository {
    void saveOrUpdate(TeacherReview review);
    List<TeacherReview> findByClassroomId(int classroomId);
    TeacherReview findByClassroomAndStudent(int classroomId, int studentId);
}
