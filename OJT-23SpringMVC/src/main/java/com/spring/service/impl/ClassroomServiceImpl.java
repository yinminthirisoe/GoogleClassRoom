package com.spring.service.impl;

import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.mapper.ClassroomMapper;
import com.spring.model.ClassMember;
import com.spring.model.Classroom;
import com.spring.model.User;
import com.spring.repository.ClassMemberRepository;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.UserRepository;
import com.spring.service.ClassroomService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Random;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Transactional
public class ClassroomServiceImpl implements ClassroomService {

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private ClassMemberRepository classMemberRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ClassroomMapper classroomMapper;

    @Autowired
    private com.spring.service.NotificationService notificationService;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void createClassroom(ClassroomDto classroomDto, int ownerId) {
        if (classroomDto.getMaxStudents() != null && classroomDto.getMaxStudents() <= 0) {
            throw new IllegalArgumentException(msg("classroom.error.invalidMaxStudents", null,
                    "Maximum student limit must be at least 1."));
        }
        User owner = userRepository.findById(ownerId);
        Classroom classroom = classroomMapper.toEntity(classroomDto);
        classroom.setOwner(owner);
        classroom.setClassCode(generateUniqueClassCode(null));
        classroom.setTeacherInviteCode(generateUniqueTeacherInviteCode());
        classroom.setClassCodeEnabled(true);
        if (classroomDto.getStreamPermission() != null) {
            classroom.setStreamPermission(classroomDto.getStreamPermission());
            classroom.setAllowStudentPosts(classroomDto.getStreamPermission() == Classroom.StreamPermission.POST_AND_COMMENT);
        }
        classroom.setArchived(false);
        classroom.setCreatedAt(new Date());
        classroom.setUpdatedAt(new Date());
        classroomRepository.save(classroom);

        // Add creator member role: STUDENT accounts stay STUDENT (no Owner/Teacher admin permissions)
        ClassMember.Role creatorRole = (owner != null && owner.getDefaultRole() == User.DefaultRole.STUDENT)
                ? ClassMember.Role.STUDENT
                : ClassMember.Role.OWNER;
        ClassMember member = new ClassMember();
        member.setClassroom(classroom);
        member.setUser(owner);
        member.setRole(creatorRole);
        member.setJoinedAt(new Date());
        classMemberRepository.save(member);
    }

