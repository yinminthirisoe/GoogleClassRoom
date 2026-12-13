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
    <title><spring:message code="moderation.pageTitle" text="Moderation &amp; Ban List – Google Classroom"/></title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
    <link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&family=Inter:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
    <script>
        (function(){
            var t = localStorage.getItem('gc_theme') || document.documentElement.getAttribute('data-theme') || 'light';
            document.documentElement.setAttribute('data-theme', t);
        })();
    </script>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
</jsp:include>

<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="moderation"/>
</jsp:include>

<div class="main-content">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div>
            <h4 class="fw-bold mb-1"><i class="fas fa-shield-alt text-danger me-2"></i><spring:message code="moderation.heading" text="Moderation, Class Reports &amp; Ban List"/></h4>
            <p class="text-muted small mb-0"><spring:message code="moderation.subtitle" text="Review reported classes, ban violating classes or Teacher/Student accounts, and manage the Ban List."/></p>
        </div>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="common.backToDashboard" text="Back to Dashboard"/>
        </a>
    </div>

    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-3" style="border-radius:12px;">
            <i class="fas fa-check-circle"></i><div>${successMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-3" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle"></i><div>${errorMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <!-- Summary Cards -->
    <div class="row g-3 mb-4">
        <div class="col-md-4">
            <div class="card border-0 shadow-sm p-3" style="border-radius:16px;">
                <div class="text-muted small fw-semibold"><spring:message code="moderation.pendingReports" text="Pending Class Reports"/></div>
                <div class="fs-3 fw-bold text-warning">${pendingReportCount}</div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card border-0 shadow-sm p-3" style="border-radius:16px;">
                <div class="text-muted small fw-semibold"><spring:message code="moderation.bannedClassesCount" text="Banned Classes"/></div>
                <div class="fs-3 fw-bold text-danger">${not empty bannedClassrooms ? bannedClassrooms.size() : 0}</div>
            </div>
        </div>
        <div class="col-md-4">
            <div class="card border-0 shadow-sm p-3" style="border-radius:16px;">
                <div class="text-muted small fw-semibold"><spring:message code="moderation.bannedAccountsCount" text="Banned User Accounts"/></div>
                <div class="fs-3 fw-bold text-danger">${not empty bannedUsers ? bannedUsers.size() : 0}</div>
            </div>
        </div>
    </div>

    <!-- Tabs -->
    <ul class="nav nav-pills mb-3 gap-2" role="tablist">
        <li class="nav-item">
            <button class="nav-link active rounded-pill px-4" data-bs-toggle="pill" data-bs-target="#modReportsTab">
                <i class="fas fa-flag me-1"></i><spring:message code="moderation.tabReports" text="Class Reports"/>
                <c:if test="${pendingReportCount > 0}"><span class="badge bg-danger ms-1">${pendingReportCount}</span></c:if>
            </button>
        </li>
        <li class="nav-item">
            <button class="nav-link rounded-pill px-4" data-bs-toggle="pill" data-bs-target="#modAccountsTab">
                <i class="fas fa-users me-1"></i><spring:message code="moderation.tabAccounts" text="Teachers &amp; Students"/>
            </button>
        </li>
        <li class="nav-item">
            <button class="nav-link rounded-pill px-4" data-bs-toggle="pill" data-bs-target="#modBanListTab">
                <i class="fas fa-ban me-1"></i><spring:message code="moderation.tabBanList" text="Ban List"/>
                <span class="badge bg-secondary ms-1">${(not empty bannedUsers ? bannedUsers.size() : 0) + (not empty bannedClassrooms ? bannedClassrooms.size() : 0)}</span>
            </button>
        </li>
    </ul>

    <div class="tab-content">
        <!-- 1. Class Reports -->
        <div class="tab-pane fade show active" id="modReportsTab">
            <div class="card border-0 shadow-sm" style="border-radius:16px;">
                <div class="card-body p-4">
                    <h5 class="fw-bold mb-3"><i class="fas fa-flag text-danger me-2"></i><spring:message code="moderation.reportedClassesHeading" text="Reported Classrooms"/></h5>
                    <c:choose>
                        <c:when test="${not empty reports}">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th><spring:message code="dashboard.selectClass" text="Classroom"/></th>
                                            <th><spring:message code="moderation.reporter" text="Reported By"/></th>
                                            <th><spring:message code="moderation.reportReason" text="Reason"/></th>
                                            <th><spring:message code="grades.status" text="Status"/></th>
                                            <th class="text-end"><spring:message code="common.actions" text="Actions"/></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="rep" items="${reports}">
                                            <tr>
                                                <td>
                                                    <div class="fw-semibold"><c:out value="${rep.classroom.className}"/></div>
                                                    <div class="small text-muted">
                                                        Owner: <c:out value="${rep.classroom.owner.name}"/> &bull; <fmt:formatDate value="${rep.createdAt}" pattern="MMM dd, yyyy hh:mm a"/>
                                                    </div>
                                                </td>
                                                <td>
                                                    <div><c:out value="${rep.reporter.name}"/></div>
                                                    <div class="small text-muted"><c:out value="${rep.reporter.email}"/></div>
                                                </td>
                                                <td>
                                                    <span class="badge bg-warning-subtle text-dark border text-wrap text-start" style="max-width:300px; font-weight:500;">
                                                        <c:out value="${rep.reason}"/>
                                                    </span>
                                                </td>
                                                <td>
                                                    <c:choose>
                                                        <c:when test="${rep.status == 'REVIEWED_BANNED'}">
                                                            <span class="badge bg-danger rounded-pill"><spring:message code="moderation.statusBanned" text="Banned"/></span>
                                                        </c:when>
                                                        <c:when test="${rep.status == 'DISMISSED'}">
                                                            <span class="badge bg-secondary rounded-pill"><spring:message code="moderation.statusDismissed" text="Dismissed"/></span>
                                                        </c:when>
                                                        <c:otherwise>
                                                            <span class="badge bg-warning text-dark rounded-pill"><spring:message code="moderation.statusPending" text="Pending"/></span>
                                                        </c:otherwise>
                                                    </c:choose>
                                                </td>
                                                <td class="text-end">
                                                    <c:if test="${rep.status == 'PENDING'}">
                                                        <div class="d-inline-flex gap-2">
                                                            <form action="${pageContext.request.contextPath}/moderation/report/${rep.id}/ban-class" method="post" class="m-0"
                                                                  onsubmit="return confirm('Ban this classroom based on this report?');">
                                                                <button type="submit" class="btn btn-sm btn-danger rounded-pill px-3">
                                                                    <i class="fas fa-ban me-1"></i><spring:message code="moderation.banClass" text="Ban Class"/>
                                                                </button>
                                                            </form>
                                                            <form action="${pageContext.request.contextPath}/moderation/report/${rep.id}/dismiss" method="post" class="m-0">
                                                                <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                                                    <spring:message code="moderation.dismiss" text="Dismiss"/>
                                                                </button>
                                                            </form>
                                                        </div>
                                                    </c:if>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center text-muted py-5">
                                <i class="fas fa-check-circle fa-3x text-success opacity-50 mb-3"></i>
                                <h6><spring:message code="moderation.noReports" text="No class reports submitted yet."/></h6>
                            </div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- 2. Teacher & Student Accounts -->
        <div class="tab-pane fade" id="modAccountsTab">
            <div class="card border-0 shadow-sm" style="border-radius:16px;">
                <div class="card-body p-4">
                    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                        <h5 class="fw-bold mb-0"><i class="fas fa-user-lock text-primary me-2"></i><spring:message code="moderation.manageAccounts" text="Ban Teacher or Student Accounts"/></h5>
                        <input type="text" id="modUserFilter" class="form-control form-control-sm" style="max-width:260px;"
                               placeholder="<spring:message code='people.searchPlaceholder' text='Type name or email to search...'/>"
                               oninput="filterModUsers(this.value)">
                    </div>
                    <c:choose>
                        <c:when test="${not empty activeUsers}">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0" id="modUsersTable">
                                    <thead class="table-light">
                                        <tr>
                                            <th>ID</th>
                                            <th><spring:message code="profile.fullName" text="Name"/></th>
                                            <th><spring:message code="auth.email" text="Email"/></th>
                                            <th><spring:message code="profile.role" text="Role"/></th>
                                            <th class="text-end"><spring:message code="common.actions" text="Actions"/></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="u" items="${activeUsers}">
                                            <tr class="mod-user-row" data-search="${fn:toLowerCase(u.name)} ${fn:toLowerCase(u.email)} ${fn:toLowerCase(u.defaultRole)}">
                                                <td>${u.id}</td>
                                                <td class="fw-semibold"><c:out value="${u.name}"/></td>
                                                <td><c:out value="${u.email}"/></td>
                                                <td>
                                                    <span class="badge ${u.defaultRole == 'TEACHER' ? 'bg-info-subtle text-info' : 'bg-success-subtle text-success'} rounded-pill px-3">
                                                        ${u.defaultRole}
                                                    </span>
                                                </td>
                                                <td class="text-end">
                                                    <button type="button" class="btn btn-sm btn-outline-danger rounded-pill px-3"
                                                            data-uid="${u.id}" data-uname="<c:out value='${u.name}'/>"
                                                            onclick="openBanUserModal(this.dataset.uid, this.dataset.uname)">
                                                        <i class="fas fa-ban me-1"></i><spring:message code="moderation.banAccount" text="Ban Account"/>
                                                    </button>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center text-muted py-4"><spring:message code="moderation.noActiveUsers" text="No active Teacher or Student accounts."/></div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>

        <!-- 3. Ban List (Banned Users & Banned Classes) -->
        <div class="tab-pane fade" id="modBanListTab">
            <div class="card border-0 shadow-sm mb-4" style="border-radius:16px;">
                <div class="card-body p-4">
                    <h5 class="fw-bold mb-3 text-danger"><i class="fas fa-user-slash me-2"></i><spring:message code="moderation.bannedUsersList" text="Banned Teacher &amp; Student Accounts"/></h5>
                    <c:choose>
                        <c:when test="${not empty bannedUsers}">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th><spring:message code="profile.fullName" text="Name"/></th>
                                            <th><spring:message code="auth.email" text="Email"/></th>
                                            <th><spring:message code="profile.role" text="Role"/></th>
                                            <th><spring:message code="moderation.banReason" text="Ban Reason"/></th>
                                            <th class="text-end"><spring:message code="common.actions" text="Actions"/></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="bu" items="${bannedUsers}">
                                            <tr>
                                                <td class="fw-semibold"><c:out value="${bu.name}"/></td>
                                                <td><c:out value="${bu.email}"/></td>
                                                <td><span class="badge bg-secondary rounded-pill">${bu.defaultRole}</span></td>
                                                <td class="text-danger small"><c:out value="${not empty bu.banReason ? bu.banReason : 'Banned by Owner'}"/></td>
                                                <td class="text-end">
                                                    <form action="${pageContext.request.contextPath}/moderation/user/${bu.id}/unban" method="post" class="m-0">
                                                        <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-3">
                                                            <i class="fas fa-undo me-1"></i><spring:message code="moderation.unban" text="Unban"/>
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center text-muted py-4"><spring:message code="moderation.noBannedUsers" text="No banned user accounts."/></div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="card border-0 shadow-sm" style="border-radius:16px;">
                <div class="card-body p-4">
                    <h5 class="fw-bold mb-3 text-danger"><i class="fas fa-ban me-2"></i><spring:message code="moderation.bannedClassesList" text="Banned Classrooms"/></h5>
                    <c:choose>
                        <c:when test="${not empty bannedClassrooms}">
                            <div class="table-responsive">
                                <table class="table table-hover align-middle mb-0">
                                    <thead class="table-light">
                                        <tr>
                                            <th><spring:message code="dashboard.selectClass" text="Classroom"/></th>
                                            <th><spring:message code="role.OWNER" text="Class Owner"/></th>
                                            <th><spring:message code="moderation.banReason" text="Ban Reason"/></th>
                                            <th class="text-end"><spring:message code="common.actions" text="Actions"/></th>
                                        </tr>
                                    </thead>
                                    <tbody>
                                        <c:forEach var="bc" items="${bannedClassrooms}">
                                            <tr>
                                                <td class="fw-semibold"><c:out value="${bc.className}"/> (${bc.classCode})</td>
                                                <td><c:out value="${bc.owner.name}"/></td>
                                                <td class="text-danger small"><c:out value="${bc.banReason}"/></td>
                                                <td class="text-end">
                                                    <form action="${pageContext.request.contextPath}/moderation/classroom/${bc.id}/unban" method="post" class="m-0">
                                                        <button type="submit" class="btn btn-sm btn-outline-success rounded-pill px-3">
                                                            <i class="fas fa-undo me-1"></i><spring:message code="moderation.unban" text="Unban"/>
                                                        </button>
                                                    </form>
                                                </td>
                                            </tr>
                                        </c:forEach>
                                    </tbody>
                                </table>
                            </div>
                        </c:when>
                        <c:otherwise>
                            <div class="text-center text-muted py-4"><spring:message code="moderation.noBannedClasses" text="No banned classrooms."/></div>
                        </c:otherwise>
                    </c:choose>
                </div>
            </div>
        </div>
    </div>
</div>

<!-- Ban User Modal -->
<div class="modal fade" id="banUserModal" data-portal="body" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered">
        <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
            <div class="modal-header border-bottom">
                <h5 class="modal-title fw-bold text-danger"><i class="fas fa-ban me-2"></i><spring:message code="moderation.banAccount" text="Ban Account"/>: <span id="banUserTargetName"></span></h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
            </div>
            <form id="banUserForm" method="post">
                <div class="modal-body p-4">
                    <label class="form-label small fw-semibold"><spring:message code="moderation.banReason" text="Reason for Ban"/></label>
                    <textarea name="reason" class="form-control" rows="3" required placeholder="e.g. Policy violation, spam, or reported misconduct..."></textarea>
                </div>
                <div class="modal-footer border-0 pt-0 px-4 pb-4">
                    <button type="button" class="btn btn-outline-secondary rounded-pill" data-bs-dismiss="modal"><spring:message code="common.cancel" text="Cancel"/></button>
                    <button type="submit" class="btn btn-danger rounded-pill px-4"><i class="fas fa-ban me-1"></i><spring:message code="moderation.confirmBan" text="Confirm Ban"/></button>
                </div>
            </form>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function openBanUserModal(uid, uname) {
        document.getElementById('banUserTargetName').textContent = uname || '';
        document.getElementById('banUserForm').action = '${pageContext.request.contextPath}/moderation/user/' + uid + '/ban';
        new bootstrap.Modal(document.getElementById('banUserModal')).show();
    }
    function filterModUsers(q) {
        var term = (q || '').trim().toLowerCase();
        document.querySelectorAll('.mod-user-row').forEach(function(row) {
            var hay = row.getAttribute('data-search') || '';
            row.style.display = (!term || hay.indexOf(term) !== -1) ? '' : 'none';
        });
    }
</script>
</body>
</html>
