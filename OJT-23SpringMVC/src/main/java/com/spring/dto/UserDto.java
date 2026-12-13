package com.spring.dto;

import com.spring.model.User.DefaultRole;
import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private String name;
    private String email;
    private String password;
    private String profileImage;
    private DefaultRole defaultRole = DefaultRole.STUDENT;
    private Boolean isActive = true;
    private String banReason;
    private Date bannedAt;
    private Date createdAt;
    private Date updatedAt;

    public boolean isActive() {
        return Boolean.TRUE.equals(isActive);
    }

    public void setActive(boolean active) {
        this.isActive = active;
    }
}
