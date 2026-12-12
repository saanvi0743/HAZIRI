
package com.haziri;

import java.sql.*;

public class DB {

    private static final String URL =
        "jdbc:mysql://localhost:3306/haziri?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=UTC";

    private static final String USER =
        System.getenv().getOrDefault("HAZIRI_DB_USER", "root");

    private static final String PASSWORD =
        System.getenv().getOrDefault("HAZIRI_DB_PASSWORD", "");

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(URL, USER, PASSWORD);
    }
}
