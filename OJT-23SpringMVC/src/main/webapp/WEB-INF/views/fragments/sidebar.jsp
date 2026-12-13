<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>

<!-- UNIFIED COLLAPSIBLE DROPDOWN SIDEBAR (Owner Controls, Announcements, Reports, Archived Classes) -->
<div class="app-sidebar">
    <nav class="sidebar-nav">

        <!-- Workspace Section -->
        <a href="#sideWorkspaceMenu"
           class="sidebar-section-label sidebar-group-toggle"
           role="button"
           data-bs-toggle="collapse"
           aria-expanded="true"
           aria-controls="sideWorkspaceMenu">
            <span><spring:message code="sidebar.workspace" text="Workspace"/></span>
            <i class="fas fa-chevron-down sidebar-chevron"></i>
        </a>
        <div class="collapse show sidebar-submenu" id="sideWorkspaceMenu">
            <a href="${pageContext.request.contextPath}/dashboard"
               class="sidebar-link ${param.activeNav == 'home' and param.viewMode != 'archived' ? 'active' : ''}"
               title="<spring:message code='sidebar.home' text='Home'/>">
                <i class="fas fa-home"></i><span><spring:message code="sidebar.home" text="Home"/></span>
            </a>

            <a href="${pageContext.request.contextPath}/dashboard#myClassesSection"
               class="sidebar-link ${param.activeNav == 'classes' ? 'active' : ''}"
               title="<spring:message code='sidebar.myClasses' text='My Classes'/>">
                <i class="fas fa-chalkboard"></i><span><spring:message code="sidebar.myClasses" text="My Classes"/></span>
            </a>

            <a href="${pageContext.request.contextPath}/todo"
               class="sidebar-link ${param.activeNav == 'todo' ? 'active' : ''}"
               title="<spring:message code='sidebar.todo' text='To-Do'/>">
                <i class="fas fa-clipboard-check"></i><span><spring:message code="sidebar.todo" text="To-Do"/></span>
            </a>

            <a href="${pageContext.request.contextPath}/invites"
               class="sidebar-link ${param.activeNav == 'invites' ? 'active' : ''}"
               title="<spring:message code='sidebar.invites' text='Invitations'/>">
                <i class="fas fa-envelope-open-text"></i>
                <span><spring:message code="sidebar.invites" text="Invitations"/></span>
                <c:if test="${not empty pendingInviteCount and pendingInviteCount > 0}">
                    <span class="badge bg-primary rounded-pill ms-auto" style="font-size:0.7rem;">${pendingInviteCount}</span>
                </c:if>
            </a>

            <c:if test="${sessionScope.loggedUser != null and sessionScope.loggedUser.defaultRole == 'OWNER'}">
                <a href="${pageContext.request.contextPath}/moderation"
                   class="sidebar-link ${param.activeNav == 'moderation' ? 'active' : ''}"
                   title="<spring:message code='sidebar.moderation' text='Moderation &amp; Ban List'/>">
                    <i class="fas fa-shield-alt"></i><span><spring:message code="sidebar.moderation" text="Moderation &amp; Ban List"/></span>
                </a>
            </c:if>

            <a href="${pageContext.request.contextPath}/dashboard?view=archived#archivedClassesSection"
               class="sidebar-link ${param.viewMode == 'archived' ? 'active' : ''}"
               title="<spring:message code='sidebar.archivedClasses' text='Archived Classes'/>">
                <i class="fas fa-archive"></i>
                <span><spring:message code="sidebar.archivedClasses" text="Archived Classes"/></span>
                <c:if test="${not empty sidebarArchivedCount and sidebarArchivedCount > 0}">
                    <span class="badge bg-secondary rounded-pill ms-auto" style="font-size:0.7rem;">${sidebarArchivedCount}</span>
                </c:if>
            </a>

            <c:choose>
                <c:when test="${not empty classroom and not empty classroom.id}">
                    <c:if test="${not classroom.archived and (isTeacher or classroom.canStudentsPost)}">
                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=stream&amp;compose=1"
                           class="sidebar-link"
                           onclick="if(typeof openStreamAnnouncementCompose==='function'){ openStreamAnnouncementCompose(); return false; }"
                           title="<spring:message code='sidebar.announcements' text='Announcements'/>">
                            <i class="fas fa-bullhorn"></i><span><spring:message code="sidebar.announcements" text="Announcements"/></span>
                        </a>
                    </c:if>
                    <c:if test="${isTeacher}">
                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}/report/preview"
                           class="sidebar-link"
                           title="<spring:message code='sidebar.classReports' text='Class Report (PDF)'/>">
                            <i class="fas fa-file-pdf"></i><span><spring:message code="sidebar.classReports" text="Class Report (PDF)"/></span>
                        </a>
                    </c:if>
                </c:when>
                <c:otherwise>
                    <c:if test="${not empty sidebarTeachingClassrooms}">
                        <button type="button"
                                class="sidebar-link"
                                data-bs-toggle="modal"
                                data-bs-target="#sidebarQuickAnnModal"
                                title="<spring:message code='sidebar.announcements' text='Announcements'/>">
                            <i class="fas fa-bullhorn"></i><span><spring:message code="sidebar.announcements" text="Announcements"/></span>
                        </button>
                        <button type="button"
                                class="sidebar-link"
                                data-bs-toggle="modal"
                                data-bs-target="#sidebarQuickReportModal"
                                title="<spring:message code='sidebar.classReports' text='Class Reports'/>">
                            <i class="fas fa-file-pdf"></i><span><spring:message code="sidebar.classReports" text="Class Reports"/></span>
                        </button>
                    </c:if>
                </c:otherwise>
            </c:choose>
        </div>

        <!-- Owner Controls & Management Section (Strictly OWNER only) -->
        <c:choose>
            <c:when test="${not empty classroom and not empty classroom.id and isOwner}">
                <hr class="sidebar-divider">
                <a href="#sideOwnerMenu"
                   class="sidebar-section-label sidebar-group-toggle"
                   role="button"
                   data-bs-toggle="collapse"
                   aria-expanded="true"
                   aria-controls="sideOwnerMenu">
                    <span><spring:message code="sidebar.ownerManagement" text="Owner Controls"/></span>
                    <i class="fas fa-chevron-down sidebar-chevron"></i>
                </a>
                <div class="collapse show sidebar-submenu" id="sideOwnerMenu">
                    <c:if test="${not classroom.archived}">
                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?edit=1"
                           class="sidebar-link"
                           onclick="if(document.getElementById('editClassModal') && typeof bootstrap!=='undefined'){ bootstrap.Modal.getOrCreateInstance(document.getElementById('editClassModal')).show(); return false; }"
                           title="<spring:message code='classroom.editAndStreamSettings' text='Class &amp; Stream Settings'/>">
                            <i class="fas fa-sliders-h"></i><span><spring:message code="classroom.editAndStreamSettings" text="Class &amp; Stream Settings"/></span>
                        </a>

                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=people"
                           class="sidebar-link"
                           onclick="if(typeof openPeopleTab==='function'){ openPeopleTab(); return false; }"
                           title="<spring:message code='classroom.manageTeachersOwnership' text='Teachers &amp; Ownership'/>">
                            <i class="fas fa-users-cog"></i><span><spring:message code="classroom.manageTeachersOwnership" text="Teachers &amp; Ownership"/></span>
                        </a>

                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=people&amp;openAssignTeacher=1"
                           class="sidebar-link"
                           onclick="if(typeof openSidebarPeopleModal==='function'){ openSidebarPeopleModal('assignTeacherModal'); return false; }"
                           title="<spring:message code='people.addCoTeacher' text='Add Co-Teacher'/>">
                            <i class="fas fa-user-shield"></i><span><spring:message code="people.addCoTeacher" text="Add Co-Teacher"/></span>
                        </a>

                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=people&amp;openAddStudent=1"
                           class="sidebar-link"
                           onclick="if(typeof openSidebarPeopleModal==='function'){ openSidebarPeopleModal('addStudentModal'); return false; }"
                           title="<spring:message code='people.addStudent' text='Add Student'/>">
                            <i class="fas fa-user-plus"></i><span><spring:message code="people.addStudent" text="Add Student"/></span>
                        </a>

                        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=people&amp;openSendInvite=1"
                           class="sidebar-link"
                           onclick="if(typeof openSidebarPeopleModal==='function'){ openSidebarPeopleModal('sendInviteModal'); return false; }"
                           title="<spring:message code='classroom.sendInvite' text='Send Class Invite'/>">
                            <i class="fas fa-paper-plane"></i><span><spring:message code="classroom.sendInvite" text="Send Class Invite"/></span>
                        </a>

                        <c:if test="${classroom.classCodeEnabled}">
                            <button type="button"
                                    class="sidebar-link"
                                    onclick="if(typeof copyInviteLink==='function'){ copyInviteLink('${classroom.classCode}'); } else if(typeof copyCode==='function'){ copyCode(window.location.origin + '${pageContext.request.contextPath}/classroom/join?code=' + encodeURIComponent('${classroom.classCode}')); }"
                                    title="<spring:message code='classroom.copyInviteLink' text='Copy Invite Link'/>">
                                <i class="fas fa-link"></i><span><spring:message code="classroom.copyInviteLink" text="Copy Invite Link"/></span>
                            </button>
                        </c:if>

                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/toggle-join-code" method="post" class="m-0">
                            <button type="submit" class="sidebar-link"
                                    title="${classroom.classCodeEnabled ? 'Disable Code' : 'Enable Code'}">
                                <i class="fas ${classroom.classCodeEnabled ? 'fa-lock' : 'fa-lock-open'}"></i>
                                <span>
                                    <c:choose>
                                        <c:when test="${classroom.classCodeEnabled}"><spring:message code="classroom.disableJoinCode" text="Disable Code"/></c:when>
                                        <c:otherwise><spring:message code="classroom.enableJoinCode" text="Enable Code"/></c:otherwise>
                                    </c:choose>
                                </span>
                            </button>
                        </form>

                        <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="sideRegenConfirmMsg"/>
                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/regenerate-code" method="post" class="m-0"
                              onsubmit="return confirm('${fn:escapeXml(sideRegenConfirmMsg)}');">
                            <button type="submit" class="sidebar-link" title="<spring:message code='classroom.regenerateCode' text='Regenerate Code'/>">
                                <i class="fas fa-sync-alt"></i><span><spring:message code="classroom.regenerateCode" text="Regenerate Code"/></span>
                            </button>
                        </form>

                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/complete" method="post" class="m-0">
                            <button type="submit" class="sidebar-link">
                                <i class="fas ${classroom.completed ? 'fa-check-double text-success' : 'fa-flag-checkered'}"></i>
                                <span>
                                    <c:choose>
                                        <c:when test="${classroom.completed}"><spring:message code="classroom.completed" text="Class Completed"/></c:when>
                                        <c:otherwise><spring:message code="classroom.finishClass" text="Finish Class"/></c:otherwise>
                                    </c:choose>
                                </span>
                            </button>
                        </form>

                        <spring:message code="dashboard.archiveConfirm" text="Archive this classroom? It will be moved to Archived Classes." var="sideArchiveConfirmMsg"/>
                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/archive" method="post" class="m-0"
                              onsubmit="return confirm('${fn:escapeXml(sideArchiveConfirmMsg)}');">
                            <button type="submit" class="sidebar-link text-warning">
                                <i class="fas fa-archive"></i><span><spring:message code="classroom.archiveBtn" text="Archive"/></span>
                            </button>
                        </form>
                    </c:if>

                    <c:if test="${classroom.archived}">
                        <spring:message code="dashboard.restoreConfirm" text="Restore this classroom to active classes?" var="sideRestoreConfirmMsg"/>
                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/unarchive" method="post" class="m-0"
                              onsubmit="return confirm('${fn:escapeXml(sideRestoreConfirmMsg)}');">
                            <button type="submit" class="sidebar-link text-success">
                                <i class="fas fa-undo"></i><span><spring:message code="classroom.restoreBtn" text="Restore Class"/></span>
                            </button>
                        </form>
                    </c:if>

                    <button type="button"
                            class="sidebar-link text-danger"
                            onclick="if(document.getElementById('deleteClassModal') && typeof bootstrap!=='undefined'){ bootstrap.Modal.getOrCreateInstance(document.getElementById('deleteClassModal')).show(); } else { window.location.href='${pageContext.request.contextPath}/classroom/${classroom.id}'; }">
                        <i class="fas fa-trash-alt"></i><span><spring:message code="classroom.deleteClass" text="Delete Class"/></span>
                    </button>
                </div>
            </c:when>
            <c:when test="${not empty classroom and not empty classroom.id and isClassCreator and not isOwner and not classroom.archived}">
                <hr class="sidebar-divider">
                <a href="#sideCreatorInviteMenu"
                   class="sidebar-section-label sidebar-group-toggle"
                   role="button"
                   data-bs-toggle="collapse"
                   aria-expanded="true"
                   aria-controls="sideCreatorInviteMenu">
                    <span><spring:message code="sidebar.inviteTools" text="Invite Controls"/></span>
                    <i class="fas fa-chevron-down sidebar-chevron"></i>
                </a>
                <div class="collapse show sidebar-submenu" id="sideCreatorInviteMenu">
                    <c:if test="${classroom.classCodeEnabled}">
                        <button type="button"
                                class="sidebar-link"
                                onclick="if(typeof copyInviteLink==='function'){ copyInviteLink('${classroom.classCode}'); } else if(typeof copyCode==='function'){ copyCode(window.location.origin + '${pageContext.request.contextPath}/classroom/join?code=' + encodeURIComponent('${classroom.classCode}')); }"
                                title="<spring:message code='classroom.copyInviteLink' text='Copy Invite Link'/>">
                            <i class="fas fa-link"></i><span><spring:message code="classroom.copyInviteLink" text="Copy Invite Link"/></span>
                        </button>
                    </c:if>

                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/toggle-join-code" method="post" class="m-0">
                        <button type="submit" class="sidebar-link"
                                title="${classroom.classCodeEnabled ? 'Disable Code' : 'Enable Code'}">
                            <i class="fas ${classroom.classCodeEnabled ? 'fa-lock' : 'fa-lock-open'}"></i>
                            <span>
                                <c:choose>
                                    <c:when test="${classroom.classCodeEnabled}"><spring:message code="classroom.disableJoinCode" text="Disable Code"/></c:when>
                                    <c:otherwise><spring:message code="classroom.enableJoinCode" text="Enable Code"/></c:otherwise>
                                </c:choose>
                            </span>
                        </button>
                    </form>

                    <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="sideCreatorRegenConfirmMsg"/>
                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/regenerate-code" method="post" class="m-0"
                          onsubmit="return confirm('${fn:escapeXml(sideCreatorRegenConfirmMsg)}');">
                        <button type="submit" class="sidebar-link" title="<spring:message code='classroom.regenerateCode' text='Regenerate Code'/>">
                            <i class="fas fa-sync-alt"></i><span><spring:message code="classroom.regenerateCode" text="Regenerate Code"/></span>
                        </button>
                    </form>

                    <a href="${pageContext.request.contextPath}/classroom/${classroom.id}?tab=people&amp;openSendInvite=1"
                       class="sidebar-link"
                       onclick="if(typeof openSidebarPeopleModal==='function'){ openSidebarPeopleModal('sendInviteModal'); return false; }"
                       title="<spring:message code='classroom.sendInvite' text='Send Class Invite'/>">
                        <i class="fas fa-paper-plane"></i><span><spring:message code="classroom.sendInvite" text="Send Class Invite"/></span>
                    </a>
                </div>
            </c:when>
            <c:when test="${empty classroom and not empty sidebarOwnedClassrooms and sessionScope.loggedUser.defaultRole != 'STUDENT'}">
                <hr class="sidebar-divider">
                <a href="#sideOwnerMenu"
                   class="sidebar-section-label sidebar-group-toggle"
                   role="button"
                   data-bs-toggle="collapse"
                   aria-expanded="true"
                   aria-controls="sideOwnerMenu">
                    <span><spring:message code="sidebar.ownerManagement" text="Owner Management"/></span>
                    <i class="fas fa-chevron-down sidebar-chevron"></i>
                </a>
                <div class="collapse show sidebar-submenu" id="sideOwnerMenu">
                    <button type="button"
                            class="sidebar-link"
                            data-bs-toggle="modal"
                            data-bs-target="#sidebarOwnerManageModal"
                            title="<spring:message code='classroom.manageTeachersOwnership' text='Teachers &amp; Ownership'/>">
                        <i class="fas fa-users-cog"></i><span><spring:message code="classroom.manageTeachersOwnership" text="Teachers &amp; Ownership"/></span>
                    </button>
                    <button type="button"
                            class="sidebar-link"
                            data-bs-toggle="modal"
                            data-bs-target="#sidebarOwnerManageModal"
                            title="<spring:message code='classroom.editAndStreamSettings' text='Class &amp; Stream Settings'/>">
                        <i class="fas fa-sliders-h"></i><span><spring:message code="classroom.editAndStreamSettings" text="Class &amp; Stream Settings"/></span>
                    </button>
                    <button type="button"
                            class="sidebar-link"
                            data-bs-toggle="modal"
                            data-bs-target="#sidebarOwnerManageModal"
                            title="<spring:message code='classroom.sendInvite' text='Send Class Invite'/>">
                        <i class="fas fa-paper-plane"></i><span><spring:message code="classroom.sendInvite" text="Send Class Invite"/></span>
                    </button>
                </div>
            </c:when>
        </c:choose>

        <hr class="sidebar-divider">

        <!-- Quick Actions Section -->
        <a href="#sideQuickActionsMenu"
           class="sidebar-section-label sidebar-group-toggle"
           role="button"
           data-bs-toggle="collapse"
           aria-expanded="true"
           aria-controls="sideQuickActionsMenu">
            <span><spring:message code="sidebar.quickActions" text="Quick Actions"/></span>
            <i class="fas fa-chevron-down sidebar-chevron"></i>
        </a>
        <div class="collapse show sidebar-submenu" id="sideQuickActionsMenu">
            <a href="${pageContext.request.contextPath}/classroom/create"
               class="sidebar-link ${param.activeNav == 'createClass' ? 'active' : ''}"
               title="<spring:message code='sidebar.createClass' text='Create Class'/>">
                <i class="fas fa-plus-circle"></i><span><spring:message code="sidebar.createClass" text="Create Class"/></span>
            </a>

            <a href="${pageContext.request.contextPath}/dashboard?join=1"
               class="sidebar-link"
               title="<spring:message code='sidebar.joinClass' text='Join Class'/>">
                <i class="fas fa-sign-in-alt"></i><span><spring:message code="sidebar.joinClass" text="Join Class"/></span>
            </a>
        </div>

        <hr class="sidebar-divider">

        <!-- Account & Settings Section -->
        <a href="#sideSettingsMenu"
           class="sidebar-section-label sidebar-group-toggle"
           role="button"
           data-bs-toggle="collapse"
           aria-expanded="true"
           aria-controls="sideSettingsMenu">
            <span><spring:message code="sidebar.account" text="Account"/></span>
            <i class="fas fa-chevron-down sidebar-chevron"></i>
        </a>
        <div class="collapse show sidebar-submenu" id="sideSettingsMenu">
            <a href="${pageContext.request.contextPath}/settings"
               class="sidebar-link ${param.activeNav == 'settings' ? 'active' : ''}"
               title="<spring:message code='sidebar.settings' text='Settings'/>">
                <i class="fas fa-cog"></i><span><spring:message code="sidebar.settings" text="Settings"/></span>
            </a>

            <a href="${pageContext.request.contextPath}/logout"
               class="sidebar-link text-danger"
               title="<spring:message code='nav.signOut' text='Sign Out'/>">
                <i class="fas fa-sign-out-alt"></i><span><spring:message code="nav.signOut" text="Sign Out"/></span>
            </a>
        </div>

    </nav>
