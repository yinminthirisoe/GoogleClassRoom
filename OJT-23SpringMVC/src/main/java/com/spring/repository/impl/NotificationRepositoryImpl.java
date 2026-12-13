package com.spring.repository.impl;

import com.spring.model.Notification;
import com.spring.repository.NotificationRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
@Transactional
public class NotificationRepositoryImpl implements NotificationRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Notification notification) {
        sessionFactory.getCurrentSession().save(notification);
    }

    @Override
    @Transactional(readOnly = true)
    public List<Notification> findActiveByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Notification n WHERE n.user.id = :userId AND (n.isDismissed = false OR n.isDismissed IS NULL) AND (n.refKey IS NULL OR n.refKey = '') ORDER BY n.createdAt DESC", Notification.class)
                .setParameter("userId", userId)
                .list();
    }

    @Override
    @Transactional(readOnly = true)
    public List<String> findDismissedRefKeysByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("SELECT n.refKey FROM Notification n WHERE n.user.id = :userId AND n.isDismissed = true AND n.refKey IS NOT NULL", String.class)
                .setParameter("userId", userId)
                .list();
    }

    @Override
    @Transactional(readOnly = true)
    public List<String> findReadRefKeysByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("SELECT n.refKey FROM Notification n WHERE n.user.id = :userId AND (n.isDismissed = false OR n.isDismissed IS NULL) AND n.refKey LIKE 'read:%'", String.class)
                .setParameter("userId", userId)
                .list();
    }

    @Override
    public int deleteByIdAndUserId(int id, int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("DELETE FROM Notification n WHERE n.id = :id AND n.user.id = :userId")
                .setParameter("id", id)
                .setParameter("userId", userId)
                .executeUpdate();
    }

    @Override
    public int deleteAllActiveByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("DELETE FROM Notification n WHERE n.user.id = :userId AND (n.isDismissed = false OR n.isDismissed IS NULL)")
                .setParameter("userId", userId)
                .executeUpdate();
    }

    @Override
    public int markAsReadByIdAndUserId(int id, int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("UPDATE Notification n SET n.isRead = true WHERE n.id = :id AND n.user.id = :userId")
                .setParameter("id", id)
                .setParameter("userId", userId)
                .executeUpdate();
    }

    @Override
    public int markAllActiveAsReadByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("UPDATE Notification n SET n.isRead = true WHERE n.user.id = :userId AND (n.isDismissed = false OR n.isDismissed IS NULL) AND (n.refKey IS NULL OR n.refKey = '') AND (n.isRead = false OR n.isRead IS NULL)")
                .setParameter("userId", userId)
                .executeUpdate();
    }
}
