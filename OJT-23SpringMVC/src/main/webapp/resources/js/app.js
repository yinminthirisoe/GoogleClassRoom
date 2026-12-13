// Google Classroom App JS: Theme Switcher + Spring Locale Switcher + Mini Sidebar Toggle + Notification Delete
function syncNotificationBadges(unreadCount, totalCount) {
    const safeUnread = (typeof unreadCount === 'number' && !isNaN(unreadCount) && unreadCount > 0) ? unreadCount : 0;
    const badge = document.getElementById('notifBadgeCount');
    const headerBadge = document.getElementById('notifHeaderCount');
    const modalBadge = document.getElementById('notifModalBadge');
    const sideBadge = document.getElementById('sidebarNotifBadge');
    const markAllBtn = document.getElementById('notifMarkAllReadBtn');
    const modalMarkBtn = document.getElementById('notifModalMarkReadBtn');

    if (safeUnread <= 0) {
        if (badge) badge.classList.add('d-none');
        if (sideBadge) sideBadge.classList.add('d-none');
        if (headerBadge) headerBadge.classList.add('d-none');
        if (modalBadge) modalBadge.classList.add('d-none');
        if (markAllBtn) markAllBtn.classList.add('d-none');
        if (modalMarkBtn) modalMarkBtn.classList.add('d-none');
    } else {
        if (badge) {
            badge.textContent = String(safeUnread);
            badge.classList.remove('d-none');
        }
        if (sideBadge) {
            sideBadge.textContent = String(safeUnread);
            sideBadge.classList.remove('d-none');
        }
        if (headerBadge) {
            const newLabel = headerBadge.getAttribute('data-new-label');
            headerBadge.textContent = newLabel ? (safeUnread + ' ' + newLabel) : String(safeUnread);
            headerBadge.classList.remove('d-none');
        }
        if (modalBadge) {
            modalBadge.textContent = String(safeUnread);
            modalBadge.classList.remove('d-none');
        }
        if (markAllBtn) markAllBtn.classList.remove('d-none');
        if (modalMarkBtn) modalMarkBtn.classList.remove('d-none');
    }

    const remainingRows = document.querySelectorAll('#notifEmptyState ~ .notif-item-row, .dropdown-menu .notif-item-row').length;
    const isEmpty = (typeof totalCount === 'number') ? (totalCount <= 0) : (remainingRows === 0);

    if (isEmpty) {
        const emptyLi = document.getElementById('notifEmptyState');
        const modalEmpty = document.getElementById('notifModalEmptyState');
        const modalList = document.getElementById('notifModalList');
        const clearBtn = document.getElementById('notifClearAllBtn');
        const modalClearBtn = document.getElementById('notifModalClearAllBtn');
        const clearForm = document.getElementById('notifClearAllForm');
        const modalClearForm = document.getElementById('notifModalClearAllForm');
        if (emptyLi) emptyLi.classList.remove('d-none');
        if (modalEmpty) modalEmpty.classList.remove('d-none');
        if (modalList) modalList.classList.add('d-none');
        if (clearBtn) clearBtn.classList.add('d-none');
        if (modalClearBtn) modalClearBtn.classList.add('d-none');
        if (clearForm) clearForm.classList.add('d-none');
        if (modalClearForm) modalClearForm.classList.add('d-none');
    }
}

window.deleteNotificationItem = function(event, notifId, contextPath, btn) {
    event.preventDefault();
    event.stopPropagation();
    fetch(contextPath + '/notifications/' + encodeURIComponent(notifId) + '/delete', {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Accept': 'application/json'
        }
    }).then(res => res.json().catch(() => null).then(data => ({ ok: res.ok, data })))
    .then(({ ok, data }) => {
        if (!ok) return;
        document.querySelectorAll('.notif-item-row').forEach(function(row) {
            if (row.getAttribute('data-notif-id') === String(notifId)) {
                row.remove();
            }
        });
        if (btn) {
            const closest = btn.closest('.notif-item-row');
            if (closest) closest.remove();
        }
        const remainingDropdownRows = document.querySelectorAll('.dropdown-menu .notif-item-row').length;
        const unreadCount = data && typeof data.unreadCount === 'number'
            ? data.unreadCount
            : document.querySelectorAll('.dropdown-menu .notif-item-row[data-notif-unread="true"]').length;
        const totalCount = data && typeof data.totalCount === 'number'
            ? data.totalCount
            : remainingDropdownRows;
        syncNotificationBadges(unreadCount, totalCount);
    }).catch(err => console.error('Failed to delete notification:', err));
};

