package com.spring.repository.impl;

import com.spring.model.TeacherReview;
import com.spring.repository.TeacherReviewRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Repository
@Transactional
public class TeacherReviewRepositoryImpl implements TeacherReviewRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void saveOrUpdate(TeacherReview review) {
        sessionFactory.getCurrentSession().saveOrUpdate(review);
    }

    @Override
    public List<TeacherReview> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM TeacherReview r WHERE r.classroom.id = :cid ORDER BY r.createdAt DESC", TeacherReview.class)
                .setParameter("cid", classroomId)
                .list();
    }

    @Override
    public TeacherReview findByClassroomAndStudent(int classroomId, int studentId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM TeacherReview r WHERE r.classroom.id = :cid AND r.student.id = :sid", TeacherReview.class)
                .setParameter("cid", classroomId)
                .setParameter("sid", studentId)
                .uniqueResult();
    }
}
