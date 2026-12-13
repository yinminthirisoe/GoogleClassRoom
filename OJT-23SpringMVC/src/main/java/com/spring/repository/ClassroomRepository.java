package com.spring.repository;

import com.spring.model.Classroom;
import java.util.List;

public interface ClassroomRepository {
    void save(Classroom classroom);
    void update(Classroom classroom);
    Classroom findById(int id);
    List<Classroom> findAll();
    void delete(int id);
    void deleteCascade(int classroomId);
    List<Classroom> findByOwner(int ownerId);
    Classroom findByClassCode(String classCode);
    Classroom findByTeacherInviteCode(String teacherInviteCode);
    Classroom findByAttachmentUrl(String attachmentUrl);
    List<Classroom> findByMember(int memberId);
}
