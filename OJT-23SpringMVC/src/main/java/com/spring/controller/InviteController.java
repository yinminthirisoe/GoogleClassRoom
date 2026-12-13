package com.spring.controller;

import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.ClassMember;
import com.spring.service.ClassroomInviteService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpSession;

@Controller
public class InviteController {

    @Autowired
    private ClassroomInviteService classroomInviteService;

    private UserDto requireLoggedUser(HttpSession session) {
        if (session == null) return null;
        UserDto u = (UserDto) session.getAttribute("loggedUser");
        if (u == null) u = (UserDto) session.getAttribute("loggedInUser");
        return u;
    }

    // GET /invites → View received & sent class invitations
    @GetMapping("/invites")
    public String listInvites(HttpSession session, Model model) {
        UserDto loggedUser = requireLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        model.addAttribute("pendingInvites", classroomInviteService.getPendingInvitesForUser(loggedUser.getId()));
        model.addAttribute("receivedInvites", classroomInviteService.getAllInvitesForUser(loggedUser.getId()));
        model.addAttribute("sentInvites", classroomInviteService.getSentInvitesByUser(loggedUser.getId()));
        return "invites";
    }

    // POST /classroom/{id}/invite/send → Send class invite & notify recipient
    @PostMapping("/classroom/{id}/invite/send")
    public String sendInvite(@PathVariable("id") int classroomId,
                             @RequestParam("userIdentifier") String userIdentifier,
                             @RequestParam(value = "role", defaultValue = "STUDENT") String role,
                             HttpSession session,
                             RedirectAttributes ra) {
        UserDto loggedUser = requireLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        ClassMember.Role targetRole = "TEACHER".equalsIgnoreCase(role)
                ? ClassMember.Role.TEACHER
                : ClassMember.Role.STUDENT;
        try {
            classroomInviteService.sendInvite(classroomId, userIdentifier, targetRole, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Class invitation sent! The user has been notified.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/classroom/" + classroomId + "?tab=people";
    }

    // POST /invites/{inviteId}/accept → Accept invitation and join classroom
    @PostMapping("/invites/{inviteId}/accept")
    public String acceptInvite(@PathVariable("inviteId") int inviteId,
                               HttpSession session,
                               RedirectAttributes ra) {
        UserDto loggedUser = requireLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        try {
            int classroomId = classroomInviteService.acceptInvite(inviteId, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Invitation accepted! You have joined the classroom.");
            return "redirect:/classroom/" + classroomId;
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
            return "redirect:/invites";
        }
    }

    // POST /invites/{inviteId}/decline → Decline invitation
    @PostMapping("/invites/{inviteId}/decline")
    public String declineInvite(@PathVariable("inviteId") int inviteId,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto loggedUser = requireLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        try {
            classroomInviteService.declineInvite(inviteId, loggedUser.getId());
            ra.addFlashAttribute("successMsg", "Invitation declined.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/invites";
    }
}
