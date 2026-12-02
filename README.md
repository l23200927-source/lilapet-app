# Nombre del proyecto
**LilaPet** - Ecosistema Móvil Integral para el Cuidado y Bienestar Animal
Realizado por Hernandez Montiel Maritza Nadyeli

## Descripción
**LilaPet** es una aplicación móvil multiplataforma desarrollada en Flutter que unifica en una sola interfaz los servicios digitales esenciales para dueños de perros y gatos, rescatistas independientes, albergues de animales y tutores de mascotas. El proyecto resuelve la fragmentación de herramientas digitales integrando geolocalización de clínicas veterinarias con navegación en Realidad Aumentada (AR), guías de primeros auxilios disponibles sin conexión a internet (Modo Offline), agendamiento de campañas de esterilización con emisión de pase digital QR, adopción comunitaria, donaciones a rescatistas, comercio electrónico de productos y gestión del carnet médico individual por mascota.

A nivel de interfaz (UI/UX), la aplicación implementa un tema visual unificado (`ThemeData`) en tonos lila y púrpura, fondos gráficos personalizados (`assets/images/fondo_splash.png` y `assets/images/fondo_home.png`), componentización mediante widgets reutilizables (`CustomButton`, `SectionCard`, `StatusViews`), datos simulados locales (`MockData`) y navegación fluida mediante `Navigator.push()`, `Navigator.pushReplacement()` y `BottomNavigationBar`.

## Pantallas implementadas

### 1. Splash Screen (`lib/screens/splash_screen.dart`)
* **Propósito:** Pantalla de bienvenida y carga inicial de la aplicación.
* **Qué contiene y qué hace:**
  * Muestra una imagen de fondo personalizada (`assets/images/fondo_splash.jpg`) combinada con una capa semitransparente púrpura mediante un widget `Stack`.
  * Presenta el logotipo de **LilaPet** con una animación de escala (`ScaleTransition` y `AnimationController`) junto al nombre de la aplicación y su lema.
  * Ejecuta un temporizador automático (`Timer`) de exactamente **10 segundos** que redirige al usuario hacia la pantalla de **Onboarding** sin permitir regresar al Splash.

### 2. Onboarding (`lib/screens/onboarding_screen.dart`)
* **Propósito:** Introducir al usuario nuevo a las funciones principales del ecosistema LilaPet antes del inicio de sesión.
* **Qué contiene y qué hace:**
  * Implementa un carrusel deslizable (`PageView`) de **2 pantallas** con indicadores visuales de progreso en la parte inferior.
  * **Pantalla 1:** Presenta los módulos de salud animal, mapa con Realidad Aumentada y donaciones a rescatistas. Incluye el botón **"Siguiente"** (que avanza a la segunda página) y el botón superior **"Omitir"** (que salta directamente al Login).
  * **Pantalla 2:** Presenta los módulos de adopciones responsables y compras rápidas en la tienda, mostrando únicamente el botón **"Empezar"** para continuar al inicio de sesión.

### 3. Inicio de Sesión / Login (`lib/screens/login_screen.dart`)
* **Propósito:** Autenticar al tutor o rescatista para acceder a las funciones personalizadas de la aplicación.
* **Qué contiene y qué hace:**
  * **Campo Correo Electrónico (`TextField`):** Valida el formato mediante una expresión regular (regex) en el evento `onBlur` (cuando el campo pierde el foco), mostrando un mensaje de error en rojo si el formato es inválido.
  * **Campo Contraseña (`TextField`):** Valida en tiempo real (`onChanged`) que la clave tenga una longitud mínima de **8 caracteres** e incluye un botón para mostrar u ocultar los caracteres.
  * **Botón "Iniciar Sesión":** Permanece **deshabilitado por defecto** y se habilita dinámicamente únicamente cuando el correo y la contraseña cumplen ambas validaciones, redirigiendo al **Home**.
  * **Enlaces auxiliares:** Incluye las opciones *"Recuperar contraseña"* (muestra notificación `SnackBar`) y *"Crear cuenta"* (navega mediante `Navigator.push` a la pantalla de **Registro**).

### 4. Registro de Usuario (`lib/screens/register_screen.dart`)
* **Propósito:** Permitir el alta de nuevos usuarios dentro de la plataforma.
* **Qué contiene y qué hace:**
  * Contiene 4 campos de texto (`TextField`): **Nombre completo**, **Email**, **Contraseña** (mínimo 8 caracteres) y **Confirmar Contraseña**, además de una casilla de verificación (`CheckboxListTile`) para **Aceptar Términos y Condiciones**.
  * Valida en tiempo real que no existan campos vacíos, que el correo sea válido, que ambas contraseñas coincidan exactamente y que los términos estén aceptados, mostrando mensajes de error debajo de cada campo que falle.
  * Habilita el botón **"Registrarse"** solo cuando todas las condiciones se cumplen y redirige a la pantalla principal (**Home**).

