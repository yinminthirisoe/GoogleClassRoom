package com.spring.dto;

import com.spring.model.Announcement.Status;
import lombok.*;
import org.springframework.format.annotation.DateTimeFormat;

import java.io.Serializable;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Date;
import java.util.List;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AnnouncementDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassroomDto classroom;
    private UserDto author;
    private String content;
    private Status status = Status.POSTED;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private Date postedAt;
    @DateTimeFormat(pattern = "yyyy-MM-dd'T'HH:mm")
    private LocalDateTime scheduledAt;
    private Date createdAt;
    private Date updatedAt;
    private List<CommentDto> comments;
    private List<AnnouncementLikeDto> likes;
    private long likeCount;

    public Date getScheduledAtAsDate() {
        if (scheduledAt == null) return null;
        return Date.from(scheduledAt.atZone(ZoneId.systemDefault()).toInstant());
    }

    public String getScheduledAtFormatted() {
        if (scheduledAt == null) return "";
        return scheduledAt.format(DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm"));
    }
}
