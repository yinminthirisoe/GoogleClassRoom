# Google Classroom Web Application (Spring MVC + Hibernate & JPA)

A complete Google Classroom clone built with **Spring MVC 5.3**, **Hibernate ORM 5.6**, **JPA Annotations**, and **MySQL**, adhering to standard Enterprise Architecture Flow:
**Browser (JSP) → Controller → Service (@Transactional) → Mapper (DTO ↔ Entity) → Repository (Hibernate Session) → MySQL Database**.

---

## 📸 Implemented Screens (Matching Mockup)
1. **Login Page** (`/login`) — Split card layout with branding, validation, and session management.
2. **Dashboard** (`/dashboard`) — Welcome banner, user stats, grid of enrolled/created classrooms, floating action button (+).
3. **Classroom View** (`/classroom/{id}`) — Class banner with customizable colors, Class Code with one-click clipboard copy, and 4 tabs (Stream, Classwork, People, Grades).
4. **Create Classroom** (`/classroom/create`) — Modal form with auto-generated class code.
5. **Create Assignment** (`/classroom/{id}/classwork/create`) — Title, instructions, points, due date, status (Draft/Posted/Scheduled).
6. **Student Assignment View** (`/classwork/{id}`) — View instructions, attachments, submit answers, and turn in.
7. **View Submissions** (`/classwork/{id}/submissions`) — Teacher overview of turned-in assignments.
8. **Grade Work** (`/submission/{id}`) — Teacher scoring panel with points and private feedback.
9. **Stream & Announcements** — Post announcements, like/unlike toggle, and nested class comments.
10. **People Tab** (`people.jsp`) — Teachers and Students list, invite code modal.

---

## 🛠️ Technology Stack
- **Backend Framework:** Spring Framework 5.3.39 (Spring MVC, Spring ORM, Spring TX)
- **ORM / Persistence:** Hibernate Core 5.6.15.Final + Jakarta Persistence API
- **Database:** MySQL 8.0 (`google_classroom_db`)
- **Driver:** MySQL Connector/J 8.3.0
- **View Layer:** JSP 2.3 + JSTL 1.2
- **UI Framework:** Bootstrap 5.3.2 + Font Awesome 6.5 + Google Poppins Font
- **File Upload:** Apache Commons FileUpload + Commons IO
- **Utilities:** Project Lombok, Hibernate Validator 6.2

---

## 📂 Project Architecture Flow

```
Browser (JSP)
    ↓
Controller
    ↓
Service (@Transactional)
    ↓
Mapper (DTO ↔ Entity)
    ↓
Repository (Hibernate Session)
    ↓
MySQL Database
```

### Package Structure:

```
src/main/java/com/spring/
├── model/                     # 11 Hibernate JPA Entities (Database Tables)
│   ├── User.java, Classroom.java, ClassMember.java, Topic.java,
│   ├── GradeCategory.java, Classwork.java, Announcement.java,
│   ├── AnnouncementLike.java, Submission.java, Attachment.java, Comment.java
│
├── dto/                       # Data Transfer Objects (DTO Layer)
│   ├── UserDto, ClassroomDto, ClassMemberDto, TopicDto,
│   ├── GradeCategoryDto, ClassworkDto, AnnouncementDto,
│   ├── AnnouncementLikeDto, SubmissionDto, AttachmentDto, CommentDto
│
├── mapper/                    # Mapper Layer (DTO ↔ Entity Conversion)
│   ├── UserMapper, ClassroomMapper, ClassMemberMapper, TopicMapper,
│   ├── GradeCategoryMapper, ClassworkMapper, AnnouncementMapper,
│   ├── AnnouncementLikeMapper, SubmissionMapper, AttachmentMapper, CommentMapper
│
├── repository/                # Repository Layer (Hibernate Session Persistence)
│   ├── UserRepository, ClassroomRepository, ClassMemberRepository,
│   ├── TopicRepository, GradeCategoryRepository, ClassworkRepository,
│   ├── AnnouncementRepository, AnnouncementLikeRepository,
│   ├── SubmissionRepository, AttachmentRepository
│   └── impl/                  # Hibernate SessionFactory Implementations
│
├── service/                   # Service Layer (Business Logic & Transactions)
│   ├── UserService, ClassroomService, ClassMemberService,
│   ├── ClassworkService, AnnouncementService, SubmissionService,
│   ├── AttachmentService, CommentService
│   └── impl/                  # @Service & @Transactional Implementations
│
└── controller/                # Spring MVC Web Controllers (DTO-based)
    ├── AuthController.java        # Login, Register, Logout
    ├── DashboardController.java   # Home dashboard
    ├── ClassroomController.java   # Class details, join by code, tabs
    ├── ClassworkController.java   # Assignments, submissions, turn in
    ├── AnnouncementController.java# Stream announcements, likes, comments
    ├── SubmissionController.java  # Grading & teacher reviews
    └── ProfileController.java     # Profile & Settings

src/main/webapp/
├── WEB-INF/
│   ├── web.xml                # DispatcherServlet & UTF-8 Encoding filter
│   ├── spring-servlet.xml     # DataSource, SessionFactory, ViewResolver, TX
│   └── views/                 # JSP Views
│       ├── login.jsp, register.jsp
│       ├── dashboard.jsp
│       ├── classroom-detail.jsp, people.jsp
│       ├── create-classroom.jsp, create-classwork.jsp
│       ├── classwork-detail.jsp, submissions.jsp, submission-detail.jsp
│       └── profile.jsp, settings.jsp
└── resources/
    └── css/style.css          # Custom Google Classroom Purple Theme
```

---

## ⚙️ Database Configuration
In `src/main/webapp/WEB-INF/spring-servlet.xml`:
```xml
<bean id="dataSource" class="org.springframework.jdbc.datasource.DriverManagerDataSource">
    <property name="driverClassName" value="com.mysql.cj.jdbc.Driver"/>
    <property name="url" value="jdbc:mysql://localhost:3306/google_classroom_db?useSSL=false&amp;serverTimezone=UTC&amp;allowPublicKeyRetrieval=true"/>
    <property name="username" value="root"/>
    <property name="password" value="12345"/>
</bean>
```

---

## 🧪 Sample Data for Testing
Import `sample_data.sql` into MySQL to pre-populate:
- Users (Teacher & Student demo accounts)
- Sample Classrooms
- Sample Assignments, Announcements, Comments & Submissions
