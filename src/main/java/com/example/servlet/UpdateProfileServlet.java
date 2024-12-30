package com.example.servlet;

import com.example.util.DatabaseUtil;
import com.google.gson.JsonObject;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.SQLException;

@WebServlet("/profile/update")
public class UpdateProfileServlet extends HttpServlet {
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
        
        // 获取表单数据
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String bio = request.getParameter("bio");
        
        try (Connection conn = DatabaseUtil.getConnection()) {
            // 更新用户信息
            String sql = "UPDATE demo.users SET email = ?, phone = ?, bio = ? WHERE username = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setString(1, email);
            stmt.setString(2, phone);
            stmt.setString(3, bio);
            stmt.setString(4, username);
            
            int rowsAffected = stmt.executeUpdate();
            
            if (rowsAffected > 0) {
                response.getWriter().write("{\"success\": true, \"message\": \"个人资料更新成功\"}");
            } else {
                response.getWriter().write("{\"success\": false, \"message\": \"更新失败，请稍后重试\"}");
            }
            
        } catch (SQLException e) {
            e.printStackTrace();
            response.getWriter().write("{\"success\": false, \"message\": \"数据库错误，请稍后重试\"}");
        }
    }
} 