</div>

<!-- Sidebar Modals (Portaled cleanly to body by app.js) -->
<c:if test="${empty classroom and not empty sidebarTeachingClassrooms}">
    <!-- Quick Post Announcement Modal -->
    <div class="modal fade" id="sidebarQuickAnnModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-bullhorn text-primary me-2"></i><spring:message code="sidebar.announcements" text="Post Announcement"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <form id="sidebarQuickAnnForm" action="${pageContext.request.contextPath}/classroom/${sidebarTeachingClassrooms[0].id}/announcement/create" method="post">
                    <div class="modal-body p-4">
                        <div class="mb-3">
                            <label class="form-label small fw-semibold"><spring:message code="dashboard.selectClass" text="Classroom"/></label>
                            <select class="form-select" onchange="document.getElementById('sidebarQuickAnnForm').action='${pageContext.request.contextPath}/classroom/' + this.value + '/announcement/create';">
                                <c:forEach var="tc" items="${sidebarTeachingClassrooms}">
                                    <option value="${tc.id}"><c:out value="${tc.className}"/> (${tc.classCode})</option>
                                </c:forEach>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label small fw-semibold"><spring:message code="classroom.announcementContent" text="Announcement Content"/></label>
                            <textarea name="content" class="form-control" rows="4" required placeholder="<spring:message code='classroom.announcePlaceholder' text='Announce something to your class...'/>"></textarea>
                        </div>
                        <div>
                            <label class="form-label small fw-semibold"><spring:message code="grades.status" text="Publish Option"/></label>
                            <select name="status" class="form-select form-select-sm" onchange="var w=document.getElementById('sideAnnScheduleWrap'); var i=document.getElementById('sideAnnScheduledAt'); var s=(this.value==='SCHEDULED'); w.classList.toggle('d-none',!s); i.required=s;">
                                <option value="POSTED"><spring:message code="classroom.postNow" text="Post now"/></option>
                                <option value="SCHEDULED"><spring:message code="classroom.schedule" text="Schedule"/></option>
                                <option value="DRAFT"><spring:message code="classroom.saveAsDraft" text="Save as draft"/></option>
                            </select>
                            <div id="sideAnnScheduleWrap" class="d-none mt-2">
                                <input type="datetime-local" name="scheduledAt" id="sideAnnScheduledAt" class="form-control form-control-sm">
                            </div>
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-0 px-4 pb-4">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-paper-plane me-1"></i><spring:message code="common.post" text="Post"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Quick Class Reports Modal -->
    <div class="modal fade" id="sidebarQuickReportModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-file-pdf text-danger me-2"></i><spring:message code="sidebar.classReports" text="Class Reports"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <p class="text-muted small mb-3"><spring:message code="sidebar.pickClassForReport" text="Select a classroom to generate or preview its Grade Report (PDF / TXT)."/></p>
                    <div class="d-flex flex-column gap-2">
                        <c:forEach var="tc" items="${sidebarTeachingClassrooms}">
                            <div class="d-flex align-items-center justify-content-between p-3 bg-light rounded-3 border">
                                <div>
                                    <div class="fw-semibold"><c:out value="${tc.className}"/></div>
                                    <div class="small text-muted">${tc.classCode}</div>
                                </div>
                                <div class="d-flex gap-2">
                                    <a href="${pageContext.request.contextPath}/classroom/${tc.id}/report/preview" class="btn btn-sm btn-primary-gradient rounded-pill px-3">
                                        <i class="fas fa-file-pdf me-1"></i>PDF
                                    </a>
                                    <form action="${pageContext.request.contextPath}/classroom/${tc.id}/grades/save-report" method="post" class="m-0">
                                        <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-3">TXT</button>
                                    </form>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </div>
