package com.spring.service;

import com.spring.model.ClassMember;
import com.spring.model.ClassroomInvite;
import java.util.List;

public interface ClassroomInviteService {
    ClassroomInvite sendInvite(int classroomId, String userIdentifier, ClassMember.Role role, int senderId);
    List<ClassroomInvite> getPendingInvitesForUser(int userId);
    List<ClassroomInvite> getAllInvitesForUser(int userId);
    List<ClassroomInvite> getSentInvitesByUser(int senderId);
    int acceptInvite(int inviteId, int userId);
    void declineInvite(int inviteId, int userId);
}