window.markNotificationRead = function(event, notifId, contextPath, targetHref) {
    if (event && (event.ctrlKey || event.metaKey || event.shiftKey || event.button === 1)) {
        return;
    }
    if (event) {
        event.preventDefault();
    }
    document.querySelectorAll('.notif-item-row').forEach(function(row) {
        if (row.getAttribute('data-notif-id') === String(notifId)) {
            row.classList.remove('notif-unread', 'bg-primary-subtle', 'bg-opacity-25');
            row.setAttribute('data-notif-unread', 'false');
            row.querySelectorAll('.notif-unread-dot').forEach(dot => dot.remove());
        }
    });
    fetch(contextPath + '/notifications/' + encodeURIComponent(notifId) + '/read', {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Accept': 'application/json'
        },
        keepalive: true
    }).then(res => res.json().catch(() => null))
    .then(data => {
        if (data && typeof data.unreadCount === 'number') {
            syncNotificationBadges(data.unreadCount, data.totalCount);
        }
    }).catch(() => {})
    .finally(() => {
        if (targetHref) {
            window.location.href = targetHref;
        }
    });
};

window.markAllNotificationsRead = function(event, contextPath) {
    if (event) {
        event.preventDefault();
        event.stopPropagation();
    }
    fetch(contextPath + '/notifications/mark-all-read', {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Accept': 'application/json'
        }
    }).then(res => res.json().catch(() => null).then(data => ({ ok: res.ok, data })))
    .then(({ ok, data }) => {
        if (!ok) return;
        document.querySelectorAll('.notif-item-row').forEach(function(row) {
            row.classList.remove('notif-unread', 'bg-primary-subtle', 'bg-opacity-25');
            row.setAttribute('data-notif-unread', 'false');
            row.querySelectorAll('.notif-unread-dot').forEach(dot => dot.remove());
        });
        const total = data && typeof data.totalCount === 'number'
            ? data.totalCount
            : document.querySelectorAll('.dropdown-menu .notif-item-row').length;
        syncNotificationBadges(0, total);
    }).catch(err => console.error('Failed to mark all notifications as read:', err));
};

window.clearAllNotifications = function(event, contextPath) {
    if (event) {
        event.preventDefault();
        event.stopPropagation();
    }
    fetch(contextPath + '/notifications/clear-all', {
        method: 'POST',
        headers: {
            'X-Requested-With': 'XMLHttpRequest',
            'Accept': 'application/json'
        }
    }).then(res => res.json().catch(() => null).then(data => ({ ok: res.ok, data })))
    .then(({ ok }) => {
        if (!ok) return;
        document.querySelectorAll('.notif-item-row').forEach(function(row) {
            row.remove();
        });
        syncNotificationBadges(0, 0);
    }).catch(err => console.error('Failed to clear notifications:', err));
};

window.copyTextSafe = function(text, onSuccess) {
    function fallbackCopy(val) {
        const textArea = document.createElement('textarea');
        textArea.value = val;
        textArea.style.position = 'fixed';
        textArea.style.left = '-999999px';
        document.body.appendChild(textArea);
        textArea.focus();
        textArea.select();
        try {
            document.execCommand('copy');
            if (onSuccess) onSuccess(val);
        } catch (err) {
            prompt('Copy:', val);
        }
        document.body.removeChild(textArea);
    }
    if (navigator.clipboard && window.isSecureContext) {
        navigator.clipboard.writeText(text).then(function() {
            if (onSuccess) onSuccess(text);
        }).catch(function() {
            fallbackCopy(text);
        });
    } else {
        fallbackCopy(text);
    }
};

window.copyCode = function(code) {
    window.copyTextSafe(code, function(text) {
        const toastEl = document.getElementById('copyToast');
        const codeTextEl = document.getElementById('copiedCodeText');
        if (codeTextEl) codeTextEl.textContent = text;
        if (toastEl && typeof bootstrap !== 'undefined') {
            bootstrap.Toast.getOrCreateInstance(toastEl).show();
        }
    });
};

window.toggleSidebar = function() {
    if (window.innerWidth <= 768) {
        document.body.classList.toggle('sidebar-open-mobile');
    } else {
        document.body.classList.toggle('sidebar-collapsed');
        localStorage.setItem('sidebarCollapsed', document.body.classList.contains('sidebar-collapsed') ? '1' : '0');
    }
};

