package com.spring.interceptor;

import org.springframework.web.servlet.HandlerInterceptor;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;

/**
 * Protects authenticated routes. Redirects unauthenticated users to /login.
 * Adds anti-caching headers and prevents unauthorized access to protected resources.
 */
public class AuthInterceptor implements HandlerInterceptor {

    @Override
    public boolean preHandle(HttpServletRequest request,
                             HttpServletResponse response,
                             Object handler) throws Exception {

        // Anti-caching HTTP headers so protected pages cannot be viewed via browser history or copied URLs after logout
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);

        String uri = request.getRequestURI();
        String contextPath = request.getContextPath();
        String path = (contextPath != null && !contextPath.isEmpty() && uri.startsWith(contextPath))
                ? uri.substring(contextPath.length())
                : uri;

        // Allow public static assets, theme preference endpoint, public class cover images, and auth endpoints without session
        if (path.equals("/") || path.equals("/welcome")
                || path.equals("/login") || path.startsWith("/login/")
                || path.equals("/register") || path.startsWith("/register/")
                || path.equals("/logout")
                || path.equals("/settings/theme")
                || path.startsWith("/resources/")
                || (path.startsWith("/uploads/class_img_") && !path.contains(".."))) {
            return true;
        }

        HttpSession session = request.getSession(false);
        Object loggedUser = (session != null) ? session.getAttribute("loggedUser") : null;
        if (loggedUser == null && session != null) {
            loggedUser = session.getAttribute("loggedInUser");
        }

        if (loggedUser == null) {
            // Not authenticated – immediately redirect to login
            response.sendRedirect(request.getContextPath() + "/login");
            return false;
        }

        return true;
    }
}
