package com.spring.controller;

import com.spring.dto.ClassMemberDto;
import com.spring.dto.UserDto;
import com.spring.service.ClassMemberService;
import com.spring.service.ClassroomService;
import com.spring.service.UserService;
import com.spring.util.StorageHelper;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.LocaleResolver;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.ServletContext;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.File;
import java.io.IOException;
import java.util.Locale;
import java.util.UUID;

@Controller
public class ProfileController {

    @Autowired
    private UserService userService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired
    private ClassMemberService classMemberService;

    @Autowired
    private ServletContext servletContext;

    @Autowired(required = false)
    private LocaleResolver localeResolver;

    @Autowired(required = false)
    private MessageSource messageSource;

    private String msg(String code, String fallback) {
        if (messageSource != null) {
            return messageSource.getMessage(code, null, fallback, LocaleContextHolder.getLocale());
        }
        return fallback;
    }

    // GET /classrooms → redirect to /dashboard or show full classes view
    @GetMapping({"/classrooms", "/classes"})
    public String showAllClassrooms(HttpSession session, Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        return "redirect:/dashboard";
    }

    // GET /profile → view & edit user profile
    @GetMapping({"/profile", "/classroom/{classroomId}/profile"})
    public String showProfile(@PathVariable(name = "classroomId", required = false) Integer pathClassroomId,
                              @RequestParam(value = "classroomId", required = false) Integer paramClassroomId,
                              HttpSession session,
                              RedirectAttributes ra,
                              Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        Integer cid = pathClassroomId != null ? pathClassroomId : paramClassroomId;
        if (cid != null && cid > 0) {
            boolean isOwner = classroomService.isOwner(cid, loggedUser.getId());
            ClassMemberDto member = classMemberService.getMember(cid, loggedUser.getId());
            if (member == null && !isOwner) {
                ra.addFlashAttribute("errorMsg", "Access denied: You are not an enrolled member of this classroom.");
                return "redirect:/dashboard";
            }
            model.addAttribute("classroom", classroomService.getClassroomById(cid));
        }

        UserDto freshUser = userService.getUserById(loggedUser.getId());
        session.setAttribute("loggedUser", freshUser);
        session.setAttribute("loggedInUser", freshUser);
        model.addAttribute("user", freshUser);
        model.addAttribute("activeTab", "profile");
        return "settings";
    }

    // POST /profile/update → update name, email, password
    @PostMapping("/profile/update")
    public String updateProfile(@RequestParam(name = "name") String name,
                                @RequestParam(name = "password", required = false) String password,
                                HttpSession session,
                                RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        UserDto user = userService.getUserById(loggedUser.getId());
        if (user != null) {
            if (name != null && !name.trim().isEmpty()) {
                user.setName(name.trim());
            }
            if (password != null && !password.trim().isEmpty()) {
                user.setPassword(password.trim());
            }
            userService.updateUser(user);
            session.setAttribute("loggedUser", user);
            session.setAttribute("loggedInUser", user);
            ra.addFlashAttribute("success", msg("profile.updateSuccess", "Profile updated successfully!"));
        }
        return "redirect:/settings?tab=profile";
    }

    // POST /profile/upload → upload avatar image
    @PostMapping("/profile/upload")
    public String uploadProfileImage(@RequestParam(name = "profileImageFile") MultipartFile file,
                                     HttpServletRequest request,
                                     HttpSession session,
                                     RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        if (file != null && !file.isEmpty()) {
            try {
                // Generate unique filename
                String originalFilename = file.getOriginalFilename();
                String baseName = originalFilename != null ? new File(originalFilename).getName() : "";
                int dotIdx = baseName.lastIndexOf('.');
                String ext = (dotIdx >= 0 && dotIdx < baseName.length() - 1) ? baseName.substring(dotIdx) : ".jpg";
                String filename = "avatar_" + loggedUser.getId() + "_" + UUID.randomUUID().toString().substring(0, 8) + ext;

                saveUploadedFile(file, request, filename);

                // Update user in DB & session
                UserDto user = userService.getUserById(loggedUser.getId());
                user.setProfileImage(filename);
                userService.updateUser(user);

                session.setAttribute("loggedUser", user);
                session.setAttribute("loggedInUser", user);
                ra.addFlashAttribute("success", msg("profile.avatarSuccess", "Profile picture updated successfully!"));
            } catch (Exception e) {
                ra.addFlashAttribute("error", msg("profile.avatarError", "Failed to upload image: ") + e.getMessage());
            }
        } else {
            ra.addFlashAttribute("error", msg("profile.avatarEmpty", "Please select an image file to upload."));
        }

        return "redirect:/settings?tab=profile";
    }

