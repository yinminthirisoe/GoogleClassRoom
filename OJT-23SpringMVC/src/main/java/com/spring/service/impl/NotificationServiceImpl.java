package com.spring.service.impl;

import com.spring.dto.*;
import com.spring.model.Announcement;
import com.spring.model.ClassMember;
import com.spring.model.Classwork;
import com.spring.model.Notification;
import com.spring.model.Submission;
import com.spring.model.User;
import com.spring.repository.NotificationRepository;
import com.spring.repository.UserRepository;
import com.spring.service.*;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
@Transactional
public class NotificationServiceImpl implements NotificationService {

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private ClassworkService classworkService;

    @Autowired
    private AnnouncementService announcementService;

    @Autowired
    private SubmissionService submissionService;

    @Autowired
    private NotificationRepository notificationRepository;

    @Autowired
    private UserRepository userRepository;

    @Override
    @Transactional(readOnly = true)
    public List<NotificationItemDto> getNotificationsForUser(int userId) {
        List<NotificationItemDto> notifications = buildAllNotificationsForUser(userId);
        // Limit to 20 notifications to keep dropdown crisp
        if (notifications.size() > 20) {
            return new ArrayList<>(notifications.subList(0, 20));
        }
        return notifications;
    }

    private List<NotificationItemDto> buildAllNotificationsForUser(int userId) {
        List<NotificationItemDto> notifications = new ArrayList<>();

        // Persistent DB notifications (e.g., student joined class)
        List<Notification> dbNotifs = notificationRepository.findActiveByUserId(userId);
        if (dbNotifs != null) {
            for (Notification n : dbNotifs) {
                notifications.add(NotificationItemDto.builder()
                        .id("db_" + n.getId())
                        .title(n.getTitle())
                        .message(n.getMessage())
                        .link(n.getLink() != null ? n.getLink() : "/dashboard")
                        .icon(n.getIcon() != null ? n.getIcon() : "fas fa-bell text-primary")
                        .type(n.getType() != null ? n.getType() : "INFO")
                        .timestamp(n.getCreatedAt() != null ? n.getCreatedAt() : new Date())
                        .read(n.isRead())
                        .build());
            }
        }

        Set<String> dismissedKeys = new HashSet<>();
        List<String> dismissedList = notificationRepository.findDismissedRefKeysByUserId(userId);
        if (dismissedList != null) {
            dismissedKeys.addAll(dismissedList);
        }

        Set<String> readKeys = new HashSet<>();
        List<String> readList = notificationRepository.findReadRefKeysByUserId(userId);
        if (readList != null) {
            for (String rk : readList) {
                if (rk != null && rk.startsWith("read:")) {
                    readKeys.add(rk.substring(5));
                }
            }
        }

        // Fetch classrooms where user is a member
        List<ClassMemberDto> memberships = classMemberService.getMembersByUser(userId);
        if (memberships == null) memberships = new ArrayList<>();

        // Also fetch classrooms owned by user
        List<ClassroomDto> ownedClassrooms = classroomService.getClassroomsByOwner(userId);
        if (ownedClassrooms == null) ownedClassrooms = new ArrayList<>();

        // Collect all distinct active classrooms
        Map<Integer, ClassroomDto> teacherClassroomMap = new HashMap<>();
        Map<Integer, ClassroomDto> studentClassroomMap = new HashMap<>();

        for (ClassroomDto c : ownedClassrooms) {
            if (!c.isArchived()) {
                teacherClassroomMap.put(c.getId(), c);
            }
        }

        for (ClassMemberDto m : memberships) {
            if (m.getClassroom() != null && !m.getClassroom().isArchived()) {
                if (m.getRole() == ClassMember.Role.OWNER || m.getRole() == ClassMember.Role.TEACHER) {
                    teacherClassroomMap.put(m.getClassroom().getId(), m.getClassroom());
                } else if (m.getRole() == ClassMember.Role.STUDENT) {
                    studentClassroomMap.put(m.getClassroom().getId(), m.getClassroom());
                }
            }
        }

        // 1. TEACHER / OWNER NOTIFICATIONS
        if (!teacherClassroomMap.isEmpty()) {
            for (ClassroomDto classroom : teacherClassroomMap.values()) {
                List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
                if (classworks != null) {
                    for (ClassworkDto cw : classworks) {
                        // Highlight any POSTED classworks missing a dueDate ("Due date မထည့်ရသေးပါ - [Classwork Title]")
                        if (cw.getStatus() == Classwork.Status.POSTED && cw.getDueDate() == null) {
                            notifications.add(NotificationItemDto.builder()
                                    .id("nodue_" + cw.getId())
                                    .title("Due date မထည့်ရသေးပါ - " + cw.getTitle())
                                    .message(classroom.getClassName() + " • No due date set")
                                    .link("/classroom/" + classroom.getId() + "/classwork/" + cw.getId() + "/edit")
                                    .icon("fas fa-calendar-times text-warning")
                                    .type("WARNING")
                                    .timestamp(cw.getCreatedAt() != null ? cw.getCreatedAt() : new Date())
                                    .build());
                        }

                        // Newly turned-in student submissions awaiting grading
                        List<SubmissionDto> subs = submissionService.getSubmissionsByClasswork(cw.getId());
                        if (subs != null) {
                            for (SubmissionDto sub : subs) {
                                if (sub.getStatus() == Submission.Status.TURNED_IN) {
                                    String studentName = sub.getStudent() != null ? sub.getStudent().getName() : "Student";
                                    notifications.add(NotificationItemDto.builder()
                                            .id("sub_" + sub.getId())
                                            .title(studentName + " turned in work")
                                            .message(cw.getTitle() + " • " + classroom.getClassName())
                                            .link("/submission/" + sub.getId())
                                            .icon("fas fa-file-signature text-info")
                                            .type("INFO")
                                            .timestamp(sub.getTurnedInAt() != null ? sub.getTurnedInAt() : sub.getUpdatedAt())
                                            .build());
                                }
                            }
                        }
                    }
                }
            }
        }

        // 2. STUDENT NOTIFICATIONS
        if (!studentClassroomMap.isEmpty()) {
            for (ClassroomDto classroom : studentClassroomMap.values()) {
                // Newly posted classworks
                List<ClassworkDto> classworks = classworkService.getClassworksByClassroom(classroom.getId());
                if (classworks != null) {
                    for (ClassworkDto cw : classworks) {
                        if (cw.getStatus() == Classwork.Status.POSTED) {
                            SubmissionDto sub = submissionService.getSubmissionByStudentAndClasswork(userId, cw.getId());
                            // If not turned in yet, notify
                            if (sub == null || sub.getStatus() == Submission.Status.ASSIGNED) {
                                String dueStr = cw.getDueDate() != null ? " • Due soon" : "";
                                notifications.add(NotificationItemDto.builder()
                                        .id("newcw_" + cw.getId())
                                        .title("New Classwork: " + cw.getTitle())
                                        .message(classroom.getClassName() + dueStr)
                                        .link("/classwork/" + cw.getId())
                                        .icon("fas fa-clipboard-list text-primary")
                                        .type("INFO")
                                        .timestamp(cw.getCreatedAt() != null ? cw.getCreatedAt() : new Date())
                                        .build());
                            }
                        }
                    }
                }

                // Newly posted announcements (only POSTED announcements notify students)
                List<AnnouncementDto> announcements = announcementService.getAnnouncementsByClassroom(classroom.getId());
                if (announcements != null) {
                    for (AnnouncementDto ann : announcements) {
                        if (ann.getStatus() != Announcement.Status.POSTED) {
                            continue;
                        }
                        String preview = ann.getContent();
                        if (preview != null && preview.length() > 40) {
                            preview = preview.substring(0, 37) + "...";
                        }
                        notifications.add(NotificationItemDto.builder()
                                .id("ann_" + ann.getId())
                                .title("Announcement in " + classroom.getClassName())
                                .message(preview != null ? preview : "New announcement posted")
                                .link("/classroom/" + classroom.getId() + "/stream")
                                .icon("fas fa-bullhorn text-success")
                                .type("INFO")
                                .timestamp(ann.getPostedAt() != null ? ann.getPostedAt() : ann.getCreatedAt())
                                .build());
                    }
                }
            }

            // Newly graded submissions for student
            List<SubmissionDto> studentSubs = submissionService.getSubmissionsByStudent(userId);
            if (studentSubs != null) {
                for (SubmissionDto sub : studentSubs) {
                    if (sub.getStatus() == Submission.Status.GRADED) {
                        String cwTitle = sub.getClasswork() != null ? sub.getClasswork().getTitle() : "Assignment";
                        notifications.add(NotificationItemDto.builder()
                                .id("graded_" + sub.getId())
                                .title("Grade Received: " + cwTitle)
                                .message("Grade: " + sub.getGrade() + " pts" + (sub.getFeedback() != null && !sub.getFeedback().isEmpty() ? " • Feedback added" : ""))
                                .link(sub.getClasswork() != null ? "/classwork/" + sub.getClasswork().getId() : "/dashboard")
                                .icon("fas fa-star text-warning")
                                .type("SUCCESS")
                                .timestamp(sub.getUpdatedAt() != null ? sub.getUpdatedAt() : new Date())
                                .build());
                    }
                }
            }
        }

        // Filter out dismissed dynamic notifications
        if (!dismissedKeys.isEmpty()) {
            notifications.removeIf(n -> n.getId() != null && dismissedKeys.contains(n.getId()));
        }

        // Apply read status to dynamic notifications
        if (!readKeys.isEmpty()) {
            for (NotificationItemDto item : notifications) {
                if (item.getId() != null && !item.getId().startsWith("db_") && readKeys.contains(item.getId())) {
                    item.setRead(true);
                }
            }
        }

        // Sort: WARNING items first, then by timestamp descending
        notifications.sort((a, b) -> {
            if ("WARNING".equals(a.getType()) && !"WARNING".equals(b.getType())) return -1;
            if (!"WARNING".equals(a.getType()) && "WARNING".equals(b.getType())) return 1;
            if (a.getTimestamp() == null) return 1;
            if (b.getTimestamp() == null) return -1;
            return b.getTimestamp().compareTo(a.getTimestamp());
        });

        return notifications;
    }