### 5. Home / Dashboard (`lib/screens/home_screen.dart`)
* **Propósito:** Centro principal de navegación y acceso rápido a todos los módulos de LilaPet.
* **Qué contiene y qué hace:**
  * Muestra un fondo visual personalizado (`assets/images/fondo_home.jpg`) con filtro de claridad para mantener la legibilidad de las tarjetas.
  * **Indicador de sesión:** Presenta una tarjeta superior con el avatar del usuario activo, saludo personalizado (*"¡Hola, Maritza Nadyeli Hernandez Montiel!"*) y resumen de mascotas registradas.
  * **Tarjetas de acceso rápido (`SectionCard`):** Lista interactiva que conecta con Mapa Vet + AR, Emergencias Offline, Esterilización y Pase QR, Adopción, Donaciones y Tienda[cite: 5].
  * **Barra de Navegación Inferior (`BottomNavigationBar`):** Permite cambiar instantáneamente entre *Mapa*, *Emergencias*, *Adopción*, *Tienda* y *Perfil*[cite: 5].
  * **Menú Lateral (`Drawer`):** Brinda acceso al inicio, agendamiento de esterilización, donaciones, simulador de error de servidor (500) y cierre de sesión[cite: 5].
  * **Simulador de Conectividad (AppBar):** Incluye un botón de Wi-Fi que permite simular la pérdida de red en tiempo real, bloqueando los módulos en línea pero manteniendo accesible el módulo de **Emergencias Offline**.

### 6. Mapa Vet + AR Live View (`lib/screens/map_ar_screen.dart`)
* **Propósito:** Localizar clínicas veterinarias cercanas y guiar al usuario hacia ellas en 2D o Realidad Aumentada.
* **Qué contiene y qué hace:**
  * Incluye un interruptor (`Switch`) para alternar entre el **Modo Mapa Geolocalizado (2D)** y el **Modo AR Live View (3D)**.
  * Al intentar activar la vista 3D, despliega un cuadro de diálogo (`AlertDialog`) solicitando permiso de cámara con el mensaje explícito sobre la proyección de flechas de dirección en la calle.
  * En vista 3D muestra una simulación de flecha direccional AR junto con el indicador de **difuminado automático de rostros y placas** para proteger la privacidad ciudadana.
  * En la parte inferior despliega una lista (`ListView`) de clínicas veterinarias cercanas con nombre, dirección, horario de atención y distancia estimada.

### 7. Emergencias en Modo Offline (`lib/screens/emergency_screen.dart`)
* **Propósito:** Proveer instrucciones críticas de primeros auxilios veterinarios sin depender de conexión a internet.
* **Qué contiene y qué hace:**
  * Muestra un banner superior que confirma que el **Modo Offline** está activo junto con la **fecha y hora de la última actualización** de la base local.
  * Presenta una lista de tarjetas desplegables (`ExpansionTile`) con protocolos paso a paso para situaciones de urgencia: **Atragantamiento en Perros y Gatos**, **Heridas y Hemorragias Leves** y **Golpe de Calor**.

### 8. Adopción y Comunidad (`lib/screens/adoption_screen.dart`)
* **Propósito:** Conectar a mascotas rescatadas con posibles adoptantes responsables.
* **Qué contiene y qué hace:**
  * Utiliza un controlador de pestañas (`TabBar` y `TabBarView`) dividido en **3 secciones**:
    1. **En Adopción:** Listado de tarjetas de perros y gatos disponibles con nombre, especie, edad, descripción de salud/temperamento y refugio responsable[cite: 3, 5].
    2. **Publicar:** Formulario con campos de texto para registrar una nueva mascota en adopción dentro de la comunidad.
    3. **Solicitud:** Formulario para que un interesado envíe sus datos de contacto y motivo de adopción al rescatista.

### 9. Apoyo y Donaciones a Rescatistas (`lib/screens/donations_screen.dart`)
* **Propósito:** Facilitar aportaciones económicas o en especie para casos urgentes de rescatistas y albergues.
* **Qué contiene y qué hace:**
  * Implementa un **flujo de 2 pantallas**:
    * **Pantalla 1 (Detalle de Donación):** Permite seleccionar el tipo de apoyo mediante chips (*Alimento*, *Cobijas* o *Medicamentos*) y elegir un monto igual o superior a **$50 MXN** mediante un control deslizante (`Slider`).
    * **Pantalla 2 (`DonationTicketScreen`):** Muestra la confirmación exitosa de la donación, un resumen tipo ticket con folio único, concepto y monto donado, además de un botón para volver al inicio.

