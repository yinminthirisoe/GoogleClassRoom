package com.spring.repository.impl;

import com.spring.model.Classroom;
import com.spring.repository.ClassroomRepository;
import org.hibernate.SessionFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class ClassroomRepositoryImpl implements ClassroomRepository {

    @Autowired
    private SessionFactory sessionFactory;

    @Override
    public void save(Classroom classroom) {
        sessionFactory.getCurrentSession().save(classroom);
    }

    @Override
    public void update(Classroom classroom) {
        sessionFactory.getCurrentSession().update(classroom);
    }

    @Override
    public Classroom findById(int id) {
        return sessionFactory.getCurrentSession().get(Classroom.class, id);
    }

    @Override
    public List<Classroom> findAll() {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classroom", Classroom.class)
                .list();
    }

    @Override
    public void delete(int id) {
        deleteCascade(id);
    }

    @Override
    public void deleteCascade(int classroomId) {
        org.hibernate.Session session = sessionFactory.getCurrentSession();

        // 1. announcement_likes
        session.createNativeQuery("DELETE FROM announcement_likes WHERE announcement_id IN (SELECT id FROM announcements WHERE classroom_id = :cid)")
                .setParameter("cid", classroomId).executeUpdate();

        // 2. comments (from announcements, classworks, and submissions in this classroom)
        session.createNativeQuery("DELETE FROM comments WHERE announcement_id IN (SELECT id FROM announcements WHERE classroom_id = :cid)" +
                " OR classwork_id IN (SELECT id FROM classworks WHERE classroom_id = :cid)" +
                " OR submission_id IN (SELECT s.id FROM submissions s JOIN classworks cw ON s.classwork_id = cw.id WHERE cw.classroom_id = :cid)")
                .setParameter("cid", classroomId).executeUpdate();

        // 3. attachments (from announcements, classworks, and submissions in this classroom)
        session.createNativeQuery("DELETE FROM attachments WHERE announcement_id IN (SELECT id FROM announcements WHERE classroom_id = :cid)" +
                " OR classwork_id IN (SELECT id FROM classworks WHERE classroom_id = :cid)" +
                " OR submission_id IN (SELECT s.id FROM submissions s JOIN classworks cw ON s.classwork_id = cw.id WHERE cw.classroom_id = :cid)")
                .setParameter("cid", classroomId).executeUpdate();

        // 4. submissions
        session.createNativeQuery("DELETE FROM submissions WHERE classwork_id IN (SELECT id FROM classworks WHERE classroom_id = :cid)")
                .setParameter("cid", classroomId).executeUpdate();

        // 5. classworks
        session.createNativeQuery("DELETE FROM classworks WHERE classroom_id = :cid")
                .setParameter("cid", classroomId).executeUpdate();

        // 6. announcements
        session.createNativeQuery("DELETE FROM announcements WHERE classroom_id = :cid")
                .setParameter("cid", classroomId).executeUpdate();

        // 7. topics
        session.createNativeQuery("DELETE FROM topics WHERE classroom_id = :cid")
                .setParameter("cid", classroomId).executeUpdate();

        // 8. grade_categories
        session.createNativeQuery("DELETE FROM grade_categories WHERE classroom_id = :cid")
                .setParameter("cid", classroomId).executeUpdate();

        // 9. class_members
        session.createNativeQuery("DELETE FROM class_members WHERE classroom_id = :cid")
                .setParameter("cid", classroomId).executeUpdate();

        // 9b. classroom_reports & classroom_invites (if present)
        try {
            session.createNativeQuery("DELETE FROM classroom_reports WHERE classroom_id = :cid")
                    .setParameter("cid", classroomId).executeUpdate();
        } catch (Exception ignored) {}
        try {
            session.createNativeQuery("DELETE FROM classroom_invites WHERE classroom_id = :cid")
                    .setParameter("cid", classroomId).executeUpdate();
        } catch (Exception ignored) {}

        // 10. classrooms
        session.createNativeQuery("DELETE FROM classrooms WHERE id = :cid")
                .setParameter("cid", classroomId).executeUpdate();
    }

    @Override
    public List<Classroom> findByOwner(int ownerId) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classroom c WHERE c.owner.id = :ownerId", Classroom.class)
                .setParameter("ownerId", ownerId)
                .list();
    }

    @Override
    public Classroom findByClassCode(String classCode) {
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classroom c WHERE c.classCode = :code", Classroom.class)
                .setParameter("code", classCode)
                .uniqueResult();
    }

    @Override
    public Classroom findByTeacherInviteCode(String teacherInviteCode) {
        if (teacherInviteCode == null || teacherInviteCode.trim().isEmpty()) {
            return null;
        }
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classroom c WHERE c.teacherInviteCode = :code", Classroom.class)
                .setParameter("code", teacherInviteCode.trim())
                .uniqueResult();
    }

    @Override
    public Classroom findByAttachmentUrl(String attachmentUrl) {
        if (attachmentUrl == null || attachmentUrl.trim().isEmpty()) {
            return null;
        }
        return sessionFactory.getCurrentSession()
                .createQuery("FROM Classroom c WHERE c.attachmentUrl = :url", Classroom.class)
                .setParameter("url", attachmentUrl.trim())
                .setMaxResults(1)
                .uniqueResult();
    }

    @Override
    public List<Classroom> findByMember(int memberId) {
        return sessionFactory.getCurrentSession()
                .createQuery("SELECT cm.classroom FROM ClassMember cm WHERE cm.user.id = :userId", Classroom.class)
                .setParameter("userId", memberId)
                .list();
    }
}
