package com.spring.service.impl;

import com.spring.dto.ClassMemberDto;
import com.spring.mapper.ClassMemberMapper;
import com.spring.model.ClassMember;
import com.spring.model.Classroom;
import com.spring.repository.ClassMemberRepository;
import com.spring.repository.ClassroomRepository;
import com.spring.service.ClassMemberService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class ClassMemberServiceImpl implements ClassMemberService {

    @Autowired
    private ClassMemberRepository classMemberRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private ClassMemberMapper classMemberMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void addMember(ClassMemberDto memberDto) {
        ClassMember member = classMemberMapper.toEntity(memberDto);
        if (member.getClassroom() != null && member.getClassroom().getId() != null) {
            Classroom classroom = classroomRepository.findById(member.getClassroom().getId());
            if (classroom != null) {
                if (classroom.isArchived()) {
                    throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                            "This classroom is archived (read-only). Changes are not permitted."));
                }
                if (member.getRole() == ClassMember.Role.STUDENT && classroom.getMaxStudents() != null) {
                    long currentStudents = classMemberRepository.countStudentsByClassroomId(classroom.getId());
                    if (currentStudents >= classroom.getMaxStudents()) {
                        throw new IllegalStateException(msg("classroom.error.capacityFull",
                                new Object[]{classroom.getMaxStudents()},
                                "This classroom has reached its maximum student limit (" + classroom.getMaxStudents() + ")."));
                    }
                }
            }
        }
        if (member.getJoinedAt() == null) {
            member.setJoinedAt(new Date());
        }
        classMemberRepository.save(member);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassMemberDto> getMembersByClassroom(int classroomId) {
        List<ClassMember> members = classMemberRepository.findByClassroomId(classroomId);
        return classMemberMapper.toDtoList(members);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassMemberDto> getMembersByUser(int userId) {
        List<ClassMember> members = classMemberRepository.findByUserId(userId);
        return classMemberMapper.toDtoList(members);
    }

    @Override
    @Transactional(readOnly = true)
    public ClassMemberDto getMember(int classroomId, int userId) {
        ClassMember member = classMemberRepository.findByClassroomAndUser(classroomId, userId);
        return classMemberMapper.toDto(member);
    }

    @Override
    @Transactional
    public void removeMember(int id) {
        ClassMember existing = classMemberRepository.findById(id);
        if (existing != null && existing.getClassroom() != null && existing.getClassroom().isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        classMemberRepository.delete(id);
    }

    @Override
    @Transactional(readOnly = true)
    public ClassMemberDto getMemberById(int id) {
        ClassMember member = classMemberRepository.findById(id);
        return classMemberMapper.toDto(member);
    }

    @Override
    @Transactional
    public void updateMemberRole(int memberId, ClassMember.Role newRole) {
        ClassMember member = classMemberRepository.findById(memberId);
        if (member != null) {
            if (member.getClassroom() != null && member.getClassroom().isArchived()) {
                throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                        "This classroom is archived (read-only). Changes are not permitted."));
            }
            member.setRole(newRole);
            classMemberRepository.update(member);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public long countMembers(int classroomId) {
        return classMemberRepository.countByClassroomId(classroomId);
    }

    @Override
    @Transactional(readOnly = true)
    public long countStudents(int classroomId) {
        return classMemberRepository.countStudentsByClassroomId(classroomId);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean canJoinAsStudent(int classroomId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null || classroom.isArchived()) {
            return false;
        }
        if (classroom.getMaxStudents() != null) {
            return classMemberRepository.countStudentsByClassroomId(classroomId) < classroom.getMaxStudents();
        }
        return true;
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}
