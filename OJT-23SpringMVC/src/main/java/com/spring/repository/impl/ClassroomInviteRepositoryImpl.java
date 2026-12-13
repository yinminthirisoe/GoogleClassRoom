package com.spring.repository.impl;

import com.spring.model.ClassroomInvite;
import com.spring.repository.ClassroomInviteRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
@Transactional
public class ClassroomInviteRepositoryImpl implements ClassroomInviteRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(ClassroomInvite invite) {
        sessionFactory.getCurrentSession().save(invite);
    }

    @Override
    public void update(ClassroomInvite invite) {
        sessionFactory.getCurrentSession().update(invite);
    }

    @Override
    public ClassroomInvite findById(int id) {
        return sessionFactory.getCurrentSession().get(ClassroomInvite.class, id);
    }

    @Override
    public List<ClassroomInvite> findByRecipientId(int recipientId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomInvite i WHERE i.recipient.id = :rid ORDER BY i.createdAt DESC", ClassroomInvite.class)
                .setParameter("rid", recipientId)
                .list();
    }

    @Override
    public List<ClassroomInvite> findPendingByRecipientId(int recipientId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomInvite i WHERE i.recipient.id = :rid AND i.status = :st ORDER BY i.createdAt DESC", ClassroomInvite.class)
                .setParameter("rid", recipientId)
                .setParameter("st", ClassroomInvite.Status.PENDING)
                .list();
    }

    @Override
    public List<ClassroomInvite> findBySenderId(int senderId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomInvite i WHERE i.sender.id = :sid ORDER BY i.createdAt DESC", ClassroomInvite.class)
                .setParameter("sid", senderId)
                .list();
    }

    @Override
    public ClassroomInvite findPendingByClassroomAndRecipient(int classroomId, int recipientId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomInvite i WHERE i.classroom.id = :cid AND i.recipient.id = :rid AND i.status = :st", ClassroomInvite.class)
                .setParameter("cid", classroomId)
                .setParameter("rid", recipientId)
                .setParameter("st", ClassroomInvite.Status.PENDING)
                .uniqueResult();
    }
}
