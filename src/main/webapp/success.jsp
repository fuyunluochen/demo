<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<html>
<head>
    <title>个人中心</title>
    <link rel="stylesheet" type="text/css" href="./static/css/common.css">
    <link rel="stylesheet" type="text/css" href="./static/css/dashboard.css">
    <link href="https://fonts.googleapis.com/icon?family=Material+Icons" rel="stylesheet">
    <link rel="stylesheet" href="./static/css/success.css">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <script>
        // 将用户名作为全局变量供JS文件使用
        const username = '${sessionScope.username}';
    </script>
<%--    <style>--%>
<%--        /* 对话框样式 */--%>
<%--        .dialog {--%>
<%--            position: fixed;--%>
<%--            top: 0;--%>
<%--            left: 0;--%>
<%--            right: 0;--%>
<%--            bottom: 0;--%>
<%--            background-color: rgba(0, 0, 0, 0.5);--%>
<%--            display: flex;--%>
<%--            justify-content: center;--%>
<%--            align-items: center;--%>
<%--            z-index: 1000;--%>
<%--        }--%>

<%--        .dialog-content {--%>
<%--            background: white;--%>
<%--            border-radius: 15px;--%>
<%--            padding: 25px;--%>
<%--            width: 90%;--%>
<%--            max-width: 500px;--%>
<%--            max-height: 90vh;--%>
<%--            overflow-y: auto;--%>
<%--        }--%>

<%--        .dialog-header {--%>
<%--            display: flex;--%>
<%--            justify-content: space-between;--%>
<%--            align-items: center;--%>
<%--            margin-bottom: 20px;--%>
<%--        }--%>

<%--        .dialog-header h2 {--%>
<%--            margin: 0;--%>
<%--            color: #2c3e50;--%>
<%--            font-size: 1.5rem;--%>
<%--        }--%>

<%--        .close-button {--%>
<%--            background: none;--%>
<%--            border: none;--%>
<%--            padding: 5px;--%>
<%--            cursor: pointer;--%>
<%--            color: #7f8c8d;--%>
<%--            transition: color 0.3s ease;--%>
<%--        }--%>

<%--        .close-button:hover {--%>
<%--            color: #34495e;--%>
<%--        }--%>

<%--        .form-group {--%>
<%--            margin-bottom: 20px;--%>
<%--        }--%>

<%--        .form-group label {--%>
<%--            display: block;--%>
<%--            margin-bottom: 8px;--%>
<%--            color: #5a6c7d;--%>
<%--            font-size: 0.95rem;--%>
<%--        }--%>

<%--        .form-group input {--%>
<%--            width: 100%;--%>
<%--            padding: 10px;--%>
<%--            border: 1px solid #e1e8ed;--%>
<%--            border-radius: 8px;--%>
<%--            font-size: 0.95rem;--%>
<%--            transition: all 0.3s ease;--%>
<%--        }--%>

<%--        .form-group input:focus {--%>
<%--            border-color: #3498db;--%>
<%--            box-shadow: 0 0 0 3px rgba(52, 152, 219, 0.1);--%>
<%--            outline: none;--%>
<%--        }--%>

<%--        .form-actions {--%>
<%--            display: flex;--%>
<%--            justify-content: flex-end;--%>
<%--            gap: 10px;--%>
<%--            margin-top: 25px;--%>
<%--        }--%>

<%--        .cancel-button {--%>
<%--            background: #e1e8ed;--%>
<%--            color: #7f8c8d;--%>
<%--            border: none;--%>
<%--            padding: 10px 20px;--%>
<%--            border-radius: 8px;--%>
<%--            cursor: pointer;--%>
<%--            font-size: 0.95rem;--%>
<%--            transition: all 0.3s ease;--%>
<%--        }--%>

<%--        .cancel-button:hover {--%>
<%--            background: #d1d8dd;--%>
<%--        }--%>

<%--        .submit-button {--%>
<%--            background: #3498db;--%>
<%--            color: white;--%>
<%--            border: none;--%>
<%--            padding: 10px 20px;--%>
<%--            border-radius: 8px;--%>
<%--            cursor: pointer;--%>
<%--            font-size: 0.95rem;--%>
<%--            transition: all 0.3s ease;--%>
<%--        }--%>

