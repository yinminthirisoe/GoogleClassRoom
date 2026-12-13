package com.spring.dto;

import com.spring.model.Classroom.StreamPermission;
import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ClassroomDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private String className;
    private String section;
    private String subject;
    private String room;
    private String themeColor;
    private String themeImage;
    private String attachmentName;
    private String attachmentUrl;
    private String classCode;
    private String teacherInviteCode;
    private Boolean isArchived = false;
    private Boolean isCompleted = false;
    private Integer maxStudents;
    private Boolean allowStudentPosts = false;
    private Boolean classCodeEnabled = true;
    private StreamPermission streamPermission = StreamPermission.COMMENT_ONLY;
    private Boolean isBanned = false;
    private String banReason;
    private Date bannedAt;
    private UserDto bannedBy;
    private UserDto owner;
    private Date createdAt;
    private Date updatedAt;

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
