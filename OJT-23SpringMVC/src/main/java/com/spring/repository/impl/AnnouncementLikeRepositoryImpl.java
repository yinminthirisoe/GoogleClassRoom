package com.spring.repository.impl;

import com.spring.model.AnnouncementLike;
import com.spring.repository.AnnouncementLikeRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

@Repository
public class AnnouncementLikeRepositoryImpl implements AnnouncementLikeRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(AnnouncementLike like) {
        sessionFactory.getCurrentSession().save(like);
    }

    @Override
    public void delete(int announcementId, int userId) {
        sessionFactory.getCurrentSession()
                .createQuery("DELETE FROM AnnouncementLike al WHERE al.announcement.id = :aId AND al.user.id = :uId")
                .setParameter("aId", announcementId)
                .setParameter("uId", userId)
                .executeUpdate();
    }

    @Override
    public long countByAnnouncementId(int announcementId) {
        Long count = sessionFactory.getCurrentSession()
                .createQuery("SELECT COUNT(al) FROM AnnouncementLike al WHERE al.announcement.id = :aId", Long.class)
                .setParameter("aId", announcementId)
                .uniqueResult();
        return count != null ? count : 0L;
    }

    @Override
    public AnnouncementLike findByAnnouncementAndUser(int announcementId, int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM AnnouncementLike al WHERE al.announcement.id = :aId AND al.user.id = :uId", AnnouncementLike.class)
                .setParameter("aId", announcementId)
                .setParameter("uId", userId)
                .uniqueResult();
    }
}
