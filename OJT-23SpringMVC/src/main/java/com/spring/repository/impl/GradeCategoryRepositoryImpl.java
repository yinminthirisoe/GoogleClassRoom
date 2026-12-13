package com.spring.repository.impl;

import com.spring.model.GradeCategory;
import com.spring.repository.GradeCategoryRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class GradeCategoryRepositoryImpl implements GradeCategoryRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(GradeCategory gradeCategory) {
        sessionFactory.getCurrentSession().save(gradeCategory);
    }

    @Override
    public void update(GradeCategory gradeCategory) {
        sessionFactory.getCurrentSession().update(gradeCategory);
    }

    @Override
    public GradeCategory findById(int id) {
        return sessionFactory.getCurrentSession().get(GradeCategory.class, id);
    }

    @Override
    public List<GradeCategory> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM GradeCategory g WHERE g.classroom.id = :classroomId", GradeCategory.class)
                .setParameter("classroomId", classroomId)
                .list();
    }

    @Override
    public void delete(int id) {
        GradeCategory gc = findById(id);
        if (gc != null) {
            sessionFactory.getCurrentSession().delete(gc);
        }
    }
}
