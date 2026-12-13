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
    <title><spring:message code="settings.title" text="Settings &amp; Profile – Google Classroom"/></title>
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
        [data-theme="dark"] .custom-card h1,
        [data-theme="dark"] .custom-card h2,
        [data-theme="dark"] .custom-card h3,
        [data-theme="dark"] .custom-card h4,
        [data-theme="dark"] .custom-card h5,
        [data-theme="dark"] .custom-card h6,
        [data-theme="dark"] .custom-card label,
        [data-theme="dark"] .custom-card .form-label,
        [data-theme="dark"] .custom-card .form-check-label,
        [data-theme="dark"] .custom-card .fw-semibold.text-dark,
        body.dark-mode .custom-card h1,
        body.dark-mode .custom-card h2,
        body.dark-mode .custom-card h3,
        body.dark-mode .custom-card h4,
        body.dark-mode .custom-card h5,
        body.dark-mode .custom-card h6,
        body.dark-mode .custom-card label,
        body.dark-mode .custom-card .form-label,
        body.dark-mode .custom-card .form-check-label,
        body.dark-mode .custom-card .fw-semibold.text-dark {
            color: #F8FAFC !important;
        }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<jsp:include page="fragments/navbar.jsp">
    <jsp:param name="backUrl" value="/dashboard"/>
    <jsp:param name="backTitle" value="Back to Dashboard"/>
</jsp:include>

<jsp:include page="fragments/sidebar.jsp">
    <jsp:param name="activeNav" value="settings"/>
</jsp:include>