    @Override
    @Transactional
    public void updateClassroom(ClassroomDto classroomDto) {
        Classroom existing = classroomRepository.findById(classroomDto.getId());
        if (existing != null) {
            if (existing.isArchived()) {
                throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                        "This classroom is archived (read-only). Changes are not permitted."));
            }
            if (classroomDto.getMaxStudents() != null && classroomDto.getMaxStudents() <= 0) {
                throw new IllegalArgumentException(msg("classroom.error.invalidMaxStudents", null,
                        "Maximum student limit must be at least 1."));
            }
            if (classroomDto.getClassName() != null) existing.setClassName(classroomDto.getClassName());
            if (classroomDto.getSection() != null) existing.setSection(classroomDto.getSection());
            if (classroomDto.getSubject() != null) existing.setSubject(classroomDto.getSubject());
            if (classroomDto.getRoom() != null) existing.setRoom(classroomDto.getRoom());
            if (classroomDto.getThemeColor() != null) existing.setThemeColor(classroomDto.getThemeColor());
            if (classroomDto.getThemeImage() != null) existing.setThemeImage(classroomDto.getThemeImage());
            existing.setMaxStudents(classroomDto.getMaxStudents());
            if (classroomDto.getStreamPermission() != null) {
                existing.setStreamPermission(classroomDto.getStreamPermission());
                existing.setAllowStudentPosts(classroomDto.getStreamPermission() == Classroom.StreamPermission.POST_AND_COMMENT);
            } else {
                existing.setAllowStudentPosts(classroomDto.isAllowStudentPosts());
            }
            existing.setUpdatedAt(new Date());
            classroomRepository.update(existing);
        }
    }

    @Override
    @Transactional
    public ClassroomDto getClassroomById(int id) {
        Classroom classroom = classroomRepository.findById(id);
        if (classroom != null && (classroom.getTeacherInviteCode() == null || classroom.getTeacherInviteCode().trim().isEmpty())) {
            classroom.setTeacherInviteCode(generateTeacherInviteCode());
            classroomRepository.update(classroom);
        }
        return classroomMapper.toDto(classroom);
    }

    @Override
    @Transactional(readOnly = true)
    public ClassroomDto getClassroomByAttachmentUrl(String attachmentUrl) {
        return classroomMapper.toDto(classroomRepository.findByAttachmentUrl(attachmentUrl));
    }

    @Override
    @Transactional
    public void deleteClassroom(int id) {
        classroomRepository.deleteCascade(id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getClassroomsByOwner(int userId) {
        List<Classroom> list = classroomRepository.findByOwner(userId);
        return classroomMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getClassroomsByMember(int userId) {
        List<Classroom> list = classroomRepository.findByMember(userId);
        return classroomMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getActiveClassroomsByMember(int userId) {
        return getClassroomsByMember(userId).stream()
                .filter(c -> !c.isArchived() && !c.isBanned())
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getArchivedClassroomsByMember(int userId) {
        return getClassroomsByMember(userId).stream()
                .filter(ClassroomDto::isArchived)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getAllActiveClassrooms() {
        List<Classroom> list = classroomRepository.findAll();
        if (list == null) return new java.util.ArrayList<>();
        return list.stream()
                .filter(c -> !c.isArchived() && !c.isBanned())
                .map(classroomMapper::toDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional
    public void joinClassroom(String classCode, int userId) {
        Classroom classroom = classroomRepository.findByClassCode(classCode);
        if (classroom == null) {
            throw new IllegalArgumentException(msg("classroom.error.codeNotFound", new Object[]{classCode},
                    "Classroom not found with code: " + classCode));
        }
        ClassMember existing = classMemberRepository.findByClassroomAndUser(classroom.getId(), userId);
        if (existing != null) {
            return;
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.joinArchived", null,
                    "Cannot join an archived classroom."));
        }
        if (!classroom.isClassCodeEnabled()) {
            throw new IllegalStateException(msg("classroom.error.joinCodeDisabled", null,
                    "Joining this classroom via class code is currently disabled by the owner."));
        }
        if (classroom.getMaxStudents() != null) {
            long currentStudents = classMemberRepository.countStudentsByClassroomId(classroom.getId());
            if (currentStudents >= classroom.getMaxStudents()) {
                throw new IllegalStateException(msg("classroom.error.capacityFull",
                        new Object[]{classroom.getMaxStudents()},
                        "This classroom has reached its maximum student capacity (" + classroom.getMaxStudents() + ")."));
            }
        }
        User user = userRepository.findById(userId);
        ClassMember member = new ClassMember();
        member.setClassroom(classroom);
        member.setUser(user);
        member.setRole(ClassMember.Role.STUDENT);
        member.setJoinedAt(new Date());
        classMemberRepository.save(member);

        // Notify class owner/teachers when a student joins
        if (classroom.getOwner() != null && !classroom.getOwner().getId().equals(userId)) {
            String studentName = user != null ? user.getName() : "A student";
            notificationService.createNotification(
                    classroom.getOwner().getId(),
                    studentName + " joined " + classroom.getClassName(),
                    studentName + " has joined your class (" + classroom.getClassCode() + ").",
                    "/classroom/" + classroom.getId() + "/people",
                    "fas fa-user-plus text-success",
                    "SUCCESS"
            );
        }
    }

    @Override
    @Transactional
    public void joinClassroomAsTeacher(String teacherInviteCode, int userId) {
        if (teacherInviteCode == null || teacherInviteCode.trim().isEmpty()) {
            throw new IllegalArgumentException("Teacher invite code cannot be empty.");
        }
        Classroom classroom = classroomRepository.findByTeacherInviteCode(teacherInviteCode.trim());
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found with teacher invite code: " + teacherInviteCode);
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.joinArchived", null,
                    "Cannot join an archived classroom."));
        }
        User user = userRepository.findById(userId);
        if (user == null) {
            throw new IllegalArgumentException("User not found.");
        }
        if (user.getDefaultRole() == User.DefaultRole.STUDENT) {
            throw new AccessDeniedException("Student accounts cannot join as Co-Teacher using a teacher invite code.");
        }
        ClassMember existing = classMemberRepository.findByClassroomAndUser(classroom.getId(), userId);
        if (existing != null) {
            if (existing.getRole() == ClassMember.Role.STUDENT) {
                existing.setRole(ClassMember.Role.TEACHER);
                classMemberRepository.update(existing);
            }
            return;
        }
        ClassMember member = new ClassMember();
        member.setClassroom(classroom);
        member.setUser(user);
        member.setRole(ClassMember.Role.TEACHER);
        member.setJoinedAt(new Date());
        classMemberRepository.save(member);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isTeacherInviteCode(String teacherInviteCode) {
        if (teacherInviteCode == null || teacherInviteCode.trim().isEmpty()) {
            return false;
        }
        return classroomRepository.findByTeacherInviteCode(teacherInviteCode.trim()) != null;
    }

    @Override
    @Transactional
    public boolean joinClassroomByCode(String code, int userId) {
        if (code == null || code.trim().isEmpty()) {
            throw new IllegalArgumentException("Class code cannot be empty.");
        }
        String cleanCode = code.trim();
        if (isTeacherInviteCode(cleanCode)) {
            joinClassroomAsTeacher(cleanCode, userId);
            return true;
        } else {
            joinClassroom(cleanCode, userId);
            return false;
        }
    }

    @Override
    @Transactional
    public void assignTeacher(int classroomId, String userIdentifier, int currentUserId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        if (!isOwner(classroomId, currentUserId)) {
            throw new AccessDeniedException("Only a Teacher or Owner classroom owner can assign co-teachers.");
        }
        if (userIdentifier == null || userIdentifier.trim().isEmpty()) {
            throw new IllegalArgumentException("User ID or Email is required.");
        }
        String ident = userIdentifier.trim();
        User targetUser = null;
        if (ident.matches("\\d+")) {
            targetUser = userRepository.findById(Integer.parseInt(ident));
        }
        if (targetUser == null) {
            targetUser = userRepository.findByEmail(ident);
        }
        if (targetUser == null) {
            throw new IllegalArgumentException("No registered user found with ID or Email: " + ident);
        }
        if (targetUser.getDefaultRole() == User.DefaultRole.STUDENT) {
            throw new IllegalArgumentException("Student accounts cannot be assigned as Co-Teacher.");
        }
        if (targetUser.getId() == currentUserId) {
            throw new IllegalArgumentException("You are already the owner of this classroom.");
        }

        ClassMember existing = classMemberRepository.findByClassroomAndUser(classroomId, targetUser.getId());
        if (existing != null) {
            if (existing.getRole() == ClassMember.Role.OWNER || existing.getRole() == ClassMember.Role.TEACHER) {
                throw new IllegalArgumentException(targetUser.getName() + " is already a teacher in this classroom.");
            }
            existing.setRole(ClassMember.Role.TEACHER);
            classMemberRepository.update(existing);
        } else {
            ClassMember member = new ClassMember();
            member.setClassroom(classroom);
            member.setUser(targetUser);
            member.setRole(ClassMember.Role.TEACHER);
            member.setJoinedAt(new Date());
            classMemberRepository.save(member);
        }
    }

    @Override
    @Transactional
    public void addStudent(int classroomId, String userIdentifier, int currentUserId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        if (!isTeacherOrOwner(classroomId, currentUserId)) {
            throw new IllegalStateException("Only Teachers or the Classroom Owner can invite/add students.");
        }
        if (userIdentifier == null || userIdentifier.trim().isEmpty()) {
            throw new IllegalArgumentException("Student User ID or Email is required.");
        }
        String ident = userIdentifier.trim();
        User targetUser = null;
        if (ident.matches("\\d+")) {
            targetUser = userRepository.findById(Integer.parseInt(ident));
        }
        if (targetUser == null) {
            targetUser = userRepository.findByEmail(ident);
        }
        if (targetUser == null || !targetUser.isActive()) {
            throw new IllegalArgumentException("No active registered user found with ID or Email: " + ident);
        }
        if (classroom.getOwner() != null && classroom.getOwner().getId().equals(targetUser.getId())) {
            throw new IllegalArgumentException("The classroom owner cannot be added as a student.");
        }
        ClassMember existing = classMemberRepository.findByClassroomAndUser(classroomId, targetUser.getId());
        if (existing != null) {
            if (existing.getRole() == ClassMember.Role.OWNER || existing.getRole() == ClassMember.Role.TEACHER) {
                throw new IllegalArgumentException(targetUser.getName() + " is already a teacher in this classroom.");
            }
            throw new IllegalArgumentException(targetUser.getName() + " is already enrolled as a student in this classroom.");
        }
        if (classroom.getMaxStudents() != null) {
            long currentStudents = classMemberRepository.countStudentsByClassroomId(classroomId);
            if (currentStudents >= classroom.getMaxStudents()) {
                throw new IllegalStateException(msg("classroom.error.capacityFull",
                        new Object[]{classroom.getMaxStudents()},
                        "This classroom has reached its maximum student capacity (" + classroom.getMaxStudents() + ")."));
            }
        }
        ClassMember member = new ClassMember();
        member.setClassroom(classroom);
        member.setUser(targetUser);
        member.setRole(ClassMember.Role.STUDENT);
        member.setJoinedAt(new Date());
        classMemberRepository.save(member);

        notificationService.createNotification(
                targetUser.getId(),
                "Added to Classroom: " + classroom.getClassName(),
                "You have been added as a student to " + classroom.getClassName() + ".",
                "/classroom/" + classroom.getId(),
                "fas fa-chalkboard text-primary",
                "INFO"
        );
    }

    @Override
    @Transactional
    public void transferOwnership(int classroomId, int newOwnerUserId, int currentUserId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        if (!isOwner(classroomId, currentUserId)) {
            throw new AccessDeniedException("Only a Teacher or Owner classroom owner can transfer ownership.");
        }
        if (newOwnerUserId == currentUserId) {
            throw new IllegalArgumentException("You are already the owner of this classroom.");
        }
        User newOwner = userRepository.findById(newOwnerUserId);
        if (newOwner == null) {
            throw new IllegalArgumentException("Target user not found.");
        }
        if (newOwner.getDefaultRole() == User.DefaultRole.STUDENT) {
            throw new IllegalArgumentException("Classroom ownership cannot be transferred to a Student account.");
        }
        ClassMember newOwnerMember = classMemberRepository.findByClassroomAndUser(classroomId, newOwnerUserId);
        if (newOwnerMember == null || newOwnerMember.getRole() != ClassMember.Role.TEACHER) {
            throw new IllegalArgumentException("Ownership can only be transferred to an existing Co-Teacher in this classroom.");
        }
        ClassMember currentOwnerMember = classMemberRepository.findByClassroomAndUser(classroomId, currentUserId);

        classroom.setOwner(newOwner);
        classroom.setUpdatedAt(new Date());
        classroomRepository.update(classroom);

        newOwnerMember.setRole(ClassMember.Role.OWNER);
        classMemberRepository.update(newOwnerMember);

        if (currentOwnerMember != null) {
            currentOwnerMember.setRole(ClassMember.Role.TEACHER);
            classMemberRepository.update(currentOwnerMember);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isTeacherOrOwner(int classroomId, int userId) {
        User user = userRepository.findById(userId);
        if (user == null || user.getDefaultRole() == User.DefaultRole.STUDENT) {
            return false;
        }
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) return false;
        if (classroom.getOwner() != null && classroom.getOwner().getId() == userId) {
            return true;
        }
        ClassMember member = classMemberRepository.findByClassroomAndUser(classroomId, userId);
        return member != null && (member.getRole() == ClassMember.Role.OWNER || member.getRole() == ClassMember.Role.TEACHER);
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isOwner(int classroomId, int userId) {
        User user = userRepository.findById(userId);
        if (user == null || user.getDefaultRole() == User.DefaultRole.STUDENT) {
            return false;
        }
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) return false;
        return classroom.getOwner() != null && classroom.getOwner().getId() == userId;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean isClassCreator(int classroomId, int userId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) return false;
        return classroom.getOwner() != null && classroom.getOwner().getId() == userId;
    }

    @Override
    @Transactional(readOnly = true)
    public boolean canManageInvites(int classroomId, int userId) {
        return isOwner(classroomId, userId) || isClassCreator(classroomId, userId);
    }

    @Override
    @Transactional
    public void leaveClassroom(int classroomId, int userId) {
        ClassMember member = classMemberRepository.findByClassroomAndUser(classroomId, userId);
        if (member != null) {
            classMemberRepository.delete(member.getId());
        }
    }

    @Override
    public String generateClassCode() {
        String chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789";
        StringBuilder sb = new StringBuilder();
        Random random = new Random();
        for (int i = 0; i < 7; i++) {
            sb.append(chars.charAt(random.nextInt(chars.length())));
        }
        return sb.toString();
    }

    @Override
    @Transactional
    public String regenerateClassCode(int classroomId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        String newCode = generateUniqueClassCode(classroom.getClassCode());
        classroom.setClassCode(newCode);
        classroom.setUpdatedAt(new Date());
        classroomRepository.update(classroom);
        return newCode;
    }

    @Override
    @Transactional
    public boolean toggleClassCodeEnabled(int classroomId, int currentUserId) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        if (!canManageInvites(classroomId, currentUserId)) {
            throw new AccessDeniedException("Only the classroom owner or class creator can enable or disable the class code.");
        }
        if (classroom.isBanned()) {
            throw new IllegalStateException(msg("classroom.error.joinBanned", null,
                    "This classroom has been banned by the platform owner and cannot be joined."));
        }
        if (classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
        boolean nextState = !classroom.isClassCodeEnabled();
        classroom.setClassCodeEnabled(nextState);
        classroom.setUpdatedAt(new Date());
        classroomRepository.update(classroom);
        return nextState;
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserDto> searchUsersForClassroom(int classroomId, String query) {
        String q = query != null ? query.trim().toLowerCase(Locale.ROOT) : "";
        List<ClassMember> members = classMemberRepository.findByClassroomId(classroomId);
        Set<Integer> existingIds = new HashSet<>();
        if (members != null) {
            for (ClassMember m : members) {
                if (m.getUser() != null && m.getUser().getId() != null) {
                    existingIds.add(m.getUser().getId());
                }
            }
        }
        List<User> all = userRepository.findAll();
        if (all == null) return new java.util.ArrayList<>();
        return all.stream()
                .filter(u -> u.isActive() && u.getId() != null && !existingIds.contains(u.getId()))
                .filter(u -> {
                    if (q.isEmpty()) return true;
                    boolean nameMatch = u.getName() != null && u.getName().toLowerCase(Locale.ROOT).contains(q);
                    boolean emailMatch = u.getEmail() != null && u.getEmail().toLowerCase(Locale.ROOT).contains(q);
                    boolean idMatch = String.valueOf(u.getId()).equals(q);
                    return nameMatch || emailMatch || idMatch;
                })
                .limit(15)
                .map(u -> UserDto.builder()
                        .id(u.getId())
                        .name(u.getName())
                        .email(u.getEmail())
                        .defaultRole(u.getDefaultRole())
                        .isActive(u.isActive())
                        .build())
                .collect(Collectors.toList());
    }

    @Override
    public String generateTeacherInviteCode() {
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        StringBuilder sb = new StringBuilder("T-");
        Random random = new Random();
        for (int i = 0; i < 6; i++) {
            sb.append(chars.charAt(random.nextInt(chars.length())));
        }
        return sb.toString();
    }

    @Override
    @Transactional
    public void archiveClassroom(int id) {
        Classroom classroom = classroomRepository.findById(id);
        if (classroom != null) {
            classroom.setArchived(true);
            classroom.setUpdatedAt(new Date());
            classroomRepository.update(classroom);
        }
    }

    @Override
    @Transactional
    public void unarchiveClassroom(int id) {
        Classroom classroom = classroomRepository.findById(id);
        if (classroom != null) {
            classroom.setArchived(false);
            classroom.setUpdatedAt(new Date());
            classroomRepository.update(classroom);
        }
    }

    private String generateUniqueClassCode(String previousCode) {
        for (int attempt = 0; attempt < 25; attempt++) {
            String candidate = generateClassCode();
            if ((previousCode == null || !candidate.equalsIgnoreCase(previousCode))
                    && classroomRepository.findByClassCode(candidate) == null) {
                return candidate;
            }
        }
        return generateClassCode();
    }

    private String generateUniqueTeacherInviteCode() {
        for (int attempt = 0; attempt < 25; attempt++) {
            String candidate = generateTeacherInviteCode();
            if (classroomRepository.findByTeacherInviteCode(candidate) == null) {
                return candidate;
            }
        }
        return generateTeacherInviteCode();
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }
}

