/****************************************************************************
** Meta object code from reading C++ file 'sistema.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.11.2)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../src/sistema.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'sistema.h' doesn't include <QObject>."
#elif Q_MOC_OUTPUT_REVISION != 69
#error "This file was generated using the moc from 6.11.2. It"
#error "cannot be used with the include files from this version of Qt."
#error "(The moc has changed too much.)"
#endif

#ifndef Q_CONSTINIT
#define Q_CONSTINIT
#endif

QT_WARNING_PUSH
QT_WARNING_DISABLE_DEPRECATED
QT_WARNING_DISABLE_GCC("-Wuseless-cast")
namespace {
struct qt_meta_tag_ZN7SistemaE_t {};
} // unnamed namespace

template <> constexpr inline auto Sistema::qt_create_metaobjectdata<qt_meta_tag_ZN7SistemaE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "Sistema",
        "datosCambiados",
        "",
        "invernaderosCambiados",
        "equiposCambiados",
        "alarmasCambiadas",
        "programasCambiados",
        "limitesCambiados",
        "recordatorioCambiado",
        "historicoCambiado",
        "usuarioRecordadoCambiado",
        "iniciarSesion",
        "QVariantMap",
        "usuario",
        "clave",
        "cerrarSesion",
        "nombre",
        "ordenar",
        "idEquipo",
        "activar",
        "devolverAutomatico",
        "descartarRecordatorio",
        "reconocer",
        "idAlarma",
        "alarma",
        "guardarPrograma",
        "inv",
        "sector",
        "cambios",
        "limitesCultivo",
        "QVariantList",
        "cultivo",
        "guardarLimites",
        "valores",
        "registrar",
        "texto",
        "tipo",
        "serie",
        "magnitud",
        "minutos",
        "eventos",
        "exportarCsv",
        "provocarFallo",
        "quitarFallo",
        "quitarFallos",
        "reiniciarEscenario",
        "hora",
        "ahora",
        "exterior",
        "aguaDisponible",
        "invernaderos",
        "equipos",
        "alarmas",
        "programas",
        "limites",
        "recordatorio",
        "numCriticas",
        "numAltas",
        "numMedias",
        "historico",
        "usuarioRecordado",
        "ficheroHistorico"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'datosCambiados'
        QtMocHelpers::SignalData<void()>(1, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'invernaderosCambiados'
        QtMocHelpers::SignalData<void()>(3, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'equiposCambiados'
        QtMocHelpers::SignalData<void()>(4, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'alarmasCambiadas'
        QtMocHelpers::SignalData<void()>(5, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'programasCambiados'
        QtMocHelpers::SignalData<void()>(6, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'limitesCambiados'
        QtMocHelpers::SignalData<void()>(7, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'recordatorioCambiado'
        QtMocHelpers::SignalData<void()>(8, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'historicoCambiado'
        QtMocHelpers::SignalData<void()>(9, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'usuarioRecordadoCambiado'
        QtMocHelpers::SignalData<void()>(10, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'iniciarSesion'
        QtMocHelpers::MethodData<QVariantMap(const QString &, const QString &)>(11, 2, QMC::AccessPublic, 0x80000000 | 12, {{
            { QMetaType::QString, 13 }, { QMetaType::QString, 14 },
        }}),
        // Method 'cerrarSesion'
        QtMocHelpers::MethodData<void(const QString &)>(15, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 16 },
        }}),
        // Method 'ordenar'
        QtMocHelpers::MethodData<void(const QString &, bool, const QString &)>(17, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::Bool, 19 }, { QMetaType::QString, 13 },
        }}),
        // Method 'devolverAutomatico'
        QtMocHelpers::MethodData<void(const QString &, const QString &)>(20, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 18 }, { QMetaType::QString, 13 },
        }}),
        // Method 'descartarRecordatorio'
        QtMocHelpers::MethodData<void()>(21, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'reconocer'
        QtMocHelpers::MethodData<void(const QString &, const QString &)>(22, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 23 }, { QMetaType::QString, 13 },
        }}),
        // Method 'alarma'
        QtMocHelpers::MethodData<QVariantMap(const QString &) const>(24, 2, QMC::AccessPublic, 0x80000000 | 12, {{
            { QMetaType::QString, 23 },
        }}),
        // Method 'guardarPrograma'
        QtMocHelpers::MethodData<void(int, const QString &, const QVariantMap &, const QString &)>(25, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 26 }, { QMetaType::QString, 27 }, { 0x80000000 | 12, 28 }, { QMetaType::QString, 13 },
        }}),
        // Method 'limitesCultivo'
        QtMocHelpers::MethodData<QVariantList(const QString &) const>(29, 2, QMC::AccessPublic, 0x80000000 | 30, {{
            { QMetaType::QString, 31 },
        }}),
        // Method 'guardarLimites'
        QtMocHelpers::MethodData<void(int, const QVariantMap &, const QString &)>(32, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 26 }, { 0x80000000 | 12, 33 }, { QMetaType::QString, 13 },
        }}),
        // Method 'registrar'
        QtMocHelpers::MethodData<void(const QString &, const QString &, const QString &, int)>(34, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 35 }, { QMetaType::QString, 13 }, { QMetaType::QString, 36 }, { QMetaType::Int, 26 },
        }}),
        // Method 'registrar'
        QtMocHelpers::MethodData<void(const QString &, const QString &, const QString &)>(34, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 35 }, { QMetaType::QString, 13 }, { QMetaType::QString, 36 },
        }}),
        // Method 'registrar'
        QtMocHelpers::MethodData<void(const QString &, const QString &)>(34, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 35 }, { QMetaType::QString, 13 },
        }}),
        // Method 'serie'
        QtMocHelpers::MethodData<QVariantList(const QString &, int, int) const>(37, 2, QMC::AccessPublic, 0x80000000 | 30, {{
            { QMetaType::QString, 38 }, { QMetaType::Int, 26 }, { QMetaType::Int, 39 },
        }}),
        // Method 'eventos'
        QtMocHelpers::MethodData<QVariantList(int) const>(40, 2, QMC::AccessPublic, 0x80000000 | 30, {{
            { QMetaType::Int, 39 },
        }}),
        // Method 'exportarCsv'
        QtMocHelpers::MethodData<QString(const QString &, int) const>(41, 2, QMC::AccessPublic, QMetaType::QString, {{
            { QMetaType::QString, 38 }, { QMetaType::Int, 39 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &, int, const QString &)>(42, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 36 }, { QMetaType::Int, 26 }, { QMetaType::QString, 27 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &, int)>(42, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 36 }, { QMetaType::Int, 26 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &)>(42, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 36 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &, int, const QString &)>(43, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 36 }, { QMetaType::Int, 26 }, { QMetaType::QString, 27 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &, int)>(43, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 36 }, { QMetaType::Int, 26 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &)>(43, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 36 },
        }}),
        // Method 'quitarFallos'
        QtMocHelpers::MethodData<void()>(44, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'reiniciarEscenario'
        QtMocHelpers::MethodData<void()>(45, 2, QMC::AccessPublic, QMetaType::Void),
    };
    QtMocHelpers::UintData qt_properties {
        // property 'hora'
        QtMocHelpers::PropertyData<QString>(46, QMetaType::QString, QMC::DefaultPropertyFlags, 0),
        // property 'ahora'
        QtMocHelpers::PropertyData<QDateTime>(47, QMetaType::QDateTime, QMC::DefaultPropertyFlags, 0),
        // property 'exterior'
        QtMocHelpers::PropertyData<QVariantMap>(48, 0x80000000 | 12, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 0),
        // property 'aguaDisponible'
        QtMocHelpers::PropertyData<bool>(49, QMetaType::Bool, QMC::DefaultPropertyFlags, 0),
        // property 'invernaderos'
        QtMocHelpers::PropertyData<QVariantList>(50, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 1),
        // property 'equipos'
        QtMocHelpers::PropertyData<QVariantList>(51, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 2),
        // property 'alarmas'
        QtMocHelpers::PropertyData<QVariantList>(52, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 3),
        // property 'programas'
        QtMocHelpers::PropertyData<QVariantList>(53, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 4),
        // property 'limites'
        QtMocHelpers::PropertyData<QVariantList>(54, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 5),
        // property 'recordatorio'
        QtMocHelpers::PropertyData<QVariantMap>(55, 0x80000000 | 12, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 6),
        // property 'numCriticas'
        QtMocHelpers::PropertyData<int>(56, QMetaType::Int, QMC::DefaultPropertyFlags, 3),
        // property 'numAltas'
        QtMocHelpers::PropertyData<int>(57, QMetaType::Int, QMC::DefaultPropertyFlags, 3),
        // property 'numMedias'
        QtMocHelpers::PropertyData<int>(58, QMetaType::Int, QMC::DefaultPropertyFlags, 3),
        // property 'historico'
        QtMocHelpers::PropertyData<QVariantList>(59, 0x80000000 | 30, QMC::DefaultPropertyFlags | QMC::EnumOrFlag, 7),
        // property 'usuarioRecordado'
        QtMocHelpers::PropertyData<QString>(60, QMetaType::QString, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 8),
        // property 'ficheroHistorico'
        QtMocHelpers::PropertyData<QString>(61, QMetaType::QString, QMC::DefaultPropertyFlags | QMC::Constant),
    };
    QtMocHelpers::UintData qt_enums {
    };
    return QtMocHelpers::metaObjectData<Sistema, qt_meta_tag_ZN7SistemaE_t>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums);
}
Q_CONSTINIT const QMetaObject Sistema::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN7SistemaE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN7SistemaE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN7SistemaE_t>.metaTypes,
    nullptr
} };

void Sistema::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<Sistema *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->datosCambiados(); break;
        case 1: _t->invernaderosCambiados(); break;
        case 2: _t->equiposCambiados(); break;
        case 3: _t->alarmasCambiadas(); break;
        case 4: _t->programasCambiados(); break;
        case 5: _t->limitesCambiados(); break;
        case 6: _t->recordatorioCambiado(); break;
        case 7: _t->historicoCambiado(); break;
        case 8: _t->usuarioRecordadoCambiado(); break;
        case 9: { QVariantMap _r = _t->iniciarSesion((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])));
            if (_a[0]) *reinterpret_cast<QVariantMap*>(_a[0]) = std::move(_r); }  break;
        case 10: _t->cerrarSesion((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 11: _t->ordenar((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 12: _t->devolverAutomatico((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 13: _t->descartarRecordatorio(); break;
        case 14: _t->reconocer((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 15: { QVariantMap _r = _t->alarma((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QVariantMap*>(_a[0]) = std::move(_r); }  break;
        case 16: _t->guardarPrograma((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QVariantMap>>(_a[3])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[4]))); break;
        case 17: { QVariantList _r = _t->limitesCultivo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QVariantList*>(_a[0]) = std::move(_r); }  break;
        case 18: _t->guardarLimites((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QVariantMap>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 19: _t->registrar((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[4]))); break;
        case 20: _t->registrar((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 21: _t->registrar((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2]))); break;
        case 22: { QVariantList _r = _t->serie((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[3])));
            if (_a[0]) *reinterpret_cast<QVariantList*>(_a[0]) = std::move(_r); }  break;
        case 23: { QVariantList _r = _t->eventos((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QVariantList*>(_a[0]) = std::move(_r); }  break;
        case 24: { QString _r = _t->exportarCsv((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])));
            if (_a[0]) *reinterpret_cast<QString*>(_a[0]) = std::move(_r); }  break;
        case 25: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 26: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2]))); break;
        case 27: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 28: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 29: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2]))); break;
        case 30: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 31: _t->quitarFallos(); break;
        case 32: _t->reiniciarEscenario(); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::datosCambiados, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::invernaderosCambiados, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::equiposCambiados, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::alarmasCambiadas, 3))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::programasCambiados, 4))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::limitesCambiados, 5))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::recordatorioCambiado, 6))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::historicoCambiado, 7))
            return;
        if (QtMocHelpers::indexOfMethod<void (Sistema::*)()>(_a, &Sistema::usuarioRecordadoCambiado, 8))
            return;
    }
    if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast<QString*>(_v) = _t->hora(); break;
        case 1: *reinterpret_cast<QDateTime*>(_v) = _t->ahora(); break;
        case 2: *reinterpret_cast<QVariantMap*>(_v) = _t->exterior(); break;
        case 3: *reinterpret_cast<bool*>(_v) = _t->aguaDisponible(); break;
        case 4: *reinterpret_cast<QVariantList*>(_v) = _t->invernaderos(); break;
        case 5: *reinterpret_cast<QVariantList*>(_v) = _t->equipos(); break;
        case 6: *reinterpret_cast<QVariantList*>(_v) = _t->alarmas(); break;
        case 7: *reinterpret_cast<QVariantList*>(_v) = _t->programas(); break;
        case 8: *reinterpret_cast<QVariantList*>(_v) = _t->limites(); break;
        case 9: *reinterpret_cast<QVariantMap*>(_v) = _t->recordatorio(); break;
        case 10: *reinterpret_cast<int*>(_v) = _t->numCriticas(); break;
        case 11: *reinterpret_cast<int*>(_v) = _t->numAltas(); break;
        case 12: *reinterpret_cast<int*>(_v) = _t->numMedias(); break;
        case 13: *reinterpret_cast<QVariantList*>(_v) = _t->historico(); break;
        case 14: *reinterpret_cast<QString*>(_v) = _t->usuarioRecordado(); break;
        case 15: *reinterpret_cast<QString*>(_v) = _t->ficheroHistorico(); break;
        default: break;
        }
    }
    if (_c == QMetaObject::WriteProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 14: _t->setUsuarioRecordado(*reinterpret_cast<QString*>(_v)); break;
        default: break;
        }
    }
}

const QMetaObject *Sistema::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *Sistema::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN7SistemaE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int Sistema::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 33)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 33;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 33)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 33;
    }
    if (_c == QMetaObject::ReadProperty || _c == QMetaObject::WriteProperty
            || _c == QMetaObject::ResetProperty || _c == QMetaObject::BindableProperty
            || _c == QMetaObject::RegisterPropertyMetaType) {
        qt_static_metacall(this, _c, _id, _a);
        _id -= 16;
    }
    return _id;
}

// SIGNAL 0
void Sistema::datosCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void Sistema::invernaderosCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void Sistema::equiposCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 2, nullptr);
}

// SIGNAL 3
void Sistema::alarmasCambiadas()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}

// SIGNAL 4
void Sistema::programasCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 4, nullptr);
}

// SIGNAL 5
void Sistema::limitesCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 5, nullptr);
}

// SIGNAL 6
void Sistema::recordatorioCambiado()
{
    QMetaObject::activate(this, &staticMetaObject, 6, nullptr);
}

// SIGNAL 7
void Sistema::historicoCambiado()
{
    QMetaObject::activate(this, &staticMetaObject, 7, nullptr);
}

// SIGNAL 8
void Sistema::usuarioRecordadoCambiado()
{
    QMetaObject::activate(this, &staticMetaObject, 8, nullptr);
}
QT_WARNING_POP
