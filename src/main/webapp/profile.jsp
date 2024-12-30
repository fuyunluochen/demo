<%--suppress JSDeprecatedSymbols --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fmt" uri="http://java.sun.com/jsp/jstl/fmt" %>
<html>
<head>
    <title>个人信息</title>
    <link rel="stylesheet" type="text/css" href="static/css/common.css">
    <link rel="stylesheet" type="text/css" href="static/css/dashboard.css">
    <link rel="stylesheet" type="text/css" href="static/css/profile.css">
    <style>
        .dialog {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            display: none;
            justify-content: center;
            align-items: center;
            z-index: 1000;
        }

        .dialog-content {
            background: white;
            padding: 20px;
            border-radius: 8px;
            width: 90%;
            max-width: 500px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }

        .dialog-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }

        .close-button {
            background: none;
            border: none;
            cursor: pointer;
            padding: 5px;
        }

        .form-group {
            margin-bottom: 15px;
        }

        .form-group label {
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }

        .form-group input,
        .form-group textarea {
            width: 100%;
            padding: 8px;
            border: 1px solid #ddd;
            border-radius: 4px;
            box-sizing: border-box;
        }

        .form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
        }

        .submit-button,
        .cancel-button {
            padding: 8px 16px;
            border-radius: 4px;
            cursor: pointer;
            border: none;
        }

        .submit-button {
            background-color: #4CAF50;
            color: white;
        }

        .cancel-button {
            background-color: #f44336;
            color: white;
        }
    </style>
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
</head>
<body>
    <div class="dashboard">
        <div class="sidebar">
            <div class="profile-section">
                <div class="avatar">
                    <span class="material-icons">account_circle</span>
                </div>
                <div class="user-info">
                    <h3>${sessionScope.username}</h3>
                    <p class="user-role">普通用户</p>
                </div>
            </div>
            <nav class="menu">
                <a href="success.jsp" class="menu-item">
                    <span class="material-icons">dashboard</span>
                    <span>控制台</span>
                </a>
                <a href="profile" class="menu-item active">
                    <span class="material-icons">person</span>
                    <span>个人信息</span>
                </a>
                <a href="studentInfo" class="menu-item">
                    <span class="material-icons">school</span>
                    <span>学生信息</span>
                </a>
                <a href="dormitory" class="menu-item">
                    <span class="material-icons">apartment</span>
                    <span>宿舍管理</span>
                </a>
                <form action="${pageContext.request.contextPath}/logout" method="post" class="logout-form">
                    <button type="submit" class="menu-item logout">
                        <span class="material-icons">logout</span>
                        <span>退出登录</span>
                    </button>
                </form>
            </nav>
        </div>

        <div class="main-content">
            <div class="profile-card">
                <div class="profile-info-section">
                    <h2>基本信息</h2>
                    <div class="profile-field">
                        <label>用户名</label>
                        <span>${user.username}</span>
                    </div>
                    <div class="profile-field">
                        <label>邮箱</label>
                        <span>${user.email}</span>
                    </div>
                    <div class="profile-field">
                        <label>联系方式</label>
                        <span>${user.phone}</span>
                    </div>
                    <div class="profile-field">
                        <label>注册时间</label>
                        <span><fmt:formatDate value="${user.registerTime}" pattern="yyyy-MM-dd HH:mm:ss"/></span>
                    </div>
                </div>

                <div class="profile-info-section">
                    <h2>个人简介</h2>
                    <div class="profile-field">
                        <span>${user.bio}</span>
                    </div>
                </div>

                <div class="form-actions">
                    <button class="edit-button" onclick="showEditDialog()">
                        <span class="material-icons">edit</span>
                        修改资料
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- 修改资料对话框 -->
    <div class="dialog" id="editDialog" style="display: none;">
        <div class="dialog-content">
            <div class="dialog-header">
                <h2>修改个人资料</h2>
                <button class="close-button" onclick="hideEditDialog()">
                    <span class="material-icons">close</span>
                </button>
            </div>
            <form id="editForm" onsubmit="submitEdit(event)">
                <div class="form-group">
                    <label for="editEmail">邮箱</label>
                    <input type="email" id="editEmail" name="email" value="${user.email}" required>
                </div>
                <div class="form-group">
                    <label for="editPhone">联系方式</label>
                    <input type="tel" id="editPhone" name="phone" value="${user.phone}" 
                           pattern="1[3-9]\d{9}" title="请输入正确的手机号码">
                </div>
                <div class="form-group">
                    <label for="editBio">个人简介</label>
                    <textarea id="editBio" name="bio" rows="4">${user.bio}</textarea>
                </div>
                <div class="form-actions">
                    <button type="button" class="cancel-button" onclick="hideEditDialog()">取消</button>
                    <button type="submit" class="submit-button">保存</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        function showEditDialog() {
            document.getElementById('editDialog').style.display = 'flex';
        }

        function hideEditDialog() {
            document.getElementById('editDialog').style.display = 'none';
        }

        function submitEdit(event) {
            event.preventDefault();
            const formData = new FormData(event.target);
            const data = {};
            formData.forEach((value, key) => {
                data[key] = value;
            });

            fetch('${pageContext.request.contextPath}/profile/update', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: new URLSearchParams(data)
            })
            .then(response => response.json())
            .then(data => {
                if (data.success) {
                    alert('个人资料更新成功');
                    hideEditDialog();
                    window.location.reload();
                } else {
                    alert(data.message || '更新失败，请稍后重试');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('更新个人资料失败，请稍后重试');
            });
        }
    </script>
</body>
</html> 