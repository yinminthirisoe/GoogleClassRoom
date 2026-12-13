package com.spring.service;

import com.spring.dto.NotificationItemDto;
import java.util.List;

public interface NotificationService {
    List<NotificationItemDto> getNotificationsForUser(int userId);
    int getUnreadNotificationCount(int userId);
    void createNotification(int userId, String title, String message, String link, String icon, String type);
    void deleteNotification(int userId, String notificationId);
    void clearAllNotifications(int userId);
    void markAsRead(int userId, String notificationId);
    void markAllAsRead(int userId);
}
