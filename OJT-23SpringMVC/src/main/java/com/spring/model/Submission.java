package com.spring.model;

import lombok.*;
import javax.persistence.*;
import java.math.BigDecimal;
import java.util.Date;

@Entity
@Table(name = "submissions", uniqueConstraints = {
    @UniqueConstraint(name = "uk_student_submission", columnNames = {"classwork_id", "student_id"})
})
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Submission {

    public enum Status { ASSIGNED, TURNED_IN, GRADED, RETURNED }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "classwork_id", nullable = false)
    private Classwork classwork;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "student_id", nullable = false)
    private User student;

    @Column(name = "answer_text", columnDefinition = "TEXT")
    private String answerText;

    @Enumerated(EnumType.STRING)
    @Column(name = "status")
    private Status status = Status.ASSIGNED;

    @Column(name = "is_late")
    private Boolean isLate = false;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "turned_in_at")
    private Date turnedInAt;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "last_turned_in_at")
    private Date lastTurnedInAt;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "unsubmitted_at")
    private Date unsubmittedAt;

    @Column(name = "grade", precision = 10, scale = 2)
    private BigDecimal grade;

    @Column(name = "raw_grade", precision = 10, scale = 2)
    private BigDecimal rawGrade;

    @Column(name = "late_days")
    private Integer lateDays;

    @Column(name = "penalty_deducted", precision = 10, scale = 2)
    private BigDecimal penaltyDeducted;

    @Column(name = "feedback", columnDefinition = "TEXT")
    private String feedback;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "graded_by")
    private User gradedBy;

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
        if (status == null) status = Status.ASSIGNED;
        if (isLate == null) isLate = false;
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = new Date();
    }

    public boolean isLate() {
        return Boolean.TRUE.equals(isLate);
    }

    public void setLate(boolean late) {
        this.isLate = late;
    }
}
