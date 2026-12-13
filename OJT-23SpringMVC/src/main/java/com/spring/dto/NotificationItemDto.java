package com.spring.dto;

import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class NotificationItemDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private String id;
    private String title;
    private String message;
    private String link;
    private String icon;
    private String type; // WARNING, INFO, SUCCESS, DANGER
    private Date timestamp;
    private boolean read;
}
