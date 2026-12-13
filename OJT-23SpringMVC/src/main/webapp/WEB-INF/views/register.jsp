<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<%@ taglib prefix="spring" uri="http://www.springframework.org/tags" %>
<!DOCTYPE html>
<html lang="${pageContext.response.locale.language}" data-theme="${sessionScope.userTheme != null ? sessionScope.userTheme : 'light'}">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><spring:message code="auth.registerTitle" text="Register – Google Classroom"/></title>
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
        body { background: var(--bg-body); font-family: 'Plus Jakarta Sans', 'Inter', sans-serif; color: var(--text-main); }
        .auth-topbar { position: fixed; top: 1rem; right: 1.25rem; z-index: 1050; display: flex; gap: 0.5rem; align-items: center; }
        .auth-wrapper { min-height: 100vh; display: flex; align-items: center; justify-content: center; padding: 1.5rem; }
        .auth-card { border-radius: 20px; overflow: hidden; box-shadow: var(--card-shadow); border: 1px solid var(--border-color); max-width: 950px; width: 100%; background: var(--bg-card); }
        .auth-left { background: linear-gradient(135deg, #2563EB 0%, #3B82F6 100%); padding: 3rem 2.5rem; color: white; display: flex; flex-direction: column; justify-content: center; align-items: center; text-align: center; }
        .auth-left .logo-icon { font-size: 4rem; margin-bottom: 1rem; color: #ffffff; }
        .auth-left h1 { font-weight: 700; font-size: 1.85rem; margin-bottom: 0.5rem; color: #ffffff !important; }
        .auth-left .tagline { opacity: 0.95; font-size: 1rem; color: rgba(255, 255, 255, 0.95); }
        .auth-left .steps { margin-top: 2.5rem; text-align: left; width: 100%; }
        .auth-left .step-item { display: flex; align-items: center; gap: 0.75rem; margin-bottom: 1.2rem; color: #ffffff; }
        .auth-left .step-num { width: 28px; height: 28px; border-radius: 50%; background: rgba(255,255,255,0.25); display: flex; align-items: center; justify-content: center; font-size: 0.8rem; font-weight: 700; flex-shrink: 0; }
        .auth-right { background: var(--bg-card); padding: 2.5rem; }
        .auth-right h2 { font-weight: 700; color: var(--text-main); margin-bottom: 0.25rem; font-size: 1.6rem; }
        .auth-right .subtitle { color: var(--text-secondary); font-size: 0.9rem; margin-bottom: 1.5rem; }
        .form-label { font-size: 0.875rem; font-weight: 600; color: var(--text-main); }
        .form-control, .form-select { border-radius: 10px; border: 1.5px solid var(--input-border); padding: 0.65rem 1rem; font-size: 0.95rem; transition: all 0.25s; font-family: inherit; color: var(--text-main); background-color: var(--input-bg); }
        .form-control:focus, .form-select:focus { border-color: #2563EB; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.15); }
        .input-group-text { border-radius: 10px 0 0 10px; border: 1.5px solid var(--input-border); background: var(--surface-nested); color: var(--text-secondary); }
        .input-group .form-control { border-radius: 0 10px 10px 0; }
        .btn-primary-gradient { background: #2563EB; border: none; color: white; font-weight: 600; padding: 0.75rem 1.5rem; border-radius: 10px; width: 100%; font-size: 1rem; transition: all 0.25s; box-shadow: 0 4px 14px rgba(37, 99, 235, 0.25); }
        .btn-primary-gradient:hover { background: #1D4ED8; transform: translateY(-2px); box-shadow: 0 8px 25px rgba(37, 99, 235, 0.35); color: white; }
        .role-card { border: 2px solid var(--border-color); border-radius: 12px; padding: 1rem; cursor: pointer; transition: all 0.25s; text-align: center; background: var(--bg-card); display: block; }
        .role-card:hover { border-color: #2563EB; background: var(--primary-soft); }
        .role-card input[type="radio"] { display: none; }
        .role-card.selected { border-color: #2563EB; background: var(--primary-soft); }
        .role-card .role-icon { font-size: 2rem; margin-bottom: 0.5rem; }
        .role-card .role-name { font-weight: 600; font-size: 0.95rem; color: var(--text-main); }
        .role-card .role-desc { font-size: 0.78rem; color: var(--text-secondary); }
        .alert-error { background: #FEE2E2; border: 1px solid #FCA5A5; color: #DC2626; border-radius: 10px; padding: 0.75rem 1rem; font-size: 0.875rem; display: flex; align-items: center; gap: 0.5rem; }
        [data-theme="dark"] .alert-error, body.dark-mode .alert-error { background: rgba(239,68,68,0.18); border-color: rgba(248,113,113,0.4); color: #FECACA; }
        .sign-in-link { text-align: center; margin-top: 1.2rem; font-size: 0.9rem; color: var(--text-secondary); }
        .sign-in-link a { color: var(--text-accent); font-weight: 600; text-decoration: none; }
        .sign-in-link a:hover { text-decoration: underline; color: var(--text-accent-hover); }
    </style>
</head>
<body class="${sessionScope.userTheme == 'dark' ? 'dark-mode' : ''}">

<div class="auth-topbar">
    <a href="${pageContext.request.contextPath}/welcome" class="icon-btn" title="<spring:message code='app.name' text='Google Classroom'/>">
        <i class="fas fa-home"></i>
    </a>
    <button class="theme-toggle-btn icon-btn" id="themeToggleBtn" title="<spring:message code='nav.toggleTheme' text='Toggle Day/Night Mode'/>" onclick="toggleTheme()">
        <i class="fas fa-moon"></i>
    </button>
    <div class="dropdown">
        <button class="icon-btn dropdown-toggle" data-bs-toggle="dropdown" title="<spring:message code='nav.changeLanguage' text='Change Language'/>">
            <i class="fas fa-globe"></i>
        </button>
        <ul class="dropdown-menu dropdown-menu-end shadow border-0" style="border-radius:12px;">
            <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('en')">🇬🇧 English</a></li>
            <li><a class="dropdown-item" href="javascript:void(0)" onclick="changeLocale('my')">🇲🇲 မြန်မာစာ (Myanmar)</a></li>
        </ul>
    </div>
</div>

<div class="auth-wrapper">
    <div class="auth-card">
        <div class="row g-0">
            <!-- Left Side -->
            <div class="col-md-4 auth-left">
                <div class="logo-icon"><i class="fas fa-graduation-cap"></i></div>
                <h1><spring:message code="app.name" text="Google Classroom"/></h1>
                <p class="tagline"><spring:message code="app.tagline" text="Learn • Share • Grow"/></p>
                <div class="steps">
                    <div class="step-item">
                        <div class="step-num">1</div>
                        <span style="font-size:0.9rem;"><spring:message code="auth.step1" text="Create your account"/></span>
                    </div>
                    <div class="step-item">
                        <div class="step-num">2</div>
                        <span style="font-size:0.9rem;"><spring:message code="auth.step2" text="Join or create classes"/></span>
                    </div>
                    <div class="step-item">
                        <div class="step-num">3</div>
                        <span style="font-size:0.9rem;"><spring:message code="auth.step3" text="Start learning today!"/></span>
                    </div>
                </div>
            </div>
            <!-- Right Side -->
            <div class="col-md-8 auth-right">
                <h2><spring:message code="auth.createAccount" text="Create Account"/></h2>
                <p class="subtitle"><spring:message code="auth.registerSubtitle" text="Join Google Classroom – it's free!"/></p>

                <c:if test="${not empty error}">
                    <div class="alert-error mb-3">
                        <i class="fas fa-exclamation-circle"></i>
                        ${error}
                    </div>
                </c:if>

                <form action="${pageContext.request.contextPath}/register" method="post" id="registerForm">
                    <div class="row g-3">
                        <div class="col-12">
                            <label class="form-label"><spring:message code="auth.fullName" text="Full Name"/></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-user"></i></span>
                                <input type="text" class="form-control" name="name" placeholder="John Doe" value="${param.name}" required>
                            </div>
                        </div>
                        <div class="col-12">
                            <label class="form-label"><spring:message code="auth.email" text="Email Address"/></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-envelope"></i></span>
                                <input type="email" class="form-control" name="email" placeholder="you@example.com" value="${param.email}" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="auth.password" text="Password"/></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-lock"></i></span>
                                <input type="password" class="form-control" name="password" id="password" placeholder="<spring:message code='auth.minChars' text='Min 6 characters'/>" required>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <label class="form-label"><spring:message code="auth.confirmPassword" text="Confirm Password"/></label>
                            <div class="input-group">
                                <span class="input-group-text"><i class="fas fa-lock"></i></span>
                                <input type="password" class="form-control" name="confirmPassword" id="confirmPassword" placeholder="<spring:message code='auth.repeatPassword' text='Repeat password'/>" required>
                            </div>
                            <div id="pwMismatch" class="text-danger" style="font-size:0.8rem; display:none; margin-top:4px;"><spring:message code="auth.passwordsMismatch" text="Passwords do not match"/></div>
                        </div>
                        <div class="col-12">
                            <label class="form-label"><spring:message code="auth.iAmA" text="I am a..."/></label>
                            <div class="row g-2 mt-1">
                                <div class="col-4">
                                    <label class="role-card" id="ownerCard">
                                        <input type="radio" name="defaultRole" value="OWNER" onchange="selectRole('ownerCard')">
                                        <div class="role-icon">👑</div>
                                        <div class="role-name"><spring:message code="role.OWNER" text="Owner"/></div>
                                        <div class="role-desc"><spring:message code="auth.ownerDescClean" text="Create &amp; manage school classes"/></div>
                                    </label>
                                </div>
                                <div class="col-4">
                                    <label class="role-card selected" id="teacherCard">
                                        <input type="radio" name="defaultRole" value="TEACHER" checked onchange="selectRole('teacherCard')">
                                        <div class="role-icon">🎓</div>
                                        <div class="role-name"><spring:message code="auth.teacher" text="Teacher"/></div>
                                        <div class="role-desc"><spring:message code="auth.teacherDesc" text="Create &amp; manage classes"/></div>
                                    </label>
                                </div>
                                <div class="col-4">
                                    <label class="role-card" id="studentCard">
                                        <input type="radio" name="defaultRole" value="STUDENT" onchange="selectRole('studentCard')">
                                        <div class="role-icon">📚</div>
                                        <div class="role-name"><spring:message code="auth.student" text="Student"/></div>
                                        <div class="role-desc"><spring:message code="auth.studentDesc" text="Join classes &amp; submit work"/></div>
                                    </label>
                                </div>
                            </div>
                        </div>

                        <div class="col-12 mt-2">
                            <button type="submit" class="btn btn-primary-gradient">
                                <i class="fas fa-user-plus me-2"></i><spring:message code="auth.createAccount" text="Create Account"/>
                            </button>
                        </div>
                    </div>
                </form>

                <div class="sign-in-link">
                    <spring:message code="auth.alreadyHaveAccount" text="Already have an account?"/> <a href="${pageContext.request.contextPath}/login"><spring:message code="auth.signIn" text="Sign In"/></a>
                </div>
            </div>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
<script src="${pageContext.request.contextPath}/resources/js/app.js"></script>
<script>
    function selectRole(selectedId) {
        document.querySelectorAll('.role-card').forEach(function(card) {
            card.classList.remove('selected');
        });
        document.getElementById(selectedId).classList.add('selected');
    }
    document.getElementById('registerForm').addEventListener('submit', function(e) {
        var pw = document.getElementById('password').value;
        var cpw = document.getElementById('confirmPassword').value;
        if (pw !== cpw) {
            e.preventDefault();
            document.getElementById('pwMismatch').style.display = 'block';
        } else {
            document.getElementById('pwMismatch').style.display = 'none';
        }
    });
</script>
</body>
</html>
