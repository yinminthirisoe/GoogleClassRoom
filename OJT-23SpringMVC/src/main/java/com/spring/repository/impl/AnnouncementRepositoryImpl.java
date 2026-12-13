package com.spring.repository.impl;

import com.spring.model.Announcement;
import com.spring.repository.AnnouncementRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public class AnnouncementRepositoryImpl implements AnnouncementRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Announcement announcement) {
        sessionFactory.getCurrentSession().save(announcement);
    }

    @Override
    public void update(Announcement announcement) {
        sessionFactory.getCurrentSession().update(announcement);
    }

    @Override
    public Announcement findById(int id) {
        return sessionFactory.getCurrentSession().get(Announcement.class, id);
    }

    @Override
    public List<Announcement> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Announcement a WHERE a.classroom.id = :classroomId ORDER BY a.postedAt DESC", Announcement.class)
                .setParameter("classroomId", classroomId)
                .list();
    }

    @Override
    public List<Announcement> findDueScheduledAnnouncements(LocalDateTime now) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Announcement a WHERE a.status = :status AND a.scheduledAt IS NOT NULL AND a.scheduledAt <= :now", Announcement.class)
                .setParameter("status", Announcement.Status.SCHEDULED)
                .setParameter("now", now)
                .list();
    }

    @Override
    public void delete(int id) {
        Announcement a = findById(id);
        if (a != null) {
            sessionFactory.getCurrentSession().delete(a);
        }
    }
}
