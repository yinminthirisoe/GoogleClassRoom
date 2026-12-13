package com.spring.model;

import lombok.*;
import org.springframework.format.annotation.DateTimeFormat;
import javax.persistence.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Date;

@Entity
@Table(name = "classworks")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Classwork {

    public enum Type { ASSIGNMENT, QUIZ, QUESTION, MATERIAL }
    public enum Status { DRAFT, POSTED, SCHEDULED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "classroom_id", nullable = false)
    private Classroom classroom;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "topic_id")
    private Topic topic;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "grade_category_id")
    private GradeCategory gradeCategory;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "teacher_id", nullable = false)
    private User teacher;

    @Enumerated(EnumType.STRING)
    @Column(name = "type")
    private Type type = Type.ASSIGNMENT;

    @Enumerated(EnumType.STRING)
    @Column(name = "status")
    private Status status = Status.POSTED;

    @Column(name = "title", nullable = false, length = 200)
    private String title;

    @Column(name = "instructions", columnDefinition = "TEXT")
    private String instructions;

    @Column(name = "points", precision = 10, scale = 2)
    private BigDecimal points = new BigDecimal("100.00");

    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "due_date")
    private Date dueDate;

    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    @Column(name = "cutoff_date")
    private LocalDateTime cutoffDate;

    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    @Column(name = "scheduled_at")
    private LocalDateTime scheduledAt;

    @Column(name = "late_penalty_per_day")
    private Double latePenaltyPerDay = 0.0;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "created_at", updatable = false)
    private Date createdAt;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "updated_at")
    private Date updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = new Date();
        updatedAt = new Date();
        if (type == null) type = Type.ASSIGNMENT;
        if (status == null) status = Status.POSTED;
        if (points == null) points = new BigDecimal("100.00");
        if (latePenaltyPerDay == null || latePenaltyPerDay < 0) latePenaltyPerDay = 0.0;
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = new Date();
        if (latePenaltyPerDay == null || latePenaltyPerDay < 0) latePenaltyPerDay = 0.0;
    }

    public void setPoints(Double points) {
        this.points = points != null ? BigDecimal.valueOf(points) : null;
    }

    public void setPoints(BigDecimal points) {
        this.points = points;
    }
}
