package com.spring.dto;

import com.spring.model.Classwork.Status;
import com.spring.model.Classwork.Type;
import lombok.*;
import org.springframework.format.annotation.DateTimeFormat;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ClassworkDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassroomDto classroom;
    private TopicDto topic;
    private GradeCategoryDto gradeCategory;
    private UserDto teacher;
    private Type type = Type.ASSIGNMENT;
    private Status status = Status.POSTED;
    private String title;
    private String instructions;
    private BigDecimal points = new BigDecimal("100.00");
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private Date dueDate;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime cutoffDate;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime scheduledAt;
    private Double latePenaltyPerDay = 0.0;
    private Date createdAt;
    private Date updatedAt;

    public boolean isPastCutoff() {
        return cutoffDate != null && LocalDateTime.now().isAfter(cutoffDate);
    }

    public boolean isPastDue() {
        return dueDate != null && new Date().after(dueDate);
    }

    public Date getCutoffDateAsDate() {
        if (cutoffDate == null) return null;
        return Date.from(cutoffDate.atZone(ZoneId.systemDefault()).toInstant());
    }

    public String getCutoffDateFormatted() {
        if (cutoffDate == null) return "";
        return cutoffDate.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));
    }

    public Date getScheduledAtAsDate() {
        if (scheduledAt == null) return null;
        return Date.from(scheduledAt.atZone(ZoneId.systemDefault()).toInstant());
    }

    public String getScheduledAtFormatted() {
        if (scheduledAt == null) return "";
        return scheduledAt.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));
    }
}