<%--        .submit-button:hover {--%>
<%--            background: #2980b9;--%>
<%--        }--%>
<%--    </style>--%>
</head>
<body>
    <div class="dashboard">
        <!-- 侧边栏 -->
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
                <a href="#" class="menu-item active" onclick="loadDashboard(); return false;">
                    <span class="material-icons">dashboard</span>
                    <span>控制台</span>
                </a>
                <a href="#" class="menu-item" onclick="loadProfile(); return false;">
                    <span class="material-icons">person</span>
                    <span>个人信息</span>
                </a>
                <a href="#" class="menu-item" onclick="loadStudentInfo(); return false;">
                    <span class="material-icons">school</span>
                    <span>学生信息</span>
                </a>
                <a href="#" class="menu-item" onclick="loadDormitory(); return false;">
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

        <!-- 主要内容区 -->
        <div class="main-content" id="mainContent">
            <div class="dashboard-content">
                <div class="welcome-section">
                    <h1>欢迎回来，${sessionScope.username}！</h1>
                    <p>今天是 <span id="currentDate"></span></p>
                </div>
                
                <div class="dashboard-cards">
                    <div class="dashboard-card">
                        <div class="card-icon">
                            <span class="material-icons">account_circle</span>
                        </div>
                        <div class="card-content">
                            <h3>个人信息</h3>
                            <p>查看和管理您的个人资料</p>
                        </div>
                        <button class="card-action" onclick="loadProfile()">
                            <span class="material-icons">arrow_forward</span>
                        </button>
                    </div>
                    
                    <div class="dashboard-card">
                        <div class="card-icon">
                            <span class="material-icons">school</span>
                        </div>
                        <div class="card-content">
                            <h3>学生信息</h3>
                            <p>查看学生和宿舍信息</p>
                        </div>
                        <button class="card-action" onclick="loadStudentInfo()">
                            <span class="material-icons">arrow_forward</span>
                        </button>
                    </div>
                    
                    <div class="dashboard-card">
                        <div class="card-icon">
                            <span class="material-icons">apartment</span>
                        </div>
                        <div class="card-content">
                            <h3>宿舍管理</h3>
                            <p>管理宿舍分配和调整</p>
                        </div>
                        <button class="card-action" onclick="loadDormitory()">
                            <span class="material-icons">arrow_forward</span>
                        </button>
                    </div>
                    
                    <div class="dashboard-card">
                        <div class="card-icon">
                            <span class="material-icons">assignment</span>
                        </div>
                        <div class="card-content">
                            <h3>统计报表</h3>
                            <p>查看宿舍入住统计</p>
                        </div>
                        <button class="card-action" onclick="loadStatistics()">
                            <span class="material-icons">arrow_forward</span>
                        </button>
                    </div>
                </div>
                
                <div class="quick-actions">
                    <h2>快捷操作</h2>
                    <div class="action-buttons">
                        <button class="action-button" onclick="loadProfile()">
                            <span class="material-icons">edit</span>
                            修改资料
                        </button>
                        <button class="action-button" onclick="loadStudentInfo()">
                            <span class="material-icons">school</span>
                            查看学生
                        </button>
                        <button class="action-button" onclick="loadDormitory()">
                            <span class="material-icons">apartment</span>
                            宿舍管理
                        </button>
                        <button class="action-button" onclick="showChangePasswordDialog()">
                            <span class="material-icons">lock</span>
                            修改密码
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>

    <!-- 修改密码对话框 -->
    <div class="dialog" id="passwordDialog" style="display: none;">
        <div class="dialog-content">
            <div class="dialog-header">
                <h2>修改密码</h2>
                <button class="close-button" onclick="hideChangePasswordDialog()">
                    <span class="material-icons">close</span>
                </button>
            </div>
            <form id="changePasswordForm" onsubmit="submitChangePassword(event)">
                <div class="form-group">
                    <label for="oldPassword">当前密码</label>
                    <input type="password" id="oldPassword" name="oldPassword" required>
                </div>
                <div class="form-group">
                    <label for="newPassword">新密码</label>
                    <input type="password" id="newPassword" name="newPassword" required>
                </div>
                <div class="form-group">
                    <label for="confirmPassword">确认新密码</label>
                    <input type="password" id="confirmPassword" name="confirmPassword" required>
                </div>
                <div class="form-actions">
                    <button type="button" class="cancel-button" onclick="hideChangePasswordDialog()">取消</button>
                    <button type="submit" class="submit-button">保存</button>
                </div>
            </form>
        </div>
    </div>

    <script src="static/js/dashboard.js"></script>
</body>
</html>