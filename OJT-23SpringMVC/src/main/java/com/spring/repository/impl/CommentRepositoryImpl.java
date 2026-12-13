package com.spring.repository.impl;

import com.spring.model.Comment;
import com.spring.repository.CommentRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class CommentRepositoryImpl implements CommentRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Comment comment) {
        sessionFactory.getCurrentSession().save(comment);
    }

    @Override
    public Comment findById(int id) {
        return sessionFactory.getCurrentSession().get(Comment.class, id);
    }

    @Override
    public List<Comment> findByAnnouncementId(int announcementId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Comment c WHERE c.announcement.id = :announcementId ORDER BY c.createdAt ASC", Comment.class)
                .setParameter("announcementId", announcementId)
                .list();
    }

    @Override
    public List<Comment> findByClassworkId(int classworkId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Comment c WHERE c.classwork.id = :classworkId ORDER BY c.createdAt ASC", Comment.class)
                .setParameter("classworkId", classworkId)
                .list();
    }

    @Override
    public void delete(int id) {
        Comment comment = findById(id);
        if (comment != null) {
            sessionFactory.getCurrentSession().delete(comment);
        }
    }
}