    /**
     * Saves an uploaded avatar image into private /WEB-INF/storage/uploads directory.
     */
    private void saveUploadedFile(MultipartFile file, HttpServletRequest request, String filename) throws IOException {
        StorageHelper.saveUploadedMultipart(file, request.getServletContext(), StorageHelper.DIR_UPLOADS, filename);
    }

    // GET /settings → system, appearance & profile settings
    @GetMapping("/settings")
    public String showSettings(@RequestParam(value = "tab", required = false) String tab,
                               HttpSession session,
                               Model model) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }
        UserDto freshUser = userService.getUserById(loggedUser.getId());
        if (freshUser != null) {
            loggedUser = freshUser;
            session.setAttribute("loggedUser", freshUser);
            session.setAttribute("loggedInUser", freshUser);
        }
        model.addAttribute("loggedUser", loggedUser);
        model.addAttribute("user", loggedUser);
        model.addAttribute("activeTab", "profile".equalsIgnoreCase(tab) ? "profile" : "preferences");
        return "settings";
    }

    // POST /settings/save → save notification, theme & localization settings
    @PostMapping("/settings/save")
    public String saveSettings(@RequestParam(name = "notificationsEnabled", defaultValue = "false") boolean notificationsEnabled,
                               @RequestParam(name = "emailAlerts", defaultValue = "false") boolean emailAlerts,
                               @RequestParam(name = "theme", defaultValue = "light") String theme,
                               @RequestParam(name = "language", defaultValue = "en") String language,
                               HttpServletRequest request,
                               HttpServletResponse response,
                               HttpSession session,
                               RedirectAttributes ra) {
        UserDto loggedUser = (UserDto) session.getAttribute("loggedUser");
        if (loggedUser == null && session != null) loggedUser = (UserDto) session.getAttribute("loggedInUser");
        if (loggedUser == null) {
            return "redirect:/login";
        }

        String normalizedLang = "my".equalsIgnoreCase(language) ? "my" : "en";
        String normalizedTheme = "dark".equalsIgnoreCase(theme) ? "dark" : "light";
        session.setAttribute("userTheme", normalizedTheme);
        session.setAttribute("userLanguage", normalizedLang);
        session.setAttribute("notificationsEnabled", notificationsEnabled);
        session.setAttribute("emailAlerts", emailAlerts);

        Locale targetLocale = new Locale(normalizedLang);
        if (localeResolver != null) {
            localeResolver.setLocale(request, response, targetLocale);
        }

        String savedMsg = (messageSource != null)
                ? messageSource.getMessage("settings.saveSuccess", null,
                    "my".equals(normalizedLang) ? "ဆက်တင်များကို အောင်မြင်စွာ သိမ်းဆည်းပြီးပါပြီ။" : "Settings saved successfully!",
                    targetLocale)
                : ("my".equals(normalizedLang) ? "ဆက်တင်များကို အောင်မြင်စွာ သိမ်းဆည်းပြီးပါပြီ။" : "Settings saved successfully!");

        ra.addFlashAttribute("success", savedMsg);
        return "redirect:/settings";
    }

    // POST /settings/theme → persist theme toggle to session
    @PostMapping("/settings/theme")
    @ResponseBody
    public String saveThemePreference(@RequestParam(name = "theme", defaultValue = "light") String theme,
                                      HttpSession session) {
        String normalized = "dark".equalsIgnoreCase(theme) ? "dark" : "light";
        if (session != null) {
            session.setAttribute("userTheme", normalized);
        }
        return normalized;
    }
}
