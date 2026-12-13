package com.spring.repository.impl;

import com.spring.model.ClassMember;
import com.spring.repository.ClassMemberRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class ClassMemberRepositoryImpl implements ClassMemberRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(ClassMember member) {
        sessionFactory.getCurrentSession().save(member);
    }

    @Override
    public void update(ClassMember member) {
        sessionFactory.getCurrentSession().update(member);
    }

    @Override
    public ClassMember findById(int id) {
        return sessionFactory.getCurrentSession().get(ClassMember.class, id);
    }

    @Override
    public List<ClassMember> findByClassroomId(int classroomId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassMember cm WHERE cm.classroom.id = :classroomId", ClassMember.class)
                .setParameter("classroomId", classroomId)
                .list();
    }

    @Override
    public List<ClassMember> findByUserId(int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassMember cm WHERE cm.user.id = :userId", ClassMember.class)
                .setParameter("userId", userId)
                .list();
    }

    @Override
    public ClassMember findByClassroomAndUser(int classroomId, int userId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM ClassMember cm WHERE cm.classroom.id = :classroomId AND cm.user.id = :userId", ClassMember.class)
                .setParameter("classroomId", classroomId)
                .setParameter("userId", userId)
                .uniqueResult();
    }

    @Override
    public void delete(int id) {
        ClassMember member = sessionFactory.getCurrentSession().get(ClassMember.class, id);
        if (member != null) {
            sessionFactory.getCurrentSession().delete(member);
        }
    }

    @Override
    public long countByClassroomId(int classroomId) {
        Long count = sessionFactory.getCurrentSession()
                .createQuery("SELECT COUNT(cm) FROM ClassMember cm WHERE cm.classroom.id = :classroomId", Long.class)
                .setParameter("classroomId", classroomId)
                .uniqueResult();
        return count != null ? count : 0L;
    }

    @Override
    public long countStudentsByClassroomId(int classroomId) {
        Long count = sessionFactory.getCurrentSession()
                .createQuery("SELECT COUNT(cm) FROM ClassMember cm WHERE cm.classroom.id = :classroomId AND cm.role = :role", Long.class)
                .setParameter("classroomId", classroomId)
                .setParameter("role", ClassMember.Role.STUDENT)
                .uniqueResult();
        return count != null ? count : 0L;
    }
}
