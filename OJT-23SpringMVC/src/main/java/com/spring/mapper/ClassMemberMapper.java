package com.spring.mapper;

import com.spring.dto.ClassMemberDto;
import com.spring.model.ClassMember;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Component;

import java.util.ArrayList;
import java.util.List;

@Component
public class ClassMemberMapper {

    @Autowired
    private ClassroomMapper classroomMapper;

    @Autowired
    private UserMapper userMapper;

    public ClassMember toEntity(ClassMemberDto dto) {
        if (dto == null) return null;
        ClassMember entity = new ClassMember();
        entity.setId(dto.getId());
        if (dto.getClassroom() != null) {
            entity.setClassroom(classroomMapper.toEntity(dto.getClassroom()));
        }
        if (dto.getUser() != null) {
            entity.setUser(userMapper.toEntity(dto.getUser()));
        }
        entity.setRole(dto.getRole());
        entity.setJoinedAt(dto.getJoinedAt());
        return entity;
    }

    public ClassMemberDto toDto(ClassMember entity) {
        if (entity == null) return null;
        ClassMemberDto dto = new ClassMemberDto();
        dto.setId(entity.getId());
        if (entity.getClassroom() != null) {
            dto.setClassroom(classroomMapper.toDto(entity.getClassroom()));
        }
        if (entity.getUser() != null) {
            dto.setUser(userMapper.toDto(entity.getUser()));
        }
        dto.setRole(entity.getRole());
        dto.setJoinedAt(entity.getJoinedAt());
        return dto;
    }

    public List<ClassMemberDto> toDtoList(List<ClassMember> entities) {
        if (entities == null) return new ArrayList<>();
        List<ClassMemberDto> list = new ArrayList<>(entities.size());
        for (ClassMember entity : entities) {
            list.add(toDto(entity));
        }
        return list;
    }

    public List<ClassMember> toEntityList(List<ClassMemberDto> dtos) {
        if (dtos == null) return new ArrayList<>();
        List<ClassMember> list = new ArrayList<>(dtos.size());
        for (ClassMemberDto dto : dtos) {
            list.add(toEntity(dto));
        }
        return list;
    }
}
