/****************************************************************************
** Meta object code from reading C++ file 'simulador.h'
**
** Created by: The Qt Meta Object Compiler version 69 (Qt 6.11.2)
**
** WARNING! All changes made in this file will be lost!
*****************************************************************************/

#include "../../src/simulador.h"
#include <QtCore/qmetatype.h>

#include <QtCore/qtmochelpers.h>

#include <memory>


#include <QtCore/qxptype_traits.h>
#if !defined(Q_MOC_OUTPUT_REVISION)
#error "The header file 'simulador.h' doesn't include <QObject>."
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
struct qt_meta_tag_ZN9SimuladorE_t {};
} // unnamed namespace

template <> constexpr inline auto Simulador::qt_create_metaobjectdata<qt_meta_tag_ZN9SimuladorE_t>()
{
    namespace QMC = QtMocConstants;
    QtMocHelpers::StringRefStorage qt_stringData {
        "Simulador",
        "minutoSimulado",
        "",
        "actualizado",
        "fallosCambiados",
        "velocidadCambiada",
        "temperaturaInterior",
        "inv",
        "humedadInterior",
        "sectores",
        "humedadSuelo",
        "sector",
        "calefaccion",
        "ventanas",
        "mallas",
        "bomba",
        "bombaAveriada",
        "valvula",
        "setCalefaccion",
        "encendida",
        "setVentanas",
        "apertura",
        "setMallas",
        "extendidas",
        "setBomba",
        "enMarcha",
        "setValvula",
        "abierta",
        "provocarFallo",
        "tipo",
        "quitarFallo",
        "quitarFallos",
        "falloActivo",
        "reiniciar",
        "inicio",
        "hora",
        "velocidad",
        "pausado",
        "temperaturaExterior",
        "humedadExterior",
        "radiacion",
        "aguaDisponible",
        "fallos"
    };

    QtMocHelpers::UintData qt_methods {
        // Signal 'minutoSimulado'
        QtMocHelpers::SignalData<void()>(1, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'actualizado'
        QtMocHelpers::SignalData<void()>(3, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'fallosCambiados'
        QtMocHelpers::SignalData<void()>(4, 2, QMC::AccessPublic, QMetaType::Void),
        // Signal 'velocidadCambiada'
        QtMocHelpers::SignalData<void()>(5, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'temperaturaInterior'
        QtMocHelpers::MethodData<double(int) const>(6, 2, QMC::AccessPublic, QMetaType::Double, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'humedadInterior'
        QtMocHelpers::MethodData<double(int) const>(8, 2, QMC::AccessPublic, QMetaType::Double, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'sectores'
        QtMocHelpers::MethodData<QStringList(int) const>(9, 2, QMC::AccessPublic, QMetaType::QStringList, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'humedadSuelo'
        QtMocHelpers::MethodData<double(int, const QString &) const>(10, 2, QMC::AccessPublic, QMetaType::Double, {{
            { QMetaType::Int, 7 }, { QMetaType::QString, 11 },
        }}),
        // Method 'calefaccion'
        QtMocHelpers::MethodData<bool(int) const>(12, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'ventanas'
        QtMocHelpers::MethodData<int(int) const>(13, 2, QMC::AccessPublic, QMetaType::Int, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'mallas'
        QtMocHelpers::MethodData<bool(int) const>(14, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'bomba'
        QtMocHelpers::MethodData<bool(int) const>(15, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'bombaAveriada'
        QtMocHelpers::MethodData<bool(int) const>(16, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::Int, 7 },
        }}),
        // Method 'valvula'
        QtMocHelpers::MethodData<bool(int, const QString &) const>(17, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::Int, 7 }, { QMetaType::QString, 11 },
        }}),
        // Method 'setCalefaccion'
        QtMocHelpers::MethodData<void(int, bool)>(18, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 7 }, { QMetaType::Bool, 19 },
        }}),
        // Method 'setVentanas'
        QtMocHelpers::MethodData<void(int, int)>(20, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 7 }, { QMetaType::Int, 21 },
        }}),
        // Method 'setMallas'
        QtMocHelpers::MethodData<void(int, bool)>(22, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 7 }, { QMetaType::Bool, 23 },
        }}),
        // Method 'setBomba'
        QtMocHelpers::MethodData<void(int, bool)>(24, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 7 }, { QMetaType::Bool, 25 },
        }}),
        // Method 'setValvula'
        QtMocHelpers::MethodData<void(int, const QString &, bool)>(26, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::Int, 7 }, { QMetaType::QString, 11 }, { QMetaType::Bool, 27 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &, int, const QString &)>(28, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 }, { QMetaType::QString, 11 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &, int)>(28, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 },
        }}),
        // Method 'provocarFallo'
        QtMocHelpers::MethodData<void(const QString &)>(28, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 29 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &, int, const QString &)>(30, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 }, { QMetaType::QString, 11 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &, int)>(30, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 },
        }}),
        // Method 'quitarFallo'
        QtMocHelpers::MethodData<void(const QString &)>(30, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Void, {{
            { QMetaType::QString, 29 },
        }}),
        // Method 'quitarFallos'
        QtMocHelpers::MethodData<void()>(31, 2, QMC::AccessPublic, QMetaType::Void),
        // Method 'falloActivo'
        QtMocHelpers::MethodData<bool(const QString &, int, const QString &) const>(32, 2, QMC::AccessPublic, QMetaType::Bool, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 }, { QMetaType::QString, 11 },
        }}),
        // Method 'falloActivo'
        QtMocHelpers::MethodData<bool(const QString &, int) const>(32, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Bool, {{
            { QMetaType::QString, 29 }, { QMetaType::Int, 7 },
        }}),
        // Method 'falloActivo'
        QtMocHelpers::MethodData<bool(const QString &) const>(32, 2, QMC::AccessPublic | QMC::MethodCloned, QMetaType::Bool, {{
            { QMetaType::QString, 29 },
        }}),
        // Method 'reiniciar'
        QtMocHelpers::MethodData<void(const QDateTime &)>(33, 2, QMC::AccessPublic, QMetaType::Void, {{
            { QMetaType::QDateTime, 34 },
        }}),
    };
    QtMocHelpers::UintData qt_properties {
        // property 'hora'
        QtMocHelpers::PropertyData<QDateTime>(35, QMetaType::QDateTime, QMC::DefaultPropertyFlags, 1),
        // property 'velocidad'
        QtMocHelpers::PropertyData<int>(36, QMetaType::Int, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 3),
        // property 'pausado'
        QtMocHelpers::PropertyData<bool>(37, QMetaType::Bool, QMC::DefaultPropertyFlags | QMC::Writable | QMC::StdCppSet, 3),
        // property 'temperaturaExterior'
        QtMocHelpers::PropertyData<double>(38, QMetaType::Double, QMC::DefaultPropertyFlags, 1),
        // property 'humedadExterior'
        QtMocHelpers::PropertyData<double>(39, QMetaType::Double, QMC::DefaultPropertyFlags, 1),
        // property 'radiacion'
        QtMocHelpers::PropertyData<double>(40, QMetaType::Double, QMC::DefaultPropertyFlags, 1),
        // property 'aguaDisponible'
        QtMocHelpers::PropertyData<bool>(41, QMetaType::Bool, QMC::DefaultPropertyFlags, 1),
        // property 'fallos'
        QtMocHelpers::PropertyData<QStringList>(42, QMetaType::QStringList, QMC::DefaultPropertyFlags, 2),
    };
    QtMocHelpers::UintData qt_enums {
    };
    return QtMocHelpers::metaObjectData<Simulador, qt_meta_tag_ZN9SimuladorE_t>(QMC::MetaObjectFlag{}, qt_stringData,
            qt_methods, qt_properties, qt_enums);
}
Q_CONSTINIT const QMetaObject Simulador::staticMetaObject = { {
    QMetaObject::SuperData::link<QObject::staticMetaObject>(),
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN9SimuladorE_t>.stringdata,
    qt_staticMetaObjectStaticContent<qt_meta_tag_ZN9SimuladorE_t>.data,
    qt_static_metacall,
    nullptr,
    qt_staticMetaObjectRelocatingContent<qt_meta_tag_ZN9SimuladorE_t>.metaTypes,
    nullptr
} };

