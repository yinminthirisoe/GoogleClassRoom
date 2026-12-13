package com.spring.repository.impl;

import com.spring.model.Topic;
import com.spring.repository.TopicRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class TopicRepositoryImpl implements TopicRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Topic topic) {
        sessionFactory.getCurrentSession().save(topic);
    }

    @Override
    public void update(Topic topic) {
        sessionFactory.getCurrentSession().update(topic);
    }

    @Override
    public Topic findById(int id) {
        return sessionFactory.getCurrentSession().get(Topic.class, id);
    }

    @Override
    public List<Topic> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Topic t WHERE t.classroom.id = :classroomId ORDER BY t.displayOrder ASC", Topic.class)
                .setParameter("classroomId", classroomId)
                .list();
    }

    @Override
    public void delete(int id) {
        sessionFactory.getCurrentSession()
                .createQuery("UPDATE Classwork c SET c.topic = null WHERE c.topic.id = :topicId")
                .setParameter("topicId", id)
                .executeUpdate();
        Topic topic = findById(id);
        if (topic != null) {
            sessionFactory.getCurrentSession().delete(topic);
        }
    }
}