### 10. Agendamiento de Esterilización y Pase QR (`lib/screens/sterilization_screen.dart`)
* **Propósito:** Gestionar citas en campañas de esterilización y emitir un pase digital de validación para la clínica.
* **Qué contiene y qué hace:**
  * Formulario interactivo con selector desplegable (`DropdownButtonFormField`) de clínicas o unidades móviles cercanas, chips de selección para cantidad de mascotas (**1, 2, 3 o +3 para rescatistas**), selector de horario disponible, campo de teléfono de contacto y casilla de confirmación de requisitos preoperatorios (ayuno de 8 horas).
  * Al confirmar, despliega un diálogo con el **Pase Digital QR** generado y los datos de la cita para presentar en recepción.

### 11. Tienda de Accesorios y Comida (`lib/screens/store_screen.dart`)
* **Propósito:** Permitir la compra en línea de alimentos y accesorios para mascotas.
* **Qué contiene y qué hace:**
  * Muestra el catálogo de productos (`ListView`) con nombre, categoría, precio en MXN y botón para añadir cada artículo al carrito.
  * Cuando existen artículos agregados, despliega un panel inferior dinámico con el contador de productos, el cálculo automático del total a pagar y el botón **"Confirmar Pago y Generar Ticket"**, el cual emite un **Comprobante Digital de Compra** con folio y vacía el carrito.

### 12. Perfil de Usuario y Mascotas (`lib/screens/profile_screen.dart`)
* **Propósito:** Administrar la información del tutor, el historial clínico de sus mascotas y los ajustes de la aplicación.
* **Qué contiene y qué hace:**
  * Muestra los datos del tutor activo junto con un contador de mascotas vinculadas[cite: 3, 5].
  * Despliega el **Carnet Individual** de cada mascota (*En total de mis 7 mascotas*) detallando su esquema de vacunas, última desparasitación, estado de esterilización y tratamientos activos.
  * Incluye interruptores (`SwitchListTile`) para activar o desactivar **Notificaciones Push** y la descarga de **Guías de Emergencia Offline**, además del botón rojo para **Cerrar Sesión**.

### 13. Pantallas de Estado Obligatorias (`lib/widgets/status_views.dart`)
* **Propósito:** Garantizar retroalimentación visual clara ante fallos de red, errores de servidor o búsquedas vacías.
* **Qué contiene y qué hace:**
  * **Sin Conexión (`offline`):** Informa la pérdida de red y ofrece un botón de acceso directo al módulo de **Emergencias Offline**.
  * **Error de Servidor 500 (`serverError`):** Pantalla informativa ante fallos del backend con botón **"Reintentar"**.
  * **Sin Resultados (`emptyResults`):** Vista informativa cuando no hay veterinarias o adopciones en la zona.
  * **Pantalla de Carga (`loading`):** Indicador circular (`CircularProgressIndicator`) con mensaje descriptivo durante peticiones.



  ## Estructura del Proyecto
```text
lilapet/
├── assets/
│   └── images/
│       ├── fondo_splash.jpg          # Imagen de fondo para pantalla de carga
│       ├── fondo_home.jpg            # Imagen de fondo para pantalla principal
│       ├── becker.jpeg               # Fotografía de mascota vinculada al perfil
│       ├── canela.jpg                # Fotografía de mascota en adopción
│       ├── copo.jpeg                 # Fotografía de mascota vinculada al perfil
│       ├── duke.jpeg                 # Fotografía de mascota vinculada al perfil
│       ├── max.jpeg                  # Fotografía de mascota vinculada al perfil
│       ├── mishi.jpg                 # Fotografía de mascota en adopción
│       ├── rata.jpeg                 # Fotografía de mascota vinculada al perfil
│       ├── rocky.jpg                 # Fotografía de mascota en adopción
│       ├── roseta.jpeg               # Fotografía de mascota vinculada al perfil
│       ├── salem.jpeg                # Fotografía de mascota vinculada al perfil
│       └── Tito.jpeg                 # Fotografía de mascota vinculada al perfil
├── lib/
│   ├── main.dart                     # Punto de entrada y configuración del ThemeData
│   ├── theme/
│   │   └── app_theme.dart            # Paleta lila/púrpura y ThemeData personalizado
│   ├── models/
│   │   └── mock_data.dart            # Datos simulados (Mock Data) del sistema
│   ├── widgets/
│   │   ├── custom_button.dart        # Botón reutilizable con soporte de estados e íconos
│   │   ├── section_card.dart         # Tarjeta reutilizable de acceso a módulos
│   │   └── status_views.dart         # Pantallas de estado obligatorias (Offline, 500, Vacío, Loading)
│   └── screens/
│       ├── splash_screen.dart
│       ├── onboarding_screen.dart
│       ├── login_screen.dart
│       ├── register_screen.dart
│       ├── home_screen.dart
│       ├── map_ar_screen.dart
│       ├── emergency_screen.dart
│       ├── adoption_screen.dart
│       ├── donations_screen.dart
│       ├── sterilization_screen.dart
│       ├── store_screen.dart
│       └── profile_screen.dart
└── pubspec.yaml                      # Configuración de dependencias y registro de assets



Instrucciones para Ejecutar
flutter pub get
flutter run