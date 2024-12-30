package com.example.servlet;

import com.example.util.DatabaseUtil;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

@WebServlet("/changePassword")
public class ChangePasswordServlet extends HttpServlet {
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        request.setCharacterEncoding("UTF-8");
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        // 获取当前登录用户
        String username = (String) request.getSession().getAttribute("username");
        if (username == null) {
            response.getWriter().write("{\"success\": false, \"message\": \"请先登录\"}");
            return;
        }
        
        // ���取表单数据
        String oldPassword = request.getParameter("oldPassword");
        String newPassword = request.getParameter("newPassword");
        String confirmPassword = request.getParameter("confirmPassword");
        
        // 验证数据
        if (oldPassword == null || newPassword == null || confirmPassword == null ||
            oldPassword.trim().isEmpty() || newPassword.trim().isEmpty() || confirmPassword.trim().isEmpty()) {
            response.getWriter().write("{\"success\": false, \"message\": \"所有字段都必须填写\"}");
            return;
        }
        
        if (!newPassword.equals(confirmPassword)) {
            response.getWriter().write("{\"success\": false, \"message\": \"新密码和确认密码不匹配\"}");
            return;
        }
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // 验证旧密码
            String checkSql = "SELECT password FROM demo.users WHERE username = ? AND password = ?";
            PreparedStatement checkStmt = conn.prepareStatement(checkSql);
            checkStmt.setString(1, username);
            checkStmt.setString(2, oldPassword);
            ResultSet rs = checkStmt.executeQuery();
            
            if (!rs.next()) {
                response.getWriter().write("{\"success\": false, \"message\": \"原密码错误\"}");
                return;
            }
            
            // 更新密码
            String updateSql = "UPDATE demo.users SET password = ? WHERE username = ?";
            PreparedStatement updateStmt = conn.prepareStatement(updateSql);
            updateStmt.setString(1, newPassword);
            updateStmt.setString(2, username);
            
            int rowsAffected = updateStmt.executeUpdate();
            
            if (rowsAffected > 0) {
                response.getWriter().write("{\"success\": true, \"message\": \"密码修改成功，请重新登录\"}");
                // 清除session，强制用户重新登录
                request.getSession().invalidate();
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"密码修改失败，请稍后重试\"}");
            }
        } catch (SQLException e) {
            //noinspection CallToPrintStackTrace
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"系统错误，请联系管理员\"}");
        }
    }
} 