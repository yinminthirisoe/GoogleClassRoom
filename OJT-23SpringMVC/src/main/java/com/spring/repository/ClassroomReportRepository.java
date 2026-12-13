package com.spring.repository;

import com.spring.model.ClassroomReport;
import java.util.List;

public interface ClassroomReportRepository {
    void save(ClassroomReport report);
    void update(ClassroomReport report);
    ClassroomReport findById(int id);
    List<ClassroomReport> findAllOrderByCreatedAtDesc();
    List<ClassroomReport> findByClassroomId(int classroomId);
}
