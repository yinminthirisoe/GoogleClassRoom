package com.spring.repository.impl;

import com.spring.model.Attachment;
import com.spring.repository.AttachmentRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class AttachmentRepositoryImpl implements AttachmentRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Attachment attachment) {
        sessionFactory.getCurrentSession().save(attachment);
    }

    @Override
    public Attachment findById(int id) {
        return sessionFactory.getCurrentSession().get(Attachment.class, id);
    }

    @Override
    public List<Attachment> findByClassworkId(int classworkId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Attachment a WHERE a.classwork.id = :classworkId", Attachment.class)
                .setParameter("classworkId", classworkId)
                .list();
    }

    @Override
    public List<Attachment> findByAnnouncementId(int announcementId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Attachment a WHERE a.announcement.id = :announcementId", Attachment.class)
                .setParameter("announcementId", announcementId)
                .list();
    }

    @Override
    public List<Attachment> findBySubmissionId(int submissionId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Attachment a WHERE a.submission.id = :submissionId", Attachment.class)
                .setParameter("submissionId", submissionId)
                .list();
    }

    @Override
    public List<Attachment> findByFileUrl(String fileUrl) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Attachment a WHERE a.fileUrl = :fileUrl", Attachment.class)
                .setParameter("fileUrl", fileUrl)
                .list();
    }

    @Override
    public void delete(int id) {
        Attachment attachment = findById(id);
        if (attachment != null) {
            sessionFactory.getCurrentSession().delete(attachment);
        }
    }
}