(function() {
    function getContextPath() {
        const styleLink = document.querySelector('link[href*="/resources/css/style.css"]');
        if (styleLink) {
            const href = styleLink.getAttribute('href');
            const idx = href.indexOf('/resources/css/style.css');
            if (idx >= 0) {
                return href.substring(0, idx);
            }
        }
        return '';
    }

    // 1. Spring Localization Switcher (reloads current page with ?lang=en|my for CookieLocaleResolver)
    window.changeLocale = function(lang) {
        const targetLang = (lang === 'my') ? 'my' : 'en';
        try {
            const url = new URL(window.location.href);
            url.searchParams.set('lang', targetLang);
            window.location.href = url.toString();
        } catch (e) {
            const sep = window.location.search ? '&' : '?';
            window.location.href = window.location.pathname + window.location.search + sep + 'lang=' + encodeURIComponent(targetLang);
        }
    };
    window.setLanguage = window.changeLocale;

    // 2. Apply Theme (Light / Dark)
    function applyTheme(theme) {
        const isDark = (theme === 'dark');
        document.documentElement.setAttribute('data-theme', isDark ? 'dark' : 'light');
        if (document.body) {
            document.body.classList.toggle('dark-mode', isDark);
        }
        document.querySelectorAll('#themeToggleBtn i, .theme-toggle-btn i').forEach(function(icon) {
            icon.className = isDark ? 'fas fa-sun text-warning' : 'fas fa-moon';
        });
    }
    window.applyTheme = applyTheme;

    window.toggleTheme = function() {
        const current = document.documentElement.getAttribute('data-theme') || 'light';
        const next = current === 'dark' ? 'light' : 'dark';
        localStorage.setItem('gc_theme', next);
        applyTheme(next);

        const switchEl = document.getElementById('themeSwitch');
        if (switchEl) {
            switchEl.checked = (next === 'dark');
            const label = document.getElementById('themeSwitchLabel');
            if (label) {
                const darkLbl = label.getAttribute('data-dark-label') || 'Night Mode';
                const lightLbl = label.getAttribute('data-light-label') || 'Day Mode';
                label.textContent = next === 'dark' ? darkLbl : lightLbl;
            }
        }

        const ctx = getContextPath();
        fetch(ctx + '/settings/theme?theme=' + encodeURIComponent(next), {
            method: 'POST',
            headers: { 'X-Requested-With': 'XMLHttpRequest' }
        }).catch(function() {});
    };

    function initUiPreferences() {
        if (document.body && window.innerWidth > 768 && localStorage.getItem('sidebarCollapsed') === '1') {
            document.body.classList.add('sidebar-collapsed');
        }
        const serverTheme = document.documentElement.getAttribute('data-theme');
        const savedTheme = localStorage.getItem('gc_theme') || serverTheme || 'light';
        applyTheme(savedTheme);
    }

    initUiPreferences();

    // 3. Initialize on DOMContentLoaded
    document.addEventListener('DOMContentLoaded', function() {
        initUiPreferences();

        const savedTheme = localStorage.getItem('gc_theme') || document.documentElement.getAttribute('data-theme') || 'light';
        const themeSwitch = document.getElementById('themeSwitch');
        if (themeSwitch) {
            themeSwitch.checked = (savedTheme === 'dark');
            const label = document.getElementById('themeSwitchLabel');
            if (label) {
                const darkLbl = label.getAttribute('data-dark-label') || 'Night Mode';
                const lightLbl = label.getAttribute('data-light-label') || 'Day Mode';
                label.textContent = savedTheme === 'dark' ? darkLbl : lightLbl;
            }
        }

        // Rich Text Instructions Editor Initialization & Sync
        initInstructionsEditor();

        // Decode any raw escaped HTML instructions in views
        decodeEscapedInstructions();

        // Instant Class Search Initialization
        initClassSearch();

        // Portal modals marked data-portal="body" directly to document.body to avoid fixed navbar/sidebar stacking traps
        document.querySelectorAll('.modal[data-portal="body"]').forEach(function(modalEl) {
            if (modalEl.parentElement !== document.body) {
                document.body.appendChild(modalEl);
            }
        });

        // Auto-open Join Class modal when navigated with ?join=1
        try {
            const urlParams = new URLSearchParams(window.location.search);
            if (urlParams.get('join') === '1') {
                const joinModalEl = document.getElementById('joinModal');
                if (joinModalEl && typeof bootstrap !== 'undefined') {
                    bootstrap.Modal.getOrCreateInstance(joinModalEl).show();
                }
            }
        } catch (e) {}
    });

    // 4. Instructions Editor Formatting & Form Sync
    function syncInstructionsEditor() {
        const editor = document.getElementById('instructionsEditor');
        const hiddenInput = document.getElementById('instructionsInput') || document.querySelector('input[name="instructions"]');
        if (editor && hiddenInput) {
            const text = editor.textContent.trim();
            const hasMedia = editor.querySelector('img, iframe, svg');
            if (!text && !hasMedia) {
                hiddenInput.value = '';
            } else {
                hiddenInput.value = editor.innerHTML;
            }
        }
    }
    window.syncInstructionsEditor = syncInstructionsEditor;

    window.formatText = function(cmd, value) {
        const editor = document.getElementById('instructionsEditor');
        if (editor && document.activeElement !== editor) {
            editor.focus();
        }
        if (cmd === 'createLink') {
            const url = value || prompt('Enter URL:', 'https://');
            if (url && url.trim() !== '' && url !== 'https://') {
                document.execCommand('createLink', false, url.trim());
            }
        } else {
            document.execCommand(cmd, false, value || null);
        }
        syncInstructionsEditor();
    };

    function initInstructionsEditor() {
        const editor = document.getElementById('instructionsEditor');
        const hiddenInput = document.getElementById('instructionsInput') || document.querySelector('input[name="instructions"]');
        if (editor && hiddenInput) {
            if (hiddenInput.value && !editor.innerHTML.trim()) {
                editor.innerHTML = hiddenInput.value;
            }
            editor.addEventListener('input', syncInstructionsEditor);
            editor.addEventListener('blur', syncInstructionsEditor);
            const form = editor.closest('form');
            if (form) {
                form.addEventListener('submit', function() {
                    syncInstructionsEditor();
                });
            }
        }
    }

    // 5. Decode Raw Escaped HTML in classwork/classroom detail views
    function decodeEscapedInstructions() {
        document.querySelectorAll('.instructions-text, .cw-instructions').forEach(function(el) {
            if (el && el.innerHTML && (el.innerHTML.indexOf('&lt;') !== -1 && el.innerHTML.indexOf('&gt;') !== -1)) {
                const txt = document.createElement('textarea');
                txt.innerHTML = el.innerHTML;
                el.innerHTML = txt.value;
            }
        });
    }
    window.decodeEscapedInstructions = decodeEscapedInstructions;

    // 6. Instant JavaScript client-side filtering for classrooms
    function initClassSearch() {
        const searchInput = document.getElementById('classSearchInput');
        if (!searchInput) return;

        const classCols = document.querySelectorAll('.classroom-col');
        const clientEmpty = document.getElementById('clientSearchEmptyState');
        const querySpan = document.getElementById('clientSearchQueryText');
        const clearBtn = document.getElementById('clearClientSearchBtn');

        function filterClasses() {
            const rawVal = searchInput.value;
            const query = rawVal ? rawVal.trim().toLowerCase() : '';

            if (querySpan) {
                querySpan.textContent = rawVal.trim();
            }

            if (!classCols || classCols.length === 0) return;

            let visibleCount = 0;
            classCols.forEach(function(col) {
                if (!query) {
                    col.style.display = '';
                    visibleCount++;
                    return;
                }
                const name = (col.getAttribute('data-name') || '').toLowerCase();
                const subject = (col.getAttribute('data-subject') || '').toLowerCase();
                const section = (col.getAttribute('data-section') || '').toLowerCase();
                const teacher = (col.getAttribute('data-teacher') || '').toLowerCase();
                const code = (col.getAttribute('data-code') || '').toLowerCase();

                if (name.includes(query) || subject.includes(query) || section.includes(query) || teacher.includes(query) || code.includes(query)) {
                    col.style.display = '';
                    visibleCount++;
                } else {
                    col.style.display = 'none';
                }
            });

            if (clientEmpty) {
                if (visibleCount === 0 && query !== '') {
                    clientEmpty.classList.remove('d-none');
                } else {
                    clientEmpty.classList.add('d-none');
                }
            }
        }

        searchInput.addEventListener('input', filterClasses);
        searchInput.addEventListener('keyup', filterClasses);

        if (clearBtn) {
            clearBtn.addEventListener('click', function() {
                searchInput.value = '';
                filterClasses();
                if (window.location.search && window.location.search.indexOf('search=') !== -1) {
                    window.location.href = window.location.pathname;
                }
            });
        }
    }
    window.initClassSearch = initClassSearch;
})();
