package com.example.servlet;

import com.example.model.Building;
import com.example.model.Room;
import com.example.util.DatabaseUtil;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.annotation.WebServlet;
import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/dormitory")
public class DormitoryServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        try (Connection conn = DatabaseUtil.getConnection()) {
            List<Building> buildings = new ArrayList<>();
            
            String buildingSql = "SELECT * FROM demo.dormitory_buildings ORDER BY building_number";
            PreparedStatement buildingStmt = conn.prepareStatement(buildingSql);
            ResultSet buildingRs = buildingStmt.executeQuery();

            while (buildingRs.next()) {
                Building building = new Building();
                building.setId(buildingRs.getInt("id"));
                building.setBuildingNumber(buildingRs.getInt("building_number"));
                building.setBuildingName(buildingRs.getString("building_name"));
                building.setTotalFloors(buildingRs.getInt("total_floors"));
                building.setGender(buildingRs.getString("gender"));
                
                String roomSql = "SELECT * FROM demo.dormitory_rooms WHERE building_id = ? ORDER BY floor, room_number LIMIT 3";
                PreparedStatement roomStmt = conn.prepareStatement(roomSql);
                roomStmt.setInt(1, building.getId());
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

                String countSql = "SELECT COUNT(*) as total FROM demo.dormitory_rooms WHERE building_id = ?";
                PreparedStatement countStmt = conn.prepareStatement(countSql);
                countStmt.setInt(1, building.getId());
                ResultSet countRs = countStmt.executeQuery();
                if (countRs.next()) {
                    building.setTotalRooms(countRs.getInt("total"));
                }

                buildings.add(building);
            }

            request.setAttribute("buildings", buildings);
            request.getRequestDispatcher("/WEB-INF/jsp/dormitory.jsp").forward(request, response);

        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String action = request.getParameter("action");
        if (action == null) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "缺少action参数");
            return;
        }

        try (Connection conn = DatabaseUtil.getConnection()) {
            switch (action) {
                case "addBuilding":
                    addBuilding(request, response, conn);
                    break;
                case "deleteBuilding":
                    deleteBuilding(request, response, conn);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "无效的action参数");
            }
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "数据库错误");
        }
    }

    private void addBuilding(HttpServletRequest request, HttpServletResponse response, Connection conn)
            throws SQLException, IOException {
        int buildingNumber = Integer.parseInt(request.getParameter("buildingNumber"));
        String buildingName = request.getParameter("buildingName");
        int totalFloors = Integer.parseInt(request.getParameter("totalFloors"));
        String gender = request.getParameter("gender");
        String description = request.getParameter("description");

        conn.setAutoCommit(false);
        try {
            String sql = "INSERT INTO demo.dormitory_buildings (building_number, building_name, total_floors, gender, description) VALUES (?, ?, ?, ?, ?)";
            PreparedStatement buildingStmt = conn.prepareStatement(sql, PreparedStatement.RETURN_GENERATED_KEYS);
            buildingStmt.setInt(1, buildingNumber);
            buildingStmt.setString(2, buildingName);
            buildingStmt.setInt(3, totalFloors);
            buildingStmt.setString(4, gender);
            buildingStmt.setString(5, description);
            buildingStmt.executeUpdate();

            ResultSet rs = buildingStmt.getGeneratedKeys();
            if (rs.next()) {
                int buildingId = rs.getInt(1);
                
                for (int floor = 1; floor <= totalFloors; floor++) {
                    for (int roomNumber = 1; roomNumber <= 10; roomNumber++) {
                        String roomSql = "INSERT INTO demo.dormitory_rooms (building_id, floor, room_number, capacity, current_occupancy, status) VALUES (?, ?, ?, ?, ?, ?)";
                        PreparedStatement roomStmt = conn.prepareStatement(roomSql);
                        roomStmt.setInt(1, buildingId);
                        roomStmt.setInt(2, floor);
                        roomStmt.setInt(3, roomNumber);
                        roomStmt.setInt(4, 6);
                        roomStmt.setInt(5, 0);
                        roomStmt.setString(6, "空闲");
                        roomStmt.executeUpdate();
                    }
                }
            }
            
            conn.commit();
            response.setStatus(HttpServletResponse.SC_OK);
        } catch (SQLException e) {
            conn.rollback();
            throw e;
        } finally {
            conn.setAutoCommit(true);
        }
    }

    private void deleteBuilding(HttpServletRequest request, HttpServletResponse response, Connection conn)
            throws SQLException, IOException {
        int id = Integer.parseInt(request.getParameter("id"));

        String checkSql = "SELECT COUNT(*) as count FROM demo.students s " +
                         "JOIN demo.dormitory_beds b ON s.bed_id = b.id " +
                         "JOIN demo.dormitory_rooms r ON b.room_id = r.id " +
                         "WHERE r.building_id = ?";
        PreparedStatement checkStmt = conn.prepareStatement(checkSql);
        checkStmt.setInt(1, id);
        ResultSet rs = checkStmt.executeQuery();
        
        if (rs.next() && rs.getInt("count") > 0) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"error\": \"该宿舍楼还有学生居住，无法删除\"}");
            return;
        }

        conn.setAutoCommit(false);
        try {
            String deleteBedsSql = "DELETE b FROM demo.dormitory_beds b " +
                                 "JOIN demo.dormitory_rooms r ON b.room_id = r.id " +
                                 "WHERE r.building_id = ?";
            PreparedStatement deleteBedStmt = conn.prepareStatement(deleteBedsSql);
            deleteBedStmt.setInt(1, id);
            deleteBedStmt.executeUpdate();

            String deleteRoomsSql = "DELETE FROM demo.dormitory_rooms WHERE building_id = ?";
            PreparedStatement deleteRoomStmt = conn.prepareStatement(deleteRoomsSql);
            deleteRoomStmt.setInt(1, id);
            deleteRoomStmt.executeUpdate();

            String deleteBuildingSql = "DELETE FROM demo.dormitory_buildings WHERE id = ?";
            PreparedStatement deleteBuildingStmt = conn.prepareStatement(deleteBuildingSql);
            deleteBuildingStmt.setInt(1, id);
            deleteBuildingStmt.executeUpdate();

            conn.commit();
            response.setStatus(HttpServletResponse.SC_OK);
            response.setContentType("application/json");
            response.setCharacterEncoding("UTF-8");
            response.getWriter().write("{\"success\": true}");
        } catch (SQLException e) {
            conn.rollback();
            throw e;
        } finally {
            conn.setAutoCommit(true);
        }
    }
} 