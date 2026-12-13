package com.spring.service;

import com.spring.model.Announcement;
import com.spring.model.ClassMember;
import com.spring.model.Classwork;
import com.spring.model.Classroom;
import com.spring.repository.AnnouncementRepository;
import com.spring.repository.ClassMemberRepository;
import com.spring.repository.ClassworkRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.Date;
import java.util.List;

/**
 * Background scheduler running every 1 minute to auto-publish SCHEDULED
 * announcements and classwork whose scheduledAt timestamp has been reached,
 * and to notify enrolled students via NotificationService.
 */
@Service
public class ScheduledPublishScheduler {

    @Autowired
    private AnnouncementRepository announcementRepository;

    @Autowired
    private ClassworkRepository classworkRepository;

    @Autowired
    private ClassMemberRepository classMemberRepository;

    @Autowired
    private NotificationService notificationService;

    @Scheduled(fixedRate = 60000)
    @Transactional
    public void publishDueScheduledItems() {
        LocalDateTime now = LocalDateTime.now();
        Date publishDate = new Date();

        publishDueAnnouncements(now, publishDate);
        publishDueClassworks(now, publishDate);
    }

    private void publishDueAnnouncements(LocalDateTime now, Date publishDate) {
        List<Announcement> dueAnnouncements = announcementRepository.findDueScheduledAnnouncements(now);
        if (dueAnnouncements == null || dueAnnouncements.isEmpty()) {
            return;
        }

        for (Announcement ann : dueAnnouncements) {
            Classroom classroom = ann.getClassroom();
            if (classroom == null || classroom.isArchived()) {
                continue;
            }

            ann.setStatus(Announcement.Status.POSTED);
            ann.setPostedAt(publishDate);
            ann.setUpdatedAt(publishDate);
            announcementRepository.update(ann);

            String preview = ann.getContent() != null ? ann.getContent().trim() : "";
            if (preview.length() > 60) {
                preview = preview.substring(0, 57) + "...";
            }
            if (preview.isEmpty()) {
                preview = "New announcement posted";
            }

            List<ClassMember> members = classMemberRepository.findByClassroomId(classroom.getId());
            if (members != null) {
                for (ClassMember member : members) {
                    if (member.getRole() == ClassMember.Role.STUDENT && member.getUser() != null) {
                        notificationService.createNotification(
                                member.getUser().getId(),
                                "Announcement in " + classroom.getClassName(),
                                preview,
                                "/classroom/" + classroom.getId() + "/stream",
                                "fas fa-bullhorn text-success",
                                "INFO"
                        );
                    }
                }
            }
        }
    }

    private void publishDueClassworks(LocalDateTime now, Date publishDate) {
        List<Classwork> dueClassworks = classworkRepository.findDueScheduledClassworks(now);
        if (dueClassworks == null || dueClassworks.isEmpty()) {
            return;
        }

        for (Classwork cw : dueClassworks) {
            Classroom classroom = cw.getClassroom();
            if (classroom == null || classroom.isArchived()) {
                continue;
            }

            cw.setStatus(Classwork.Status.POSTED);
            cw.setUpdatedAt(publishDate);
            classworkRepository.update(cw);

            String dueStr = cw.getDueDate() != null ? " • Due soon" : "";
            String message = classroom.getClassName() + dueStr;

            List<ClassMember> members = classMemberRepository.findByClassroomId(classroom.getId());
            if (members != null) {
                for (ClassMember member : members) {
                    if (member.getRole() == ClassMember.Role.STUDENT && member.getUser() != null) {
                        notificationService.createNotification(
                                member.getUser().getId(),
                                "New Classwork: " + cw.getTitle(),
                                message,
                                "/classwork/" + cw.getId(),
                                "fas fa-clipboard-list text-primary",
                                "INFO"
                        );
                    }
                }
            }
        }
    }
}
