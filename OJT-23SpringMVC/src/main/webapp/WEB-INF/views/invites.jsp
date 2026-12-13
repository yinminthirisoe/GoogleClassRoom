<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="invites.pageTitle" text="Class Invitations – Google Classroom"/></title>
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
    <jsp:param name="activeNav" value="invites"/>
</jsp:include>

<div class="main-content">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div>
            <h4 class="fw-bold mb-1"><i class="fas fa-envelope-open-text text-primary me-2"></i><spring:message code="invites.heading" text="Class Invitations"/></h4>
            <p class="text-muted small mb-0"><spring:message code="invites.subtitle" text="Accept invitations to join classes directly, or review invitations you have sent."/></p>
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

    <!-- Pending Invitations -->
    <div class="card border-0 shadow-sm mb-4" style="border-radius:16px;">
        <div class="card-body p-4">
            <h5 class="fw-bold mb-3">
                <i class="fas fa-inbox text-primary me-2"></i><spring:message code="invites.pendingTitle" text="Pending Invitations"/>
                <c:if test="${not empty pendingInvites}">
                    <span class="badge bg-primary rounded-pill ms-1">${pendingInvites.size()}</span>
                </c:if>
            </h5>
            <c:choose>
                <c:when test="${not empty pendingInvites}">
                    <div class="d-flex flex-column gap-3">
                        <c:forEach var="inv" items="${pendingInvites}">
                            <div class="p-3 bg-light rounded-4 border d-flex justify-content-between align-items-center flex-wrap gap-3">
                                <div>
                                    <div class="fw-bold fs-6"><c:out value="${inv.classroom.className}"/></div>
                                    <div class="small text-muted">
                                        <c:if test="${not empty inv.classroom.section}"><c:out value="${inv.classroom.section}"/> &bull; </c:if>
                                        <spring:message code="invites.invitedBy" text="Invited by"/> <strong><c:out value="${inv.sender.name}"/></strong>
                                        &bull; <spring:message code="profile.role" text="Role"/>:
                                        <span class="badge ${inv.role == 'TEACHER' ? 'bg-info-subtle text-info' : 'bg-success-subtle text-success'} rounded-pill">${inv.role}</span>
                                        &bull; <fmt:formatDate value="${inv.createdAt}" pattern="MMM dd, yyyy hh:mm a"/>
                                    </div>
                                </div>
                                <div class="d-flex gap-2">
                                    <form action="${pageContext.request.contextPath}/invites/${inv.id}/accept" method="post" class="m-0">
                                        <button type="submit" class="btn btn-sm btn-primary-gradient rounded-pill px-4">
                                            <i class="fas fa-check me-1"></i><spring:message code="invites.acceptAndJoin" text="Accept &amp; Join"/>
                                        </button>
                                    </form>
                                    <form action="${pageContext.request.contextPath}/invites/${inv.id}/decline" method="post" class="m-0">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                            <spring:message code="invites.decline" text="Decline"/>
                                        </button>
                                    </form>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="text-center text-muted py-4">
                        <i class="fas fa-envelope-open fa-2x opacity-50 mb-2"></i>
                        <div class="small"><spring:message code="invites.noPending" text="You have no pending class invitations."/></div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Sent Invitations -->
    <div class="card border-0 shadow-sm" style="border-radius:16px;">
        <div class="card-body p-4">
            <h5 class="fw-bold mb-3"><i class="fas fa-paper-plane text-success me-2"></i><spring:message code="invites.sentTitle" text="Sent Invitations"/></h5>
            <c:choose>
                <c:when test="${not empty sentInvites}">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light">
                                <tr>
                                    <th><spring:message code="dashboard.selectClass" text="Classroom"/></th>
                                    <th><spring:message code="invites.recipient" text="Recipient"/></th>
                                    <th><spring:message code="profile.role" text="Role"/></th>
                                    <th><spring:message code="grades.status" text="Status"/></th>
                                    <th><spring:message code="common.date" text="Sent"/></th>
                                </tr>
                            </thead>
                            <tbody>
                                <c:forEach var="sinv" items="${sentInvites}">
                                    <tr>
                                        <td class="fw-semibold"><c:out value="${sinv.classroom.className}"/></td>
                                        <td><c:out value="${sinv.recipient.name}"/> <span class="text-muted small">(<c:out value="${sinv.recipient.email}"/>)</span></td>
                                        <td><span class="badge bg-light text-dark border rounded-pill">${sinv.role}</span></td>
                                        <td>
                                            <c:choose>
                                                <c:when test="${sinv.status == 'ACCEPTED'}"><span class="badge bg-success rounded-pill">Accepted</span></c:when>
                                                <c:when test="${sinv.status == 'DECLINED'}"><span class="badge bg-secondary rounded-pill">Declined</span></c:when>
                                                <c:otherwise><span class="badge bg-warning text-dark rounded-pill">Pending</span></c:otherwise>
                                            </c:choose>
                                        </td>
                                        <td class="small text-muted"><fmt:formatDate value="${sinv.createdAt}" pattern="MMM dd, yyyy"/></td>
                                    </tr>
                                </c:forEach>
                            </tbody>
                        </table>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="text-center text-muted py-3 small"><spring:message code="invites.noSent" text="You haven't sent any invitations yet."/></div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
</body>
</html>
