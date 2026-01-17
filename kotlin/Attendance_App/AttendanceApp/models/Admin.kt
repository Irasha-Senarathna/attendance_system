package models

data class Admin(
    var id: Int? = null,
    var username: String,
    var passwordHash: String,
    var name: String
) {
    companion object {
        // Equivalent of Dart's factory constructor: Admin.fromMap()
        fun fromMap(map: Map<String, Any?>): Admin {
            return Admin(
                id = (map["id"] as? Int),
                username = map["username"] as String,
                passwordHash = map["passwordHash"] as String,
                name = map["name"] as String
            )
        }
    }

    // Equivalent of Dart's toMap()
    fun toMap(): Map<String, Any?> {
        val map = mutableMapOf<String, Any?>(
            "username" to username,
            "passwordHash" to passwordHash,
            "name" to name
        )
        if (id != null) {
            map["id"] = id
        }
        return map
    }
}
