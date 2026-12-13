package com.spring.service;

import com.spring.dto.ClassMemberDto;
import com.spring.model.ClassMember;
import java.util.List;

public interface ClassMemberService {
    void addMember(ClassMemberDto memberDto);
    List<ClassMemberDto> getMembersByClassroom(int classroomId);
    List<ClassMemberDto> getMembersByUser(int userId);
    ClassMemberDto getMember(int classroomId, int userId);
    ClassMemberDto getMemberById(int id);
    void removeMember(int id);
    void updateMemberRole(int memberId, ClassMember.Role newRole);
    long countMembers(int classroomId);
    long countStudents(int classroomId);
    boolean canJoinAsStudent(int classroomId);
}
