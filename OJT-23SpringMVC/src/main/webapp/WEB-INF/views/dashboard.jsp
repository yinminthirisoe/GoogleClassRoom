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
    <title><spring:message code="dashboard.title" text="Dashboard – Google Classroom"/></title>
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
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<!-- TOP NAVBAR -->
<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="showSearch" value="true"/>
    <jsp:param name="showPlusMenu" value="true"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="home"/>
    <jsp:param name="viewMode" value="${viewMode}"/>
</jsp:include>

<!-- MAIN CONTENT -->
<div class="main-content">

    <!-- Flash Message Alerts -->
    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-3" role="alert" style="border-radius:12px;">
            <i class="fas fa-check-circle"></i>
            <div>${successMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-3" role="alert" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle"></i>
            <div>${errorMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Role-Aware Welcome Banner -->
    <div class="welcome-banner mb-4 d-flex flex-column flex-lg-row align-items-lg-center justify-content-between gap-3">
        <div class="welcome-text position-relative" style="z-index:1;">
            <div class="d-flex align-items-center gap-2 mb-1">
                <span class="badge bg-primary rounded-pill px-3 py-1" style="font-size:0.72rem;">
                    <c:choose>
                        <c:when test="${sessionScope.loggedUser.defaultRole == 'OWNER'}"><i class="fas fa-crown me-1"></i><spring:message code="role.OWNER" text="Owner"/></c:when>
                        <c:when test="${sessionScope.loggedUser.defaultRole == 'TEACHER'}"><i class="fas fa-chalkboard-teacher me-1"></i><spring:message code="role.TEACHER" text="Teacher"/></c:when>
                        <c:otherwise><i class="fas fa-user-graduate me-1"></i><spring:message code="role.STUDENT" text="Student"/></c:otherwise>
                    </c:choose>
                </span>
            </div>
            <h4 class="mb-1"><spring:message code="dashboard.hello" text="Hello"/>, <strong>${sessionScope.loggedUser.name}</strong>! 👋</h4>
            <p class="mb-0"><spring:message code="dashboard.welcomeSub" text="Ready to learn, teach, and collaborate today?"/></p>
        </div>
        <div class="d-flex flex-wrap gap-2 position-relative" style="z-index:1;">
            <a href="${pageContext.request.contextPath}/classroom/create" class="btn btn-primary-gradient px-3 py-2">
                <i class="fas fa-plus me-1"></i><spring:message code="dashboard.createClass" text="Create Class"/>
            </a>
            <button type="button" class="btn btn-outline-primary bg-white px-3 py-2" data-bs-toggle="modal" data-bs-target="#joinModal">
                <i class="fas fa-sign-in-alt me-1"></i><spring:message code="dashboard.joinClass" text="Join Class"/>
            </button>
            <c:choose>
                <c:when test="${isTeacher}">
                    <a href="${pageContext.request.contextPath}/todo?tab=to_review" class="btn btn-outline-primary bg-white px-3 py-2">
                        <i class="fas fa-inbox me-1"></i><spring:message code="todo.tabToReview" text="To Review"/>
                    </a>
                </c:when>
                <c:otherwise>
                    <a href="${pageContext.request.contextPath}/todo" class="btn btn-outline-primary bg-white px-3 py-2">
                        <i class="fas fa-clipboard-check me-1"></i><spring:message code="sidebar.todo" text="To-Do"/>
                    </a>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Compact Project Workflow Overview -->
    <div class="workflow-card mb-4">
        <div class="d-flex justify-content-between align-items-center mb-2 flex-wrap gap-2">
            <div>
                <h6 class="fw-bold mb-0"><i class="fas fa-route text-primary me-2"></i><spring:message code="dashboard.workflowTitle" text="How Google Classroom Works"/></h6>
                <small class="text-muted"><spring:message code="dashboard.workflowSubClean" text="Follow these steps from joining a class to completing coursework and tracking grades"/></small>
            </div>
            <button type="button" class="btn btn-sm btn-outline-primary rounded-pill px-3" data-bs-toggle="modal" data-bs-target="#systemFlowsModal">
                <i class="fas fa-diagram-project me-1"></i>Flow &amp; Rules Guide
            </button>
        </div>
        <c:set var="firstOwnedClassId" value=""/>
        <c:forEach var="cls" items="${classrooms}">
            <c:if test="${empty firstOwnedClassId and cls.owner != null and cls.owner.id == sessionScope.loggedUser.id}">
                <c:set var="firstOwnedClassId" value="${cls.id}"/>
            </c:if>
        </c:forEach>
        <div class="workflow-stepper">
            <!-- Step 1: Create / Join Class -->
            <c:choose>
                <c:when test="${sessionScope.loggedUser.defaultRole == 'TEACHER' or sessionScope.loggedUser.defaultRole == 'OWNER'}">
                    <a href="${pageContext.request.contextPath}/classroom/create" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-plus-circle"></i></div>
                        <div class="workflow-step-num">1</div>
                        <div class="workflow-step-title">Create / Join Class</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#joinModal">
                        <div class="workflow-step-icon"><i class="fas fa-plus-circle"></i></div>
                        <div class="workflow-step-num">1</div>
                        <div class="workflow-step-title">Join Class</div>
                    </button>
                </c:otherwise>
            </c:choose>

            <!-- Step 2: Classroom Stream -->
            <c:choose>
                <c:when test="${not empty classrooms}">
                    <a href="${pageContext.request.contextPath}/classroom/${classrooms[0].id}/stream" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-stream"></i></div>
                        <div class="workflow-step-num">2</div>
                        <div class="workflow-step-title">Classroom Stream</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#joinModal">
                        <div class="workflow-step-icon"><i class="fas fa-stream"></i></div>
                        <div class="workflow-step-num">2</div>
                        <div class="workflow-step-title">Classroom Stream</div>
                    </button>
                </c:otherwise>
            </c:choose>

            <!-- Step 3: Classwork -->
            <c:choose>
                <c:when test="${not empty classrooms}">
                    <a href="${pageContext.request.contextPath}/classroom/${classrooms[0].id}/classwork" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-tasks"></i></div>
                        <div class="workflow-step-num">3</div>
                        <div class="workflow-step-title">Classwork</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#joinModal">
                        <div class="workflow-step-icon"><i class="fas fa-tasks"></i></div>
                        <div class="workflow-step-num">3</div>
                        <div class="workflow-step-title">Classwork</div>
                    </button>
                </c:otherwise>
            </c:choose>

            <!-- Step 4: Track Submissions / Submit Work -->
            <a href="${pageContext.request.contextPath}/todo?tab=${isTeacher ? 'to_review' : 'assigned'}" class="workflow-step">
                <div class="workflow-step-icon"><i class="fas fa-paper-plane"></i></div>
                <div class="workflow-step-num">4</div>
                <div class="workflow-step-title">
                    <c:choose>
                        <c:when test="${isTeacher}">Track Submissions</c:when>
                        <c:otherwise>Submit Work</c:otherwise>
                    </c:choose>
                </div>
            </a>

            <!-- Step 5: Grade & Feedback -->
            <a href="${pageContext.request.contextPath}/todo?tab=${isTeacher ? (not empty teacherPendingTasks ? 'to_review' : 'reviewed') : 'done'}" class="workflow-step">
                <div class="workflow-step-icon"><i class="fas fa-star"></i></div>
                <div class="workflow-step-num">5</div>
                <div class="workflow-step-title">Grade &amp; Feedback</div>
            </a>

            <!-- Step 6: Grade Reports (PDF) / Review Teacher -->
            <c:choose>
                <c:when test="${isTeacher and not empty firstOwnedClassId}">
                    <a href="${pageContext.request.contextPath}/classroom/${firstOwnedClassId}/grades" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-chart-bar"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">Grade Reports (PDF)</div>
                    </a>
                </c:when>
                <c:when test="${isTeacher and not empty classrooms}">
                    <a href="#myClassesSection" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-chart-bar"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">Grade Reports (PDF)</div>
                    </a>
                </c:when>
                <c:when test="${not empty classrooms}">
                    <a href="${pageContext.request.contextPath}/classroom/${classrooms[0].id}?tab=reviews" class="workflow-step">
                        <div class="workflow-step-icon"><i class="fas fa-chart-bar"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">Review Teacher</div>
                    </a>
                </c:when>
                <c:otherwise>
                    <button type="button" class="workflow-step" data-bs-toggle="modal" data-bs-target="#joinModal">
                        <div class="workflow-step-icon"><i class="fas fa-chart-bar"></i></div>
                        <div class="workflow-step-num">6</div>
                        <div class="workflow-step-title">${isTeacher ? 'Grade Reports (PDF)' : 'Review Teacher'}</div>
                    </button>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Unified Quick Stats Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="stat-card">
                <div class="stat-icon bg-primary-soft"><i class="fas fa-chalkboard text-primary"></i></div>
                <div class="stat-info">
                    <div class="stat-num">${classesEnrolledCount != null ? classesEnrolledCount : (not empty classrooms ? classrooms.size() : 0)}</div>
                    <div class="stat-label"><spring:message code="dashboard.classesTotal" text="My Classes"/></div>
                </div>
            </div>
        </div>
        <div class="col-md-4">
            <a href="${pageContext.request.contextPath}/todo" class="text-decoration-none" style="display:block;">
                <div class="stat-card" style="cursor:pointer; transition:transform 0.2s, box-shadow 0.2s;">
                    <div class="stat-icon bg-success-soft"><i class="fas fa-tasks text-success"></i></div>
                    <div class="stat-info">
                        <div class="stat-num">${pendingTasksCount != null ? pendingTasksCount : 0}</div>
                        <div class="stat-label"><spring:message code="dashboard.pendingTasks" text="Pending Tasks"/></div>
                    </div>
                </div>
            </a>
        </div>
        <div class="col-md-4">
            <div class="stat-card">
                <div class="stat-icon bg-warning-soft"><i class="fas fa-star text-warning"></i></div>
                <div class="stat-info">
                    <div class="stat-num">${gradesCount != null ? gradesCount : 0}</div>
                    <div class="stat-label"><spring:message code="dashboard.gradesCount" text="Graded Work"/></div>
                </div>
            </div>
        </div>
    </div>

    <!-- Unified Pending Tasks / To-Do Section (Single Home for Student & Teacher) -->
    <div id="todoSection" class="card border-0 shadow-sm mb-4" style="border-radius:18px;">
        <div class="card-header bg-transparent border-0 pt-3 pb-2 px-4 d-flex justify-content-between align-items-center">
            <h6 class="fw-bold mb-0 text-dark d-flex align-items-center gap-2">
                <i class="fas fa-tasks text-success"></i>
                <span><spring:message code="dashboard.todoHubTitle" text="To-Do & Pending Tasks"/></span>
                <span class="badge ${pendingTasksCount > 0 ? 'bg-success' : 'bg-secondary'} rounded-pill ms-1" style="font-size:0.75rem;">${pendingTasksCount}</span>
            </h6>
            <a href="${pageContext.request.contextPath}/todo" class="btn btn-sm btn-outline-primary" style="border-radius:10px;">
                <span><spring:message code="dashboard.viewFullHub" text="View Full Hub"/></span> <i class="fas fa-arrow-right ms-1"></i>
            </a>
        </div>
        <div class="card-body p-0">
            <c:choose>
                <c:when test="${not empty teacherPendingTasks or not empty teacherAssignedTasks or not empty studentPendingTasks}">
                    <div class="list-group list-group-flush rounded-bottom-4">
                        <c:forEach var="sub" items="${teacherPendingTasks}">
                            <div class="list-group-item list-group-item-action px-4 py-3 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="stat-icon bg-primary-soft flex-shrink-0" style="width:42px; height:42px; border-radius:12px; font-size:1.1rem;">
                                        <i class="fas fa-file-invoice text-primary"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold text-dark" style="font-size:0.95rem;">
                                            <span class="badge bg-primary-subtle text-primary rounded-pill me-1" style="font-size:0.7rem;"><spring:message code="dashboard.toReviewLabel" text="To Review"/></span>
                                            <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="text-decoration-none text-dark">
                                                <c:out value="${sub.classwork.title}"/>
                                            </a>
                                            <c:if test="${sub.late}">
                                                <span class="badge bg-danger rounded-pill ms-1" style="font-size:0.7rem;"><spring:message code="dashboard.late" text="Late"/></span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-user me-1 text-primary"></i><c:out value="${sub.student.name}"/></span>
                                            <span>•</span>
                                            <span><i class="fas fa-chalkboard me-1 text-secondary"></i><c:out value="${sub.classwork.classroom.className}"/></span>
                                            <c:if test="${not empty sub.turnedInAt}">
                                                <span>•</span>
                                                <span><i class="far fa-clock me-1"></i><fmt:formatDate value="${sub.turnedInAt}" pattern="MMM d, yyyy h:mm a"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-2 align-self-end align-self-md-center">
                                    <a href="${pageContext.request.contextPath}/submission/${sub.id}" class="btn btn-sm btn-primary-gradient px-3" style="border-radius:10px;">
                                        <span><spring:message code="dashboard.gradeWork" text="Grade Work"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </c:forEach>

                        <c:forEach var="tItem" items="${teacherAssignedTasks}">
                            <c:set var="cw" value="${tItem.classwork}"/>
                            <div class="list-group-item list-group-item-action px-4 py-3 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="stat-icon bg-info-soft flex-shrink-0" style="width:42px; height:42px; border-radius:12px; font-size:1.1rem;">
                                        <i class="fas fa-chalkboard-teacher text-info"></i>
                                    </div>
                                    <div>
                                        <div class="fw-bold text-dark" style="font-size:0.95rem;">
                                            <span class="badge bg-info-subtle text-info rounded-pill me-1" style="font-size:0.7rem;"><spring:message code="todo.teachingAssignedBadge" text="Assigned to Class"/></span>
                                            <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions" class="text-decoration-none text-dark">
                                                <c:out value="${cw.title}"/>
                                            </a>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${cw.classroom.className}"/></span>
                                            <span>•</span>
                                            <span><i class="fas fa-user-check text-success me-1"></i>${tItem.turnedInCount} / ${tItem.totalStudents} <spring:message code="classwork.turnedIn" text="Turned In"/></span>
                                            <c:if test="${not empty cw.dueDate}">
                                                <span>•</span>
                                                <span class="text-danger fw-semibold"><i class="far fa-calendar-alt me-1"></i><spring:message code="dashboard.due" text="Due"/> <fmt:formatDate value="${cw.dueDate}" pattern="MMM d, yyyy h:mm a"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-2 align-self-end align-self-md-center">
                                    <a href="${pageContext.request.contextPath}/classwork/${cw.id}/submissions" class="btn btn-sm btn-outline-info px-3" style="border-radius:10px;">
                                        <span><spring:message code="classwork.viewSubmissions" text="View Submissions"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </c:forEach>

                        <c:forEach var="task" items="${studentPendingTasks}">
                            <div class="list-group-item list-group-item-action px-4 py-3 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                                <div class="d-flex align-items-center gap-3">
                                    <div class="stat-icon bg-warning-soft flex-shrink-0" style="width:42px; height:42px; border-radius:12px; font-size:1.1rem;">
                                        <c:choose>
                                            <c:when test="${task.type == 'QUESTION'}"><i class="fas fa-question-circle text-info"></i></c:when>
                                            <c:when test="${task.type == 'MATERIAL'}"><i class="fas fa-book-open text-success"></i></c:when>
                                            <c:when test="${task.type == 'QUIZ'}"><i class="fas fa-file-alt text-warning"></i></c:when>
                                            <c:otherwise><i class="fas fa-clipboard-list text-primary"></i></c:otherwise>
                                        </c:choose>
                                    </div>
                                    <div>
                                        <div class="fw-bold text-dark" style="font-size:0.95rem;">
                                            <span class="badge bg-warning-subtle text-warning rounded-pill me-1" style="font-size:0.7rem;"><spring:message code="dashboard.toDoLabel" text="To Do"/></span>
                                            <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="text-decoration-none text-dark">
                                                <c:out value="${task.title}"/>
                                            </a>
                                            <c:if test="${task.points != null && task.points > 0}">
                                                <span class="badge bg-light text-dark border rounded-pill ms-1" style="font-size:0.72rem;">${task.points} <spring:message code="dashboard.pts" text="pts"/></span>
                                            </c:if>
                                        </div>
                                        <div class="text-muted small d-flex flex-wrap align-items-center gap-2 mt-1">
                                            <span><i class="fas fa-chalkboard me-1 text-primary"></i><c:out value="${task.classroom.className}"/></span>
                                            <c:if test="${not empty task.dueDate}">
                                                <span>•</span>
                                                <span class="text-danger fw-semibold"><i class="far fa-calendar-alt me-1"></i><spring:message code="dashboard.due" text="Due"/> <fmt:formatDate value="${task.dueDate}" pattern="MMM d, yyyy h:mm a"/></span>
                                            </c:if>
                                        </div>
                                    </div>
                                </div>
                                <div class="d-flex align-items-center gap-2 align-self-end align-self-md-center">
                                    <a href="${pageContext.request.contextPath}/classwork/${task.id}" class="btn btn-sm btn-outline-primary px-3" style="border-radius:10px;">
                                        <span><spring:message code="dashboard.openTask" text="Open Task"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                    </a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="p-4 text-center text-muted">
                        <i class="fas fa-check-circle fa-2x text-success opacity-50 mb-2"></i>
                        <div class="fw-semibold"><spring:message code="dashboard.allCaughtUp" text="All caught up!"/></div>
                        <small><spring:message code="dashboard.noPendingAll" text="No pending tasks or submissions awaiting review."/></small>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- My Classes Section Header -->
    <div id="myClassesSection" class="d-flex flex-column flex-sm-row justify-content-between align-items-sm-center gap-3 mb-3">
        <h5 class="fw-bold mb-0 text-dark"><i class="fas fa-chalkboard me-2 text-primary"></i><span><spring:message code="dashboard.myClasses" text="My Classes"/></span></h5>
        <div class="d-flex flex-wrap align-items-center gap-2">
            <!-- Inline Search Bar for real-time live filtering -->
            <div class="input-group input-group-sm" style="max-width:240px;">
                <span class="input-group-text bg-white border-end-0 text-muted"><i class="fas fa-search"></i></span>
                <input type="text" id="inlineClassSearch" class="form-control border-start-0" placeholder="<spring:message code='dashboard.filterPlaceholder' text='Filter classes...'/>" value="<c:out value='${searchQuery}'/>">
            </div>
        </div>
    </div>

    <!-- Server-side Search Results Banner -->
    <c:if test="${not empty searchQuery}">
        <div class="alert alert-light border d-flex justify-content-between align-items-center mb-3 py-2 px-3" style="border-radius:12px;">
            <div>
                <i class="fas fa-search me-2 text-primary"></i>
                <spring:message code="dashboard.searchResultsFor" text="Search results for"/>: "<strong><c:out value="${searchQuery}"/></strong>"
                <span class="badge bg-secondary ms-2">${not empty classrooms ? classrooms.size() : 0} <spring:message code="common.found" text="found"/></span>
            </div>
            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-sm btn-outline-secondary" style="border-radius:8px;">
                <i class="fas fa-times me-1"></i> <spring:message code="common.clearSearch" text="Clear search"/>
            </a>
        </div>
    </c:if>

    <!-- Client-side Search No Results Placeholder -->
    <div id="clientSearchEmptyState" class="card border-0 shadow-sm text-center py-5 my-3 d-none" style="border-radius:20px;">
        <div class="card-body">
            <i class="fas fa-search-minus fa-4x text-muted opacity-50 mb-3"></i>
            <h5 class="fw-bold"><spring:message code="dashboard.noClassesFound" text="No classes found"/></h5>
            <p class="text-muted small mb-4"><spring:message code="dashboard.searchResultsFor" text="Search results for"/> "<span id="clientSearchQueryText"></span>".</p>
            <button type="button" class="btn btn-primary-gradient px-4" id="clearClientSearchBtn">
                <i class="fas fa-times me-1"></i> <spring:message code="common.clearSearch" text="Clear search"/>
            </button>
        </div>
    </div>

    <!-- Classrooms Grid -->
    <c:choose>
        <c:when test="${not empty classrooms}">
            <div class="row g-4" id="classroomGrid">
                <c:forEach var="c" items="${classrooms}">
                    <div class="col-xl-4 col-lg-6 col-md-6 classroom-col"
                         data-name="<c:out value='${c.className}'/>"
                         data-subject="<c:out value='${c.subject}'/>"
                         data-section="<c:out value='${c.section}'/>"
                         data-teacher="<c:out value='${c.owner != null ? c.owner.name : ""}'/>"
                         data-code="<c:out value='${c.classCode}'/>">
                        <div class="classroom-card">
                            <c:set var="cardBgStyle" value="${not empty c.themeColor ? c.themeColor : 'linear-gradient(135deg, #2563EB, #3B82F6)'}" />
                            <c:if test="${not empty c.themeImage}">
                                <c:set var="themeImgUrl" value="${fn:startsWith(c.themeImage, 'http') ? c.themeImage : (fn:startsWith(c.themeImage, '/') ? pageContext.request.contextPath.concat(c.themeImage) : (fn:startsWith(c.themeImage, 'resources/') ? pageContext.request.contextPath.concat('/').concat(c.themeImage) : pageContext.request.contextPath.concat('/uploads/').concat(c.themeImage)))}" />
                                <c:set var="cardBgStyle" value="url('${themeImgUrl}') center/cover no-repeat" />
                            </c:if>
                            <div class="card-header-band" style="background: ${cardBgStyle}; position:relative;">
                                <c:if test="${not empty c.themeImage}">
                                    <div style="position:absolute; inset:0; background:linear-gradient(180deg, rgba(15,23,42,0.35) 0%, rgba(15,23,42,0.65) 100%); border-radius:inherit;"></div>
                                </c:if>
                                <div class="d-flex justify-content-between align-items-start gap-2" style="position:relative; z-index:10;">
                                    <div class="min-w-0 flex-grow-1">
                                        <div class="card-class-name text-truncate">${c.className}</div>
                                        <div class="card-section text-truncate">${c.section}</div>
                                    </div>
                                    <c:set var="isStaffUser" value="${sessionScope.loggedUser.defaultRole != 'STUDENT'}"/>
                                    <c:set var="isCardCreator" value="${sessionScope.loggedUser.id == c.owner.id}"/>
                                    <c:set var="isCardOwner" value="${isStaffUser and isCardCreator}"/>
                                    <c:set var="isCardTeacher" value="${isStaffUser and (isCardOwner or (not empty teacherClassroomIds and teacherClassroomIds.contains(c.id)))}"/>
                                    <div class="dropdown">
                                        <button type="button" class="btn btn-sm text-white border-0 rounded-circle d-flex align-items-center justify-content-center"
                                                style="width:32px; height:32px; background:rgba(15,23,42,0.28);"
                                                data-bs-toggle="dropdown" aria-expanded="false"
                                                title="<spring:message code='classroom.classActions' text='Class Actions'/>">
                                            <i class="fas fa-ellipsis-v"></i>
                                        </button>
                                        <ul class="dropdown-menu dropdown-menu-end border-0 shadow-lg" style="border-radius:12px; min-width:210px; z-index:1060;">
                                            <c:if test="${isCardOwner}">
                                                <li>
                                                    <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${c.id}?edit=1">
                                                        <i class="fas fa-edit me-2 text-primary"></i><spring:message code="classroom.editClass" text="Edit Class"/>
                                                    </a>
                                                </li>
                                                <li>
                                                    <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${c.id}?tab=people">
                                                        <i class="fas fa-users-cog me-2 text-info"></i><spring:message code="classroom.manageTeachersOwnership" text="Teachers &amp; Ownership"/>
                                                    </a>
                                                </li>
                                            </c:if>
                                            <c:if test="${isCardTeacher}">
                                                <li>
                                                    <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${c.id}/report/preview">
                                                        <i class="fas fa-file-pdf me-2 text-danger"></i><spring:message code="classroom.pdfReport" text="PDF Grade Report"/>
                                                    </a>
                                                </li>
                                                <li>
                                                    <form action="${pageContext.request.contextPath}/classroom/${c.id}/grades/save-report" method="post" class="m-0">
                                                        <button type="submit" class="dropdown-item py-2">
                                                            <i class="fas fa-file-alt me-2 text-secondary"></i><spring:message code="classroom.saveTxtReport" text="Save TXT Report"/>
                                                        </button>
                                                    </form>
                                                </li>
                                            </c:if>
                                            <c:if test="${isCardCreator and not isCardOwner}">
                                                <c:if test="${c.classCodeEnabled}">
                                                    <li>
                                                        <button type="button" class="dropdown-item py-2" onclick="copyInviteLink('${c.classCode}')">
                                                            <i class="fas fa-link me-2 text-primary"></i><spring:message code="classroom.copyInviteLink" text="Copy Invite Link"/>
                                                        </button>
                                                    </li>
                                                </c:if>
                                                <li>
                                                    <form action="${pageContext.request.contextPath}/classroom/${c.id}/toggle-join-code" method="post" class="m-0">
                                                        <button type="submit" class="dropdown-item py-2">
                                                            <i class="fas ${c.classCodeEnabled ? 'fa-lock text-warning' : 'fa-lock-open text-success'} me-2"></i>
                                                            <c:choose>
                                                                <c:when test="${c.classCodeEnabled}"><spring:message code="classroom.disableJoinCode" text="Disable Code"/></c:when>
                                                                <c:otherwise><spring:message code="classroom.enableJoinCode" text="Enable Code"/></c:otherwise>
                                                            </c:choose>
                                                        </button>
                                                    </form>
                                                </li>
                                                <li>
                                                    <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="dashCreatorRegenConfirmMsg"/>
                                                    <form action="${pageContext.request.contextPath}/classroom/${c.id}/regenerate-code" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(dashCreatorRegenConfirmMsg)}');">
                                                        <button type="submit" class="dropdown-item py-2">
                                                            <i class="fas fa-sync-alt me-2 text-secondary"></i><spring:message code="classroom.regenerateCode" text="Regenerate Code"/>
                                                        </button>
                                                    </form>
                                                </li>
                                                <li>
                                                    <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${c.id}?tab=people&amp;openSendInvite=1">
                                                        <i class="fas fa-paper-plane me-2 text-success"></i><spring:message code="classroom.sendInvite" text="Send Class Invite"/>
                                                    </a>
                                                </li>
                                            </c:if>
                                            <c:if test="${isCardOwner}">
                                                <li><hr class="dropdown-divider my-1"></li>
                                                <li>
                                                    <spring:message code="dashboard.archiveConfirm" text="Archive this classroom? It will be moved to Archived Classes." var="archiveConfirmMsg"/>
                                                    <form action="${pageContext.request.contextPath}/classroom/${c.id}/archive" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(archiveConfirmMsg)}');">
                                                        <button type="submit" class="dropdown-item py-2 text-warning">
                                                            <i class="fas fa-archive me-2"></i><spring:message code="classroom.archiveBtn" text="Archive"/>
                                                        </button>
                                                    </form>
                                                </li>
                                                <li>
                                                    <spring:message code="dashboard.deleteConfirm" text="Delete this classroom?" var="deleteConfirmMsg"/>
                                                    <form action="${pageContext.request.contextPath}/classroom/${c.id}/delete" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(deleteConfirmMsg)}');">
                                                        <button type="submit" class="dropdown-item py-2 text-danger">
                                                            <i class="fas fa-trash-alt me-2"></i><spring:message code="common.delete" text="Delete"/>
                                                        </button>
                                                    </form>
                                                </li>
                                            </c:if>
                                            <c:if test="${isCardTeacher or isCardCreator}">
                                                <li><hr class="dropdown-divider my-1"></li>
                                            </c:if>
                                            <li>
                                                <button type="button" class="dropdown-item py-2 text-warning"
                                                        data-class-id="${c.id}"
                                                        data-class-name="${fn:escapeXml(c.className)}"
                                                        onclick="openReportClassModal(this);">
                                                    <i class="fas fa-flag me-2"></i><spring:message code="classroom.reportClass" text="Report Class"/>
                                                </button>
                                            </li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="card-avatar-teacher" style="z-index:2;">
                                    <span>${c.owner.name.substring(0,1).toUpperCase()}</span>
                                </div>
                            </div>
                            <div class="card-body-content">
                                <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
                                    <div class="card-teacher mb-0 text-truncate">
                                        <i class="fas fa-chalkboard-teacher me-1 text-primary"></i>${c.owner.name}
                                    </div>
                                    <c:choose>
                                        <c:when test="${isCardOwner}">
                                            <span class="badge bg-primary-subtle text-primary rounded-pill px-2 py-1" style="font-size:0.7rem;">
                                                <i class="fas fa-crown text-warning me-1"></i><spring:message code="role.OWNER" text="Owner"/>
                                            </span>
                                        </c:when>
                                        <c:when test="${isCardCreator}">
                                            <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2 py-1" style="font-size:0.7rem;">
                                                <i class="fas fa-user me-1"></i><spring:message code="dashboard.creatorRole" text="Creator"/>
                                            </span>
                                        </c:when>
                                        <c:when test="${isCardTeacher}">
                                            <span class="badge bg-info-subtle text-info rounded-pill px-2 py-1" style="font-size:0.7rem;">
                                                <i class="fas fa-user-shield me-1"></i><spring:message code="people.coTeacher" text="Co-Teacher"/>
                                            </span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-success-subtle text-success rounded-pill px-2 py-1" style="font-size:0.7rem;">
                                                <spring:message code="dashboard.enrolledRole" text="Enrolled"/>
                                            </span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                                <div class="card-meta-row">
                                    <span><span><spring:message code="dashboard.classCode" text="Class Code"/></span>:</span>
                                    <span class="card-code-badge">${c.classCode}</span>
                                    <c:if test="${not c.classCodeEnabled}">
                                        <span class="badge bg-danger-subtle text-danger ms-1" style="font-size:0.65rem;"><spring:message code="classroom.codeDisabled" text="Disabled"/></span>
                                    </c:if>
                                </div>
                                <c:if test="${not empty c.maxStudents}">
                                    <div class="card-meta-row mt-1">
                                        <span class="text-muted small"><spring:message code="classroom.enrollmentCapacity" text="Enrollment Capacity:"/></span>
                                        <span class="badge ${(not empty studentCountMap[c.id] and studentCountMap[c.id] >= c.maxStudents) ? 'bg-danger-subtle text-danger' : 'bg-light text-dark border'} rounded-pill" style="font-size:0.72rem;">
                                            ${not empty studentCountMap[c.id] ? studentCountMap[c.id] : 0} / ${c.maxStudents}
                                        </span>
                                    </div>
                                </c:if>
                            </div>
                            <div class="card-footer-actions d-flex justify-content-between align-items-center">
                                <a href="${pageContext.request.contextPath}/classroom/${c.id}" class="btn-card-action">
                                    <span><spring:message code="common.open" text="Open"/></span> <i class="fas fa-arrow-right ms-1"></i>
                                </a>
                                <c:if test="${isCardTeacher}">
                                    <a href="${pageContext.request.contextPath}/classroom/${c.id}/report/preview" class="btn-card-icon text-danger" title="<spring:message code='classroom.pdfReport' text='PDF Grade Report'/>">
                                        <i class="fas fa-file-pdf"></i>
                                    </a>
                                </c:if>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <c:choose>
                <c:when test="${not empty searchQuery}">
                    <!-- Server-side Search Empty State -->
                    <div class="card border-0 shadow-sm text-center py-5 my-3" style="border-radius:20px;">
                        <div class="card-body">
                            <i class="fas fa-search-minus fa-4x text-muted opacity-50 mb-3"></i>
                            <h5 class="fw-bold"><spring:message code="dashboard.noClassesFound" text="No classes found"/></h5>
                            <p class="text-muted small mb-4"><spring:message code="dashboard.searchResultsFor" text="Search results for"/> "<strong><c:out value="${searchQuery}"/></strong>".</p>
                            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-primary-gradient px-4">
                                <i class="fas fa-times me-1"></i> <spring:message code="common.clearSearch" text="Clear search"/>
                            </a>
                        </div>
                    </div>
                </c:when>
                <c:otherwise>
                    <!-- Empty State -->
                    <div class="card border-0 shadow-sm text-center py-5 my-3" style="border-radius:20px;">
                        <div class="card-body">
                            <i class="fas fa-chalkboard fa-4x text-primary opacity-50 mb-3"></i>
                            <h5 class="fw-bold"><spring:message code="dashboard.noClassesYet" text="No classes yet"/></h5>
                            <p class="text-muted small mb-4"><spring:message code="dashboard.noClassesDesc" text="Create a new class or join an existing class using a class code."/></p>
                            <div class="d-flex justify-content-center gap-3">
                                <a href="${pageContext.request.contextPath}/classroom/create" class="btn btn-primary-gradient px-4">
                                    <i class="fas fa-plus me-1"></i><span><spring:message code="dashboard.createClass" text="Create Class"/></span>
                                </a>
                                <button class="btn btn-outline-primary px-4" data-bs-toggle="modal" data-bs-target="#joinModal" style="border-radius:10px;">
                                    <i class="fas fa-sign-in-alt me-1"></i><span><spring:message code="dashboard.joinClass" text="Join Class"/></span>
                                </button>
                            </div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </c:otherwise>
    </c:choose>

    <!-- All Classes (Explore & Join by Code) Section -->
    <c:if test="${not empty exploreClassrooms}">
        <div id="exploreClassesSection" class="mt-5 pt-4 border-top">
            <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
                <div>
                    <h5 class="fw-bold mb-1">
                        <i class="fas fa-globe me-2 text-primary"></i><spring:message code="dashboard.allClassesExplore" text="All Classes (Explore &amp; Join)"/>
                        <span class="badge bg-primary-subtle text-primary rounded-pill ms-2" style="font-size:0.75rem;">${exploreClassrooms.size()}</span>
                    </h5>
                    <p class="text-muted small mb-0"><spring:message code="dashboard.allClassesExploreDesc" text="Classes created across the platform. Enter the class code or accept an invite from the creator to join."/></p>
                </div>
            </div>
            <div class="row g-4">
                <c:forEach var="c" items="${exploreClassrooms}">
                    <div class="col-xl-4 col-lg-6 col-md-6">
                        <div class="classroom-card shadow-sm border" style="border-radius:16px; overflow:visible;">
                            <div class="card-header-band" style="background: linear-gradient(135deg, #334155, #475569);">
                                <div class="d-flex justify-content-between align-items-start gap-2" style="position:relative; z-index:10;">
                                    <div class="min-w-0 flex-grow-1">
                                        <div class="card-class-name text-truncate"><c:out value="${c.className}"/></div>
                                        <div class="card-section text-truncate"><c:out value="${c.section}"/></div>
                                    </div>
                                    <div class="dropdown">
                                        <button type="button" class="btn btn-sm text-white border-0 rounded-circle d-flex align-items-center justify-content-center"
                                                style="width:32px; height:32px; background:rgba(15,23,42,0.28);"
                                                data-bs-toggle="dropdown" aria-expanded="false"
                                                title="<spring:message code='classroom.classActions' text='Class Actions'/>">
                                            <i class="fas fa-ellipsis-v"></i>
                                        </button>
                                        <ul class="dropdown-menu dropdown-menu-end border-0 shadow-lg" style="border-radius:12px; min-width:190px; z-index:1060;">
                                            <li>
                                                <button type="button" class="dropdown-item py-2 text-warning"
                                                        data-class-id="${c.id}"
                                                        data-class-name="${fn:escapeXml(c.className)}"
                                                        onclick="openReportClassModal(this);">
                                                    <i class="fas fa-flag me-2"></i><spring:message code="classroom.reportClass" text="Report Class"/>
                                                </button>
                                            </li>
                                        </ul>
                                    </div>
                                </div>
                                <div class="card-avatar-teacher" style="z-index:2;">
                                    <span>${c.owner.name.substring(0,1).toUpperCase()}</span>
                                </div>
                            </div>
                            <div class="card-body-content">
                                <div class="d-flex align-items-center justify-content-between gap-2 mb-2">
                                    <div class="card-teacher mb-0 text-truncate">
                                        <i class="fas fa-user-circle me-1 text-primary"></i><c:out value="${c.owner.name}"/>
                                    </div>
                                    <span class="badge bg-secondary-subtle text-secondary rounded-pill px-2 py-1" style="font-size:0.7rem;">
                                        ${c.owner.defaultRole}
                                    </span>
                                </div>
                                <div class="small text-muted text-truncate mb-3">
                                    <i class="fas fa-book-open me-1"></i>
                                    <c:out value="${not empty c.subject ? c.subject : 'General'}"/>
                                </div>
                                <button type="button" class="btn btn-sm btn-outline-primary rounded-pill w-100"
                                        data-bs-toggle="modal" data-bs-target="#joinModal">
                                    <i class="fas fa-key me-1"></i><spring:message code="dashboard.joinWithCode" text="Join with Code"/>
                                </button>
                            </div>
                        </div>
                    </div>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <!-- Archived Classes Section -->
    <c:if test="${not empty archivedClassrooms or viewMode == 'archived'}">
        <div id="archivedClassesSection" class="mt-5 pt-4 border-top">
            <div class="d-flex justify-content-between align-items-center mb-3">
                <h5 class="fw-bold mb-0 text-muted">
                    <i class="fas fa-archive me-2 text-secondary"></i><spring:message code="dashboard.archivedClasses" text="Archived Classes"/>
                    <span class="badge bg-secondary rounded-pill ms-2" style="font-size:0.75rem;">${not empty archivedClassrooms ? archivedClassrooms.size() : 0}</span>
                </h5>
            </div>
            <c:choose>
                <c:when test="${not empty archivedClassrooms}">
                    <div class="row g-4">
                        <c:forEach var="c" items="${archivedClassrooms}">
                            <c:set var="isArchStaff" value="${sessionScope.loggedUser.defaultRole != 'STUDENT'}"/>
                            <c:set var="isArchOwner" value="${isArchStaff and sessionScope.loggedUser.id == c.owner.id}"/>
                            <c:set var="isArchTeacher" value="${isArchStaff and (isArchOwner or (not empty teacherClassroomIds and teacherClassroomIds.contains(c.id)))}"/>
                            <div class="col-xl-4 col-lg-6 col-md-6">
                                <div class="classroom-card shadow-sm border opacity-75" style="border-radius:16px; overflow:visible;">
                                    <div class="card-header-band" style="background: linear-gradient(135deg, #64748b, #94a3b8);">
                                        <div class="d-flex justify-content-between align-items-start gap-2" style="position:relative; z-index:10;">
                                            <div class="min-w-0 flex-grow-1">
                                                <div class="card-class-name text-truncate">${c.className}</div>
                                                <div class="card-section text-truncate">${c.section} <span class="badge bg-dark-subtle text-dark ms-1"><spring:message code="dashboard.archivedBadge" text="Archived"/></span></div>
                                            </div>
                                            <c:if test="${isArchTeacher}">
                                                <div class="dropdown">
                                                    <button type="button" class="btn btn-sm text-white border-0 rounded-circle d-flex align-items-center justify-content-center"
                                                            style="width:32px; height:32px; background:rgba(15,23,42,0.28);"
                                                            data-bs-toggle="dropdown" aria-expanded="false">
                                                        <i class="fas fa-ellipsis-v"></i>
                                                    </button>
                                                    <ul class="dropdown-menu dropdown-menu-end border-0 shadow-lg" style="border-radius:12px; min-width:200px; z-index:1060;">
                                                        <li>
                                                            <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/${c.id}/report/preview">
                                                                <i class="fas fa-file-pdf me-2 text-danger"></i><spring:message code="classroom.pdfReport" text="PDF Grade Report"/>
                                                            </a>
                                                        </li>
                                                        <c:if test="${isArchOwner}">
                                                            <li>
                                                                <spring:message code="dashboard.restoreConfirm" text="Restore this classroom to active classes?" var="restoreConfirmMsg"/>
                                                                <form action="${pageContext.request.contextPath}/classroom/${c.id}/unarchive" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(restoreConfirmMsg)}');">
                                                                    <button type="submit" class="dropdown-item py-2 text-success">
                                                                        <i class="fas fa-undo me-2"></i><spring:message code="common.restore" text="Restore"/>
                                                                    </button>
                                                                </form>
                                                            </li>
                                                            <li><hr class="dropdown-divider my-1"></li>
                                                            <li>
                                                                <spring:message code="dashboard.deletePermanentConfirm" text="Permanently delete this classroom?" var="permDeleteConfirmMsg"/>
                                                                <form action="${pageContext.request.contextPath}/classroom/${c.id}/delete" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(permDeleteConfirmMsg)}');">
                                                                    <button type="submit" class="dropdown-item py-2 text-danger">
                                                                        <i class="fas fa-trash-alt me-2"></i><spring:message code="common.delete" text="Delete"/>
                                                                    </button>
                                                                </form>
                                                            </li>
                                                        </c:if>
                                                    </ul>
                                                </div>
                                            </c:if>
                                        </div>
                                        <div class="card-avatar-teacher">
                                            <span>${c.owner.name.substring(0,1).toUpperCase()}</span>
                                        </div>
                                    </div>
                                    <div class="card-body-content">
                                        <div class="card-teacher">
                                            <i class="fas fa-chalkboard-teacher me-1 text-secondary"></i>${c.owner.name}
                                        </div>
                                        <div class="card-meta-row">
                                            <span><spring:message code="dashboard.classCode" text="Class Code"/>:</span>
                                            <span class="card-code-badge bg-secondary text-white">${c.classCode}</span>
                                        </div>
                                    </div>
                                    <div class="card-footer-actions d-flex justify-content-between align-items-center">
                                        <a href="${pageContext.request.contextPath}/classroom/${c.id}" class="btn btn-sm btn-outline-secondary" style="border-radius:8px;">
                                            <span><spring:message code="common.view" text="View"/></span> <i class="fas fa-eye ms-1"></i>
                                        </a>
                                        <c:if test="${isArchTeacher}">
                                            <a href="${pageContext.request.contextPath}/classroom/${c.id}/report/preview" class="btn-card-icon text-danger" title="<spring:message code='classroom.pdfReport' text='PDF Grade Report'/>">
                                                <i class="fas fa-file-pdf"></i>
                                            </a>
                                        </c:if>
                                    </div>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="card border-0 shadow-sm text-center py-4" style="border-radius:16px;">
                        <div class="card-body">
                            <i class="fas fa-archive fa-2x text-muted opacity-50 mb-2"></i>
                            <div class="text-muted small"><spring:message code="dashboard.noArchivedClasses" text="No archived classes yet."/></div>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </c:if>
