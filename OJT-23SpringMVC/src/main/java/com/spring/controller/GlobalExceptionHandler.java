package com.spring.controller;

import com.spring.exception.AccessDeniedException;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.LinkedHashMap;
import java.util.Map;

@ControllerAdvice
public class GlobalExceptionHandler {

    @ExceptionHandler(AccessDeniedException.class)
    public Object handleAccessDenied(AccessDeniedException ex,
                                     HttpServletRequest request,
                                     HttpServletResponse response) {
        response.setStatus(HttpServletResponse.SC_FORBIDDEN);
        String accept = request.getHeader("Accept");
        String xRequested = request.getHeader("X-Requested-With");
        boolean wantsJson = (accept != null && accept.contains(MediaType.APPLICATION_JSON_VALUE))
                || "XMLHttpRequest".equalsIgnoreCase(xRequested);

        if (wantsJson) {
            Map<String, Object> body = new LinkedHashMap<>();
            body.put("status", 403);
            body.put("error", "Forbidden");
            body.put("message", ex.getMessage());
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(body);
        }

        ModelAndView mav = new ModelAndView("error-403");
        mav.setStatus(HttpStatus.FORBIDDEN);
        mav.addObject("errorMessage", ex.getMessage());
        return mav;
    }
}
