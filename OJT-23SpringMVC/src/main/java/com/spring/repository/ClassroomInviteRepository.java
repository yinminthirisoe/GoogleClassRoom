package com.spring.repository;

import com.spring.model.ClassroomInvite;
import java.util.List;

public interface ClassroomInviteRepository {
    void save(ClassroomInvite invite);
    void update(ClassroomInvite invite);
    ClassroomInvite findById(int id);
    List<ClassroomInvite> findByRecipientId(int recipientId);
    List<ClassroomInvite> findPendingByRecipientId(int recipientId);
    List<ClassroomInvite> findBySenderId(int senderId);
    ClassroomInvite findPendingByClassroomAndRecipient(int classroomId, int recipientId);
}
