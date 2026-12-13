package com.spring.repository;

import com.spring.model.AnnouncementLike;

public interface AnnouncementLikeRepository {
    void save(AnnouncementLike like);
    void delete(int announcementId, int userId);
    long countByAnnouncementId(int announcementId);
    AnnouncementLike findByAnnouncementAndUser(int announcementId, int userId);
}
