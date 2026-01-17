package models

data class Shift(
    var id: Int? = null,
    var name: String,          // e.g., Morning, Evening, Night
    var startTime: String,     // HH:mm
    var endTime: String,       // HH:mm
    var description: String = ""
) {
    companion object {
        // Equivalent of Dart's factory Shift.fromMap()
        fun fromMap(map: Map<String, Any?>): Shift {
            return Shift(
                id = map["id"] as? Int,
                name = map["name"] as String,
                startTime = map["startTime"] as String,
                endTime = map["endTime"] as String,
                description = map["description"] as? String ?: ""
            )
        }
    }

    // Equivalent of Dart's toMap()
    fun toMap(): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>(
            "name" to name,
            "startTime" to startTime,
            "endTime" to endTime,
            "description" to description
        )
        if (id != null) map["id"] = id
        return map
    }
}
