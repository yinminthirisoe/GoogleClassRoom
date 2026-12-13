<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="todo.title" text="To-Do & Deadlines – Google Classroom"/></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@300;400;500;600;700;800&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <script>
        (function(){
            var t = localStorage.getItem('gc_theme') || document.documentElement.getAttribute('data-theme') || 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
    <style>
        .todo-tab-btn {
            font-weight: 600;
            font-size: 0.95rem;
            padding: 0.75rem 1.25rem;
            border-radius: 12px;
            color: var(--text-secondary);
            text-decoration: none;
            display: inline-flex;
            align-items: center;
            gap: 8px;
            transition: all 0.2s ease;
            background: transparent;
            border: 1px solid transparent;
        }
        .todo-tab-btn:hover {
            color: var(--text-accent);
            background: var(--primary-soft);
        }
        .todo-tab-btn.active {
            color: var(--text-accent);
            background: #BFDBFE;
            border-color: rgba(37, 99, 235, 0.3);
            box-shadow: 0 2px 8px rgba(37, 99, 235, 0.15);
        }
        .todo-card-item {
            transition: transform 0.2s ease, box-shadow 0.2s ease;
            border-radius: 14px;
            border: 1px solid var(--border-color);
            background: var(--bg-card);
            box-shadow: var(--card-shadow);
        }
        .todo-card-item:hover {
            transform: translateY(-2px);
            box-shadow: var(--card-hover);
        }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="todo"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">

    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <nav class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><spring:message code="sidebar.todo" text="To-Do"/></span>
        </nav>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToDashboard" text="Back to Dashboard"/>
        </a>
    </div>

    <!-- Header Section -->
    <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3 mb-4">
        <div>
            <h4 class="fw-bold mb-1 text-dark d-flex align-items-center gap-2">
                <i class="fas fa-clipboard-list text-primary"></i>
                <span><spring:message code="todo.unifiedHub" text="To-Do & Review Hub"/></span>
            </h4>
            <p class="text-muted small mb-0"><spring:message code="todo.subtitle" text="Track upcoming assignments, missing work, and submissions requiring review."/></p>
        </div>

        <!-- Class Filter Dropdown -->
        <div class="d-flex align-items-center gap-2">
            <label class="form-label mb-0 small text-muted fw-semibold d-none d-sm-inline"><spring:message code="todo.classFilter" text="Class:"/></label>
            <div class="dropdown">
                <button class="btn btn-sm btn-outline-secondary dropdown-toggle px-3 py-2 shadow-sm" type="button" data-bs-toggle="dropdown" style="border-radius:10px; background:var(--bg-card); color:var(--text-main);">
                    <c:choose>
                        <c:when test="${not empty filterClassroomId}">
                            <i class="fas fa-filter text-primary me-1"></i>
                            <c:set var="foundClass" value="false"/>
                            <c:forEach var="c" items="${studentClassrooms}">
                                <c:if test="${c.id == filterClassroomId}">
                                    <c:out value="${c.className}"/>
                                    <c:set var="foundClass" value="true"/>
                                </c:if>
                            </c:forEach>
                            <c:if test="${!foundClass}">
                                <c:forEach var="c" items="${teacherClassrooms}">
                                    <c:if test="${c.id == filterClassroomId}">
                                        <c:out value="${c.className}"/>
                                    </c:if>
                                </c:forEach>
                            </c:if>
                        </c:when>
                        <c:otherwise>
                            <i class="fas fa-globe text-muted me-1"></i><spring:message code="todo.allClasses" text="All Classes"/>
                        </c:otherwise>
                    </c:choose>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px; min-width:200px;">
                    <li>
                        <a class="dropdown-item ${empty filterClassroomId ? 'active fw-bold' : ''}" href="${pageContext.request.contextPath}/todo?tab=${activeTab}">
                            <i class="fas fa-globe me-2 text-muted"></i><spring:message code="todo.allClasses" text="All Classes"/>
                        </a>
                    </li>
                    <c:if test="${not empty studentClassrooms}">
                        <li><hr class="dropdown-divider my-1"></li>
                        <li class="dropdown-header text-uppercase small text-muted"><spring:message code="todo.enrolledClasses" text="Enrolled Classes"/></li>
                        <c:forEach var="c" items="${studentClassrooms}">
                            <li>
                                <a class="dropdown-item ${filterClassroomId == c.id ? 'active fw-bold' : ''}" href="${pageContext.request.contextPath}/todo?tab=${activeTab}&classroomId=${c.id}">
                                    <i class="fas fa-book-reader me-2 text-primary"></i><c:out value="${c.className}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </c:if>
                    <c:if test="${not empty teacherClassrooms}">
                        <li><hr class="dropdown-divider my-1"></li>
                        <li class="dropdown-header text-uppercase small text-muted"><spring:message code="todo.teachingClasses" text="Teaching Classes"/></li>
                        <c:forEach var="c" items="${teacherClassrooms}">
                            <li>
                                <a class="dropdown-item ${filterClassroomId == c.id ? 'active fw-bold' : ''}" href="${pageContext.request.contextPath}/todo?tab=${activeTab}&classroomId=${c.id}">
                                    <i class="fas fa-chalkboard-teacher me-2 text-success"></i><c:out value="${c.className}"/>
                                </a>
                            </li>
                        </c:forEach>
                    </c:if>
                </ul>
            </div>
        </div>
    </div>

    <!-- TABS NAVIGATION -->
    <div class="card border-0 shadow-sm mb-4" style="border-radius:16px;">
        <div class="card-body p-2 d-flex flex-wrap align-items-center gap-2">
            <!-- Assigned Tab (Visible to both Students & Teachers) -->
            <c:if test="${hasStudentClasses or hasTeacherClasses}">
                <c:set var="totalAssignedBadge" value="${(assignedCount != null ? assignedCount : 0) + (teacherAssignedCount != null ? teacherAssignedCount : 0)}"/>
                <a href="${pageContext.request.contextPath}/todo?tab=assigned${not empty filterClassroomId ? '&classroomId='.concat(filterClassroomId) : ''}"
                   class="todo-tab-btn ${activeTab == 'assigned' ? 'active' : ''}">
                    <i class="fas fa-calendar-check"></i>
                    <span><spring:message code="todo.tabAssigned" text="Assigned"/></span>
                    <span class="badge ${totalAssignedBadge > 0 ? 'bg-primary' : 'bg-light text-muted border'} rounded-pill ms-1">${totalAssignedBadge}</span>
                </a>
            </c:if>

            <!-- Student Missing / Done Tabs -->
            <c:if test="${hasStudentClasses}">
                <a href="${pageContext.request.contextPath}/todo?tab=missing${not empty filterClassroomId ? '&classroomId='.concat(filterClassroomId) : ''}"
                   class="todo-tab-btn ${activeTab == 'missing' ? 'active' : ''}">
                    <i class="fas fa-exclamation-circle text-danger"></i>
                    <span><spring:message code="todo.tabMissing" text="Missing"/></span>
                    <span class="badge ${missingCount > 0 ? 'bg-danger text-white' : 'bg-light text-muted border'} rounded-pill ms-1">${missingCount}</span>
                </a>
                <a href="${pageContext.request.contextPath}/todo?tab=done${not empty filterClassroomId ? '&classroomId='.concat(filterClassroomId) : ''}"
                   class="todo-tab-btn ${activeTab == 'done' ? 'active' : ''}">
                    <i class="fas fa-check-circle text-success"></i>
                    <span><spring:message code="todo.tabDone" text="Done"/></span>
                    <span class="badge ${doneCount > 0 ? 'bg-success text-white' : 'bg-light text-muted border'} rounded-pill ms-1">${doneCount}</span>
                </a>
            </c:if>

            <!-- Teacher Tabs Divider -->
            <c:if test="${hasStudentClasses and hasTeacherClasses}">
                <div class="vr my-1 mx-2 text-muted d-none d-sm-block"></div>
            </c:if>

            <!-- Teacher Tabs -->
            <c:if test="${hasTeacherClasses}">
                <a href="${pageContext.request.contextPath}/todo?tab=to_review${not empty filterClassroomId ? '&classroomId='.concat(filterClassroomId) : ''}"
                   class="todo-tab-btn ${activeTab == 'to_review' ? 'active' : ''}">
                    <i class="fas fa-inbox text-warning"></i>
                    <span><spring:message code="todo.tabToReview" text="To Review"/></span>
                    <span class="badge ${toReviewCount > 0 ? 'bg-warning text-dark' : 'bg-light text-muted border'} rounded-pill ms-1">${toReviewCount}</span>
                </a>
                <a href="${pageContext.request.contextPath}/todo?tab=reviewed${not empty filterClassroomId ? '&classroomId='.concat(filterClassroomId) : ''}"
                   class="todo-tab-btn ${activeTab == 'reviewed' ? 'active' : ''}">
                    <i class="fas fa-star text-info"></i>
                    <span><spring:message code="todo.tabReviewed" text="Reviewed"/></span>
                    <span class="badge ${reviewedCount > 0 ? 'bg-info text-white' : 'bg-light text-muted border'} rounded-pill ms-1">${reviewedCount}</span>
                </a>
            </c:if>
        </div>
    </div>

    <!-- TAB CONTENTS -->

    <!-- 1. ASSIGNED TAB -->
    <c:if test="${activeTab == 'assigned'}">
        <c:set var="totalAssignedTabCount" value="${(assignedCount != null ? assignedCount : 0) + (teacherAssignedCount != null ? teacherAssignedCount : 0)}"/>
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <span class="text-muted small fw-semibold"><spring:message code="todo.assignedDesc" text="Upcoming assignments and classwork assigned"/></span>
            <span class="badge bg-secondary rounded-pill">${totalAssignedTabCount} <spring:message code="todo.assignedUnit" text="tasks"/></span>
        </div>

        <c:choose>
            <c:when test="${not empty assignedTasks or not empty teacherAssignedTasks}">
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="tItem" items="${teacherAssignedTasks}">
                        <c:set var="cw" value="${tItem.classwork}"/>
                        <div class="todo-card-item p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-info-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-chalkboard-teacher text-info"></i>
                                    </div>
                                    <div>
                                        <div class="d-flex flex-wrap align-items-center gap-2 mb-1">
                                            <span class="badge bg-info-subtle text-info rounded-pill px-2 py-1" style="font-size:0.72rem;"><spring:message code="todo.teachingAssignedBadge" text="Assigned to Class"/></span>
                                            <h5 class="fw-bold mb-0">
                                                <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions" class="text-decoration-none text-dark">
                                                    <c:out value="${cw.title}"/>
                                                </a>
                                            </h5>
                                            <c:if test="${tItem.overdue}">
                                                <span class="badge bg-danger-subtle text-danger rounded-pill px-2 py-1" style="font-size:0.72rem;"><spring:message code="todo.pastDue" text="Past Due"/></span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${cw.classroom.className}"/></span>
                                            <span>•</span>
                                            <span><i class="fas fa-user-check text-success me-1"></i>${tItem.turnedInCount} / ${tItem.totalStudents} <spring:message code="classwork.turnedIn" text="Turned In"/></span>
                                            <c:if test="${tItem.ungradedCount > 0}">
                                                <span>•</span>
                                                <span class="text-warning fw-semibold">${tItem.ungradedCount} <spring:message code="classwork.ungraded" text="Ungraded"/></span>
                                            </c:if>
                                            <c:if test="${not empty cw.points}">
                                                <span>•</span>
                                                <span><i class="fas fa-award me-1 text-warning"></i>${cw.points} <spring:message code="classwork.pointsUnit" text="points"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-3 align-self-end align-self-md-center">
                                    <div class="text-sm-end">
                                        <c:choose>
                                            <c:when test="${not empty cw.dueDate}">
                                                <div class="fw-semibold text-dark" style="font-size:0.88rem;">
                                                    <i class="far fa-calendar-alt text-primary me-1"></i><spring:message code="dashboard.due" text="Due"/> <fmt:formatDate value="${cw.dueDate}" pattern="MMM d, yyyy"/>
                                                </div>
                                                <div class="text-muted small"><fmt:formatDate value="${cw.dueDate}" pattern="h:mm a"/></div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-light text-muted border px-2 py-1"><spring:message code="todo.noDueDate" text="No due date"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions" class="btn btn-sm btn-primary-gradient px-3 py-2" style="border-radius:10px;">
                                        <span><spring:message code="classwork.viewSubmissions" text="View Submissions"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                    <c:forEach var="task" items="${assignedTasks}">
                        <div class="todo-card-item p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-primary-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-file-alt text-primary"></i>
                                    </div>
                                    <div>
                                        <h5 class="fw-bold mb-1">
                                            <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="text-decoration-none text-dark">
                                                <c:out value="${task.title}"/>
                                            </a>
                                        </h5>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${task.classroom.className}"/></span>
                                            <span>•</span>
                                            <span><i class="fas fa-award me-1 text-warning"></i>${task.points} <spring:message code="classwork.pointsUnit" text="points"/></span>
                                            <c:if test="${not empty task.topic}">
                                                <span>•</span>
                                                <span class="badge bg-light text-secondary border"><c:out value="${task.topic.topicName}"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-3 align-self-end align-self-md-center">
                                    <div class="text-sm-end">
                                        <c:choose>
                                            <c:when test="${not empty task.dueDate}">
                                                <div class="fw-semibold text-dark" style="font-size:0.88rem;">
                                                    <i class="far fa-calendar-alt text-primary me-1"></i><spring:message code="dashboard.due" text="Due"/> <fmt:formatDate value="${task.dueDate}" pattern="MMM d, yyyy"/>
                                                </div>
                                                <div class="text-muted small">
                                                    <fmt:formatDate value="${task.dueDate}" pattern="h:mm a"/>
                                                </div>
                                            </c:when>
                                            <c:otherwise>
                                                <span class="badge bg-light text-muted border px-2 py-1"><spring:message code="todo.noDueDate" text="No due date"/></span>
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="btn btn-sm btn-primary-gradient px-3 py-2" style="border-radius:10px;">
                                        <span><spring:message code="todo.viewTask" text="View Task"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card border-0 shadow-sm text-center py-5" style="border-radius:20px;">
                    <div class="card-body">
                        <i class="fas fa-check-circle fa-4x text-success opacity-50 mb-3"></i>
                        <h5 class="fw-bold"><spring:message code="todo.noAssignedTitle" text="No assigned tasks!"/></h5>
                        <p class="text-muted small mb-0"><spring:message code="todo.noAssignedDesc" text="You're all caught up on upcoming assignments."/></p>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

    <!-- 2. MISSING TAB -->
    <c:if test="${activeTab == 'missing'}">
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <span class="text-danger small fw-semibold"><i class="fas fa-exclamation-triangle me-1"></i><spring:message code="todo.missingBanner" text="Assignments past their due date that have not been turned in"/></span>
            <span class="badge bg-danger rounded-pill">${missingCount} <spring:message code="todo.overdueUnit" text="overdue"/></span>
        </div>

        <c:choose>
            <c:when test="${not empty missingTasks}">
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="task" items="${missingTasks}">
                        <div class="todo-card-item p-4 border">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-danger-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-exclamation-triangle text-danger"></i>
                                    </div>
                                    <div>
                                        <div class="d-flex align-items-center gap-2">
                                            <h5 class="fw-bold mb-1">
                                                <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="text-decoration-none text-dark">
                                                    <c:out value="${task.title}"/>
                                                </a>
                                            </h5>
                                            <span class="badge bg-danger text-white rounded-pill px-2 py-1 shadow-sm" style="font-size:0.72rem;"><spring:message code="todo.tabMissing" text="Missing"/></span>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${task.classroom.className}"/></span>
                                            <span>•</span>
                                            <span><i class="fas fa-award me-1 text-warning"></i>${task.points} <spring:message code="classwork.pointsUnit" text="points"/></span>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-3 align-self-end align-self-md-center">
                                    <div class="text-sm-end">
                                        <div class="fw-bold text-danger" style="font-size:0.88rem;">
                                            <i class="far fa-clock me-1"></i><spring:message code="todo.overdueLabel" text="Overdue:"/> <fmt:formatDate value="${task.dueDate}" pattern="MMM d, yyyy h:mm a"/>
                                        </div>
                                        <div class="text-muted small"><spring:message code="todo.submitSoon" text="Submit as soon as possible"/></div>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="btn btn-sm btn-danger px-3 py-2 shadow-sm" style="border-radius:10px;">
                                        <i class="fas fa-upload me-1"></i><span><spring:message code="todo.turnInLate" text="Turn In Late"/></span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card border-0 shadow-sm text-center py-5" style="border-radius:20px;">
                    <div class="card-body">
                        <i class="fas fa-shield-alt fa-4x text-success opacity-50 mb-3"></i>
                        <h5 class="fw-bold"><spring:message code="todo.noMissingTitle" text="Nothing missing!"/></h5>
                        <p class="text-muted small mb-0"><spring:message code="todo.noMissingDesc" text="Great job staying on top of your deadlines."/></p>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

    <!-- 3. DONE TAB -->
    <c:if test="${activeTab == 'done'}">
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <span class="text-muted small fw-semibold"><spring:message code="todo.doneDesc" text="Completed and submitted work"/></span>
            <span class="badge bg-success rounded-pill">${doneCount} <spring:message code="todo.completedUnit" text="completed"/></span>
        </div>

        <c:choose>
            <c:when test="${not empty doneSubmissions}">
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="sub" items="${doneSubmissions}">
                        <div class="todo-card-item p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-success-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-check-circle text-success"></i>
                                    </div>
                                    <div>
                                        <div class="d-flex flex-wrap align-items-center gap-2">
                                            <h5 class="fw-bold mb-1">
                                                <a href="${pageContext.request.contextPath}/classwork/${sub.classwork.id}" class="text-decoration-none text-dark">
                                                    <c:out value="${sub.classwork.title}"/>
                                                </a>
                                            </h5>
                                            <span class="badge ${sub.status == 'GRADED' ? 'bg-primary' : 'bg-success'} rounded-pill px-2 py-1" style="font-size:0.72rem;">
                                                <c:choose>
                                                    <c:when test="${sub.status == 'GRADED'}"><spring:message code="classwork.graded" text="Graded"/></c:when>
                                                    <c:otherwise><spring:message code="classwork.turnedIn" text="Turned In"/></c:otherwise>
                                                </c:choose>
                                            </span>
                                            <c:if test="${sub.late}">
                                                <span class="badge bg-danger text-white rounded-pill px-2 py-1 shadow-sm" style="font-size:0.72rem;">
                                                    <i class="fas fa-clock me-1"></i><spring:message code="submissions.turnedInLate" text="Turned in Late"/>
                                                </span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${sub.classwork.classroom.className}"/></span>
                                            <c:if test="${not empty sub.turnedInAt}">
                                                <span>•</span>
                                                <span><i class="far fa-clock me-1"></i><spring:message code="submissions.turnedInLabel" text="Turned in:"/> <fmt:formatDate value="${sub.turnedInAt}" pattern="MMM d, yyyy h:mm a"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-3 align-self-end align-self-md-center">
                                    <c:choose>
                                        <c:when test="${sub.status == 'GRADED'}">
                                            <div class="text-sm-end">
                                                <div class="fw-bold text-success fs-5">
                                                    ${sub.grade} <span class="fs-6 text-muted">/ ${sub.classwork.points}</span>
                                                </div>
                                                <c:if test="${not empty sub.feedback}">
                                                    <div class="text-muted small text-truncate" style="max-width:200px;" title="${sub.feedback}">
                                                        "${sub.feedback}"
                                                    </div>
                                                </c:if>
                                            </div>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="text-muted small"><i class="fas fa-hourglass-half me-1"></i><spring:message code="todo.awaitingGrading" text="Awaiting grading"/></span>
                                        </c:otherwise>
                                    </c:choose>
                                    <a href="${pageContext.request.contextPath}/classwork/${sub.classwork.id}" class="btn btn-sm btn-outline-primary px-3 py-2" style="border-radius:10px;">
                                        <span><spring:message code="todo.viewDetails" text="View Details"/></span> <i class="fas fa-chevron-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card border-0 shadow-sm text-center py-5" style="border-radius:20px;">
                    <div class="card-body">
                        <i class="fas fa-folder-open fa-4x text-muted opacity-50 mb-3"></i>
                        <h5 class="fw-bold"><spring:message code="todo.noDoneTitle" text="No completed work yet"/></h5>
                        <p class="text-muted small mb-0"><spring:message code="todo.noDoneDesc" text="Assignments you turn in will appear here."/></p>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

    <!-- 4. TO REVIEW TAB (TEACHER) -->
    <c:if test="${activeTab == 'to_review'}">
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <span class="text-warning small fw-semibold"><i class="fas fa-inbox me-1"></i><spring:message code="todo.toReviewBanner" text="Student submissions turned in and awaiting your grading"/></span>
            <span class="badge bg-warning text-dark rounded-pill">${toReviewCount} <spring:message code="todo.pendingReviewUnit" text="pending review"/></span>
        </div>

        <c:choose>
            <c:when test="${not empty toReviewSubmissions}">
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="sub" items="${toReviewSubmissions}">
                        <div class="todo-card-item p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-warning-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-file-invoice text-warning"></i>
                                    </div>
                                    <div>
                                        <div class="d-flex flex-wrap align-items-center gap-2">
                                            <h5 class="fw-bold mb-1">
                                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none text-dark">
                                                    <c:out value="${sub.classwork.title}"/>
                                                </a>
                                            </h5>
                                            <c:if test="${sub.late}">
                                                <span class="badge bg-danger text-white rounded-pill px-2 py-1 shadow-sm" style="font-size:0.72rem;">
                                                    <i class="fas fa-clock me-1"></i><spring:message code="submissions.turnedInLate" text="Turned in Late"/>
                                                </span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-user text-primary me-1"></i><strong><c:out value="${sub.student.name}"/></strong></span>
                                            <span>•</span>
                                            <span><i class="fas fa-chalkboard text-secondary me-1"></i><c:out value="${sub.classwork.classroom.className}"/></span>
                                            <c:if test="${not empty sub.turnedInAt}">
                                                <span>•</span>
                                                <span><i class="far fa-clock me-1"></i><spring:message code="submissions.turnedInLabel" text="Turned in:"/> <fmt:formatDate value="${sub.turnedInAt}" pattern="MMM d, yyyy h:mm a"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-3 align-self-end align-self-md-center">
                                    <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="btn btn-sm btn-primary-gradient px-4 py-2" style="border-radius:10px;">
                                        <i class="fas fa-edit me-1"></i><span><spring:message code="dashboard.gradeWork" text="Grade Work"/></span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card border-0 shadow-sm text-center py-5" style="border-radius:20px;">
                    <div class="card-body">
                        <i class="fas fa-thumbs-up fa-4x text-success opacity-50 mb-3"></i>
                        <h5 class="fw-bold"><spring:message code="todo.toReviewEmptyTitle" text="All caught up!"/></h5>
                        <p class="text-muted small mb-0"><spring:message code="todo.toReviewEmptyDesc" text="No submissions currently waiting for your review."/></p>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

    <!-- 5. REVIEWED TAB (TEACHER) -->
    <c:if test="${activeTab == 'reviewed'}">
        <div class="mb-3 d-flex justify-content-between align-items-center">
            <span class="text-muted small fw-semibold"><spring:message code="todo.reviewedDesc" text="Submissions you have already graded"/></span>
            <span class="badge bg-info text-white rounded-pill">${reviewedCount} <spring:message code="todo.gradedUnit" text="graded"/></span>
        </div>

        <c:choose>
            <c:when test="${not empty reviewedSubmissions}">
                <div class="d-flex flex-column gap-3">
                    <c:forEach var="sub" items="${reviewedSubmissions}">
                        <div class="todo-card-item p-4">
                            <div class="d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-start gap-3">
                                    <div class="stat-icon bg-info-soft flex-shrink-0" style="width:48px; height:48px; border-radius:14px; font-size:1.25rem;">
                                        <i class="fas fa-star text-info"></i>
                                    </div>
                                    <div>
                                        <div class="d-flex flex-wrap align-items-center gap-2">
                                            <h5 class="fw-bold mb-1">
                                                <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none text-dark">
                                                    <c:out value="${sub.classwork.title}"/>
                                                </a>
                                            </h5>
                                            <span class="badge bg-info text-white rounded-pill px-2 py-1" style="font-size:0.72rem;"><spring:message code="classwork.graded" text="Graded"/></span>
                                            <c:if test="${sub.late}">
                                                <span class="badge bg-danger text-white rounded-pill px-2 py-1 shadow-sm" style="font-size:0.72rem;">
                                                    <i class="fas fa-clock me-1"></i><spring:message code="submissions.turnedInLate" text="Turned in Late"/>
                                                </span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-user text-primary me-1"></i><strong><c:out value="${sub.student.name}"/></strong></span>
                                            <span>•</span>
                                            <span><i class="fas fa-chalkboard text-secondary me-1"></i><c:out value="${sub.classwork.classroom.className}"/></span>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex flex-column flex-sm-row align-items-sm-center gap-3 align-self-end align-self-md-center">
                                    <div class="text-sm-end">
                                        <div class="fw-bold text-success fs-5">
                                            ${sub.grade} <span class="fs-6 text-muted">/ ${sub.classwork.points}</span>
                                        </div>
                                        <c:if test="${not empty sub.feedback}">
                                            <div class="text-muted small text-truncate" style="max-width:200px;" title="${sub.feedback}">
                                                <spring:message code="todo.feedbackPrefix" text="Feedback:"/> "${sub.feedback}"
                                            </div>
                                        </c:if>
                                    </div>
                                    <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="btn btn-sm btn-outline-secondary px-3 py-2" style="border-radius:10px;">
                                        <i class="fas fa-eye me-1"></i><span><spring:message code="todo.review" text="Review"/></span>
                                    </a>
                                </div>
                            </div>
                        </div>
                    </c:forEach>
                </div>
            </c:when>
            <c:otherwise>
                <div class="card border-0 shadow-sm text-center py-5" style="border-radius:20px;">
                    <div class="card-body">
                        <i class="fas fa-clipboard-check fa-4x text-muted opacity-50 mb-3"></i>
                        <h5 class="fw-bold"><spring:message code="todo.noReviewedTitle" text="No reviewed submissions yet"/></h5>
                        <p class="text-muted small mb-0"><spring:message code="todo.noReviewedDesc" text="Submissions you grade will appear here."/></p>
                    </div>
                </div>
            </c:otherwise>
        </c:choose>
    </c:if>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
