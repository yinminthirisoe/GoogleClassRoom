package com.spring.service;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationListener;
import org.springframework.context.event.ContextRefreshedEvent;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;
import java.sql.Connection;
import java.sql.Statement;

/**
 * Ensures existing MySQL columns are widened to match updated JPA entity definitions
 * since Hibernate hbm2ddl.auto=update does not automatically alter existing column lengths/precisions.
 */
@Component
public class SchemaMigrationInitializer implements ApplicationListener<ContextRefreshedEvent> {

    @Autowired
    private DataSource dataSource;

    private volatile boolean initialized = false;

    @Override
    public void onApplicationEvent(ContextRefreshedEvent event) {
        if (initialized) return;
        initialized = true;
        try (Connection conn = dataSource.getConnection(); Statement st = conn.createStatement()) {
            try {
                st.executeUpdate("ALTER TABLE classrooms MODIFY COLUMN theme_color VARCHAR(255)");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE submissions MODIFY COLUMN grade DECIMAL(10,2)");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classworks MODIFY COLUMN points DECIMAL(10,2)");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classworks ADD COLUMN cutoff_date DATETIME NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classworks ADD COLUMN late_penalty_per_day DOUBLE DEFAULT 0.0");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("UPDATE classworks SET late_penalty_per_day = 0.0 WHERE late_penalty_per_day IS NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE submissions ADD COLUMN raw_grade DECIMAL(10,2) NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE submissions ADD COLUMN late_days INT NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE submissions ADD COLUMN penalty_deducted DECIMAL(10,2) NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN max_students INT NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE announcements ADD COLUMN scheduled_at DATETIME NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classworks ADD COLUMN scheduled_at DATETIME NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE notifications ADD COLUMN is_read BOOLEAN DEFAULT FALSE");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE users MODIFY COLUMN default_role VARCHAR(20) NOT NULL DEFAULT 'STUDENT'");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN allow_student_posts BOOLEAN DEFAULT FALSE");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN class_code_enabled BOOLEAN DEFAULT TRUE");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("UPDATE classrooms SET class_code_enabled = TRUE WHERE class_code_enabled IS NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN stream_permission VARCHAR(30) DEFAULT 'COMMENT_ONLY'");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("UPDATE classrooms SET stream_permission = 'POST_AND_COMMENT' WHERE allow_student_posts = TRUE AND (stream_permission IS NULL OR stream_permission = 'COMMENT_ONLY')");
                st.executeUpdate("UPDATE classrooms SET stream_permission = 'COMMENT_ONLY' WHERE stream_permission IS NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE users ADD COLUMN ban_reason VARCHAR(500) NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE users ADD COLUMN banned_at DATETIME NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN is_banned BOOLEAN DEFAULT FALSE");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("UPDATE classrooms SET is_banned = FALSE WHERE is_banned IS NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN ban_reason VARCHAR(500) NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN banned_at DATETIME NULL");
            } catch (Exception ignored) {}
            try {
                st.executeUpdate("ALTER TABLE classrooms ADD COLUMN banned_by_id INT NULL");
            } catch (Exception ignored) {}
        } catch (Exception e) {
            e.printStackTrace();
        }
    }
}
