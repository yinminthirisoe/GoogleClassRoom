package com.spring.repository;

import com.spring.model.Comment;
import java.util.List;

public interface CommentRepository {
    void save(Comment comment);
    Comment findById(int id);
    List<Comment> findByAnnouncementId(int announcementId);
    List<Comment> findByClassworkId(int classworkId);
    void delete(int id);
}
