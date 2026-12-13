package com.spring.repository.impl;

import com.spring.model.Submission;
import com.spring.repository.SubmissionRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.Date;
import java.util.List;

@Repository
public class SubmissionRepositoryImpl implements SubmissionRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Submission submission) {
        sessionFactory.getCurrentSession().save(submission);
    }

    @Override
    public void update(Submission submission) {
        sessionFactory.getCurrentSession().update(submission);
    }

    @Override
    public Submission findById(int id) {
        return sessionFactory.getCurrentSession().get(Submission.class, id);
    }

    @Override
    public List<Submission> findByClassworkId(int classworkId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Submission s WHERE s.classwork.id = :classworkId ORDER BY s.createdAt DESC", Submission.class)
                .setParameter("classworkId", classworkId)
                .list();
    }

    @Override
    public List<Submission> findByStudentId(int studentId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Submission s WHERE s.student.id = :studentId ORDER BY s.createdAt DESC", Submission.class)
                .setParameter("studentId", studentId)
                .list();
    }

    @Override
    public Submission findByClassworkAndStudent(int classworkId, int studentId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Submission s WHERE s.classwork.id = :classworkId AND s.student.id = :studentId", Submission.class)
                .setParameter("classworkId", classworkId)
                .setParameter("studentId", studentId)
                .uniqueResult();
    }

    @Override
    public void delete(int id) {
        Submission submission = findById(id);
        if (submission != null) {
            sessionFactory.getCurrentSession().delete(submission);
        }
    }

    @Override
    public int deleteUnsubmittedOlderThan(Date cutoffDate) {
        List<Submission> oldUnsubmitted = sessionFactory.getCurrentSession()
                .createQuery("FROM Submission s WHERE s.status = :status AND s.unsubmittedAt IS NOT NULL AND s.unsubmittedAt < :cutoff", Submission.class)
                .setParameter("status", Submission.Status.ASSIGNED)
                .setParameter("cutoff", cutoffDate)
                .list();
        int count = 0;
        for (Submission sub : oldUnsubmitted) {
            sessionFactory.getCurrentSession()
                    .createQuery("DELETE FROM Attachment a WHERE a.submission.id = :subId")
                    .setParameter("subId", sub.getId())
                    .executeUpdate();
            sessionFactory.getCurrentSession().delete(sub);
            count++;
        }
        return count;
    }
}