void Simulador::qt_static_metacall(QObject *_o, QMetaObject::Call _c, int _id, void **_a)
{
    auto *_t = static_cast<Simulador *>(_o);
    if (_c == QMetaObject::InvokeMetaMethod) {
        switch (_id) {
        case 0: _t->minutoSimulado(); break;
        case 1: _t->actualizado(); break;
        case 2: _t->fallosCambiados(); break;
        case 3: _t->velocidadCambiada(); break;
        case 4: { double _r = _t->temperaturaInterior((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<double*>(_a[0]) = std::move(_r); }  break;
        case 5: { double _r = _t->humedadInterior((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<double*>(_a[0]) = std::move(_r); }  break;
        case 6: { QStringList _r = _t->sectores((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<QStringList*>(_a[0]) = std::move(_r); }  break;
        case 7: { double _r = _t->humedadSuelo((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])));
            if (_a[0]) *reinterpret_cast<double*>(_a[0]) = std::move(_r); }  break;
        case 8: { bool _r = _t->calefaccion((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 9: { int _r = _t->ventanas((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<int*>(_a[0]) = std::move(_r); }  break;
        case 10: { bool _r = _t->mallas((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 11: { bool _r = _t->bomba((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 12: { bool _r = _t->bombaAveriada((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 13: { bool _r = _t->valvula((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 14: _t->setCalefaccion((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[2]))); break;
        case 15: _t->setVentanas((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2]))); break;
        case 16: _t->setMallas((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[2]))); break;
        case 17: _t->setBomba((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[2]))); break;
        case 18: _t->setValvula((*reinterpret_cast<std::add_pointer_t<int>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<bool>>(_a[3]))); break;
        case 19: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 20: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2]))); break;
        case 21: _t->provocarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 22: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3]))); break;
        case 23: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2]))); break;
        case 24: _t->quitarFallo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1]))); break;
        case 25: _t->quitarFallos(); break;
        case 26: { bool _r = _t->falloActivo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])),(*reinterpret_cast<std::add_pointer_t<QString>>(_a[3])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 27: { bool _r = _t->falloActivo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])),(*reinterpret_cast<std::add_pointer_t<int>>(_a[2])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 28: { bool _r = _t->falloActivo((*reinterpret_cast<std::add_pointer_t<QString>>(_a[1])));
            if (_a[0]) *reinterpret_cast<bool*>(_a[0]) = std::move(_r); }  break;
        case 29: _t->reiniciar((*reinterpret_cast<std::add_pointer_t<QDateTime>>(_a[1]))); break;
        default: ;
        }
    }
    if (_c == QMetaObject::IndexOfMethod) {
        if (QtMocHelpers::indexOfMethod<void (Simulador::*)()>(_a, &Simulador::minutoSimulado, 0))
            return;
        if (QtMocHelpers::indexOfMethod<void (Simulador::*)()>(_a, &Simulador::actualizado, 1))
            return;
        if (QtMocHelpers::indexOfMethod<void (Simulador::*)()>(_a, &Simulador::fallosCambiados, 2))
            return;
        if (QtMocHelpers::indexOfMethod<void (Simulador::*)()>(_a, &Simulador::velocidadCambiada, 3))
            return;
    }
    if (_c == QMetaObject::ReadProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 0: *reinterpret_cast<QDateTime*>(_v) = _t->hora(); break;
        case 1: *reinterpret_cast<int*>(_v) = _t->velocidad(); break;
        case 2: *reinterpret_cast<bool*>(_v) = _t->pausado(); break;
        case 3: *reinterpret_cast<double*>(_v) = _t->temperaturaExterior(); break;
        case 4: *reinterpret_cast<double*>(_v) = _t->humedadExterior(); break;
        case 5: *reinterpret_cast<double*>(_v) = _t->radiacion(); break;
        case 6: *reinterpret_cast<bool*>(_v) = _t->aguaDisponible(); break;
        case 7: *reinterpret_cast<QStringList*>(_v) = _t->fallos(); break;
        default: break;
        }
    }
    if (_c == QMetaObject::WriteProperty) {
        void *_v = _a[0];
        switch (_id) {
        case 1: _t->setVelocidad(*reinterpret_cast<int*>(_v)); break;
        case 2: _t->setPausado(*reinterpret_cast<bool*>(_v)); break;
        default: break;
        }
    }
}

