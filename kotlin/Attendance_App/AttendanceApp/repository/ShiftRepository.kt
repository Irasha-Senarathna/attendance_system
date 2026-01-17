import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase

class ShiftRepository(context: Context) {

    private val dbHelper = DbProvider(context)

    // Insert shift
    fun insert(shift: Shift): Long {
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("name", shift.name)
            put("startTime", shift.startTime)
            put("endTime", shift.endTime)
        }
        return db.insert("shifts", null, values)
    }

    // Update shift
    fun update(shift: Shift): Int {
        if (shift.id == null) throw Exception("Shift id is null")
        val db = dbHelper.writableDatabase
        val values = ContentValues().apply {
            put("name", shift.name)
            put("startTime", shift.startTime)
            put("endTime", shift.endTime)
        }
        return db.update("shifts", values, "id = ?", arrayOf(shift.id.toString()))
    }

    // Delete shift
    fun delete(id: Int): Int {
        val db = dbHelper.writableDatabase
        return db.delete("shifts", "id = ?", arrayOf(id.toString()))
    }

    // Get all shifts
    fun getAll(): List<Shift> {
        val db = dbHelper.readableDatabase
        val cursor = db.query(
            "shifts",
            null,
            null,
            null,
            null,
            null,
            "id ASC"
        )
        val list = mutableListOf<Shift>()
        while (cursor.moveToNext()) {
            list.add(Shift.fromCursor(cursor))
        }
        cursor.close()
        return list
    }
}
