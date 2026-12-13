package com.spring.repository.impl;

import com.spring.model.ClassroomReport;
import com.spring.repository.ClassroomReportRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
@Transactional
public class ClassroomReportRepositoryImpl implements ClassroomReportRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(ClassroomReport report) {
        sessionFactory.getCurrentSession().save(report);
    }

    @Override
    public void update(ClassroomReport report) {
        sessionFactory.getCurrentSession().update(report);
    }

    @Override
    public ClassroomReport findById(int id) {
        return sessionFactory.getCurrentSession().get(ClassroomReport.class, id);
    }

    @Override
    public List<ClassroomReport> findAllOrderByCreatedAtDesc() {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomReport r ORDER BY r.createdAt DESC", ClassroomReport.class)
                .list();
    }

    @Override
    public List<ClassroomReport> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassroomReport r WHERE r.classroom.id = :cid ORDER BY r.createdAt DESC", ClassroomReport.class)
                .setParameter("cid", classroomId)
                .list();
    }
}
