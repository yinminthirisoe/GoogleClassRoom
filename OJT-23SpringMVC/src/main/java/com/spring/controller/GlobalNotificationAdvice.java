package com.spring.controller;

import com.spring.dto.ClassMemberDto;
import com.spring.dto.ClassroomDto;
import com.spring.dto.NotificationItemDto;
import com.spring.dto.UserDto;
import com.spring.model.ClassMember;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomInviteService;
import com.spring.service.ClassroomService;
import com.spring.service.NotificationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ModelAttribute;

import javax.servlet.http.HttpSession;
import java.util.*;

@ControllerAdvice
public class GlobalNotificationAdvice {

    @Autowired
    private NotificationService notificationService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private ClassroomInviteService classroomInviteService;

    @ModelAttribute
    public void addNotifications(HttpSession session, Model model) {
        if (session != null) {
            UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
            if (loggedUser == null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
            if (loggedUser != null) {
                try {
                    List<NotificationItemDto> notifications = notificationService.getNotificationsForUser(loggedUser.getId());
                    List<NotificationItemDto> safeList = notifications != null ? notifications : new ArrayList<>();
                    int unreadCount = 0;
                    for (NotificationItemDto item : safeList) {
                        if (!item.isRead()) unreadCount++;
                    }
                    model.addAttribute("notifications", safeList);
                    model.addAttribute("notificationCount", unreadCount);
                    model.addAttribute("totalNotificationCount", safeList.size());
                } catch (Exception e) {
                    model.addAttribute("notifications", new ArrayList<>());
                    model.addAttribute("notificationCount", 0);
                    model.addAttribute("totalNotificationCount", 0);
                }

                try {
                    Map<Integer, ClassroomDto> ownedMap = new LinkedHashMap<>();
                    Map<Integer, ClassroomDto> teachingMap = new LinkedHashMap<>();
                    Set<Integer> archivedIds = new HashSet<>();
                    boolean isStudentAccount = loggedUser.getDefaultRole() == com.spring.model.User.DefaultRole.STUDENT;

                    List<ClassroomDto> owned = classroomService.getClassroomsByOwner(loggedUser.getId());
                    if (owned != null) {
                        for (ClassroomDto c : owned) {
                            if (c == null || c.getId() == null || c.isBanned()) continue;
                            if (c.isArchived()) {
                                archivedIds.add(c.getId());
                            } else if (!isStudentAccount) {
                                ownedMap.put(c.getId(), c);
                                teachingMap.put(c.getId(), c);
                            }
                        }
                    }

                    List<ClassMemberDto> memberships = classMemberService.getMembersByUser(loggedUser.getId());
                    if (memberships != null) {
                        for (ClassMemberDto m : memberships) {
                            ClassroomDto c = m != null ? m.getClassroom() : null;
                            if (c == null || c.getId() == null || c.isBanned()) continue;
                            if (c.isArchived()) {
                                archivedIds.add(c.getId());
                            } else if (!isStudentAccount && (m.getRole() == ClassMember.Role.OWNER || m.getRole() == ClassMember.Role.TEACHER)) {
                                teachingMap.put(c.getId(), c);
                            }
                        }
                    }

                    model.addAttribute("sidebarOwnedClassrooms", new ArrayList<>(ownedMap.values()));
                    model.addAttribute("sidebarTeachingClassrooms", new ArrayList<>(teachingMap.values()));
                    model.addAttribute("sidebarArchivedCount", archivedIds.size());
                    model.addAttribute("pendingInviteCount", classroomInviteService.getPendingInvitesForUser(loggedUser.getId()).size());
                } catch (Exception e) {
                    model.addAttribute("sidebarOwnedClassrooms", new ArrayList<>());
                    model.addAttribute("sidebarTeachingClassrooms", new ArrayList<>());
                    model.addAttribute("sidebarArchivedCount", 0);
                    model.addAttribute("pendingInviteCount", 0);
                }
            }
        }
    }
}
