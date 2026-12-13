package com.spring.repository.impl;

import com.spring.model.Classwork;
import com.spring.repository.ClassworkRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public class ClassworkRepositoryImpl implements ClassworkRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Classwork classwork) {
        sessionFactory.getCurrentSession().save(classwork);
    }

    @Override
    public void update(Classwork classwork) {
        sessionFactory.getCurrentSession().update(classwork);
    }

    @Override
    public Classwork findById(int id) {
        return sessionFactory.getCurrentSession().get(Classwork.class, id);
    }

    @Override
    public List<Classwork> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classwork c WHERE c.classroom.id = :classroomId ORDER BY c.createdAt DESC", Classwork.class)
                .setParameter("classroomId", classroomId)
                .list();
    }

    @Override
    public List<Classwork> findByClassroomAndType(int classroomId, String type) {
        Classwork.Type classworkType = Classwork.Type.valueOf(type.toUpperCase());
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classwork c WHERE c.classroom.id = :classroomId AND c.type = :type ORDER BY c.createdAt DESC", Classwork.class)
                .setParameter("classroomId", classroomId)
                .setParameter("type", classworkType)
                .list();
    }

    @Override
    public List<Classwork> findDueScheduledClassworks(LocalDateTime now) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classwork c WHERE c.status = :status AND c.scheduledAt IS NOT NULL AND c.scheduledAt <= :now", Classwork.class)
                .setParameter("status", Classwork.Status.SCHEDULED)
                .setParameter("now", now)
                .list();
    }

    @Override
    public void delete(int id) {
        Classwork classwork = findById(id);
        if (classwork != null) {
            sessionFactory.getCurrentSession().delete(classwork);
        }
    }
}
