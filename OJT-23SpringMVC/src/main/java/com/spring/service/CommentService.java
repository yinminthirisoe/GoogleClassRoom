package com.spring.service;

import com.spring.dto.CommentDto;
import java.util.List;

public interface CommentService {
    void addComment(CommentDto commentDto);
    CommentDto getCommentById(int id);
    void deleteComment(int id);
    List<CommentDto> getCommentsByAnnouncement(int announcementId);
    List<CommentDto> getCommentsByClasswork(int classworkId);
}
