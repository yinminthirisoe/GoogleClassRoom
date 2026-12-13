package com.spring.controller;

import com.spring.dto.ClassroomDto;
import com.spring.dto.UserDto;
import com.spring.model.User;
import com.spring.service.ClassroomService;
import com.spring.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.util.List;

@Controller
public class AuthController {

    @Autowired
    private UserService userService;

    @Autowired
    private ClassroomService classroomService;

    @Autowired(required = false)
    private MessageSource messageSource;

    private String msg(String code, String fallback) {
        if (messageSource != null) {
            return messageSource.getMessage(code, null, fallback, LocaleContextHolder.getLocale());
        }
        return fallback;
    }

    // GET / or /welcome → show welcome.jsp (landing welcome page with public classes and login/register modal dialogs)
    @GetMapping({"/", "/welcome"})
    public String welcome(@RequestParam(value = "loginError", required = false) String loginError,
                          @RequestParam(value = "registerError", required = false) String registerError,
                          @RequestParam(value = "registered", required = false) String registered,
                          HttpSession session,
                          Model model) {
        List<ClassroomDto> publicClassrooms = classroomService.getAllActiveClassrooms();
        model.addAttribute("publicClassrooms", publicClassrooms);
        if (loginError != null) {
            model.addAttribute("loginError", msg("auth.invalidCredentials", "Invalid email or password. Please try again."));
            model.addAttribute("openLoginModal", true);
        }
        if (registerError != null) {
            model.addAttribute("registerError", registerError);
            model.addAttribute("openRegisterModal", true);
        }
        if (registered != null) {
            model.addAttribute("registerSuccess", msg("auth.registerSuccess", "Account created successfully! You can now log in."));
            model.addAttribute("openLoginModal", true);
        }
        return "welcome";
    }

    // GET /login → show login.jsp
    @GetMapping("/login")
    public String showLogin(@RequestParam(value = "banned", required = false) String banned,
                            HttpSession session, Model model) {
        if (session.getAttribute("loggedUser") != null || session.getAttribute("loggedInUser") != null) {
            return "redirect:/dashboard";
        }
        if ("1".equals(banned)) {
            model.addAttribute("error", "Your account has been banned by the Owner.");
        }
        return "login";
    }

    // POST /login → validate credentials
    @PostMapping("/login")
    public String processLogin(@RequestParam(name = "email") String email,
                               @RequestParam(name = "password") String password,
                               @RequestParam(name = "source", required = false) String source,
                               HttpServletRequest request,
                               HttpSession session,
                               Model model,
                               RedirectAttributes ra) {
        UserDto existingUser = userService.getUserByEmail(email);
        if (existingUser != null && !existingUser.isActive()) {
            String banMsg = "Your account has been banned"
                    + (existingUser.getBanReason() != null && !existingUser.getBanReason().trim().isEmpty()
                    ? ": " + existingUser.getBanReason() : ".");
            if ("welcome".equalsIgnoreCase(source)) {
                ra.addAttribute("loginError", "1");
                return "redirect:/welcome";
            }
            model.addAttribute("error", banMsg);
            return "login";
        }
        UserDto user = userService.login(email, password);
        if (user != null) {
            session.setAttribute("loggedUser", user);
            session.setAttribute("loggedInUser", user);
            return "redirect:/dashboard";
        } else {
            if ("welcome".equalsIgnoreCase(source)) {
                ra.addAttribute("loginError", "1");
                return "redirect:/welcome";
            }
            model.addAttribute("error", msg("auth.invalidCredentials", "Invalid email or password. Please try again."));
            return "login";
        }
    }

    // GET /register → show register.jsp
    @GetMapping("/register")
    public String showRegister(HttpSession session) {
        if (session.getAttribute("loggedUser") != null || session.getAttribute("loggedInUser") != null) {
            return "redirect:/dashboard";
        }
        return "register";
    }

    // POST /register → save new user
    @PostMapping("/register")
    public String processRegister(@ModelAttribute("user") UserDto userDto,
                                  BindingResult bindingResult,
                                  @RequestParam(name = "source", required = false) String source,
                                  Model model,
                                  RedirectAttributes ra) {
        if (bindingResult.hasErrors()) {
            String invalidMsg = msg("auth.invalidForm", "Registration form has invalid input.");
            if ("welcome".equalsIgnoreCase(source)) {
                ra.addAttribute("registerError", invalidMsg);
                return "redirect:/welcome";
            }
            model.addAttribute("error", invalidMsg);
            return "register";
        }
        try {
            userService.register(userDto);

            if ("welcome".equalsIgnoreCase(source)) {
                ra.addAttribute("registered", "1");
                return "redirect:/welcome";
            }
            return "redirect:/login";
        } catch (Exception e) {
            if ("welcome".equalsIgnoreCase(source)) {
                ra.addAttribute("registerError", e.getMessage());
                return "redirect:/welcome";
            }
            model.addAttribute("error", msg("auth.registerFailed", "Registration failed: ") + e.getMessage());
            return "register";
        }
    }

    // GET /logout → invalidate session, redirect to /login
    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }
}
