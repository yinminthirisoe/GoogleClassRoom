package com.spring.controller;

import com.spring.dto.NotificationItemDto;
import com.spring.dto.UserDto;
import com.spring.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.nio.charset.StandardCharsets;
import java.util.List;

@Controller
public class NotificationController {

    private static final MediaType JSON_UTF8 = new MediaType("application", "json", StandardCharsets.UTF_8);

    @Autowired
    private NotificationService notificationService;

    @PostMapping("/notifications/{id}/delete")
    @ResponseBody
    public ResponseEntity<String> deleteNotification(@PathVariable("id") String id,
                                                     HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return jsonError(HttpStatus.UNAUTHORIZED, "Unauthorized");
        }
        notificationService.deleteNotification(loggedUser.getId(), id);
        return jsonStatus(loggedUser.getId(), "deleted", true);
    }

    @PostMapping("/notifications/{id}/read")
    @ResponseBody
    public ResponseEntity<String> markAsRead(@PathVariable("id") String id,
                                             HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return jsonError(HttpStatus.UNAUTHORIZED, "Unauthorized");
        }
        notificationService.markAsRead(loggedUser.getId(), id);
        return jsonStatus(loggedUser.getId(), "read", true);
    }

    @PostMapping(value = "/notifications/mark-all-read", headers = "X-Requested-With=XMLHttpRequest")
    @ResponseBody
    public ResponseEntity<String> markAllAsReadAjax(HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return jsonError(HttpStatus.UNAUTHORIZED, "Unauthorized");
        }
        notificationService.markAllAsRead(loggedUser.getId());
        return jsonStatus(loggedUser.getId(), "markedAllRead", true);
    }

    @PostMapping("/notifications/mark-all-read")
    public String markAllAsReadRedirect(HttpServletRequest request, HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        notificationService.markAllAsRead(loggedUser.getId());
        return "redirect:" + resolveSafeRedirect(request);
    }

    @PostMapping(value = "/notifications/clear-all", headers = "X-Requested-With=XMLHttpRequest")
    @ResponseBody
    public ResponseEntity<String> clearAllNotificationsAjax(HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return jsonError(HttpStatus.UNAUTHORIZED, "Unauthorized");
        }
        notificationService.clearAllNotifications(loggedUser.getId());
        return jsonStatus(loggedUser.getId(), "clearedAll", true);
    }

    @PostMapping("/notifications/clear-all")
    public String clearAllNotificationsRedirect(HttpServletRequest request, HttpSession session) {
        UserDto loggedUser = resolveUser(session);
        if (loggedUser == null) {
            return "redirect:/login";
        }
        notificationService.clearAllNotifications(loggedUser.getId());
        return "redirect:" + resolveSafeRedirect(request);
    }

    private UserDto resolveUser(HttpSession session) {
        if (session == null) return null;
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        return loggedUser;
    }

    private ResponseEntity<String> jsonStatus(int userId, String actionKey, boolean actionVal) {
        List<NotificationItemDto> list = notificationService.getNotificationsForUser(userId);
        int totalCount = list != null ? list.size() : 0;
        int unreadCount = 0;
        if (list != null) {
            for (NotificationItemDto item : list) {
                if (!item.isRead()) unreadCount++;
            }
        }
        String json = "{\"success\":true,\"" + actionKey + "\":" + actionVal
                + ",\"unreadCount\":" + unreadCount
                + ",\"totalCount\":" + totalCount + "}";
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(JSON_UTF8);
        return new ResponseEntity<>(json, headers, HttpStatus.OK);
    }

    private ResponseEntity<String> jsonError(HttpStatus status, String message) {
        String safeMsg = message != null ? message.replace("\"", "'") : "Error";
        String json = "{\"success\":false,\"error\":\"" + safeMsg + "\"}";
        HttpHeaders headers = new HttpHeaders();
        headers.setContentType(JSON_UTF8);
        return new ResponseEntity<>(json, headers, status);
    }

    private String resolveSafeRedirect(HttpServletRequest request) {
        String referer = request != null ? request.getHeader("Referer") : null;
        if (referer != null && !referer.isEmpty()) {
            return referer;
        }
        return "/dashboard";
    }
}
