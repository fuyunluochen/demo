// 更新当前日期显示
document.addEventListener('DOMContentLoaded', function() {
    const currentDateElement = document.getElementById('currentDate');
    if (currentDateElement) {
        const now = new Date();
        const options = { year: 'numeric', month: 'long', day: 'numeric', weekday: 'long' };
        currentDateElement.textContent = now.toLocaleDateString('zh-CN', options);
    }
});

// 页面导航函数
function loadDashboard() {
    window.location.href = 'success.jsp';
}

function loadProfile() {
    window.location.href = 'profile';
}

function loadStudentInfo() {
    window.location.href = 'studentInfo';
}

function loadDormitory() {
    window.location.href = 'dormitory';
}

function loadStatistics() {
    // 统计报表功能待实现
    alert('统计报表功能开发中...');
}

// 显示修改密码对话框
function showChangePasswordDialog() {
    const dialog = document.getElementById('passwordDialog');
    if (dialog) {
        dialog.style.display = 'flex';
    }
}

// 隐藏修改密码对话框
function hideChangePasswordDialog() {
    const dialog = document.getElementById('passwordDialog');
    if (dialog) {
        dialog.style.display = 'none';
    }
}

// 处理修改密码表单提交
document.addEventListener('DOMContentLoaded', function() {
    const form = document.getElementById('changePasswordForm');
    if (form) {
        form.addEventListener('submit', function(e) {
            e.preventDefault();
            
            const oldPassword = document.getElementById('oldPassword').value;
            const newPassword = document.getElementById('newPassword').value;
            const confirmPassword = document.getElementById('confirmPassword').value;
            
            if (newPassword !== confirmPassword) {
                alert('新密码和确认密码不匹配');
                return;
            }
            
            // 发送修改密码请求
            fetch('changePassword', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `oldPassword=${encodeURIComponent(oldPassword)}&newPassword=${encodeURIComponent(newPassword)}&confirmPassword=${encodeURIComponent(confirmPassword)}`
            })
            .then(response => response.json())
            .then(data => {
                alert(data.message);
                if (data.success) {
                    hideChangePasswordDialog();
                    // 如果密码修改成功，重定向到登录页面
                    window.location.href = 'login';
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('修改密码失败，请稍后重试');
            });
        });
    }
}); 