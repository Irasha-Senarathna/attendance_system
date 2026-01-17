import android.content.ContentValues
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.content.Context
import java.text.SimpleDateFormat
import java.util.*

class AttendanceRepository(context: Context) {

    private val dbHelper = DbProvider(context)

    // Insert attendance
    fun insert(attendance: Attendance): Long {
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("employeeId", attendance.employeeId)
            put("date", formatDate(attendance.date))
        }
        return db.insert("attendance", null, values)
    }

    // Update attendance
    fun update(attendance: Attendance): Int {
        if (attendance.id == null) throw Exception("Attendance id is null")
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("employeeId", attendance.employeeId)
            put("date", formatDate(attendance.date))
        }
        return db.update("attendance", values, "id = ?", arrayOf(attendance.id.toString()))
    }

    // Delete attendance
    fun delete(id: Int): Int {
        val db = dbHelper.writableDatabase
        return db.delete("attendance", "id = ?", arrayOf(id.toString()))
    }

    // Get by employee and date
    fun getByEmployeeAndDate(employeeId: Int, date: Date): Attendance? {
        val db = dbHelper.readableDatabase
        val dateStr = formatDate(date)
        val cursor = db.query(
            "attendance",
            null,
            "employeeId = ? AND date = ?",
            arrayOf(employeeId.toString(), dateStr),
            null,
            null,
            null
        )
        return if (cursor.moveToFirst()) {
            val attendance = Attendance.fromCursor(cursor)
            cursor.close()
            attendance
        } else {
            cursor.close()
            null
        }
    }

    // Get all by employee
    fun getAllByEmployee(employeeId: Int): List<Attendance> {
        val db = dbHelper.readableDatabase
        val cursor = db.query(
            "attendance",
            null,
            "employeeId = ?",
            arrayOf(employeeId.toString()),
            null,
            null,
            "date DESC"
        )
        val list = mutableListOf<Attendance>()
        while (cursor.moveToNext()) {
            list.add(Attendance.fromCursor(cursor))
        }
        cursor.close()
        return list
    }

    // Get all between dates
    fun getAllBetween(from: Date, to: Date): List<Attendance> {
        val db = dbHelper.readableDatabase
        val fromStr = formatDate(from)
        val toStr = formatDate(to)
        val cursor = db.query(
            "attendance",
            null,
            "date BETWEEN ? AND ?",
            arrayOf(fromStr, toStr),
            null,
            null,
            "date DESC"
        )
        val list = mutableListOf<Attendance>()
        while (cursor.moveToNext()) {
            list.add(Attendance.fromCursor(cursor))
        }
        cursor.close()
        return list
    }

    // Get all
    fun getAll(): List<Attendance> {
        val db = dbHelper.readableDatabase
        val cursor = db.query("attendance", null, null, null, null, null, "date DESC")
        val list = mutableListOf<Attendance>()
        while (cursor.moveToNext()) {
            list.add(Attendance.fromCursor(cursor))
        }
        cursor.close()
        return list
    }

    // Helper to format Date
    private fun formatDate(date: Date): String {
        val sdf = SimpleDateFormat("yyyy-MM-dd", Locale.getDefault())
        return sdf.format(date)
    }
}