    @Override
    @Transactional(readOnly = true)
    public int getUnreadNotificationCount(int userId) {
        List<NotificationItemDto> list = getNotificationsForUser(userId);
        if (list == null) return 0;
        int unread = 0;
        for (NotificationItemDto item : list) {
            if (!item.isRead()) unread++;
        }
        return unread;
    }

    @Override
    @Transactional
    public void createNotification(int userId, String title, String message, String link, String icon, String type) {
        User user = userRepository.findById(userId);
        if (user == null) return;
        Notification n = Notification.builder()
                .user(user)
                .title(title)
                .message(message)
                .link(link)
                .icon(icon)
                .type(type)
                .isDismissed(false)
                .isRead(false)
                .createdAt(new Date())
                .build();
        notificationRepository.save(n);
    }

    @Override
    @Transactional
    public void deleteNotification(int userId, String notificationId) {
        if (notificationId == null || notificationId.trim().isEmpty()) return;
        String trimmedId = notificationId.trim();
        if (trimmedId.startsWith("db_")) {
            try {
                int id = Integer.parseInt(trimmedId.substring(3));
                notificationRepository.deleteByIdAndUserId(id, userId);
            } catch (NumberFormatException ignored) {}
        } else {
            User user = userRepository.findById(userId);
            if (user == null) return;
            List<String> dismissed = notificationRepository.findDismissedRefKeysByUserId(userId);
            if (dismissed == null || !dismissed.contains(trimmedId)) {
                Notification marker = Notification.builder()
                        .user(user)
                        .refKey(trimmedId)
                        .title("dismissed")
                        .isDismissed(true)
                        .isRead(true)
                        .createdAt(new Date())
                        .build();
                notificationRepository.save(marker);
            }
        }
    }