<div class="main-content">
<div class="mx-auto" style="max-width: 880px;">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div class="breadcrumbs-bar mb-0">
            <a href="${pageContext.request.contextPath}/dashboard"><spring:message code="common.dashboard" text="Dashboard"/></a>
            <i class="fas fa-chevron-right crumb-sep"></i>
            <span class="crumb-current"><spring:message code="nav.settings" text="Settings"/> &amp; <spring:message code="nav.myProfile" text="Profile"/></span>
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

    <c:set var="isProfileTab" value="${activeTab == 'profile'}"/>

    <!-- Settings / Profile Tabs -->
    <ul class="nav nav-pills mb-3 gap-2" role="tablist">
        <li class="nav-item" role="presentation">
            <button class="nav-link rounded-pill px-4 fw-semibold ${isProfileTab ? 'active' : 'bg-white border text-dark'}"
                    id="settingsProfileTabBtn" data-bs-toggle="pill" data-bs-target="#settingsProfilePane" type="button" role="tab">
                <i class="fas fa-user-circle me-2"></i><spring:message code="nav.myProfile" text="My Profile"/>
            </button>
        </li>
        <li class="nav-item" role="presentation">
            <button class="nav-link rounded-pill px-4 fw-semibold ${!isProfileTab ? 'active' : 'bg-white border text-dark'}"
                    id="settingsPrefTabBtn" data-bs-toggle="pill" data-bs-target="#settingsPrefPane" type="button" role="tab">
                <i class="fas fa-sliders-h me-2"></i><spring:message code="settings.heading" text="General &amp; Appearance Settings"/>
            </button>
        </li>
    </ul>

    <div class="tab-content">
        <!-- ══════════ PROFILE TAB (Consolidated inside Settings) ══════════ -->
        <div class="tab-pane fade ${isProfileTab ? 'show active' : ''}" id="settingsProfilePane" role="tabpanel">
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
                                         style="width: 112px; height: 112px; object-fit: cover; border: 4px solid var(--primary);"
                                         onerror="this.onerror=null;this.src='data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E';">
                                </c:when>
                                <c:otherwise>
                                    <div class="user-avatar shadow mx-auto" id="profilePlaceholder"
                                         style="width: 112px; height: 112px; font-size: 2.5rem; border: 4px solid var(--primary);">
                                        ${user.name.substring(0,1).toUpperCase()}
                                    </div>
                                    <img src="data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E" alt="Profile" class="rounded-circle shadow d-none" id="profilePreview"
                                         style="width: 112px; height: 112px; object-fit: cover; border: 4px solid var(--primary);">
                                </c:otherwise>
                            </c:choose>
                            <label for="profileImageFileInput" class="btn btn-sm btn-primary-gradient position-absolute bottom-0 end-0 rounded-circle"
                                   style="width: 36px; height: 36px; display: flex; align-items: center; justify-content: center; cursor: pointer;" title="<spring:message code='profile.changePhoto' text='Change Photo'/>">
                                <i class="fas fa-camera"></i>
                            </label>
                        </div>

                        <h4 class="fw-bold mt-3 mb-1">${user.name}</h4>
                        <div class="text-muted small mb-2">${user.email}</div>
                        <span class="badge rounded-pill bg-primary-subtle text-primary px-3 py-2 fw-semibold" style="font-size:0.85rem;">
                            <i class="fas ${user.defaultRole == 'OWNER' ? 'fa-crown' : (user.defaultRole == 'TEACHER' ? 'fa-chalkboard-teacher' : 'fa-user-graduate')} me-1"></i>
                            <c:choose>
                                <c:when test="${user.defaultRole == 'OWNER'}"><spring:message code="role.OWNER" text="Owner"/></c:when>
                                <c:when test="${user.defaultRole == 'TEACHER'}"><spring:message code="role.TEACHER" text="Teacher"/></c:when>
                                <c:otherwise><spring:message code="role.STUDENT" text="Student"/></c:otherwise>
                            </c:choose>
                        </span>

                        <form action="${pageContext.request.contextPath}/profile/upload" method="post" enctype="multipart/form-data" id="uploadForm" class="mt-3">
                            <input type="file" name="profileImageFile" id="profileImageFileInput" class="d-none" accept="image/*" onchange="previewAndSubmitImage(this)">
                            <small class="text-muted d-block mt-1"><spring:message code="profile.uploadHint" text="Click camera icon to upload profile photo (JPG, PNG, GIF up to 10MB)"/></small>
                        </form>
                    </div>

                    <form action="${pageContext.request.contextPath}/profile/update" method="post">
                        <div class="row g-3">
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small text-muted"><spring:message code="auth.fullName" text="Full Name"/></label>
                                <div class="input-group">
                                    <span class="input-group-text bg-light border-end-0"><i class="fas fa-user text-muted"></i></span>
                                    <input type="text" name="name" class="form-control border-start-0" value="${user.name}" required>
                                </div>
                            </div>
                            <div class="col-md-6">
                                <label class="form-label fw-semibold small text-muted"><spring:message code="auth.email" text="Email Address"/></label>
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
                            <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                                <i class="fas fa-save me-1"></i><spring:message code="common.saveChanges" text="Save Changes"/>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>

        <!-- ══════════ PREFERENCES TAB ══════════ -->
        <div class="tab-pane fade ${!isProfileTab ? 'show active' : ''}" id="settingsPrefPane" role="tabpanel">
            <div class="card border-0 shadow-sm custom-card mb-4" style="border-radius:20px;">
                <div class="card-body p-4 p-md-5">
                    <h4 class="fw-bold mb-4 pb-2 border-bottom">
                        <i class="fas fa-cog text-primary me-2"></i><span><spring:message code="settings.heading" text="General &amp; Appearance Settings"/></span>
                    </h4>

                    <form action="${pageContext.request.contextPath}/settings/save" method="post">
                        <div class="mb-4">
                            <h5 class="fw-bold text-dark mb-3"><i class="fas fa-palette text-warning me-2"></i><span><spring:message code="settings.appearance" text="Appearance"/></span></h5>

                            <div class="p-3 bg-light rounded-4 border mb-3 d-flex align-items-center justify-content-between gap-3">
                                <div>
                                    <div class="fw-semibold text-dark"><spring:message code="settings.dayNightMode" text="Day &amp; Night Mode (Theme)"/></div>
                                    <small class="text-muted"><spring:message code="settings.dayNightDesc" text="Switch between light day mode and dark night mode for the entire UI"/></small>
                                </div>
                                <div class="form-check form-switch form-switch-lg flex-shrink-0">
                                    <input class="form-check-input" type="checkbox" role="switch" id="themeSwitch"
                                           name="theme" value="dark" ${sessionScope.userTheme == 'dark' ? 'checked' : ''} onchange="onThemeSwitchChange(this)">
                                    <label class="form-check-label fw-semibold" for="themeSwitch" id="themeSwitchLabel"
                                           data-dark-label="<spring:message code='settings.nightMode' text='Night Mode'/>"
                                           data-light-label="<spring:message code='settings.dayMode' text='Day Mode'/>">
                                        <c:choose>
                                            <c:when test="${sessionScope.userTheme == 'dark'}"><spring:message code="settings.nightMode" text="Night Mode"/></c:when>
                                            <c:otherwise><spring:message code="settings.dayMode" text="Day Mode"/></c:otherwise>
                                        </c:choose>
                                    </label>
                                </div>
                            </div>

                            <div class="p-3 bg-light rounded-4 border d-flex align-items-center justify-content-between gap-3">
                                <div>
                                    <div class="fw-semibold text-dark"><spring:message code="settings.language" text="Language"/></div>
                                    <small class="text-muted"><spring:message code="settings.languageDesc" text="Choose your preferred language (English or Myanmar)"/></small>
                                </div>
                                <div>
                                    <c:set var="currentLang" value="${pageContext.response.locale.language}"/>
                                    <select name="language" id="langSelect" class="form-select form-select-sm" style="border-radius:10px; width: 170px;" onchange="window.location.href='?tab=preferences&lang=' + encodeURIComponent(this.value)">
                                        <option value="en" ${currentLang == 'my' ? '' : 'selected'}>🇬🇧 English</option>
                                        <option value="my" ${currentLang == 'my' ? 'selected' : ''}>🇲🇲 မြန်မာစာ</option>
                                    </select>
                                </div>
                            </div>
                        </div>

                        <div class="mb-4 pt-3 border-top">
                            <h5 class="fw-bold text-dark mb-3"><i class="fas fa-bell text-danger me-2"></i><span><spring:message code="settings.notifications" text="Notifications"/></span></h5>

                            <div class="p-3 bg-light rounded-4 border mb-3 d-flex align-items-center justify-content-between gap-3">
                                <div>
                                    <div class="fw-semibold text-dark"><spring:message code="settings.classNotif" text="Class Notifications"/></div>
                                    <small class="text-muted"><spring:message code="settings.classNotifDesc" text="Receive in-app alerts when teachers post announcements or classwork"/></small>
                                </div>
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="notificationsEnabled" value="true"
                                           id="notifSwitch" ${sessionScope.notificationsEnabled == false ? '' : 'checked'}>
                                </div>
                            </div>

                            <div class="p-3 bg-light rounded-4 border d-flex align-items-center justify-content-between gap-3">
                                <div>
                                    <div class="fw-semibold text-dark"><spring:message code="settings.emailAlerts" text="Email Notifications"/></div>
                                    <small class="text-muted"><spring:message code="settings.emailAlertsDesc" text="Receive updates and assignment reminders directly to your email"/></small>
                                </div>
                                <div class="form-check form-switch">
                                    <input class="form-check-input" type="checkbox" name="emailAlerts" value="true"
                                           id="emailSwitch" ${sessionScope.emailAlerts == true ? 'checked' : ''}>
                                </div>
                            </div>
                        </div>

                        <div class="d-flex justify-content-end gap-2 pt-3 border-top">
                            <a href="${pageContext.request.contextPath}/dashboard" class="btn btn-outline-secondary px-4" style="border-radius:10px;">
                                <spring:message code="common.cancel" text="Cancel"/>
                            </a>
                            <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                                <i class="fas fa-save me-1"></i><spring:message code="settings.saveSettings" text="Save Settings"/>
                            </button>
                        </div>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function previewAndSubmitImage(input) {
        if (input.files && input.files[0]) {
            document.getElementById('uploadForm').submit();
        }
    }
    function onThemeSwitchChange(checkbox) {
        var next = checkbox.checked ? 'dark' : 'light';
        localStorage.setItem('gc_theme', next);
        if (window.applyTheme) {
            window.applyTheme(next);
        } else {
            document.documentElement.setAttribute('data-theme', next);
            document.body.classList.toggle('dark-mode', next === 'dark');
        }
        var label = document.getElementById('themeSwitchLabel');
        if (label) {
            var darkLbl = label.getAttribute('data-dark-label') || 'Night Mode';
            var lightLbl = label.getAttribute('data-light-label') || 'Day Mode';
            label.textContent = (next === 'dark') ? darkLbl : lightLbl;
        }
        fetch('${pageContext.request.contextPath}/settings/theme?theme=' + encodeURIComponent(next), {
            method: 'POST',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        }).catch(function() {});
    }
</script>
</body>
</html>
