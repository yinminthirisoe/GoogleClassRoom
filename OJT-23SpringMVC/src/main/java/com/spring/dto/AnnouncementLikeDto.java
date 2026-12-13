package com.spring.dto;

import lombok.*;

import java.io.Serializable;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AnnouncementLikeDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private Integer announcementId;
    private UserDto user;
}