</c:if>

<c:if test="${empty classroom and not empty sidebarOwnedClassrooms}">
    <!-- Owner Management Class Picker Modal -->
    <div class="modal fade" id="sidebarOwnerManageModal" data-portal="body" tabindex="-1" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-bottom">
                    <h5 class="modal-title fw-bold mb-0"><i class="fas fa-crown text-warning me-2"></i><spring:message code="sidebar.ownerManagement" text="Owner Management"/></h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                </div>
                <div class="modal-body p-4">
                    <p class="text-muted small mb-3"><spring:message code="sidebar.ownerManagePickDesc" text="Manage Teachers &amp; Ownership, Class &amp; Stream Settings, or Grade Reports for classes you own."/></p>
                    <div class="d-flex flex-column gap-2">
                        <c:forEach var="oc" items="${sidebarOwnedClassrooms}">
                            <div class="d-flex align-items-center justify-content-between flex-wrap gap-2 p-3 bg-light rounded-3 border">
                                <div>
                                    <div class="fw-bold"><c:out value="${oc.className}"/></div>
                                    <div class="small text-muted">${oc.classCode}</div>
                                </div>
                                <div class="d-flex flex-wrap gap-2">
                                    <a href="${pageContext.request.contextPath}/classroom/${oc.id}?tab=people" class="btn btn-sm btn-outline-primary rounded-pill px-3">
                                        <i class="fas fa-users-cog me-1"></i><spring:message code="classroom.manageTeachersOwnership" text="Teachers &amp; Ownership"/>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/classroom/${oc.id}?tab=people&amp;openSendInvite=1" class="btn btn-sm btn-outline-info rounded-pill px-3">
                                        <i class="fas fa-paper-plane me-1"></i><spring:message code="classroom.sendInvite" text="Send Invite"/>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/classroom/${oc.id}?edit=1" class="btn btn-sm btn-outline-secondary rounded-pill px-3">
                                        <i class="fas fa-sliders-h me-1"></i><spring:message code="classroom.editSettings" text="Settings"/>
                                    </a>
                                    <a href="${pageContext.request.contextPath}/classroom/${oc.id}/report/preview" class="btn btn-sm btn-outline-danger rounded-pill px-3">
                                        <i class="fas fa-file-pdf me-1"></i>PDF
                                    </a>
                                </div>
                            </div>
                        </c:forEach>
                    </div>
                </div>
            </div>
        </div>
    </div>
</c:if>
