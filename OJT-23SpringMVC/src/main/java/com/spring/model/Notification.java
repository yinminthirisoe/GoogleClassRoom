package com.spring.model;

import lombok.*;
import javax.persistence.*;
import java.util.Date;

@Entity
@Table(name = "notifications")
@Data
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Notification {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Integer id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "ref_key", length = 100)
    private String refKey;

    @Column(name = "title", nullable = false, length = 255)
    private String title;

    @Column(name = "message", length = 500)
    private String message;

    @Column(name = "link", length = 255)
    private String link;

    @Column(name = "icon", length = 100)
    private String icon;

    @Column(name = "type", length = 30)
    private String type;

    @Column(name = "is_dismissed")
    private Boolean isDismissed = false;

    @Column(name = "is_read")
    private Boolean isRead = false;

    @Temporal(TemporalType.TIMESTAMP)
    @Column(name = "created_at", updatable = false)
    private Date createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = new Date();
        if (isDismissed == null) isDismissed = false;
        if (isRead == null) isRead = false;
    }

    public boolean isDismissed() {
        return Boolean.TRUE.equals(isDismissed);
    }

    public void setDismissed(boolean dismissed) {
        this.isDismissed = dismissed;
    }

    public boolean isRead() {
        return Boolean.TRUE.equals(isRead);
    }

    public void setRead(boolean read) {
        this.isRead = read;
    }
}
