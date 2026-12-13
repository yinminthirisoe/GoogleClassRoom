package com.spring.service.impl;

import com.spring.dto.CommentDto;
import com.spring.mapper.CommentMapper;
import com.spring.model.Announcement;
import com.spring.model.Classroom;
import com.spring.model.Classwork;
import com.spring.model.Comment;
import com.spring.repository.AnnouncementRepository;
import com.spring.repository.ClassworkRepository;
import com.spring.repository.CommentRepository;
import com.spring.service.CommentService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class CommentServiceImpl implements CommentService {

    @Autowired
    private CommentRepository commentRepository;

    @Autowired
    private AnnouncementRepository announcementRepository;

    @Autowired
    private ClassworkRepository classworkRepository;

    @Autowired
    private CommentMapper commentMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void addComment(CommentDto commentDto) {
        if (commentDto != null) {
            if (commentDto.getAnnouncementId() != null) {
                Announcement ann = announcementRepository.findById(commentDto.getAnnouncementId());
                if (ann != null) {
                    assertNotArchived(ann.getClassroom());
                }
            }
            if (commentDto.getClassworkId() != null) {
                Classwork cw = classworkRepository.findById(commentDto.getClassworkId());
                if (cw != null) {
                    assertNotArchived(cw.getClassroom());
                }
            }
        }
        Comment comment = commentMapper.toEntity(commentDto);
        comment.setCreatedAt(new Date());
        comment.setUpdatedAt(new Date());
        commentRepository.save(comment);
    }

    @Override
    @Transactional(readOnly = true)
    public CommentDto getCommentById(int id) {
        return commentMapper.toDto(commentRepository.findById(id));
    }

    @Override
    @Transactional
    public void deleteComment(int id) {
        Comment existing = commentRepository.findById(id);
        if (existing != null) {
            if (existing.getAnnouncement() != null) {
                assertNotArchived(existing.getAnnouncement().getClassroom());
            }
            if (existing.getClasswork() != null) {
                assertNotArchived(existing.getClasswork().getClassroom());
            }
        }
        commentRepository.delete(id);
    }

    private void assertNotArchived(Classroom classroom) {
        if (classroom != null && classroom.isArchived()) {
            throw new IllegalStateException(msg("classroom.error.archivedReadOnly", null,
                    "This classroom is archived (read-only). Changes are not permitted."));
        }
    }

    private String msg(String key, Object[] args, String fallback) {
        if (messageSource == null) return fallback;
        return messageSource.getMessage(key, args, fallback, LocaleContextHolder.getLocale());
    }

    @Override
    @Transactional(readOnly = true)
    public List<CommentDto> getCommentsByAnnouncement(int announcementId) {
        List<Comment> list = commentRepository.findByAnnouncementId(announcementId);
        return commentMapper.toDtoList(list);
    }

    @Override
    @Transactional(readOnly = true)
    public List<CommentDto> getCommentsByClasswork(int classworkId) {
        List<Comment> list = commentRepository.findByClassworkId(classworkId);
        return commentMapper.toDtoList(list);
    }
}
