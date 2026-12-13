package com.spring.service.impl;

import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.mapper.ClassroomMapper;
import com.spring.mapper.UserMapper;
import com.spring.model.Classroom;
import com.spring.model.ClassroomReport;
import com.spring.model.User;
import com.spring.repository.ClassroomReportRepository;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.UserRepository;
import com.spring.service.ModerationService;
import com.spring.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.stream.Collectors;

@Service
@Transactional
public class ModerationServiceImpl implements ModerationService {

    @Autowired
    private ClassroomReportRepository reportRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private ClassroomMapper classroomMapper;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private NotificationService notificationService;

    private User requirePlatformOwner(int ownerId) {
        User owner = userRepository.findById(ownerId);
        if (owner == null || owner.getDefaultRole() != User.DefaultRole.OWNER) {
            throw new AccessDeniedException("Access denied: Platform Owner privileges are required.");
        }
        return owner;
    }

    @Override
    public void reportClassroom(int classroomId, int reporterId, String reason) {
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        User reporter = userRepository.findById(reporterId);
        if (reporter == null || !reporter.isActive()) {
            throw new IllegalArgumentException("Reporter account not found or inactive.");
        }
        String cleanReason = reason != null ? reason.trim() : "";
        if (cleanReason.isEmpty()) {
            throw new IllegalArgumentException("Please provide a reason for reporting this classroom.");
        }
        if (cleanReason.length() > 500) {
            cleanReason = cleanReason.substring(0, 500);
        }

        ClassroomReport report = ClassroomReport.builder()
                .classroom(classroom)
                .reporter(reporter)
                .reason(cleanReason)
                .status(ClassroomReport.Status.PENDING)
                .createdAt(new Date())
                .build();
        reportRepository.save(report);

        // Notify all active Platform OWNER accounts so they can review & ban if needed
        List<User> owners = userRepository.findActiveByDefaultRole(User.DefaultRole.OWNER);
        if (owners != null) {
            for (User platformOwner : owners) {
                if (platformOwner.getId() != null) {
                    notificationService.createNotification(
                            platformOwner.getId(),
                            "Classroom Reported: " + classroom.getClassName(),
                            reporter.getName() + " reported \"" + classroom.getClassName() + "\" — Reason: " + cleanReason,
                            "/moderation",
                            "fas fa-flag text-danger",
                            "WARNING"
                    );
                }
            }
        }
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomReport> getAllReports() {
        List<ClassroomReport> list = reportRepository.findAllOrderByCreatedAtDesc();
        return list != null ? list : new ArrayList<>();
    }

    @Override
    public void dismissReport(int reportId, int ownerId) {
        User owner = requirePlatformOwner(ownerId);
        ClassroomReport report = reportRepository.findById(reportId);
        if (report == null) {
            throw new IllegalArgumentException("Report not found.");
        }
        report.setStatus(ClassroomReport.Status.DISMISSED);
        report.setReviewedBy(owner);
        report.setReviewedAt(new Date());
        reportRepository.update(report);
    }

    @Override
    public void banClassroomFromReport(int reportId, int ownerId, String customReason) {
        User owner = requirePlatformOwner(ownerId);
        ClassroomReport report = reportRepository.findById(reportId);
        if (report == null || report.getClassroom() == null) {
            throw new IllegalArgumentException("Report or classroom not found.");
        }
        String reasonToUse = (customReason != null && !customReason.trim().isEmpty())
                ? customReason.trim()
                : report.getReason();
        banClassroomInternal(report.getClassroom(), owner, reasonToUse);

        // Mark all pending reports on this classroom as REVIEWED_BANNED
        List<ClassroomReport> related = reportRepository.findByClassroomId(report.getClassroom().getId());
        if (related != null) {
            Date now = new Date();
            for (ClassroomReport r : related) {
                if (r.getStatus() == ClassroomReport.Status.PENDING) {
                    r.setStatus(ClassroomReport.Status.REVIEWED_BANNED);
                    r.setReviewedBy(owner);
                    r.setReviewedAt(now);
                    reportRepository.update(r);
                }
            }
        }
    }

    @Override
    public void banClassroom(int classroomId, int ownerId, String reason) {
        User owner = requirePlatformOwner(ownerId);
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        banClassroomInternal(classroom, owner, reason);
    }

    private void banClassroomInternal(Classroom classroom, User owner, String reason) {
        String cleanReason = (reason != null && !reason.trim().isEmpty())
                ? reason.trim()
                : "Banned by platform owner after moderation review.";
        classroom.setBanned(true);
        classroom.setBanReason(cleanReason.length() > 500 ? cleanReason.substring(0, 500) : cleanReason);
        classroom.setBannedAt(new Date());
        classroom.setBannedBy(owner);
        classroom.setUpdatedAt(new Date());
        classroomRepository.update(classroom);

        if (classroom.getOwner() != null && classroom.getOwner().getId() != null) {
            notificationService.createNotification(
                    classroom.getOwner().getId(),
                    "Classroom Banned: " + classroom.getClassName(),
                    "Your classroom \"" + classroom.getClassName() + "\" was banned by the Owner. Reason: " + classroom.getBanReason(),
                    "/dashboard",
                    "fas fa-ban text-danger",
                    "WARNING"
            );
        }
    }

    @Override
    public void unbanClassroom(int classroomId, int ownerId) {
        requirePlatformOwner(ownerId);
        Classroom classroom = classroomRepository.findById(classroomId);
        if (classroom == null) {
            throw new IllegalArgumentException("Classroom not found.");
        }
        classroom.setBanned(false);
        classroom.setBanReason(null);
        classroom.setBannedAt(null);
        classroom.setBannedBy(null);
        classroom.setUpdatedAt(new Date());
        classroomRepository.update(classroom);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ClassroomDto> getBannedClassrooms() {
        List<Classroom> all = classroomRepository.findAll();
        if (all == null) return new ArrayList<>();
        return all.stream()
                .filter(Classroom::isBanned)
                .map(classroomMapper::toDto)
                .collect(Collectors.toList());
    }

    @Override
    public void banUserAccount(int targetUserId, int ownerId, String reason) {
        requirePlatformOwner(ownerId);
        if (targetUserId == ownerId) {
            throw new IllegalArgumentException("You cannot ban your own account.");
        }
        User target = userRepository.findById(targetUserId);
        if (target == null) {
            throw new IllegalArgumentException("Target user not found.");
        }
        if (target.getDefaultRole() == User.DefaultRole.OWNER) {
            throw new AccessDeniedException("Owner accounts cannot be banned here.");
        }
        String cleanReason = (reason != null && !reason.trim().isEmpty())
                ? reason.trim()
                : "Account banned by Owner.";
        target.setActive(false);
        target.setBanReason(cleanReason.length() > 500 ? cleanReason.substring(0, 500) : cleanReason);
        target.setBannedAt(new Date());
        target.setUpdatedAt(new Date());
        userRepository.update(target);
    }

    @Override
    public void unbanUserAccount(int targetUserId, int ownerId) {
        requirePlatformOwner(ownerId);
        User target = userRepository.findById(targetUserId);
        if (target == null) {
            throw new IllegalArgumentException("Target user not found.");
        }
        target.setActive(true);
        target.setBanReason(null);
        target.setBannedAt(null);
        target.setUpdatedAt(new Date());
        userRepository.update(target);
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserDto> getActiveNonOwnerUsers() {
        List<User> all = userRepository.findAll();
        if (all == null) return new ArrayList<>();
        return all.stream()
                .filter(u -> u.isActive() && u.getDefaultRole() != User.DefaultRole.OWNER)
                .map(userMapper::toDto)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserDto> getBannedUsers() {
        List<User> all = userRepository.findAll();
        if (all == null) return new ArrayList<>();
        return all.stream()
                .filter(u -> !u.isActive())
                .map(userMapper::toDto)
                .collect(Collectors.toList());
    }
}
