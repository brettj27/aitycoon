enum RoomID {
    case dorm
    case nextRoomPlaceholder
}

enum RoomDisplayMode {
    case expanded
    case preview
}

enum RoomAccessState {
    case unlocked
    case locked
}

struct RoomSlotConfiguration {
    let roomID: RoomID
    let displayMode: RoomDisplayMode
    let accessState: RoomAccessState
}
