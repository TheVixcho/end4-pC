import QtQuick
import qs.modules.common
import qs.modules.common.widgets
import qs.modules.ii.background.widgets

// Chuleta de atajos básicos para el fondo del escritorio.
AbstractBackgroundWidget {
    id: root

    configEntryName: "shortcuts"

    implicitWidth: card.implicitWidth
    implicitHeight: card.implicitHeight

    readonly property var sections: [
        { title: "Ventanas", rows: [
            ["Super + Q", "Cerrar"],
            ["Super + H", "Minimizar"],
            ["Super + Shift + H", "Recuperar minimizada"],
            ["Super + F", "Pantalla completa"],
            ["Super + D", "Maximizar"],
            ["Super + Alt + Espacio", "Flotante / mosaico"],
            ["Super + clic izq. / der.", "Mover / redimensionar"],
        ] },
        { title: "Abrir", rows: [
            ["Super + Espacio", "Buscar aplicaciones"],
            ["Super + Enter", "Terminal"],
            ["Super + E", "Archivos"],
            ["Super + 1…4", "Cambiar de escritorio"],
        ] },
        { title: "Capturas", rows: [
            ["Super + Shift + S", "Recortar una zona"],
            ["Impr Pant", "Pantalla al portapapeles"],
            ["Super + V", "Historial del portapapeles"],
        ] },
        { title: "Acentos (Alt derecho = AltGr)", rows: [
            ["AltGr + a e i o u", "á é í ó ú"],
            ["AltGr + n", "ñ"],
            ["AltGr + y", "ü"],
            ["AltGr + /", "¿"],
            ["AltGr + 1", "¡"],
            ["… + Shift", "Mayúsculas"],
        ] },
    ]

    Rectangle {
        id: card
        implicitWidth: column.implicitWidth + 36
        implicitHeight: column.implicitHeight + 32
        radius: Appearance.rounding.large
        color: Appearance.colors.colLayer0
        border.width: 1
        border.color: Appearance.colors.colLayer0Border

        Column {
            id: column
            anchors.centerIn: parent
            spacing: 4

            Repeater {
                model: root.sections
                delegate: Column {
                    id: section
                    required property var modelData
                    required property int index
                    spacing: 4
                    topPadding: index > 0 ? 10 : 0

                    StyledText {
                        text: section.modelData.title
                        font.pixelSize: Appearance.font.pixelSize.large
                        font.weight: Font.DemiBold
                        color: Appearance.colors.colPrimary
                    }
                    Repeater {
                        model: section.modelData.rows
                        delegate: Row {
                            id: line
                            required property var modelData
                            spacing: 12
                            StyledText {
                                width: 235
                                text: line.modelData[0]
                                font.family: Appearance.font.family.monospace
                                font.pixelSize: Appearance.font.pixelSize.small
                                color: Appearance.colors.colOnLayer0
                            }
                            StyledText {
                                width: 200
                                text: line.modelData[1]
                                font.pixelSize: Appearance.font.pixelSize.small
                                color: Appearance.colors.colSubtext
                            }
                        }
                    }
                }
            }
        }
    }
}
