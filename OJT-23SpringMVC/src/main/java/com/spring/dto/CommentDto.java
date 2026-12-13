package com.spring.dto;

import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class CommentDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private UserDto user;
    private Integer announcementId;
    private Integer classworkId;
    private Integer submissionId;
    private String commentText;
    private Date createdAt;
    private Date updatedAt;
}
