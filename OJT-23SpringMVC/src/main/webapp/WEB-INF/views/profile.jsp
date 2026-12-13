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
    <title><spring:message code="profile.title" text="User Profile – Google Classroom"/></title>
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
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
</jsp:include>

<!-- SIDEBAR -->
<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="profile"/>
</jsp:include>

<!-- MAIN CONTAINER -->
<div class="main-content">
<div class="mx-auto" style="max-width: 850px;">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><spring:message code="nav.myProfile" text="My Profile"/></span>
        </div>
        <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToDashboard" text="Back to Dashboard"/>
        </a>
    </div>

    <c:if test="${not empty success}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-check-circle fa-lg"></i>
            <div>${success}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <c:if test="${not empty error}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 shadow-sm" role="alert" style="border-radius:12px;">
            <i class="fas fa-exclamation-triangle fa-lg"></i>
            <div>${error}</div>
            <button type="button" class="btn-close ms-auto" data-bs-dismiss="alert"></button>
        </div>
    </c:if>

    <div class="card border-0 shadow-sm custom-card mb-4" style="border-radius:20px;">
        <div class="card-body p-4 p-md-5">
            <div class="text-center pb-4 border-bottom mb-4">
                <div class="position-relative d-inline-block">
                    <c:choose>
                        <c:when test="${not empty user.profileImage}">
                            <c:set var="profileImg" value="${user.profileImage}" />
                            <c:choose>
                                <c:when test="${fn:startsWith(profileImg, 'http://') or fn:startsWith(profileImg, 'https://')}">
                                    <c:set var="profileImgSrc" value="${profileImg}" />
                                </c:when>
                                <c:when test="${fn:startsWith(profileImg, '/')}">
                                    <c:set var="profileImgSrc" value="${pageContext.request.contextPath}${profileImg}" />
                                </c:when>
                                <c:when test="${fn:startsWith(profileImg, 'resources/')}">
                                    <c:set var="profileImgSrc" value="${pageContext.request.contextPath}/${profileImg}" />
                                </c:when>
                                <c:otherwise>
                                    <c:set var="profileImgSrc" value="${pageContext.request.contextPath}/uploads/${profileImg}" />
                                </c:otherwise>
                            </c:choose>
                            <img src="${profileImgSrc}" alt="Profile"
                                 class="rounded-circle shadow" id="profilePreview"
                                 style="width: 120px; height: 120px; object-fit: cover; border: 4px solid var(--primary);"
                                 onerror="this.onerror=null;this.src='data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E';">
                        </c:when>
                        <c:otherwise>
                            <div class="user-avatar shadow mx-auto" id="profilePlaceholder"
                                 style="width: 120px; height: 120px; font-size: 2.8rem; border: 4px solid var(--primary);">
                                ${user.name.substring(0,1).toUpperCase()}
                            </div>
                            <img src="data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E" alt="Profile" class="rounded-circle shadow d-none" id="profilePreview"
                                 style="width: 120px; height: 120px; object-fit: cover; border: 4px solid var(--primary);"
                                 onerror="this.onerror=null;this.src='data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E';">
                        </c:otherwise>
                    </c:choose>
                    <label for="profileImageFileInput" class="btn btn-sm btn-primary-gradient position-absolute bottom-0 end-0 rounded-circle"
                           style="width: 38px; height: 38px; display: flex; align-items: center; justify-content: center; cursor: pointer;" title="<spring:message code='profile.changePhoto' text='Change Photo'/>">
                        <i class="fas fa-camera"></i>
                    </label>
                </div>

                <h4 class="fw-bold mt-3 mb-1" id="userDisplayName">${user.name}</h4>
                <div class="text-muted small mb-2">${user.email}</div>
                <span class="badge rounded-pill bg-primary-subtle text-primary px-3 py-2 fw-semibold" style="font-size:0.85rem;">
                    <i class="fas ${user.defaultRole == 'OWNER' ? 'fa-crown' : (user.defaultRole == 'TEACHER' ? 'fa-chalkboard-teacher' : 'fa-user-graduate')} me-1"></i>
                    <c:choose>
                        <c:when test="${user.defaultRole == 'OWNER'}"><spring:message code="role.OWNER" text="Owner"/></c:when>
                        <c:when test="${user.defaultRole == 'TEACHER'}"><spring:message code="role.TEACHER" text="Teacher"/></c:when>
                        <c:otherwise><spring:message code="role.STUDENT" text="Student"/></c:otherwise>
                    </c:choose>
                </span>

                <!-- Upload Form -->
                <form action="${pageContext.request.contextPath}/profile/upload" method="post" enctype="multipart/form-data" id="uploadForm" class="mt-3">
                    <input type="file" name="profileImageFile" id="profileImageFileInput" class="d-none" accept="image/*" onchange="previewAndSubmitImage(this)">
                    <small class="text-muted d-block mt-2"><spring:message code="profile.uploadHint" text="Click camera icon to upload profile photo (JPG, PNG, GIF up to 10MB)"/></small>
                </form>
            </div>

            <!-- Profile Details Form -->
            <form action="${pageContext.request.contextPath}/profile/update" method="post">
                <h5 class="fw-bold mb-3"><i class="fas fa-user-edit me-2 text-primary"></i><span><spring:message code="profile.editInfo" text="Edit Profile Information"/></span></h5>

                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label fw-semibold small text-muted"><spring:message code="profile.fullName" text="Full Name"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-user text-muted"></i></span>
                            <input type="text" name="name" class="form-control border-start-0" value="${user.name}" required>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-semibold small text-muted"><spring:message code="profile.emailReadOnly" text="Email Address (Read Only)"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-envelope text-muted"></i></span>
                            <input type="email" class="form-control border-start-0" value="${user.email}" readonly disabled>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-semibold small text-muted"><spring:message code="profile.newPassword" text="New Password (leave blank to keep current)"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-lock text-muted"></i></span>
                            <input type="password" name="password" class="form-control border-start-0" placeholder="••••••••">
                        </div>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-semibold small text-muted"><spring:message code="profile.role" text="Role"/></label>
                        <div class="input-group">
                            <span class="input-group-text bg-light border-end-0"><i class="fas fa-id-badge text-muted"></i></span>
                            <c:choose>
                                <c:when test="${user.defaultRole == 'OWNER'}"><spring:message code="role.OWNER" text="Owner" var="roleLabel"/></c:when>
                                <c:when test="${user.defaultRole == 'TEACHER'}"><spring:message code="role.TEACHER" text="Teacher" var="roleLabel"/></c:when>
                                <c:otherwise><spring:message code="role.STUDENT" text="Student" var="roleLabel"/></c:otherwise>
                            </c:choose>
                            <input type="text" class="form-control border-start-0" value="${roleLabel}" readonly disabled>
                        </div>
                    </div>
                </div>

                <div class="d-flex justify-content-end gap-2 mt-4 pt-3 border-top">
                    <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary px-4" style="border-radius:10px;">
                        <spring:message code="common.cancel" text="Cancel"/>
                    </a>
                    <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                        <i class="fas fa-save me-1"></i><spring:message code="common.saveChanges" text="Save Changes"/>
                    </button>
                </div>
            </form>
        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function previewAndSubmitImage(input) {
        if (input.files && input.files[0]) {
            var reader = new FileReader();
            reader.onload = function(e) {
                var preview = document.getElementById('profilePreview');
                var placeholder = document.getElementById('profilePlaceholder');
                preview.src = e.target.result;
                preview.classList.remove('d-none');
                if (placeholder) placeholder.classList.add('d-none');
            };
            reader.readAsDataURL(input.files[0]);
            document.getElementById('uploadForm').submit();
        }
    }
</script>
</body>
</html>
