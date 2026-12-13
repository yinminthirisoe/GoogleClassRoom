package com.spring.service;

import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.model.ClassroomReport;
import java.util.List;

public interface ModerationService {
    void reportClassroom(int classroomId, int reporterId, String reason);
    List<ClassroomReport> getAllReports();
    void dismissReport(int reportId, int ownerId);
    void banClassroomFromReport(int reportId, int ownerId, String customReason);
    void banClassroom(int classroomId, int ownerId, String reason);
    void unbanClassroom(int classroomId, int ownerId);
    List<ClassroomDto> getBannedClassrooms();

    void banUserAccount(int targetUserId, int ownerId, String reason);
    void unbanUserAccount(int targetUserId, int ownerId);
    List<UserDto> getActiveNonOwnerUsers();
    List<UserDto> getBannedUsers();
}
