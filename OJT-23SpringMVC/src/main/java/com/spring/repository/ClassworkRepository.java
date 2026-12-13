package com.spring.repository;

import com.spring.model.Classwork;
import java.time.LocalDateTime;
import java.util.List;

public interface ClassworkRepository {
    void save(Classwork classwork);
    void update(Classwork classwork);
    Classwork findById(int id);
    List<Classwork> findByClassroomId(int classroomId);
    List<Classwork> findByClassroomAndType(int classroomId, String type);
    List<Classwork> findDueScheduledClassworks(LocalDateTime now);
    void delete(int id);
}
