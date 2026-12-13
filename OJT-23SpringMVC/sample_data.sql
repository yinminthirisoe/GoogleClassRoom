-- Sample data for google_classroom_db to match the UI screens
USE `google_classroom_db`;

-- Users
INSERT INTO `users` (`id`, `name`, `email`, `password`, `default_role`, `is_active`, `created_at`) VALUES
(1, 'Dr. Win Ko', 'dr.winko@gmail.com', '123456', 'TEACHER', 1, NOW()),
(2, 'Yin Min Thiri Soe', 'yinmin@gmail.com', '123456', 'STUDENT', 1, NOW());

-- Classrooms
INSERT INTO `classrooms` (`id`, `class_name`, `section`, `subject`, `room`, `theme_color`, `class_code`, `is_archived`, `owner_id`, `created_at`) VALUES
(1, 'Computer Science', 'Section A', 'Computer Science', 'Lab 1', 'linear-gradient(135deg, #0984e3, #74b9ff)', 'CS1234', 0, 1, NOW()),
(2, 'History Class', 'Section B', 'World History', 'Room 201', 'linear-gradient(135deg, #e17055, #fab1a0)', 'HIST01', 0, 1, NOW()),
(3, 'English Class', 'Section A', 'Literature', 'Room 102', 'linear-gradient(135deg, #6c5ce7, #a29bfe)', 'ENG101', 0, 1, NOW());

-- Class Members
INSERT INTO `class_members` (`id`, `classroom_id`, `user_id`, `role`, `joined_at`) VALUES
(1, 1, 1, 'OWNER', NOW()),
(2, 1, 2, 'STUDENT', NOW()),
(3, 2, 1, 'OWNER', NOW()),
(4, 3, 1, 'OWNER', NOW());

-- Announcements
INSERT INTO `announcements` (`id`, `classroom_id`, `author_id`, `content`, `status`, `posted_at`, `created_at`) VALUES
(1, 1, 1, 'Welcome to Computer Science Class! Please check the syllabus and prepare your IDE.', 'POSTED', NOW(), NOW()),
(2, 1, 1, 'Midterm Exam Schedule: The midterm exam will be held on November 25, 2026. Please prepare well!', 'POSTED', NOW(), NOW());

-- Classworks
INSERT INTO `classworks` (`id`, `classroom_id`, `teacher_id`, `type`, `status`, `title`, `instructions`, `points`, `due_date`, `created_at`) VALUES
(1, 1, 1, 'ASSIGNMENT', 'POSTED', 'Homework 1', 'Solve the following questions:\n1. What is 2 + 2?\n2. Explain basic math and algorithms.', 100.00, '2026-11-20 23:59:59', NOW()),
(2, 1, 1, 'ASSIGNMENT', 'SCHEDULED', 'Project Report', 'Submit your midterm project documentation and system design.', 100.00, '2026-11-30 23:59:59', NOW());

-- Submissions
INSERT INTO `submissions` (`id`, `classwork_id`, `student_id`, `answer_text`, `status`, `is_late`, `turned_in_at`, `grade`, `feedback`, `graded_by`, `created_at`) VALUES
(1, 1, 2, 'Answer:\n1. 2 + 2 = 4\n2. Mathematics is the science and study of quality, structure, space, and change. Algorithms are step-by-step instructions for calculations.', 'GRADED', 0, NOW(), 95.00, 'Excellent work!', 1, NOW());

-- Comments
INSERT INTO `comments` (`id`, `user_id`, `announcement_id`, `comment_text`, `created_at`) VALUES
(1, 2, 2, 'Thank you Dr. Win Ko! We will be ready.', NOW());
