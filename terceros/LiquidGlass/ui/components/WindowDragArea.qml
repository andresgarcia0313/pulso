import QtQuick

// Empty title-bar space of a frameless window: dragging moves the window through the compositor
// (snapping and multiple screens behave natively) and a double click toggles maximize.
// It takes the press, so content scrolling beneath a toolbar never steals the drag.
MouseArea {
    id: area

    property point origin

    enabled: Window.window !== null && (Window.window.flags & Qt.FramelessWindowHint) !== 0
    onPressed: mouse => origin = Qt.point(mouse.x, mouse.y)
    onPositionChanged: mouse => {
        if (pressed && Math.hypot(mouse.x - origin.x, mouse.y - origin.y) >= Application.styleHints.startDragDistance)
            Window.window.startSystemMove()
    }
    onDoubleClicked: {
        const w = Window.window
        if (w.visibility === Window.Maximized)
            w.showNormal()
        else
            w.showMaximized()
    }
}
