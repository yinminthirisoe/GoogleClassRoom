package com.spring.model;

import lombok.*;
import javax.persistence.*;
import java.util.Date;

@Entity
@Table(name = "class_members")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class ClassMember {

    public enum Role { OWNER, TEACHER, STUDENT }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "classroom_id", nullable = false)
    private Classroom classroom;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(name = "role", nullable = false)
    private Role role;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "joined_at", updatable = false)
    private Date joinedAt;

    @PrePersist
    protected void onCreate() {
        if (joinedAt == null) joinedAt = new Date();
    }
}
