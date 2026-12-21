import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// C0 · Inicio de sesión. Nuevo: casilla «Recordar mi usuario en este puesto».
Rectangle {
    id: pantalla
    readonly property var app: ApplicationWindow.window
    property string error: ""
    color: Tema.fondo

    function entrar() {
        if (!app.iniciarSesion(campoUsuario.text, recordar.checked))
            error = "Usuario no reconocido. En el prototipo: amparo (Operario), rafael (Experto) o lucia (Investigador/Estudiante)."
        else {
            error = ""
            campoClave.text = ""
        }
    }

    // Al volver a esta pantalla se rellena el usuario recordado
    onVisibleChanged: if (visible) {
        campoUsuario.text = Datos.usuarioRecordado
        recordar.checked = Datos.usuarioRecordado !== ""
        if (campoUsuario.text !== "") campoClave.forceActiveFocus()
    }

    Tarjeta {
        anchors.centerIn: parent
        width: Math.round(500 * Tema.escala)
        height: columna.implicitHeight + 2 * Math.round(24 * Tema.escala)

        ColumnLayout {
            id: columna
            anchors.fill: parent
            anchors.margins: Math.round(24 * Tema.escala)
            spacing: 8

            Text {
                text: "Invernaderos · " + (pantalla.app ? pantalla.app.puesto : "")
                font.pixelSize: Tema.tTitulo
                font.bold: true
                color: Tema.texto
                Layout.alignment: Qt.AlignHCenter
                Layout.bottomMargin: 8
            }
            Text { text: "Usuario"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
            TextField {
                id: campoUsuario
                Layout.fillWidth: true
                implicitHeight: Tema.alturaBoton
                font.pixelSize: Tema.tMedio
                color: Tema.texto
                placeholderText: "amparo, rafael o lucia"
                placeholderTextColor: Tema.textoSuave
                onAccepted: campoClave.forceActiveFocus()
                background: Rectangle { radius: Tema.radio; color: Tema.superficie; border.color: campoUsuario.activeFocus ? Tema.foco : Tema.borde; border.width: campoUsuario.activeFocus ? 3 : 2 }
            }
            Text { text: "Contraseña"; font.pixelSize: Tema.tNormal; font.bold: true; color: Tema.texto }
            TextField {
                id: campoClave
                Layout.fillWidth: true
                implicitHeight: Tema.alturaBoton
                font.pixelSize: Tema.tMedio
                color: Tema.texto
                echoMode: TextInput.Password
                placeholderText: "cualquiera en el prototipo"
                placeholderTextColor: Tema.textoSuave
                onAccepted: pantalla.entrar()
                background: Rectangle { radius: Tema.radio; color: Tema.superficie; border.color: campoClave.activeFocus ? Tema.foco : Tema.borde; border.width: campoClave.activeFocus ? 3 : 2 }
            }
            CasillaVerificacion {
                id: recordar
                text: "Recordar mi usuario en este puesto"
                Layout.topMargin: 4
            }
            Text {
                text: "Solo se guarda el usuario, nunca la contraseña."
                font.pixelSize: Tema.tPeque
                color: Tema.textoSuave
                Layout.leftMargin: Math.round(40 * Tema.escala)
            }
            Text {
                visible: pantalla.error !== ""
                text: "▲ " + pantalla.error
                color: Tema.critica
                font.pixelSize: Tema.tNormal
                font.bold: true
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: 8
                spacing: 10
                Boton {
                    text: "Entrar"
                    principal: true
                    grande: true
                    Layout.fillWidth: true
                    onClicked: pantalla.entrar()
                }
                Boton {
                    text: "Crear cuenta"
                    grande: true
                    onClicked: pantalla.app.avisar("En la aplicación final, las cuentas nuevas empiezan con el rol Investigador/Estudiante y un Experto les asigna otro rol (RF-23). No forma parte de las tareas de esta prueba.")
                }
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottomMargin: Tema.margen
        text: "Prototipo sin lógica · teclas del facilitador: F2 helada · F3 resolver · F4 reiniciar · F5 panel/oficina · F6 alto contraste"
        font.pixelSize: Tema.tPeque
        color: Tema.textoSuave
    }
}
