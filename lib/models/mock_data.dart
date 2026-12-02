/// Clase encargada de centralizar los datos simulados (Mock Data) de LilaPet.
/// Permite alimentar listas, tarjetas y formularios de la interfaz sin requerir
/// una conexión activa a base de datos o servidor externo.
class MockData {
  // Datos del usuario activo simulado en la sesión
  static const String userName = "Maritza Nadyeli Hernandez Montiel";
  static const String userEmail = "maritza.tutor@lilapet.mx";

  // Listado de clínicas veterinarias cercanas para el módulo de Mapa 2D y Realidad Aumentada
  static const  veterinarias = [
    {
      "nombre": "Clínica Veterinaria San Francisco",
      "distancia": "450 m",
      "direccion": "Blvd. Felipe Ángeles 102, Pachuca",
      "estado": "Abierto 24 hrs",
    },
    {
      "nombre": "Hospital Veterinario PetCare",
      "distancia": "1.2 km",
      "direccion": "Col. Venta Prieta, Pachuca",
      "estado": "Abierto hasta 21:00",
    },
    {
      "nombre": "Centro Médico Animal Hidalgo",
      "distancia": "2.4 km",
      "direccion": "Av. Revolución 410, Pachuca",
      "estado": "Abierto hasta 20:00",
    },
    
  ];

  // Protocolos de primeros auxilios veterinarios disponibles sin conexión (Modo Offline)
  static const String ultimaActualizacionOffline = "21/09/2026 - 09:30 AM";
  static const  guiasEmergencia = [
    {
      "titulo": "Atragantamiento en Perros y Gatos",
      "nivel": "CRÍTICA",
      "pasos": [
        "1. Mantén la calma y sujeta con firmeza a tu mascota.",
        "2. Abre cuidadosamente su hocico para revisar si el objeto es visible.",
        "3. Si no puedes retirarlo con los dedos, aplica la maniobra de Heimlich adaptada al tamaño.",
        "4. Acude de inmediato a la veterinaria más cercana usando el Mapa Vet.",
      ],
    },
    {
      "titulo": "Heridas y Hemorragias Leves",
      "nivel": "ALTA",
      "pasos": [
        "1. Aplica presión directa con una gasa limpia durante 5 minutos.",
        "2. Limpia con solución salina o agua limpia (no usar alcohol directo).",
        "3. Coloca un vendaje firme sin cortar la circulación.",
      ],
    },
    {
      "titulo": "Golpe de Calor",
      "nivel": "CRÍTICA",
      "pasos": [
        "1. Traslada a la mascota a un lugar fresco y con sombra.",
        "2. Humedece almohadillas, abdomen y cuello con agua fresca (no helada).",
        "3. Ofrece pequeñas cantidades de agua y traslada a urgencias.",
      ],
    },
  ];

  // Catálogo de mascotas rescatadas disponibles en la sección de Adopción y Comunidad
  static const  mascotasAdopcion = [
    {
      "nombre": "Canela",
      "especie": "Perro • Mestizo",
      "edad": "8 meses",
      "descripcion": "Juguetona, vacunada y lista para hogar responsable.",
      "refugio": "Albergue Patitas Felices",
      "imagen": "assets/images/canela.jpg",
    },
    {
      "nombre": "Mishi",
      "especie": "Gato • Criollo",
      "edad": "1 año",
      "descripcion": "Tranquilo, esterilizado y convive con otros gatos.",
      "refugio": "Rescatista Independiente",
      "imagen": "assets/images/mishi.jpg",
    },
    {
      "nombre": "Rocky",
      "especie": "Perro • Labrador Mix",
      "edad": "2 años",
      "descripcion": "Muy noble, ideal para familias activas.",
      "refugio": "Refugio Esperanza Animal",
      "imagen": "assets/images/rocky.jpg",
    },
  ];

  // Sedes, fechas y requisitos para el agendamiento de campañas de esterilización
  static const  campanasEsterilizacion = [
    {
      "clinica": "Unidad Móvil Venta Prieta",
      "fecha": "26 de Septiembre, 2026",
      "requisitos": "Ayuno de 8 hrs (agua y alimento), cobija limpia y transportadora.",
    },
    {
      "clinica": "Centro de Control Canino Pachuca",
      "fecha": "03 de Octubre, 2026",
      "requisitos": "Mascota limpia, sin pulgas/garrapatas, mayor a 4 meses.",
    },
  ];

  // Catálogo de alimentos y accesorios disponibles en la Tienda en línea
  static const  productosTienda = [
    {
      "nombre": "Croquetas Premium Adulto 4kg",
      "categoria": "Comida",
      "precio": 480.0,
    },
    {
      "nombre": "Arena Aglomerante para Gato 6kg",
      "categoria": "Accesorios",
      "precio": 220.0,
    },
    {
      "nombre": "Pechera Reflejante Ajustable",
      "categoria": "Accesorios",
      "precio": 195.0,
    },
    {
      "nombre": "Alimento Húmedo Cachorro (Pack 6)",
      "categoria": "Comida",
      "precio": 260.0,
    },
  ];

  // Registros médicos individuales de las mascotas vinculadas al perfil del tutor
  static const  misMascotas = [
    {
      "nombre": "Rata",
      "tipo": "Gata • 2 años",
      "vacunas": "Triple Felina y Rabia al día",
      "desparasitacion": "15/08/2026",
      "esterilizacion": "Realizada",
      "tratamiento": "Ninguno activo",
      "imagen": "assets/images/rata.jpeg",
    },
    {
      "nombre": "Duke",
      "tipo": "Perro • 12 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Aun no",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/duke.jpeg",
    },
    {
      "nombre": "Roseta",
      "tipo": "Gata • 3 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Realizada",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/roseta.jpeg",
    },
    {
      "nombre": "Salem",
      "tipo": "Gata • 4 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Realizada",
      "tratamiento": "Ninguno activo",
      "imagen": "assets/images/salem.jpeg",
    },
    {
      "nombre": "Copo",
      "tipo": "Gato • 3 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Aun no",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/copo.jpeg",
    },
    {
      "nombre": "Max",
      "tipo": "Gato • 8 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Realizada",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/max.jpeg",
    },
    {
      "nombre": "Tito",
      "tipo": "Gato • 4 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Realizada",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/Tito.jpeg",
    },
    {
      "nombre": "Becker",
      "tipo": "Gato • 5 años",
      "vacunas": "Séxtuple y Rabia al día",
      "desparasitacion": "01/09/2026",
      "esterilizacion": "Aun no",
      "tratamiento": "Suplemento articular",
      "imagen": "assets/images/becker.jpeg",
    },
  ];
}