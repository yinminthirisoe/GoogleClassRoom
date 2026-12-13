package com.spring.service.impl;

import com.spring.dto.AnnouncementDto;
import com.spring.mapper.AnnouncementMapper;
import com.spring.model.Announcement;
import com.spring.model.AnnouncementLike;
import com.spring.model.Classroom;
import com.spring.model.User;
import com.spring.repository.AnnouncementLikeRepository;
import com.spring.repository.AnnouncementRepository;
import com.spring.repository.ClassroomRepository;
import com.spring.repository.UserRepository;
import com.spring.service.AnnouncementService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.context.i18n.LocaleContextHolder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class AnnouncementServiceImpl implements AnnouncementService {

    @Autowired
    private AnnouncementRepository announcementRepository;

    @Autowired
    private AnnouncementLikeRepository announcementLikeRepository;

    @Autowired
    private ClassroomRepository classroomRepository;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private AnnouncementMapper announcementMapper;

    @Autowired(required = false)
    private MessageSource messageSource;

    @Override
    @Transactional
    public void createAnnouncement(AnnouncementDto announcementDto) {
        if (announcementDto != null && announcementDto.getClassroom() != null && announcementDto.getClassroom().getId() != null) {
            assertNotArchived(classroomRepository.findById(announcementDto.getClassroom().getId()));
        }
        Announcement announcement = announcementMapper.toEntity(announcementDto);
        if (announcement.getStatus() == null) {
            announcement.setStatus(Announcement.Status.POSTED);
        }
        if (announcement.getStatus() == Announcement.Status.SCHEDULED) {
            if (announcement.getScheduledAt() == null) {
                throw new IllegalArgumentException(msg("schedule.error.missingDate", null,
                        "Please select a scheduled date and time."));
            }
            announcement.setPostedAt(null);
        } else if (announcement.getStatus() == Announcement.Status.POSTED) {
            announcement.setScheduledAt(null);
            if (announcement.getPostedAt() == null) {
                announcement.setPostedAt(new Date());
            }
        } else {
            announcement.setScheduledAt(null);
            announcement.setPostedAt(null);
        }
        announcement.setCreatedAt(new Date());
        announcement.setUpdatedAt(new Date());
        announcementRepository.save(announcement);
    }

    @Override
    @Transactional
    public void updateAnnouncement(AnnouncementDto announcementDto) {
        Announcement existing = announcementRepository.findById(announcementDto.getId());
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
            existing.setContent(announcementDto.getContent());
            if (announcementDto.getStatus() != null) {
                existing.setStatus(announcementDto.getStatus());
            }
            existing.setUpdatedAt(new Date());
            announcementRepository.update(existing);
        }
    }

    @Override
    @Transactional
    public void deleteAnnouncement(int id) {
        Announcement existing = announcementRepository.findById(id);
        if (existing != null) {
            assertNotArchived(existing.getClassroom());
        }
        announcementRepository.delete(id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<AnnouncementDto> getAnnouncementsByClassroom(int classroomId) {
        List<Announcement> list = announcementRepository.findByClassroomId(classroomId);
        List<AnnouncementDto> dtos = announcementMapper.toDtoList(list);
        for (AnnouncementDto dto : dtos) {
            dto.setLikeCount(announcementLikeRepository.countByAnnouncementId(dto.getId()));
        }
        return dtos;
    }

    @Override
    @Transactional
    public void likeAnnouncement(int announcementId, int userId) {
        Announcement announcement = announcementRepository.findById(announcementId);
        if (announcement != null) {
            assertNotArchived(announcement.getClassroom());
        }
        AnnouncementLike existing = announcementLikeRepository.findByAnnouncementAndUser(announcementId, userId);
        if (existing == null) {
            AnnouncementLike like = new AnnouncementLike();
            User user = userRepository.findById(userId);
            like.setAnnouncement(announcement);
            like.setUser(user);
            announcementLikeRepository.save(like);
        }
    }

    @Override
    @Transactional
    public void unlikeAnnouncement(int announcementId, int userId) {
        Announcement announcement = announcementRepository.findById(announcementId);
        if (announcement != null) {
            assertNotArchived(announcement.getClassroom());
        }
        announcementLikeRepository.delete(announcementId, userId);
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
    public long getLikeCount(int announcementId) {
        return announcementLikeRepository.countByAnnouncementId(announcementId);
    }

    @Override
    @Transactional(readOnly = true)
    public AnnouncementDto getAnnouncementById(int id) {
        Announcement announcement = announcementRepository.findById(id);
        AnnouncementDto dto = announcementMapper.toDto(announcement);
        if (dto != null) {
            dto.setLikeCount(announcementLikeRepository.countByAnnouncementId(dto.getId()));
        }
        return dto;
    }
}
