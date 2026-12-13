package com.spring.repository;

import com.spring.model.ClassMember;
import java.util.List;

public interface ClassMemberRepository {
    void save(ClassMember member);
    void update(ClassMember member);
    ClassMember findById(int id);
    List<ClassMember> findByClassroomId(int classroomId);
    List<ClassMember> findByUserId(int userId);
    ClassMember findByClassroomAndUser(int classroomId, int userId);
    void delete(int id);
    long countByClassroomId(int classroomId);
    long countStudentsByClassroomId(int classroomId);
}
