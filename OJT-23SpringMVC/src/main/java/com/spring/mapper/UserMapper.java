package com.spring.mapper;

import com.spring.dto.UserDto;
import com.spring.model.User;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class UserMapper {

    public User toEntity(UserDto dto) {
        if (dto == null) return null;
        User user = new User();
        user.setId(dto.getId());
        user.setName(dto.getName());
        user.setEmail(dto.getEmail());
        user.setPassword(dto.getPassword());
        user.setProfileImage(dto.getProfileImage());
        user.setDefaultRole(dto.getDefaultRole() != null ? dto.getDefaultRole() : User.DefaultRole.STUDENT);
        user.setActive(dto.isActive());
        user.setBanReason(dto.getBanReason());
        user.setBannedAt(dto.getBannedAt());
        user.setCreatedAt(dto.getCreatedAt());
        user.setUpdatedAt(dto.getUpdatedAt());
        return user;
    }

    public UserDto toDto(User entity) {
        if (entity == null) return null;
        UserDto dto = new UserDto();
        dto.setId(entity.getId());
        dto.setName(entity.getName());
        dto.setEmail(entity.getEmail());
        dto.setPassword(entity.getPassword());
        dto.setProfileImage(entity.getProfileImage());
        dto.setDefaultRole(entity.getDefaultRole());
        dto.setActive(entity.isActive());
        dto.setBanReason(entity.getBanReason());
        dto.setBannedAt(entity.getBannedAt());
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<UserDto> toDtoList(List<User> entities) {
        if (entities == null) return new ArrayList<>();
        List<UserDto> list = new ArrayList<>(entities.size());
        for (User entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<User> toEntityList(List<UserDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<User> list = new ArrayList<>(dtos.size());
        for (UserDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
