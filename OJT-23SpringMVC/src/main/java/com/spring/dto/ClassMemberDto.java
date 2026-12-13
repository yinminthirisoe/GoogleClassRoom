package com.spring.dto;

import com.spring.model.ClassMember.Role;
import lombok.*;

import java.io.Serializable;
import java.util.Date;

@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ClassMemberDto implements Serializable {
    private static final long serialVersionUID = 1L;

    private Integer id;
    private ClassroomDto classroom;
    private UserDto user;
    private Role role;
    private Date joinedAt;
}
