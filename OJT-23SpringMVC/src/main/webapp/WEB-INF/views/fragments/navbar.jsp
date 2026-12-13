<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>

<!-- UNIFIED TOP NAVBAR -->
<nav class="app-navbar navbar navbar-expand-lg fixed-top">
    <div class="container-fluid px-3">
        <div class="d-flex align-items-center gap-2 min-w-0">
            <c:if test="${param.hideSidebarToggle != 'true'}">
                <button class="icon-btn" onclick="toggleSidebar()" title="<spring:message code='nav.toggleSidebar' text='Toggle Sidebar'/>">
                    <i class="fas fa-bars"></i>
                </button>
            </c:if>
            <c:if test="${not empty param.backUrl}">
                <a href="${pageContext.request.contextPath}${param.backUrl}" class="back-btn"
                   title="${not empty param.backTitle ? param.backTitle : 'Back'}">
                    <i class="fas fa-arrow-left"></i>
                </a>
            </c:if>
            <a class="navbar-brand d-flex align-items-center gap-2 m-0 text-truncate" href="${pageContext.request.contextPath}/dashboard">
                <div class="brand-icon flex-shrink-0"><i class="fas fa-graduation-cap"></i></div>
                <span class="brand-text text-truncate">
                    <c:choose>
                        <c:when test="${not empty param.pageTitle}"><c:out value="${param.pageTitle}"/></c:when>
                        <c:otherwise><spring:message code="app.name" text="Google Classroom"/></c:otherwise>
                    </c:choose>
                </span>
            </a>
        </div>

        <div class="d-flex align-items-center gap-2 ms-auto">
            <!-- Optional Dashboard Search -->
            <c:if test="${param.showSearch == 'true'}">
                <form action="${pageContext.request.contextPath}/dashboard" method="get" class="search-wrapper d-none d-md-block me-1" id="searchClassForm">
                    <i class="fas fa-search search-icon-inner"></i>
                    <input type="search" name="search" id="classSearchInput" class="search-input"
                           placeholder="<spring:message code='dashboard.searchPlaceholder' text='Search classes...'/>"
                           value="<c:out value='${searchQuery}'/>" autocomplete="off">
                </form>
            </c:if>

            <!-- Optional Create / Join Class (+) Dropdown -->
            <c:if test="${param.showPlusMenu == 'true'}">
                <div class="dropdown">
                    <button class="icon-btn dropdown-toggle" data-bs-toggle="dropdown"
                            title="<spring:message code='dashboard.createClass' text='Create Class'/> / <spring:message code='dashboard.joinClass' text='Join Class'/>">
                        <i class="fas fa-plus"></i>
                    </button>
                    <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px;">
                        <c:choose>
                            <c:when test="${sessionScope.loggedUser.defaultRole == 'TEACHER' or sessionScope.loggedUser.defaultRole == 'OWNER'}">
                                <li>
                                    <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/classroom/create">
                                        <i class="fas fa-chalkboard-teacher me-2 text-primary"></i><span><spring:message code="dashboard.createClass" text="Create Class"/></span>
                                    </a>
                                </li>
                                <li>
                                    <a class="dropdown-item py-2" href="#" data-bs-toggle="modal" data-bs-target="#joinModal">
                                        <i class="fas fa-sign-in-alt me-2 text-success"></i><span><spring:message code="dashboard.joinClass" text="Join Class"/></span>
                                    </a>
                                </li>
                            </c:when>
                            <c:otherwise>
                                <li>
                                    <a class="dropdown-item py-2" href="#" data-bs-toggle="modal" data-bs-target="#joinModal">
                                        <i class="fas fa-sign-in-alt me-2 text-primary"></i><span><spring:message code="dashboard.joinClass" text="Join Class"/></span>
                                    </a>
                                </li>
                            </c:otherwise>
                        </c:choose>
                    </ul>
                </div>
            </c:if>

            <!-- Notifications Dropdown -->
            <div class="dropdown">
                <button class="icon-btn position-relative" data-bs-toggle="dropdown" aria-expanded="false"
                        title="<spring:message code='nav.notifications' text='Notifications'/>">
                    <i class="fas fa-bell"></i>
                    <c:if test="${notificationCount > 0}">
                        <span id="notifBadgeCount" class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" style="font-size:0.65rem; padding:0.25em 0.5em;">
                            ${notificationCount}
                        </span>
                    </c:if>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow-lg border-0 py-0" style="border-radius:14px; min-width:340px; max-width:380px; max-height:440px; overflow-y:auto;">
                    <li class="px-3 py-2 border-bottom d-flex align-items-center justify-content-between bg-light notif-header-bar rounded-top">
                        <span class="fw-bold small text-dark"><i class="fas fa-bell me-1 text-primary"></i><spring:message code="nav.notifications" text="Notifications"/></span>
                        <div class="d-flex align-items-center gap-2">
                            <span id="notifHeaderCount"
                                  class="badge bg-primary rounded-pill small ${notificationCount <= 0 ? 'd-none' : ''}"
                                  data-new-label="<spring:message code='nav.newBadge' text='new'/>">${notificationCount} <spring:message code="nav.newBadge" text="new"/></span>
                            <button type="button" id="notifMarkAllReadBtn"
                                    class="btn btn-sm btn-link text-primary p-0 text-decoration-none ${notificationCount <= 0 ? 'd-none' : ''}"
                                    style="font-size:0.75rem;"
                                    onclick="markAllNotificationsRead(event, '${pageContext.request.contextPath}')">
                                <spring:message code="nav.markAllRead" text="Mark all read"/>
                            </button>
                            <button type="button" id="notifClearAllBtn"
                                    class="btn btn-sm btn-link text-danger p-0 text-decoration-none ${empty notifications ? 'd-none' : ''}"
                                    style="font-size:0.75rem;"
                                    onclick="clearAllNotifications(event, '${pageContext.request.contextPath}')">
                                <spring:message code="nav.clearAll" text="Clear all"/>
                            </button>
                        </div>
                    </li>
                    <c:forEach var="n" items="${notifications}">
                        <li class="notif-item-row border-bottom ${!n.read ? 'notif-unread bg-primary-subtle bg-opacity-25' : ''}"
                            data-notif-id="${n.id}" data-notif-unread="${!n.read}">
                            <div class="d-flex align-items-start gap-2 px-3 py-2">
                                <a class="notif-link text-decoration-none d-flex align-items-start gap-2 flex-grow-1"
                                   href="${pageContext.request.contextPath}${n.link}"
                                   onclick="markNotificationRead(event, '${n.id}', '${pageContext.request.contextPath}', this.href)"
                                   style="white-space:normal;">
                                    <div class="mt-1 flex-shrink-0">
                                        <i class="${n.icon} fa-fw"></i>
                                    </div>
                                    <div class="flex-grow-1" style="font-size:0.83rem;">
                                        <div class="fw-semibold text-dark d-flex align-items-center gap-1">
                                            <c:if test="${!n.read}">
                                                <span class="notif-unread-dot badge bg-primary rounded-circle p-1" style="width:7px;height:7px;display:inline-block;" aria-hidden="true"></span>
                                            </c:if>
                                            <span>${n.title}</span>
                                        </div>
                                        <div class="text-muted small">${n.message}</div>
                                    </div>
                                </a>
                                <button type="button" class="btn btn-sm btn-outline-danger border-0 px-2 py-1 flex-shrink-0"
                                        onclick="deleteNotificationItem(event, '${n.id}', '${pageContext.request.contextPath}', this)"
                                        title="<spring:message code='nav.delete' text='Delete'/>" style="font-size:0.75rem; border-radius:6px;">
                                    <i class="fas fa-trash-alt"></i>
                                </button>
                            </div>
                        </li>
                    </c:forEach>
                    <li id="notifEmptyState" class="p-4 text-center text-muted ${not empty notifications ? 'd-none' : ''}">
                        <i class="far fa-bell-slash fa-2x mb-2 opacity-50"></i>
                        <div class="small"><spring:message code="nav.noNotifications" text="No new notifications"/></div>
                    </li>
                    <li class="p-2 text-center border-top bg-light notif-header-bar rounded-bottom">
                        <button type="button" class="btn btn-sm btn-link text-primary text-decoration-none fw-semibold p-0"
                                data-bs-toggle="modal" data-bs-target="#allNotificationsModal">
                            <i class="fas fa-expand-alt me-1"></i><spring:message code="nav.viewAll" text="View all notifications"/>
                        </button>
                    </li>
                </ul>
            </div>

            <!-- Day / Night Mode Toggle -->
            <button class="theme-toggle-btn icon-btn" id="themeToggleBtn" title="<spring:message code='nav.toggleTheme' text='Toggle Day/Night Mode'/>" onclick="toggleTheme()">
                <i class="fas fa-moon"></i>
            </button>

            <!-- Language Switcher -->
            <div class="dropdown">
                <button class="icon-btn dropdown-toggle" data-bs-toggle="dropdown" title="<spring:message code='nav.changeLanguage' text='Change Language'/>">
                    <i class="fas fa-globe"></i>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px;">
                    <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('en')">🇬🇧 English</a></li>
                    <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('my')">🇲🇲 မြန်မာစာ (Myanmar)</a></li>
                </ul>
            </div>

            <!-- User Avatar & Menu (clean clickable avatar without downward arrow) -->
            <div class="dropdown ms-1">
                <button class="avatar-btn" data-bs-toggle="dropdown" aria-expanded="false"
                        title="<spring:message code='nav.accountMenu' text='Account &amp; Profile'/>">
                    <c:choose>
                        <c:when test="${not empty sessionScope.loggedUser.profileImage}">
                            <c:set var="navAvatarImg" value="${sessionScope.loggedUser.profileImage}" />
                            <c:choose>
                                <c:when test="${fn:startsWith(navAvatarImg, 'http://') or fn:startsWith(navAvatarImg, 'https://')}">
                                    <c:set var="navAvatarSrc" value="${navAvatarImg}" />
                                </c:when>
                                <c:when test="${fn:startsWith(navAvatarImg, '/')}">
                                    <c:set var="navAvatarSrc" value="${pageContext.request.contextPath}${navAvatarImg}" />
                                </c:when>
                                <c:when test="${fn:startsWith(navAvatarImg, 'resources/')}">
                                    <c:set var="navAvatarSrc" value="${pageContext.request.contextPath}/${navAvatarImg}" />
                                </c:when>
                                <c:otherwise>
                                    <c:set var="navAvatarSrc" value="${pageContext.request.contextPath}/uploads/${navAvatarImg}" />
                                </c:otherwise>
                            </c:choose>
                            <img src="${navAvatarSrc}" alt="Avatar" class="user-avatar"
                                 onerror="this.onerror=null;this.src='data:image/svg+xml,%3Csvg xmlns=%27http://www.w3.org/2000/svg%27 viewBox=%270 0 64 64%27%3E%3Crect width=%2764%27 height=%2764%27 rx=%2732%27 fill=%27%232563EB%27/%3E%3Ccircle cx=%2732%27 cy=%2724%27 r=%2711%27 fill=%27%23FFFFFF%27/%3E%3Cpath d=%27M14 54c0-10 8-16 18-16s18 6 18 16%27 fill=%27%23FFFFFF%27/%3E%3C/svg%3E';">
                        </c:when>
                        <c:otherwise>
                            <div class="user-avatar">${not empty sessionScope.loggedUser.name ? sessionScope.loggedUser.name.substring(0,1).toUpperCase() : 'U'}</div>
                        </c:otherwise>
                    </c:choose>
                </button>
                <ul class="dropdown-menu dropdown-menu-end shadow-lg border-0" style="border-radius:14px; min-width:255px;">
                    <li class="px-3 py-2 border-bottom">
                        <div class="fw-bold" style="font-size:0.92rem;">${sessionScope.loggedUser.name}</div>
                        <div class="text-muted" style="font-size:0.8rem;">${sessionScope.loggedUser.email}</div>
                        <div class="d-flex flex-wrap align-items-center gap-1 mt-1">
                            <span class="badge bg-primary-subtle text-primary rounded-pill" style="font-size:0.72rem;">
                                <c:choose>
                                    <c:when test="${sessionScope.loggedUser.defaultRole == 'OWNER'}"><spring:message code="role.OWNER" text="Owner"/></c:when>
                                    <c:when test="${sessionScope.loggedUser.defaultRole == 'TEACHER'}"><spring:message code="role.TEACHER" text="Teacher"/></c:when>
                                    <c:otherwise><spring:message code="role.STUDENT" text="Student"/></c:otherwise>
                                </c:choose>
                            </span>
                        </div>
                    </li>
                    <li>
                        <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/dashboard">
                            <i class="fas fa-home me-2 text-primary"></i><span><spring:message code="sidebar.home" text="Home"/></span>
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/settings?tab=profile">
                            <i class="fas fa-user-circle me-2 text-primary"></i><span><spring:message code="nav.myProfile" text="My Profile"/></span>
                        </a>
                    </li>
                    <li>
                        <a class="dropdown-item py-2" href="${pageContext.request.contextPath}/settings?tab=preferences">
                            <i class="fas fa-cog me-2 text-warning"></i><span><spring:message code="nav.settings" text="Settings"/></span>
                        </a>
                    </li>
                    <li><hr class="dropdown-divider my-1"></li>
                    <li>
                        <a class="dropdown-item py-2 text-danger" href="${pageContext.request.contextPath}/logout">
                            <i class="fas fa-sign-out-alt me-2"></i><span><spring:message code="nav.signOut" text="Sign Out"/></span>
                        </a>
                    </li>
                </ul>
            </div>
        </div>
    </div>
