package com.spring.repository;

import com.spring.model.Topic;
import java.util.List;

public interface TopicRepository {
    void save(Topic topic);
    void update(Topic topic);
    Topic findById(int id);
    List<Topic> findByClassroomId(int classroomId);
    void delete(int id);
}