    @Override
    @Transactional
    public void clearAllNotifications(int userId) {
        List<NotificationItemDto> current = buildAllNotificationsForUser(userId);
        notificationRepository.deleteAllActiveByUserId(userId);
        User user = userRepository.findById(userId);
        if (user == null || current == null) return;
        List<String> existingDismissed = notificationRepository.findDismissedRefKeysByUserId(userId);
        Set<String> dismissedSet = existingDismissed != null ? new HashSet<>(existingDismissed) : new HashSet<>();
        for (NotificationItemDto item : current) {
            if (item.getId() != null && !item.getId().startsWith("db_") && !dismissedSet.contains(item.getId())) {
                Notification marker = Notification.builder()
                        .user(user)
                        .refKey(item.getId())
                        .title("dismissed")
                        .isDismissed(true)
                        .isRead(true)
                        .createdAt(new Date())
                        .build();
                notificationRepository.save(marker);
                dismissedSet.add(item.getId());
            }
        }
    }

    @Override
    @Transactional
    public void markAsRead(int userId, String notificationId) {
        if (notificationId == null || notificationId.trim().isEmpty()) return;
        String trimmedId = notificationId.trim();
        if (trimmedId.startsWith("db_")) {
            try {
                int id = Integer.parseInt(trimmedId.substring(3));
                notificationRepository.markAsReadByIdAndUserId(id, userId);
            } catch (NumberFormatException ignored) {}
        } else {
            User user = userRepository.findById(userId);
            if (user == null) return;
            String markerKey = "read:" + trimmedId;
            List<String> existingRead = notificationRepository.findReadRefKeysByUserId(userId);
            if (existingRead == null || !existingRead.contains(markerKey)) {
                Notification marker = Notification.builder()
                        .user(user)
                        .refKey(markerKey)
                        .title("read")
                        .isDismissed(false)
                        .isRead(true)
                        .createdAt(new Date())
                        .build();
                notificationRepository.save(marker);
            }
        }
    }

    @Override
    @Transactional
    public void markAllAsRead(int userId) {
        notificationRepository.markAllActiveAsReadByUserId(userId);
        List<NotificationItemDto> current = buildAllNotificationsForUser(userId);
        User user = userRepository.findById(userId);
        if (user == null || current == null) return;
        List<String> existingRead = notificationRepository.findReadRefKeysByUserId(userId);
        Set<String> readSet = existingRead != null ? new HashSet<>(existingRead) : new HashSet<>();
        for (NotificationItemDto item : current) {
            if (item.getId() != null && !item.getId().startsWith("db_") && !item.isRead()) {
                String markerKey = "read:" + item.getId();
                if (!readSet.contains(markerKey)) {
                    Notification marker = Notification.builder()
                            .user(user)
                            .refKey(markerKey)
                            .title("read")
                            .isDismissed(false)
                            .isRead(true)
                            .createdAt(new Date())
                            .build();
                    notificationRepository.save(marker);
                    readSet.add(markerKey);
                }
            }
        }
    }
}
