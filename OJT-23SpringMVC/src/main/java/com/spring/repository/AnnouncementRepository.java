package com.spring.repository;

import com.spring.model.Announcement;
import java.time.LocalDateTime;
import java.util.List;

public interface AnnouncementRepository {
    void save(Announcement announcement);
    void update(Announcement announcement);
    Announcement findById(int id);
    List<Announcement> findByClassroomId(int classroomId);
    List<Announcement> findDueScheduledAnnouncements(LocalDateTime now);
    void delete(int id);
}
