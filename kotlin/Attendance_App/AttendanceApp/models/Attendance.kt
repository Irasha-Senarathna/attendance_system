package models

import java.time.LocalDateTime
import java.time.format.DateTimeFormatter

data class Attendance(
    var id: Int? = null,
    var employeeId: Int,
    var date: LocalDateTime,       // Date of attendance
    var checkIn: LocalDateTime? = null,
    var checkOut: LocalDateTime? = null,
    var shiftId: Int? = null,
    var note: String? = null
) {
    companion object {
        private val formatter = DateTimeFormatter.ISO_DATE_TIME

        // Equivalent of Dart's factory Attendance.fromMap()
        fun fromMap(map: Map<String, Any?>): Attendance {
            return Attendance(
                id = map["id"] as? Int,
                employeeId = map["employeeId"] as Int,
                date = LocalDateTime.parse(map["date"] as String, formatter),
                checkIn = (map["checkIn"] as? String)?.let { LocalDateTime.parse(it, formatter) },
                checkOut = (map["checkOut"] as? String)?.let { LocalDateTime.parse(it, formatter) },
                shiftId = map["shiftId"] as? Int,
                note = map["note"] as? String
            )
        }
    }

    // Equivalent of Dart's toMap()
    fun toMap(): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>(
            "employeeId" to employeeId,
            "date" to date.format(formatter),
            "checkIn" to checkIn?.format(formatter),
            "checkOut" to checkOut?.format(formatter),
            "shiftId" to shiftId,
            "note" to note
        )
        if (id != null) map["id"] = id
        return map
    }
}
