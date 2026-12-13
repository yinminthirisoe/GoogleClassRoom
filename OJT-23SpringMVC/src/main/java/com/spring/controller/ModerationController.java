package com.spring.controller;

import com.spring.dto.UserDto;
import com.spring.exception.AccessDeniedException;
import com.spring.model.ClassroomReport;
import com.spring.model.User;
import com.spring.service.ModerationService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.List;

@Controller
public class ModerationController {

    @Autowired
    private ModerationService moderationService;

    private UserDto requireLoggedUser(HttpSession session) {
        if (session == null) return null;
        UserDto u = (UserDto) session.getAttribute("loggedUser");
        if (u == null) u = (UserDto) session.getAttribute("loggedInUser");
        return u;
    }

    private UserDto requirePlatformOwner(HttpSession session) {
        UserDto u = requireLoggedUser(session);
        if (u == null) return null;
        if (u.getDefaultRole() != User.DefaultRole.OWNER) {
            throw new AccessDeniedException("Access denied: Only Owner accounts can access moderation and ban management.");
        }
        return u;
    }

    // GET /moderation → Owner Moderation, Class Reports & Ban List
    @GetMapping("/moderation")
    public String moderationDashboard(HttpSession session, Model model) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        List<ClassroomReport> reports = moderationService.getAllReports();
        long pendingCount = reports.stream().filter(r -> r.getStatus() == ClassroomReport.Status.PENDING).count();

        model.addAttribute("reports", reports);
        model.addAttribute("pendingReportCount", pendingCount);
        model.addAttribute("bannedClassrooms", moderationService.getBannedClassrooms());
        model.addAttribute("activeUsers", moderationService.getActiveNonOwnerUsers());
        model.addAttribute("bannedUsers", moderationService.getBannedUsers());
        return "moderation";
    }

    // POST /classroom/{id}/report → Any active user reports a class with a reason
    @PostMapping("/classroom/{id}/report")
    public String reportClassroom(@PathVariable("id") int classroomId,
                                  @RequestParam("reason") String reason,
                                  HttpServletRequest request,
                                  HttpSession session,
                                  RedirectAttributes ra) {
        UserDto loggedUser = requireLoggedUser(session);
        if (loggedUser == null) return "redirect:/login";

        try {
            moderationService.reportClassroom(classroomId, loggedUser.getId(), reason);
            ra.addFlashAttribute("successMsg", "Classroom reported. The Owner will review your report.");
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains("/classroom/" + classroomId)) {
            return "redirect:/classroom/" + classroomId;
        }
        return "redirect:/dashboard";
    }

    // POST /moderation/report/{reportId}/ban-class → Owner bans reported classroom
    @PostMapping("/moderation/report/{reportId}/ban-class")
    public String banClassFromReport(@PathVariable("reportId") int reportId,
                                     @RequestParam(value = "customReason", required = false) String customReason,
                                     HttpSession session,
                                     RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.banClassroomFromReport(reportId, owner.getId(), customReason);
            ra.addFlashAttribute("successMsg", "Reported classroom has been banned and added to the Ban List.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }

    // POST /moderation/report/{reportId}/dismiss → Owner dismisses report
    @PostMapping("/moderation/report/{reportId}/dismiss")
    public String dismissReport(@PathVariable("reportId") int reportId,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.dismissReport(reportId, owner.getId());
            ra.addFlashAttribute("successMsg", "Report dismissed.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }

    // POST /moderation/classroom/{id}/ban → Owner bans classroom directly
    @PostMapping("/moderation/classroom/{id}/ban")
    public String banClassroom(@PathVariable("id") int classroomId,
                               @RequestParam("reason") String reason,
                               HttpSession session,
                               RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.banClassroom(classroomId, owner.getId(), reason);
            ra.addFlashAttribute("successMsg", "Classroom has been banned.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }

    // POST /moderation/classroom/{id}/unban → Owner unbans classroom
    @PostMapping("/moderation/classroom/{id}/unban")
    public String unbanClassroom(@PathVariable("id") int classroomId,
                                 HttpSession session,
                                 RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.unbanClassroom(classroomId, owner.getId());
            ra.addFlashAttribute("successMsg", "Classroom unbanned and restored.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }

    // POST /moderation/user/{id}/ban → Owner bans Teacher or Student account
    @PostMapping("/moderation/user/{id}/ban")
    public String banUser(@PathVariable("id") int userId,
                          @RequestParam("reason") String reason,
                          HttpSession session,
                          RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.banUserAccount(userId, owner.getId(), reason);
            ra.addFlashAttribute("successMsg", "User account has been banned and added to the Ban List.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }

    // POST /moderation/user/{id}/unban → Owner unbans Teacher or Student account
    @PostMapping("/moderation/user/{id}/unban")
    public String unbanUser(@PathVariable("id") int userId,
                            HttpSession session,
                            RedirectAttributes ra) {
        UserDto owner = requirePlatformOwner(session);
        if (owner == null) return "redirect:/login";

        try {
            moderationService.unbanUserAccount(userId, owner.getId());
            ra.addFlashAttribute("successMsg", "User account unbanned successfully.");
        } catch (AccessDeniedException ade) {
            throw ade;
        } catch (Exception e) {
            ra.addFlashAttribute("errorMsg", e.getMessage());
        }
        return "redirect:/moderation";
    }
}
