package com.spring.service;

import com.spring.dto.AnnouncementDto;
import java.util.List;

public interface AnnouncementService {
    void createAnnouncement(AnnouncementDto announcementDto);
    void updateAnnouncement(AnnouncementDto announcementDto);
    void deleteAnnouncement(int id);
    List<AnnouncementDto> getAnnouncementsByClassroom(int classroomId);
    void likeAnnouncement(int announcementId, int userId);
    void unlikeAnnouncement(int announcementId, int userId);
    long getLikeCount(int announcementId);
    AnnouncementDto getAnnouncementById(int id);
}