const QMetaObject *Simulador::metaObject() const
{
    return QObject::d_ptr->metaObject ? QObject::d_ptr->dynamicMetaObject() : &staticMetaObject;
}

void *Simulador::qt_metacast(const char *_clname)
{
    if (!_clname) return nullptr;
    if (!strcmp(_clname, qt_staticMetaObjectStaticContent<qt_meta_tag_ZN9SimuladorE_t>.strings))
        return static_cast<void*>(this);
    return QObject::qt_metacast(_clname);
}

int Simulador::qt_metacall(QMetaObject::Call _c, int _id, void **_a)
{
    _id = QObject::qt_metacall(_c, _id, _a);
    if (_id < 0)
        return _id;
    if (_c == QMetaObject::InvokeMetaMethod) {
        if (_id < 30)
            qt_static_metacall(this, _c, _id, _a);
        _id -= 30;
    }
    if (_c == QMetaObject::RegisterMethodArgumentMetaType) {
        if (_id < 30)
            *reinterpret_cast<QMetaType *>(_a[0]) = QMetaType();
        _id -= 30;
    }
    if (_c == QMetaObject::ReadProperty || _c == QMetaObject::WriteProperty
            || _c == QMetaObject::ResetProperty || _c == QMetaObject::BindableProperty
            || _c == QMetaObject::RegisterPropertyMetaType) {
        qt_static_metacall(this, _c, _id, _a);
        _id -= 8;
    }
    return _id;
}

// SIGNAL 0
void Simulador::minutoSimulado()
{
    QMetaObject::activate(this, &staticMetaObject, 0, nullptr);
}

// SIGNAL 1
void Simulador::actualizado()
{
    QMetaObject::activate(this, &staticMetaObject, 1, nullptr);
}

// SIGNAL 2
void Simulador::fallosCambiados()
{
    QMetaObject::activate(this, &staticMetaObject, 2, nullptr);
}

// SIGNAL 3
void Simulador::velocidadCambiada()
{
    QMetaObject::activate(this, &staticMetaObject, 3, nullptr);
}
QT_WARNING_POP
