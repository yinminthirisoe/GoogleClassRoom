package com.spring.repository;

import com.spring.model.Notification;
import java.util.List;

public interface NotificationRepository {
    void save(Notification notification);
    List<Notification> findActiveByUserId(int userId);
    List<String> findDismissedRefKeysByUserId(int userId);
    List<String> findReadRefKeysByUserId(int userId);
    int deleteByIdAndUserId(int id, int userId);
    int deleteAllActiveByUserId(int userId);
    int markAsReadByIdAndUserId(int id, int userId);
    int markAllActiveAsReadByUserId(int userId);
}
