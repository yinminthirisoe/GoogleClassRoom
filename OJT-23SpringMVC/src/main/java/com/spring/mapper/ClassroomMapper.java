package com.spring.mapper;

import com.spring.dto.ClassroomDto;
import com.spring.model.Classroom;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class ClassroomMapper {

    @Autowired
    private UserMapper userMapper;

    public Classroom toEntity(ClassroomDto dto) {
        if (dto == null) return null;
        Classroom entity = new Classroom();
        entity.setId(dto.getId());
        entity.setClassName(dto.getClassName());
        entity.setSection(dto.getSection());
        entity.setSubject(dto.getSubject());
        entity.setRoom(dto.getRoom());
        entity.setThemeColor(dto.getThemeColor());
        entity.setThemeImage(dto.getThemeImage());
        entity.setAttachmentName(dto.getAttachmentName());
        entity.setAttachmentUrl(dto.getAttachmentUrl());
        entity.setClassCode(dto.getClassCode());
        entity.setTeacherInviteCode(dto.getTeacherInviteCode());
        entity.setArchived(dto.isArchived());
        entity.setCompleted(dto.isCompleted());
        entity.setMaxStudents(dto.getMaxStudents());
        entity.setClassCodeEnabled(dto.isClassCodeEnabled());
        entity.setStreamPermission(dto.getEffectiveStreamPermission());
        entity.setAllowStudentPosts(dto.isAllowStudentPosts());
        entity.setBanned(dto.isBanned());
        entity.setBanReason(dto.getBanReason());
        entity.setBannedAt(dto.getBannedAt());
        if (dto.getBannedBy() != null) {
            entity.setBannedBy(userMapper.toEntity(dto.getBannedBy()));
        }
        if (dto.getOwner() != null) {
            entity.setOwner(userMapper.toEntity(dto.getOwner()));
        }
        entity.setCreatedAt(dto.getCreatedAt());
        entity.setUpdatedAt(dto.getUpdatedAt());
        return entity;
    }

    public ClassroomDto toDto(Classroom entity) {
        if (entity == null) return null;
        ClassroomDto dto = new ClassroomDto();
        dto.setId(entity.getId());
        dto.setClassName(entity.getClassName());
        dto.setSection(entity.getSection());
        dto.setSubject(entity.getSubject());
        dto.setRoom(entity.getRoom());
        dto.setThemeColor(entity.getThemeColor());
        dto.setThemeImage(entity.getThemeImage());
        dto.setAttachmentName(entity.getAttachmentName());
        dto.setAttachmentUrl(entity.getAttachmentUrl());
        dto.setClassCode(entity.getClassCode());
        dto.setTeacherInviteCode(entity.getTeacherInviteCode());
        dto.setArchived(entity.isArchived());
        dto.setCompleted(entity.isCompleted());
        dto.setMaxStudents(entity.getMaxStudents());
        dto.setClassCodeEnabled(entity.isClassCodeEnabled());
        dto.setStreamPermission(entity.getEffectiveStreamPermission());
        dto.setAllowStudentPosts(entity.isAllowStudentPosts());
        dto.setBanned(entity.isBanned());
        dto.setBanReason(entity.getBanReason());
        dto.setBannedAt(entity.getBannedAt());
        if (entity.getBannedBy() != null) {
            dto.setBannedBy(userMapper.toDto(entity.getBannedBy()));
        }
        if (entity.getOwner() != null) {
            dto.setOwner(userMapper.toDto(entity.getOwner()));
        }
        dto.setCreatedAt(entity.getCreatedAt());
        dto.setUpdatedAt(entity.getUpdatedAt());
        return dto;
    }

    public List<ClassroomDto> toDtoList(List<Classroom> entities) {
        if (entities == null) return new ArrayList<>();
        List<ClassroomDto> list = new ArrayList<>(entities.size());
        for (Classroom entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<Classroom> toEntityList(List<ClassroomDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<Classroom> list = new ArrayList<>(dtos.size());
        for (ClassroomDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
