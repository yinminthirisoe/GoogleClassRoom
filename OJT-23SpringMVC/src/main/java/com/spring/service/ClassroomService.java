package com.spring.service;

import com.spring.dto.ClassroomDto;
import java.util.List;

public interface ClassroomService {
    void createClassroom(ClassroomDto classroomDto, int ownerId);
    void updateClassroom(ClassroomDto classroomDto);
    ClassroomDto getClassroomById(int id);
    ClassroomDto getClassroomByAttachmentUrl(String attachmentUrl);
    void deleteClassroom(int id);
    List<ClassroomDto> getClassroomsByOwner(int userId);
    List<ClassroomDto> getClassroomsByMember(int userId);
    /** Returns only non-archived classrooms for dashboard. */
    List<ClassroomDto> getActiveClassroomsByMember(int userId);
    /** Returns only archived classrooms for a user. */
    List<ClassroomDto> getArchivedClassroomsByMember(int userId);
    List<ClassroomDto> getAllActiveClassrooms();
    void joinClassroom(String classCode, int userId);
    void joinClassroomAsTeacher(String teacherInviteCode, int userId);
    boolean isTeacherInviteCode(String teacherInviteCode);
    boolean joinClassroomByCode(String code, int userId);
    void assignTeacher(int classroomId, String userIdentifier, int currentUserId);
    void addStudent(int classroomId, String userIdentifier, int currentUserId);
    void transferOwnership(int classroomId, int newOwnerUserId, int currentUserId);
    boolean isTeacherOrOwner(int classroomId, int userId);
    boolean isOwner(int classroomId, int userId);
    boolean isClassCreator(int classroomId, int userId);
    boolean canManageInvites(int classroomId, int userId);
    void leaveClassroom(int classroomId, int userId);
    String generateClassCode();
    String regenerateClassCode(int classroomId);
    boolean toggleClassCodeEnabled(int classroomId, int currentUserId);
    List<com.spring.dto.UserDto> searchUsersForClassroom(int classroomId, String query);
    String generateTeacherInviteCode();
    void archiveClassroom(int id);
    void unarchiveClassroom(int id);
}
