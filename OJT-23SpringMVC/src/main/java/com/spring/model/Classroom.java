package com.spring.model;

import lombok.*;
import javax.persistence.*;
import java.util.Date;

@Entity
@Table(name = "classrooms")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Classroom {

    public enum StreamPermission {
        POST_AND_COMMENT,
        COMMENT_ONLY,
        TEACHER_ONLY
    }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @Column(name = "class_name", nullable = false, length = 150)
    private String className;

    @Column(name = "section", length = 100)
    private String section;

    @Column(name = "subject", length = 100)
    private String subject;

    @Column(name = "room", length = 50)
    private String room;

    @Column(name = "theme_color", length = 255)
    private String themeColor;

    @Column(name = "theme_image", length = 255)
    private String themeImage;

    @Column(name = "attachment_name", length = 255)
    private String attachmentName;

    @Column(name = "attachment_url", length = 255)
    private String attachmentUrl;

    @Column(name = "class_code", nullable = false, unique = true, length = 10)
    private String classCode;

    @Column(name = "teacher_invite_code", unique = true, length = 12)
    private String teacherInviteCode;

    @Column(name = "is_archived")
    private Boolean isArchived = false;

    @Column(name = "is_completed")
    private Boolean isCompleted = false;

    @Column(name = "max_students")
    private Integer maxStudents;

    @Column(name = "allow_student_posts")
    private Boolean allowStudentPosts = false;

    @Column(name = "class_code_enabled")
    private Boolean classCodeEnabled = true;

    @Enumerated(EnumType.STRING)
    @Column(name = "stream_permission", length = 30)
    private StreamPermission streamPermission = StreamPermission.COMMENT_ONLY;

    @Column(name = "is_banned")
    private Boolean isBanned = false;

    @Column(name = "ban_reason", length = 500)
    private String banReason;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "banned_at")
    private Date bannedAt;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "banned_by_id")
    private User bannedBy;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "owner_id", nullable = false)
    private User owner;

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
        if (isArchived == null) isArchived = false;
        if (isCompleted == null) isCompleted = false;
        if (isBanned == null) isBanned = false;
        if (allowStudentPosts == null) allowStudentPosts = false;
        if (classCodeEnabled == null) classCodeEnabled = true;
        if (streamPermission == null) {
            streamPermission = Boolean.TRUE.equals(allowStudentPosts)
                    ? StreamPermission.POST_AND_COMMENT
                    : StreamPermission.COMMENT_ONLY;
        }
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = new Date();
    }

    public boolean isArchived() {
        return Boolean.TRUE.equals(isArchived);
    }

    public void setArchived(boolean archived) {
        this.isArchived = archived;
    }

    public boolean isCompleted() {
        return Boolean.TRUE.equals(isCompleted);
    }

    public void setCompleted(boolean completed) {
        this.isCompleted = completed;
    }

    public boolean isAllowStudentPosts() {
        return getEffectiveStreamPermission() == StreamPermission.POST_AND_COMMENT;
    }

    public void setAllowStudentPosts(boolean allowStudentPosts) {
        this.allowStudentPosts = allowStudentPosts;
        if (allowStudentPosts) {
            this.streamPermission = StreamPermission.POST_AND_COMMENT;
        } else if (this.streamPermission == null || this.streamPermission == StreamPermission.POST_AND_COMMENT) {
            this.streamPermission = StreamPermission.COMMENT_ONLY;
        }
    }

    public boolean isClassCodeEnabled() {
        return classCodeEnabled == null || Boolean.TRUE.equals(classCodeEnabled);
    }

    public void setClassCodeEnabled(boolean classCodeEnabled) {
        this.classCodeEnabled = classCodeEnabled;
    }

    public StreamPermission getEffectiveStreamPermission() {
        if (streamPermission != null) {
            return streamPermission;
        }
        return Boolean.TRUE.equals(allowStudentPosts)
                ? StreamPermission.POST_AND_COMMENT
                : StreamPermission.COMMENT_ONLY;
    }

    public boolean isCanStudentsPost() {
        return getEffectiveStreamPermission() == StreamPermission.POST_AND_COMMENT;
    }

    public boolean isCanStudentsComment() {
        return getEffectiveStreamPermission() != StreamPermission.TEACHER_ONLY;
    }

    public boolean isBanned() {
        return Boolean.TRUE.equals(isBanned);
    }

    public void setBanned(boolean banned) {
        this.isBanned = banned;
    }
}
