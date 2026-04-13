# Gestor de Gastos - GastosPro

Aplicación móvil desarrollada con Flutter que permite registrar, gestionar y controlar gastos personales de forma sencilla.

## Descripción

GastosPro es una aplicación de control financiero que permite a los usuarios registrar sus gastos, administrarlos y visualizar su información de forma organizada.

La aplicación utiliza almacenamiento local mediante Hive, lo que permite guardar los datos incluso sin conexión a internet.

## Tecnologías utilizadas

- Flutter
- Dart
- Hive (Base de datos local)
- Material Design

## Funcionalidades principales

- Registro de usuarios
- Inicio de sesión
- Registro de gastos
- Almacenamiento local de datos
- Interfaz moderna con tema oscuro
- Usuario administrador por defecto

##  Usuario administrador inicial

Al iniciar la aplicación por primera vez se crea automáticamente un usuario administrador:

Usuario: admin  
Contraseña: admin

## Funcionamiento principal

El archivo `main.dart` se encarga de:

- Inicializar Flutter
- Inicializar la base de datos Hive
- Registrar los modelos de datos (Gasto y Usuario)
- Abrir las cajas de almacenamiento
- Crear un usuario administrador si no existe
- Iniciar la aplicación mostrando la pantalla de login

## Instalación

Clonar el repositorio:

git clone https://github.com/tuusuario/gestor_gastos.git

Entrar al proyecto:

cd gestor_gastos

Instalar dependencias:

flutter pub get

Ejecutar la aplicación:

flutter run

## 📁 Estructura del proyecto

lib/
│
├── Modelo/
│   ├── gasto.dart
│   └── usuario.dart
│
├── Pantallas/
│   └── login_pantalla.dart
│
├── tema/
│   └── app_theme.dart
│
└── main.dart