</nav>

<!-- ALL NOTIFICATIONS MODAL (Portaled to body by app.js) -->
<div class="modal fade" id="allNotificationsModal" data-portal="body" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-dialog-centered modal-dialog-scrollable modal-lg">
        <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
            <div class="modal-header border-bottom">
                <h5 class="modal-title fw-bold d-flex align-items-center gap-2">
                    <i class="fas fa-bell text-primary"></i>
                    <span><spring:message code="nav.allNotificationsTitle" text="Notifications Center"/></span>
                    <span id="notifModalBadge" class="badge bg-primary rounded-pill ${notificationCount <= 0 ? 'd-none' : ''}" style="font-size:0.75rem;">${notificationCount}</span>
                </h5>
                <div class="d-flex align-items-center gap-2 ms-auto">
                    <button type="button" id="notifModalMarkReadBtn"
                            class="btn btn-sm btn-outline-primary rounded-pill px-3 ${notificationCount <= 0 ? 'd-none' : ''}"
                            onclick="markAllNotificationsRead(event, '${pageContext.request.contextPath}')">
                        <i class="fas fa-check-double me-1"></i><spring:message code="nav.markAllRead" text="Mark all read"/>
                    </button>
                    <button type="button" id="notifModalClearAllBtn"
                            class="btn btn-sm btn-outline-danger rounded-pill px-3 ${empty notifications ? 'd-none' : ''}"
                            onclick="clearAllNotifications(event, '${pageContext.request.contextPath}')">
                        <i class="fas fa-trash-alt me-1"></i><spring:message code="nav.clearAll" text="Clear all"/>
                    </button>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
            </div>
            <div class="modal-body p-0">
                <div id="notifModalList" class="list-group list-group-flush ${empty notifications ? 'd-none' : ''}">
                    <c:forEach var="n" items="${notifications}">
                        <div class="list-group-item px-4 py-3 notif-item-row ${!n.read ? 'notif-unread bg-primary-subtle bg-opacity-25' : ''}"
                             data-notif-id="${n.id}" data-notif-unread="${!n.read}">
                            <div class="d-flex align-items-start gap-3">
                                <div class="stat-icon bg-primary-soft flex-shrink-0" style="width:40px; height:40px; border-radius:10px; font-size:1rem;">
                                    <i class="${n.icon}"></i>
                                </div>
                                <a href="${pageContext.request.contextPath}${n.link}"
                                   class="notif-link flex-grow-1 text-decoration-none"
                                   onclick="markNotificationRead(event, '${n.id}', '${pageContext.request.contextPath}', this.href)">
                                    <div class="fw-semibold text-dark d-flex align-items-center gap-2">
                                        <c:if test="${!n.read}">
                                            <span class="notif-unread-dot badge bg-primary rounded-circle p-1" style="width:8px;height:8px;display:inline-block;" aria-hidden="true"></span>
                                        </c:if>
                                        <span>${n.title}</span>
                                    </div>
                                    <div class="text-muted small mt-1">${n.message}</div>
                                    <c:if test="${not empty n.timestamp}">
                                        <div class="text-muted mt-1" style="font-size:0.75rem;">
                                            <i class="far fa-clock me-1"></i><fmt:formatDate value="${n.timestamp}" pattern="MMM d, yyyy h:mm a"/>
                                        </div>
                                    </c:if>
                                </a>
                                <button type="button" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1 flex-shrink-0"
                                        onclick="deleteNotificationItem(event, '${n.id}', '${pageContext.request.contextPath}', this)"
                                        title="<spring:message code='nav.dismiss' text='Dismiss'/>">
                                    <i class="fas fa-times me-1"></i><spring:message code="nav.dismiss" text="Dismiss"/>
                                </button>
                            </div>
                        </div>
                    </c:forEach>
                </div>
                <div id="notifModalEmptyState" class="p-5 text-center text-muted ${not empty notifications ? 'd-none' : ''}">
                    <i class="far fa-bell-slash fa-3x mb-3 opacity-50"></i>
                    <h6 class="fw-bold"><spring:message code="nav.noNotifications" text="No new notifications"/></h6>
                </div>
            </div>
        </div>
    </div>
</div>
