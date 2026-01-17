package db

import java.sql.Connection
import java.sql.DriverManager
import java.sql.SQLException
import java.sql.Statement
import java.io.File

class DbProvider private constructor() {

    companion object {
        private const val DB_NAME = "employee_attendance.db"
        private var connection: Connection? = null

        // Singleton instance
        val instance: DbProvider by lazy { DbProvider() }
    }

    // Initialize database
    fun getDatabase(): Connection {
        if (connection == null) {
            connection = initDB()
        }
        return connection!!
    }

    private fun initDB(): Connection {
        try {
            val dbPath = System.getProperty("user.dir") + File.separator + DB_NAME
            val url = "jdbc:sqlite:$dbPath"
            val conn = DriverManager.getConnection(url)
            onCreate(conn)
            return conn
        } catch (e: SQLException) {
            e.printStackTrace()
            throw RuntimeException("Error initializing database: ${e.message}")
        }
    }

    private fun onCreate(db: Connection) {
        val stmt: Statement = db.createStatement()

        // Employees table
        stmt.execute(
            """
            CREATE TABLE IF NOT EXISTS employees (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                email TEXT,
                phone TEXT,
                position TEXT,
                employeeCode TEXT UNIQUE
            );
            """
        )

        // Shifts table
        stmt.execute(
            """
            CREATE TABLE IF NOT EXISTS shifts (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                startTime TEXT NOT NULL,
                endTime TEXT NOT NULL,
                description TEXT
            );
            """
        )

        // Attendance table
        stmt.execute(
            """
            CREATE TABLE IF NOT EXISTS attendance (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                employeeId INTEGER NOT NULL,
                date TEXT NOT NULL,
                checkIn TEXT,
                checkOut TEXT,
                shiftId INTEGER,
                note TEXT,
                FOREIGN KEY(employeeId) REFERENCES employees(id),
                FOREIGN KEY(shiftId) REFERENCES shifts(id)
            );
            """
        )

        // Admins table
        stmt.execute(
            """
            CREATE TABLE IF NOT EXISTS admins (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT UNIQUE NOT NULL,
                passwordHash TEXT NOT NULL,
                name TEXT
            );
            """
        )

        stmt.close()
    }

    fun close() {
        try {
            connection?.close()
        } catch (e: SQLException) {
            e.printStackTrace()
        }
    }
}
