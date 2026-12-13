package com.spring.service.impl;

import com.spring.exception.AccessDeniedException;
import com.spring.model.ClassMember;
import com.spring.model.Classroom;
import com.spring.model.ClassroomInvite;
import com.spring.model.User;
import com.spring.repository.ClassMemberRepository;
import com.spring.repository.ClassroomInviteRepository;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.UserRepository;
import com.spring.service.ClassroomInviteService;
import com.spring.service.ClassroomService;
import com.spring.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

@Service
@Transactional
public class ClassroomInviteServiceImpl implements ClassroomInviteService {

    @Autowired
    private ClassroomInviteRepository inviteRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private ClassMemberRepository classMemberRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private NotificationService notificationService;

    @Override
    public ClassroomInvite sendInvite(int classroomId, String userIdentifier, ClassMember.Role role, int senderId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException("Cannot send invitations for a banned classroom.");
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException("Cannot send invitations for an archived classroom.");
        }
        boolean isClassOwner = classroomService.isOwner(classroomId, senderId);
        boolean isTeacherOrOwner = classroomService.isTeacherOrOwner(classroomId, senderId);
        boolean isCreator = classroomService.isClassCreator(classroomId, senderId);
        if (!isTeacherOrOwner && !isCreator) {
            throw new AccessDeniedException("Access denied: Only teachers, class owners, or class creators can send invites.");
        }
        ClassMember.Role targetRole = (role == ClassMember.Role.TEACHER) ? ClassMember.Role.TEACHER : ClassMember.Role.STUDENT;
        if (targetRole == ClassMember.Role.TEACHER && !isClassOwner) {
            throw new AccessDeniedException("Access denied: Only a Teacher or Owner classroom owner can invite Co-Teachers.");
        }

        if (userIdentifier == null || userIdentifier.trim().isEmpty()) {
            throw new IllegalArgumentException("Recipient User ID or Email is required.");
        }
        String ident = userIdentifier.trim();
        User recipient = null;
        if (ident.matches("\\d+")) {
            recipient = userRepository.findById(Integer.parseInt(ident));
        }
        if (recipient == null) {
            recipient = userRepository.findByEmail(ident);
        }
        if (recipient == null || !recipient.isActive()) {
            throw new IllegalArgumentException("No active registered user found with ID or Email: " + ident);
        }
        if (targetRole == ClassMember.Role.TEACHER && recipient.getDefaultRole() == User.DefaultRole.STUDENT) {
            throw new IllegalArgumentException("Student accounts cannot be invited as Co-Teacher.");
        }
        if (recipient.getId() == senderId) {
            throw new IllegalArgumentException("You cannot send a class invitation to yourself.");
        }
        if (classMemberRepository.findByClassroomAndUser(classroomId, recipient.getId()) != null) {
            throw new IllegalArgumentException(recipient.getName() + " is already a member of this classroom.");
        }

        ClassroomInvite existingPending = inviteRepository.findPendingByClassroomAndRecipient(classroomId, recipient.getId());
        if (existingPending != null) {
            throw new IllegalArgumentException("A pending invitation has already been sent to " + recipient.getName() + ".");
        }

        User sender = userRepository.findById(senderId);
        ClassroomInvite invite = ClassroomInvite.builder()
                .classroom(classroom)
                .sender(sender)
                .recipient(recipient)
                .role(targetRole)
                .status(ClassroomInvite.Status.PENDING)
                .createdAt(new Date())
                .build();
        inviteRepository.save(invite);

        String roleText = targetRole == ClassMember.Role.TEACHER ? "Co-Teacher" : "Student";
        notificationService.createNotification(
                recipient.getId(),
                "Class Invitation: " + classroom.getClassName(),
                (sender != null ? sender.getName() : "Class Owner") + " invited you to join \"" + classroom.getClassName() + "\" as " + roleText + ". Click to Accept & Join.",
                "/invites",
                "fas fa-envelope-open-text text-primary",
                "INFO"
        );
        return invite;
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomInvite> getPendingInvitesForUser(int userId) {
        List<ClassroomInvite> list = inviteRepository.findPendingByRecipientId(userId);
        return list != null ? list : new ArrayList<>();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomInvite> getAllInvitesForUser(int userId) {
        List<ClassroomInvite> list = inviteRepository.findByRecipientId(userId);
        return list != null ? list : new ArrayList<>();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomInvite> getSentInvitesByUser(int senderId) {
        List<ClassroomInvite> list = inviteRepository.findBySenderId(senderId);
        return list != null ? list : new ArrayList<>();
    }

    @Override
    public int acceptInvite(int inviteId, int userId) {
        ClassroomInvite invite = inviteRepository.findById(inviteId);
        if (invite == null) {
            throw new IllegalArgumentException("Invitation not found.");
        }
        if (invite.getRecipient() == null || !invite.getRecipient().getId().equals(userId)) {
            throw new AccessDeniedException("Access denied: This invitation does not belong to your account.");
        }
        Classroom classroom = invite.getClassroom();
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom no longer exists.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException("This classroom has been banned and cannot be joined.");
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException("This classroom is archived and cannot be joined.");
        }

        ClassMember existing = classMemberRepository.findByClassroomAndUser(classroom.getId(), userId);
        if (existing == null) {
            if (invite.getRole() == ClassMember.Role.STUDENT && classroom.getMaxStudents() != null) {
                long currentStudents = classMemberRepository.countStudentsByClassroomId(classroom.getId());
                if (currentStudents >= classroom.getMaxStudents()) {
                    throw new IllegalStateException("This classroom has reached its maximum student capacity.");
                }
            }
            ClassMember.Role resolvedRole = (invite.getRole() == ClassMember.Role.TEACHER
                    && invite.getRecipient() != null
                    && invite.getRecipient().getDefaultRole() != User.DefaultRole.STUDENT)
                    ? ClassMember.Role.TEACHER
                    : ClassMember.Role.STUDENT;
            ClassMember member = new ClassMember();
            member.setClassroom(classroom);
            member.setUser(invite.getRecipient());
            member.setRole(resolvedRole);
            member.setJoinedAt(new Date());
            classMemberRepository.save(member);
        }

        invite.setStatus(ClassroomInvite.Status.ACCEPTED);
        invite.setRespondedAt(new Date());
        inviteRepository.update(invite);

        if (invite.getSender() != null && invite.getSender().getId() != null) {
            notificationService.createNotification(
                    invite.getSender().getId(),
                    "Invitation Accepted: " + classroom.getClassName(),
                    invite.getRecipient().getName() + " accepted your invitation and joined " + classroom.getClassName() + ".",
                    "/classroom/" + classroom.getId() + "?tab=people",
                    "fas fa-user-check text-success",
                    "SUCCESS"
            );
        }
        return classroom.getId();
    }

    @Override
    public void declineInvite(int inviteId, int userId) {
        ClassroomInvite invite = inviteRepository.findById(inviteId);
        if (invite == null) {
            throw new IllegalArgumentException("Invitation not found.");
        }
        if (invite.getRecipient() == null || !invite.getRecipient().getId().equals(userId)) {
            throw new AccessDeniedException("Access denied: This invitation does not belong to your account.");
        }
        invite.setStatus(ClassroomInvite.Status.DECLINED);
        invite.setRespondedAt(new Date());
        inviteRepository.update(invite);
    }
}