</div>

<!-- System Flows & Rules Modal -->
<div class="modal fade" id="systemFlowsModal" data-portal="body" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-lg modal-dialog-scrollable">
        <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
            <div class="modal-header border-bottom">
                <div>
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-sitemap text-primary me-2"></i>Project Flow &amp; Rules Guide</h5>
                    <small class="text-muted">Actual implemented rules in this Spring MVC + Hibernate application</small>
                </div>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body p-4">
                <ul class="nav nav-pills mb-3 gap-2" role="tablist">
                    <li class="nav-item"><button class="nav-link active btn-sm" data-bs-toggle="pill" data-bs-target="#flowRoleTab">Role Permissions</button></li>
                    <li class="nav-item"><button class="nav-link btn-sm" data-bs-toggle="pill" data-bs-target="#flowSubTab">Submission Status</button></li>
                    <li class="nav-item"><button class="nav-link btn-sm" data-bs-toggle="pill" data-bs-target="#flowGradeTab">Grade Calculation</button></li>
                    <li class="nav-item"><button class="nav-link btn-sm" data-bs-toggle="pill" data-bs-target="#flowNotifTab">Notification Triggers</button></li>
                </ul>
                <div class="tab-content">
                    <div class="tab-pane fade show active" id="flowRoleTab">
                        <div class="row g-3">
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 border bg-light h-100">
                                    <div class="fw-bold text-primary mb-2"><i class="fas fa-crown text-warning me-1"></i>Owner (Main Teacher)</div>
                                    <ul class="small ps-3 mb-0">
                                        <li>Create, edit, archive &amp; delete classroom</li>
                                        <li>Share Student Code &amp; Teacher Invite Code</li>
                                        <li>Assign Co-Teachers, transfer ownership, remove members</li>
                                        <li>All Teacher classwork, grading &amp; grade report actions</li>
                                    </ul>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 border bg-light h-100">
                                    <div class="fw-bold text-info mb-2"><i class="fas fa-user-shield me-1"></i>Co-Teacher</div>
                                    <ul class="small ps-3 mb-0">
                                        <li>Post, edit &amp; delete announcements</li>
                                        <li>Create, edit, publish &amp; delete classwork &amp; topics</li>
                                        <li>Grade submissions &amp; view class Gradebook</li>
                                        <li>Export PDF/TXT reports &amp; manage student members</li>
                                    </ul>
                                </div>
                            </div>
                            <div class="col-md-4">
                                <div class="p-3 rounded-3 border bg-light h-100">
                                    <div class="fw-bold text-success mb-2"><i class="fas fa-user-graduate me-1"></i>Student</div>
                                    <ul class="small ps-3 mb-0">
                                        <li>Join class using Student Class Code</li>
                                        <li>Read stream, like &amp; comment</li>
                                        <li>View POSTED classwork, submit &amp; unsubmit (before graded)</li>
                                        <li>View own grade/feedback &amp; review teacher (1–5&#9733;)</li>
                                    </ul>
                                </div>
                            </div>
                        </div>
                    </div>
                    <div class="tab-pane fade" id="flowSubTab">
                        <div class="p-3 rounded-3 border bg-light small">
                            <div class="fw-bold mb-2">Classwork &amp; Submission Lifecycle:</div>
                            <ol class="mb-2 ps-3">
                                <li><strong>Classwork Status:</strong> Teacher creates as <code>DRAFT</code> (hidden from students), <code>SCHEDULED</code>, or <code>POSTED</code> (visible to students; one-click Publish converts <code>DRAFT &rarr; POSTED</code>).</li>
                                <li><strong>ASSIGNED:</strong> Default state before student submits.</li>
                                <li><strong>TURNED_IN (+ Late):</strong> Student submits answer/file via <code>POST /classwork/{id}/submit</code>. If submitted after <code>dueDate</code>, <code>isLate = true</code>.</li>
                                <li><strong>UNSUBMIT (Resubmit):</strong> Allowed only while status &ne; <code>GRADED</code>. Resets status to <code>ASSIGNED</code>, saves <code>unsubmittedAt</code> (auto-deleted after 1 month if never resubmitted).</li>
                                <li><strong>GRADED:</strong> Teacher saves score &amp; feedback; locks unsubmit and publishes score to student &amp; Gradebook.</li>
                            </ol>
                        </div>
                    </div>
                    <div class="tab-pane fade" id="flowGradeTab">
                        <div class="p-3 rounded-3 border bg-light small">
                            <div class="fw-bold mb-2">How Assignments Enter the Gradebook:</div>
                            <ol class="mb-2 ps-3">
                                <li>Teacher creates Grade Categories (total weight &le; 100%) and posts Classwork with <code>status = POSTED</code> and <code>points != null</code>.</li>
                                <li>Each student cell reads their <code>Submission</code>: <code>GRADED</code> shows <em>score/max</em>, <code>TURNED_IN</code> shows pending review, otherwise <em>Missing</em>.</li>
                                <li><strong>Overall % Formula:</strong> <code>(Sum of GRADED scores &divide; Sum of Gradeable Max Points) &times; 100%</code> (both in Gradebook UI and OpenPDF/TXT Reports).</li>
                            </ol>
                        </div>
                    </div>
                    <div class="tab-pane fade" id="flowNotifTab">
                        <div class="p-3 rounded-3 border bg-light small">
                            <div class="fw-bold mb-2">When Notifications Appear (Top 20 via GlobalNotificationAdvice):</div>
                            <ul class="mb-0 ps-3">
                                <li><strong>Student Joins Class:</strong> Persistent DB alert to Class Owner.</li>
                                <li><strong>New Assignment Posted (<code>POSTED</code>):</strong> Dynamic alert to enrolled Students until turned in.</li>
                                <li><strong>Teacher Posts Announcement:</strong> Dynamic alert to enrolled Students.</li>
                                <li><strong>Classwork Missing Due Date:</strong> Dynamic <code>WARNING</code> alert to Teachers.</li>
                                <li><strong>Student Turns In Work:</strong> Dynamic alert to Teachers linking to <code>/submission/{id}</code>.</li>
                                <li><strong>Teacher Grades Work:</strong> Dynamic <code>SUCCESS</code> alert to Student with score.</li>
                                <li><strong>Student Reviews Teacher:</strong> Persistent DB alert to Class Owner.</li>
                            </ul>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Join Class Modal -->
<div class="modal fade" id="joinModal" data-portal="body" tabindex="-1">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg custom-card" style="border-radius:18px;">
            <div class="modal-header border-0 pb-0">
                <h5 class="modal-title fw-bold"><i class="fas fa-sign-in-alt me-2 text-primary"></i><span><spring:message code="dashboard.joinModalTitle" text="Join a Class"/></span></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <div class="modal-body">
                <p class="text-muted small"><spring:message code="dashboard.joinModalDesc" text="Ask your teacher for the class code, or enter a designated Teacher Invite Code to join as a Co-Teacher."/></p>
                <form action="${pageContext.request.contextPath}/classroom/join" method="post">
                    <div class="mb-4">
                        <label class="form-label fw-semibold small"><spring:message code="dashboard.classCodeInputLabel" text="Class Code or Teacher Invite Code"/></label>
                        <input type="text" class="form-control form-control-lg fw-bold font-monospace" name="classCode"
                               placeholder="e.g. CS1234 or T-..." style="text-align:center; letter-spacing:2px;" required>
                    </div>
                    <button type="submit" class="btn btn-primary-gradient w-100 py-2">
                        <i class="fas fa-sign-in-alt me-2"></i><span><spring:message code="dashboard.joinClass" text="Join Class"/></span>
                    </button>
                </form>
            </div>
        </div>
    </div>
</div>

<!-- Report Class Modal -->
<div class="modal fade" id="reportClassModal" data-portal="body" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg custom-card" style="border-radius:18px;">
            <div class="modal-header border-bottom">
                <h5 class="modal-title fw-bold mb-0"><i class="fas fa-flag text-warning me-2"></i><spring:message code="classroom.reportClass" text="Report Class"/></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="reportClassForm" action="" method="post">
                <div class="modal-body p-4">
                    <div class="mb-3">
                        <span class="small text-muted"><spring:message code="classroom.reportingClassLabel" text="Classroom:"/></span>
                        <strong id="reportClassNameLabel" class="ms-1"></strong>
                    </div>
                    <div class="mb-2">
                        <label class="form-label fw-semibold small"><spring:message code="classroom.reportReasonPrompt" text="Reason for reporting this class"/></label>
                        <textarea name="reason" id="reportReasonInput" class="form-control" rows="4" required maxlength="1000"
                                  placeholder="<spring:message code='classroom.reportReasonPlaceholder' text='Describe what is inappropriate or why this class should be reviewed by the Owner...'/>"></textarea>
                    </div>
                </div>
                <div class="modal-footer border-0 pt-0 px-4 pb-4">
                    <button type="button" class="btn btn-light rounded-pill px-4" data-bs-dismiss="modal"><spring:message code="common.cancel" text="Cancel"/></button>
                    <button type="submit" class="btn btn-warning rounded-pill px-4 fw-semibold">
                        <i class="fas fa-paper-plane me-1"></i><spring:message code="classroom.submitReport" text="Submit Report"/>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function copyInviteLink(code) {
        var url = window.location.origin + '${pageContext.request.contextPath}/classroom/join?code=' + encodeURIComponent(code);
        if (navigator.clipboard) {
            navigator.clipboard.writeText(url).then(function() {
                alert(url);
            });
        } else {
            prompt('', url);
        }
    }
    function openReportClassModal(btn) {
        var cid = btn.getAttribute('data-class-id');
        var cname = btn.getAttribute('data-class-name') || '';
        document.getElementById('reportClassForm').action = '${pageContext.request.contextPath}/classroom/' + encodeURIComponent(cid) + '/report';
        document.getElementById('reportClassNameLabel').textContent = cname;
        document.getElementById('reportReasonInput').value = '';
        bootstrap.Modal.getOrCreateInstance(document.getElementById('reportClassModal')).show();
    }
    document.addEventListener('DOMContentLoaded', function() {
        const inlineInput = document.getElementById('inlineClassSearch');
        const navInput = document.getElementById('classSearchInput');
        if (inlineInput) {
            inlineInput.addEventListener('input', function() {
                if (navInput) {
                    navInput.value = inlineInput.value;
                    navInput.dispatchEvent(new Event('input'));
                }
            });
            inlineInput.addEventListener('keyup', function() {
                if (navInput) {
                    navInput.value = inlineInput.value;
                    navInput.dispatchEvent(new Event('keyup'));
                }
            });
            if (navInput) {
                navInput.addEventListener('input', function() {
                    inlineInput.value = navInput.value;
                });
            }
        }
    });
</script>
</body>
</html>
