package com.spring.service;

import com.spring.dto.ClassworkDto;
import java.util.List;

public interface ClassworkService {
    void createClasswork(ClassworkDto classworkDto);
    void updateClasswork(ClassworkDto classworkDto);
    void deleteClasswork(int id);
    ClassworkDto getClassworkById(int id);
    List<ClassworkDto> getClassworksByClassroom(int classroomId);
    List<ClassworkDto> getClassworksByType(int classroomId, String type);
}
