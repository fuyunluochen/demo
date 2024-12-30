package com.example.servlet;

import com.example.model.Building;
import com.example.model.Room;
import com.example.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/dormitory/building")
public class BuildingServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String idStr = request.getParameter("id");
        if (idStr == null || idStr.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少宿舍楼ID");
            return;
        }

        int id;
        try {
            id = Integer.parseInt(idStr);
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "无效的宿舍楼ID");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            // 获取宿舍楼信息
            String buildingSql = "SELECT * FROM demo.dormitory_buildings WHERE id = ?";
            PreparedStatement buildingStmt = conn.prepareStatement(buildingSql);
            buildingStmt.setInt(1, id);
            ResultSet buildingRs = buildingStmt.executeQuery();

            if (!buildingRs.next()) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "未找到指定的宿舍楼");
                return;
            }

            Building building = new Building();
            building.setId(buildingRs.getInt("id"));
            building.setBuildingNumber(buildingRs.getInt("building_number"));
            building.setBuildingName(buildingRs.getString("building_name"));
            building.setTotalFloors(buildingRs.getInt("total_floors"));
            building.setGender(buildingRs.getString("gender"));
            building.setDescription(buildingRs.getString("description"));

            // 获取所有房间信息
            String roomSql = "SELECT * FROM demo.dormitory_rooms WHERE building_id = ? ORDER BY floor, room_number";
            PreparedStatement roomStmt = conn.prepareStatement(roomSql);
            roomStmt.setInt(1, id);
            ResultSet roomRs = roomStmt.executeQuery();

            List<Room> rooms = new ArrayList<>();
            while (roomRs.next()) {
                Room room = new Room();
                room.setId(roomRs.getInt("id"));
                room.setFloor(roomRs.getInt("floor"));
                room.setRoomNumber(roomRs.getInt("room_number"));
                room.setCapacity(roomRs.getInt("capacity"));
                room.setCurrentOccupancy(roomRs.getInt("current_occupancy"));
                room.setStatus(roomRs.getString("status"));
                rooms.add(room);
            }
            building.setRooms(rooms);
            HttpSession session=request.getSession();
            session.setAttribute("building",building);
            request.setAttribute("building", building);
            request.getRequestDispatcher("/WEB-INF/jsp/building.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }
} 