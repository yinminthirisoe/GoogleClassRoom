<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<div class="people-container">

    <div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
        <h6 class="fw-bold mb-0"><i class="fas fa-users me-2 text-primary"></i><spring:message code="classroom.tab.people" text="People"/></h6>
        <a href="${pageContext.request.contextPath}/classroom/${classroom.id}" class="btn btn-outline-secondary btn-sm rounded-pill px-3">
            <i class="fas fa-arrow-left me-1"></i><spring:message code="classroom.backToClassroom" text="Back to Classroom"/>
        </a>
    </div>

    <!-- Flash message alerts -->
    <c:if test="${not empty successMsg}">
        <div class="alert alert-success alert-dismissible fade show d-flex align-items-center gap-2 mb-3" style="border-radius:12px;">
            <i class="fas fa-check-circle"></i>
            <div>${successMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>
    <c:if test="${not empty errorMsg}">
        <div class="alert alert-danger alert-dismissible fade show d-flex align-items-center gap-2 mb-3" style="border-radius:12px;">
            <i class="fas fa-exclamation-circle"></i>
            <div>${errorMsg}</div>
            <button type="button" class="btn-close" data-bs-dismiss="alert" aria-label="Close"></button>
        </div>
    </c:if>

    <!-- Teacher Invite Code Banner (Owner Only) -->
    <c:if test="${isOwner}">
        <div class="card border-0 shadow-sm mb-4" style="border-radius:16px; background: linear-gradient(135deg, rgba(37, 99, 235, 0.08), rgba(2, 132, 199, 0.1)); border: 1px dashed #3B82F6 !important;">
            <div class="card-body p-3 p-md-4 d-flex flex-column flex-md-row justify-content-between align-items-md-center gap-3">
                <div>
                    <div class="fw-bold text-primary d-flex align-items-center gap-2" style="font-size:1.05rem;">
                        <i class="fas fa-user-shield"></i> <spring:message code="people.coTeacherAuth" text="Designated Co-Teacher Authorization"/>
                    </div>
                    <div class="text-muted small mt-1">
                        <spring:message code="people.coTeacherDesc" text="Share this secret Teacher Invite Code or designate a teacher by their User ID / Email to grant full co-teacher permissions."/>
                    </div>
                </div>
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <span class="badge bg-primary fs-6 font-monospace px-3 py-2" style="letter-spacing:1px;">
                        ${classroom.teacherInviteCode}
                    </span>
                    <button class="btn btn-sm btn-outline-primary" style="border-radius:8px;" onclick="copyCode('${classroom.teacherInviteCode}')" title="<spring:message code='people.copyTeacherCodeHint' text='Copy teacher invite code'/>">
                        <i class="fas fa-copy me-1"></i><spring:message code="people.copyCode" text="Copy Code"/>
                    </button>
                    <c:if test="${not classroom.archived}">
                        <button class="btn btn-sm btn-primary-gradient" style="border-radius:8px;" data-bs-toggle="modal" data-bs-target="#assignTeacherModal">
                            <i class="fas fa-user-plus me-1"></i><spring:message code="people.addCoTeacher" text="Add Co-Teacher"/>
                        </button>
                    </c:if>
                </div>
            </div>
        </div>
    </c:if>

    <!-- Teachers Section -->
    <div class="card border-0 shadow-sm mb-4" style="border-radius:16px;">
        <div class="card-body p-4">
            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                <h5 class="fw-bold mb-0 text-primary" style="font-size:1.25rem;">
                    <i class="fas fa-chalkboard-teacher me-2"></i><spring:message code="people.teachers" text="Teachers"/>
                </h5>
                <span class="badge rounded-pill bg-light text-primary px-3 py-2 border">
                    ${not empty teachers ? teachers.size() : 1}
                </span>
            </div>

            <spring:message code="people.transferConfirm" text="Transfer primary ownership of this classroom to this teacher? You will become a Co-Teacher." var="transferConfirmMsg"/>
            <spring:message code="people.removeTeacherConfirm" text="Remove this teacher from this classroom?" var="removeTeacherConfirmMsg"/>
            <spring:message code="people.removeStudentConfirm" text="Remove this student from this class?" var="removeStudentConfirmMsg"/>

            <c:choose>
                <c:when test="${not empty teachers}">
                    <c:forEach var="t" items="${teachers}">
                        <div class="people-row d-flex align-items-center justify-content-between py-2 border-bottom">
                            <div class="d-flex align-items-center gap-3">
                                <div class="people-avatar">
                                    ${t.user.name.substring(0,1).toUpperCase()}
                                </div>
                                <div>
                                    <div class="fw-semibold text-dark">${t.user.name}</div>
                                    <c:if test="${isTeacher or isOwner}">
                                        <div class="text-muted" style="font-size:0.8rem;">${t.user.email} (ID: ${t.user.id})</div>
                                    </c:if>
                                </div>
                            </div>
                            <div class="d-flex align-items-center gap-2">
                                <c:choose>
                                    <c:when test="${t.user.id == classroom.owner.id or t.role == 'OWNER'}">
                                        <span class="badge bg-primary-subtle text-primary rounded-pill px-3 py-1" style="font-size:0.75rem;">
                                            <i class="fas fa-crown text-warning me-1"></i><spring:message code="people.mainTeacher" text="Main Teacher (Owner)"/>
                                        </span>
                                    </c:when>
                                    <c:otherwise>
                                        <span class="badge bg-info-subtle text-info rounded-pill px-3 py-1" style="font-size:0.75rem;">
                                            <i class="fas fa-user-shield me-1"></i><spring:message code="people.coTeacher" text="Co-Teacher"/>
                                        </span>
                                        <c:if test="${not classroom.archived and isOwner}">
                                            <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/transfer-owner" method="post" style="display:inline;" onsubmit="return confirm('${fn:escapeXml(transferConfirmMsg)}');">
                                                <input type="hidden" name="newOwnerId" value="${t.user.id}">
                                                <button type="submit" class="btn btn-sm btn-outline-warning rounded-pill px-2 py-1" style="font-size:0.75rem;" title="<spring:message code='people.transferOwnerHint' text='Transfer primary ownership to this teacher'/>">
                                                    <i class="fas fa-exchange-alt me-1"></i><spring:message code="people.makeOwner" text="Make Owner"/>
                                                </button>
                                            </form>
                                            <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/member/${t.id}/remove" method="post" style="display:inline;" onsubmit="return confirm('${fn:escapeXml(removeTeacherConfirmMsg)}');">
                                                <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1" style="font-size:0.75rem;" title="<spring:message code='people.removeCoTeacherHint' text='Remove Co-Teacher'/>">
                                                    <i class="fas fa-user-minus"></i>
                                                </button>
                                            </form>
                                        </c:if>
                                    </c:otherwise>
                                </c:choose>
                            </div>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="people-row d-flex align-items-center justify-content-between py-2">
                        <div class="d-flex align-items-center gap-3">
                            <div class="people-avatar">
                                ${classroom.owner.name.substring(0,1).toUpperCase()}
                            </div>
                            <div>
                                <div class="fw-semibold text-dark">${classroom.owner.name}</div>
                                <c:if test="${isTeacher or isOwner}">
                                    <div class="text-muted" style="font-size:0.8rem;">${classroom.owner.email}</div>
                                </c:if>
                            </div>
                        </div>
                        <span class="badge bg-primary-subtle text-primary rounded-pill px-3 py-1" style="font-size:0.75rem;">
                            <c:choose>
                                <c:when test="${classroom.owner.defaultRole == 'STUDENT'}">
                                    <i class="fas fa-user me-1"></i><spring:message code="people.classCreatorStudent" text="Class Creator (Student)"/>
                                </c:when>
                                <c:otherwise>
                                    <i class="fas fa-crown text-warning me-1"></i><spring:message code="people.mainTeacher" text="Main Teacher (Owner)"/>
                                </c:otherwise>
                            </c:choose>
                        </span>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>

    <!-- Students Section -->
    <div class="card border-0 shadow-sm" style="border-radius:16px;">
        <div class="card-body p-4">
            <div class="d-flex justify-content-between align-items-center mb-3 pb-2 border-bottom">
                <h5 class="fw-bold mb-0 text-success" style="font-size:1.25rem;">
                    <i class="fas fa-user-graduate me-2"></i><spring:message code="people.classmates" text="Classmates"/>
                </h5>
                <div class="d-flex align-items-center gap-2 flex-wrap">
                    <span class="badge rounded-pill bg-light text-success px-3 py-2 border">
                        ${not empty students ? students.size() : 0}
                        <c:if test="${not empty classroom.maxStudents}"> / ${classroom.maxStudents}</c:if>
                        <spring:message code="people.studentsUnit" text="students"/>
                    </span>
                    <c:if test="${not classroom.classCodeEnabled}">
                        <span class="badge bg-secondary rounded-pill px-2 py-1"><spring:message code="classroom.codeDisabled" text="Join Code Disabled"/></span>
                    </c:if>
                    <c:if test="${isCapacityFull}">
                        <span class="badge bg-danger rounded-pill px-2 py-1"><spring:message code="classroom.capacityFullBadge" text="Full"/></span>
                    </c:if>
                    <c:if test="${(isTeacher or isOwner or isClassCreator) and not classroom.archived}">
                        <c:if test="${classroom.classCodeEnabled}">
                            <button class="btn btn-sm btn-outline-primary" style="border-radius:8px;" onclick="copyCode('${classroom.classCode}')">
                                <i class="fas fa-user-plus me-1"></i><spring:message code="people.inviteStudents" text="Invite Students"/>
                            </button>
                            <button type="button" class="btn btn-sm btn-outline-info" style="border-radius:8px;" onclick="copyInviteLink('${classroom.classCode}')">
                                <i class="fas fa-link me-1"></i><spring:message code="classroom.copyInviteLink" text="Invite Link"/>
                            </button>
                        </c:if>
                        <c:if test="${isTeacher or isOwner}">
                            <button type="button" class="btn btn-sm btn-primary-gradient" style="border-radius:8px;" data-bs-toggle="modal" data-bs-target="#addStudentModal">
                                <i class="fas fa-plus me-1"></i><spring:message code="people.addStudent" text="Add Student"/>
                            </button>
                        </c:if>
                        <button type="button" class="btn btn-sm btn-outline-success" style="border-radius:8px;" data-bs-toggle="modal" data-bs-target="#sendInviteModal">
                            <i class="fas fa-paper-plane me-1"></i><spring:message code="classroom.sendInvite" text="Send Invite"/>
                        </button>
                    </c:if>
                    <c:if test="${(isOwner or isClassCreator) and not classroom.archived}">
                        <spring:message code="classroom.regenerateCodeConfirm" text="Generate a new class code? The old code will immediately stop working." var="regenPeopleConfirmMsg"/>
                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/regenerate-code" method="post" class="m-0" onsubmit="return confirm('${fn:escapeXml(regenPeopleConfirmMsg)}');">
                            <button type="submit" class="btn btn-sm btn-outline-secondary" style="border-radius:8px;">
                                <i class="fas fa-sync-alt me-1"></i><spring:message code="classroom.regenerateCode" text="Regenerate Code"/>
                            </button>
                        </form>
                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/toggle-join-code" method="post" class="m-0">
                            <button type="submit" class="btn btn-sm ${classroom.classCodeEnabled ? 'btn-outline-warning' : 'btn-outline-success'}" style="border-radius:8px;">
                                <i class="fas ${classroom.classCodeEnabled ? 'fa-lock' : 'fa-lock-open'} me-1"></i>
                                <c:choose>
                                    <c:when test="${classroom.classCodeEnabled}"><spring:message code="classroom.disableJoinCode" text="Disable Code"/></c:when>
                                    <c:otherwise><spring:message code="classroom.enableJoinCode" text="Enable Code"/></c:otherwise>
                                </c:choose>
                            </button>
                        </form>
                    </c:if>
                </div>
            </div>

            <c:choose>
                <c:when test="${not empty students}">
                    <c:forEach var="s" items="${students}">
                        <div class="people-row d-flex align-items-center justify-content-between py-2 border-bottom">
                            <div class="d-flex align-items-center gap-3">
                                <div class="people-avatar" style="background:linear-gradient(135deg, #2563EB, #3B82F6);">
                                    ${s.user.name.substring(0,1).toUpperCase()}
                                </div>
                                <div>
                                    <div class="fw-semibold text-dark">${s.user.name}</div>
                                    <c:if test="${isTeacher or isOwner}">
                                        <div class="text-muted" style="font-size:0.8rem;">${s.user.email} (ID: ${s.user.id})</div>
                                    </c:if>
                                </div>
                            </div>
                            <c:if test="${not classroom.archived and (isTeacher or isOwner)}">
                                <div class="d-flex align-items-center gap-1">
                                    <c:if test="${isOwner}">
                                        <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/member/${s.id}/role" method="post" style="display:inline;">
                                            <input type="hidden" name="role" value="TEACHER">
                                            <button type="submit" class="btn btn-sm btn-outline-secondary rounded-pill px-2 py-1" style="font-size:0.75rem;" title="<spring:message code='people.promoteCoTeacherHint' text='Promote to Co-Teacher'/>">
                                                <i class="fas fa-user-shield me-1"></i><spring:message code="people.makeCoTeacher" text="Make Co-Teacher"/>
                                            </button>
                                        </form>
                                    </c:if>
                                    <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/member/${s.id}/remove" method="post" style="display:inline;" onsubmit="return confirm('${fn:escapeXml(removeStudentConfirmMsg)}');">
                                        <button type="submit" class="btn btn-sm btn-outline-danger rounded-pill px-2 py-1" style="font-size:0.75rem;" title="<spring:message code='people.removeStudentHint' text='Remove Student'/>">
                                            <i class="fas fa-times"></i>
                                        </button>
                                    </form>
                                </div>
                            </c:if>
                        </div>
                    </c:forEach>
                </c:when>
                <c:otherwise>
                    <div class="text-center py-5 text-muted">
                        <i class="fas fa-user-friends fa-3x mb-3 text-secondary opacity-50"></i>
                        <h6><spring:message code="people.noStudents" text="No students joined yet"/></h6>
                        <p class="small mb-3"><spring:message code="people.noStudentsDesc" text="Share the class code with your students so they can join:"/></p>
                        <div class="d-inline-flex align-items-center gap-2 p-2 px-3 bg-light rounded-pill border">
                            <span class="fw-bold text-primary font-monospace">${classroom.classCode}</span>
                            <button class="btn btn-link btn-sm p-0 text-primary" onclick="copyCode('${classroom.classCode}')" title="<spring:message code='people.copyCodeHint' text='Copy code'/>">
                                <i class="fas fa-copy"></i>
                            </button>
                        </div>
                    </div>
                </c:otherwise>
            </c:choose>
        </div>
    </div>
</div>

<!-- Assign Co-Teacher Modal (Owner Only) -->
<c:if test="${isOwner}">
    <div class="modal fade" id="assignTeacherModal" data-portal="body" tabindex="-1" aria-labelledby="assignTeacherModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold text-primary" id="assignTeacherModalLabel">
                        <i class="fas fa-user-plus me-2"></i><spring:message code="people.designateCoTeacher" text="Designate Co-Teacher"/>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/assign-teacher" method="post">
                    <div class="modal-body py-3">
                        <p class="text-muted small mb-3">
                            <spring:message code="people.designateDesc" text="Directly invite or assign an authorized teacher by searching their name or entering their User ID or Email address."/>
                        </p>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="people.searchUsers" text="Search Registered Users"/></label>
                            <input type="text" class="form-control" placeholder="<spring:message code='people.searchPlaceholder' text='Type name or email to search...'/>"
                                   oninput="searchClassroomUsers(this.value, 'teacherSearchResults', 'assignTeacherIdentifier')" style="border-radius:10px;">
                            <div id="teacherSearchResults" class="list-group mt-2" style="max-height:160px; overflow-y:auto;"></div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="people.teacherIdOrEmail" text="Teacher User ID or Email"/></label>
                            <input type="text" id="assignTeacherIdentifier" class="form-control form-control-lg" name="userIdentifier" placeholder="<spring:message code='people.userIdentifierPlaceholder' text='e.g. 5 or teacher@example.com'/>" required style="border-radius:10px;">
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-0">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-check me-1"></i><spring:message code="people.addTeacher" text="Add Teacher"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>

<!-- Add Student Modal (Owner & Teacher) -->
<c:if test="${(isTeacher or isOwner) and not classroom.archived}">
    <div class="modal fade" id="addStudentModal" data-portal="body" tabindex="-1" aria-labelledby="addStudentModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold text-success" id="addStudentModalLabel">
                        <i class="fas fa-user-graduate me-2"></i><spring:message code="people.addStudent" text="Add Student"/>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/add-student" method="post">
                    <div class="modal-body py-3">
                        <p class="text-muted small mb-3">
                            <spring:message code="people.addStudentDesc" text="Enroll a registered student directly by searching their name or entering their User ID or Email address."/>
                        </p>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="people.searchUsers" text="Search Registered Users"/></label>
                            <input type="text" class="form-control" placeholder="<spring:message code='people.searchPlaceholder' text='Type name or email to search...'/>"
                                   oninput="searchClassroomUsers(this.value, 'studentSearchResults', 'addStudentIdentifier')" style="border-radius:10px;">
                            <div id="studentSearchResults" class="list-group mt-2" style="max-height:160px; overflow-y:auto;"></div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="people.studentIdOrEmail" text="Student User ID or Email"/></label>
                            <input type="text" id="addStudentIdentifier" class="form-control form-control-lg" name="userIdentifier" placeholder="<spring:message code='people.studentIdentifierPlaceholder' text='e.g. 12 or student@example.com'/>" required style="border-radius:10px;">
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-0">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-check me-1"></i><spring:message code="people.addStudent" text="Add Student"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Send Invitation Modal (Notifies recipient with Accept & Join option) -->
</c:if>
<c:if test="${(isTeacher or isOwner or isClassCreator) and not classroom.archived}">
    <div class="modal fade" id="sendInviteModal" data-portal="body" tabindex="-1" aria-labelledby="sendInviteModalLabel" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content border-0 shadow-lg" style="border-radius:18px;">
                <div class="modal-header border-0 pb-0">
                    <h5 class="modal-title fw-bold text-primary" id="sendInviteModalLabel">
                        <i class="fas fa-paper-plane me-2"></i><spring:message code="classroom.sendInvite" text="Send Class Invite"/>
                    </h5>
                    <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
                </div>
                <form action="${pageContext.request.contextPath}/classroom/${classroom.id}/invite/send" method="post">
                    <div class="modal-body py-3">
                        <p class="text-muted small mb-3">
                            <spring:message code="classroom.sendInviteDesc" text="Send a notification invitation to a user. They can accept and join your classroom directly from Notifications or Invitations."/>
                        </p>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="people.searchUsers" text="Search Registered Users"/></label>
                            <input type="text" class="form-control" placeholder="<spring:message code='people.searchPlaceholder' text='Type name or email to search...'/>"
                                   oninput="searchClassroomUsers(this.value, 'inviteSearchResults', 'sendInviteIdentifier')" style="border-radius:10px;">
                            <div id="inviteSearchResults" class="list-group mt-2" style="max-height:160px; overflow-y:auto;"></div>
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-semibold small"><spring:message code="classroom.inviteTargetLabel" text="User ID or Email"/></label>
                            <input type="text" id="sendInviteIdentifier" class="form-control form-control-lg" name="userIdentifier"
                                   placeholder="<spring:message code='people.studentIdentifierPlaceholder' text='e.g. 12 or user@example.com'/>" required style="border-radius:10px;">
                        </div>
                        <div class="mb-2">
                            <label class="form-label fw-semibold small"><spring:message code="classroom.inviteRoleLabel" text="Invite As"/></label>
                            <select name="role" class="form-select" style="border-radius:10px;">
                                <option value="STUDENT"><spring:message code="role.STUDENT" text="Student"/></option>
                                <c:if test="${isOwner}">
                                    <option value="TEACHER"><spring:message code="people.coTeacher" text="Co-Teacher"/></option>
                                </c:if>
                            </select>
                        </div>
                    </div>
                    <div class="modal-footer border-0 pt-0">
                        <button type="button" class="btn btn-outline-secondary" data-bs-dismiss="modal" style="border-radius:10px;"><spring:message code="common.cancel" text="Cancel"/></button>
                        <button type="submit" class="btn btn-primary-gradient px-4" style="border-radius:10px;">
                            <i class="fas fa-paper-plane me-1"></i><spring:message code="classroom.sendInviteBtn" text="Send Invite"/>
                        </button>
                    </div>
                </form>
            </div>
        </div>
    </div>
</c:if>
<script>
    if (typeof copyCode === 'undefined') {
        window.copyCode = function(text) {
            if (navigator.clipboard) {
                navigator.clipboard.writeText(text).then(function() {
                    alert(text);
                });
            } else {
                prompt('', text);
            }
        };
    }
    if (typeof copyInviteLink === 'undefined') {
        window.copyInviteLink = function(code) {
            var url = window.location.origin + '${pageContext.request.contextPath}/classroom/join?code=' + encodeURIComponent(code);
            copyCode(url);
        };
    }
    var userSearchTimer = null;
    function searchClassroomUsers(q, resultsElId, targetInputId) {
        clearTimeout(userSearchTimer);
        var box = document.getElementById(resultsElId);
        if (!box) return;
        if (!q || q.trim().length < 1) {
            box.innerHTML = '';
            return;
        }
        userSearchTimer = setTimeout(function() {
            fetch('${pageContext.request.contextPath}/classroom/${classroom.id}/users/search?q=' + encodeURIComponent(q.trim()))
                .then(function(r) { return r.ok ? r.json() : []; })
                .then(function(list) {
                    box.innerHTML = '';
                    list.forEach(function(u) {
                        var btn = document.createElement('button');
                        btn.type = 'button';
                        btn.className = 'list-group-item list-group-item-action py-2 px-3 d-flex justify-content-between align-items-center small';
                        var infoSpan = document.createElement('span');
                        var strongName = document.createElement('strong');
                        strongName.textContent = u.name || '';
                        var emailSpan = document.createElement('span');
                        emailSpan.className = 'text-muted ms-1';
                        emailSpan.textContent = '(' + (u.email || '') + ')';
                        infoSpan.appendChild(strongName);
                        infoSpan.appendChild(emailSpan);
                        var idBadge = document.createElement('span');
                        idBadge.className = 'badge bg-light text-secondary border';
                        idBadge.textContent = 'ID: ' + u.id;
                        btn.appendChild(infoSpan);
                        btn.appendChild(idBadge);
                        btn.onclick = function() {
                            var inp = document.getElementById(targetInputId);
                            if (inp) inp.value = u.email || u.id;
                            box.innerHTML = '';
                        };
                        box.appendChild(btn);
                    });
                })
                .catch(function() { box.innerHTML = ''; });
        }, 200);
    }
</script>
