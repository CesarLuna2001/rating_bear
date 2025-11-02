import 'package:flutter/material.dart'; // Importa la librería principal de widgets de Flutter.
import 'package:rive/rive.dart'; // Importa Rive para reproducir animaciones .riv.
import 'package:flutter_rating_bar/flutter_rating_bar.dart'; // Importa el paquete para la barra de rating (estrellas).

// Definición del widget Stateful que contiene toda la pantalla de rating con el oso animado.
class RatingBearScreen extends StatefulWidget {
  const RatingBearScreen({super.key}); // Constructor const y pasa la key al padre.

  @override
  State<RatingBearScreen> createState() => _RatingBearScreenState(); // Crea el estado asociado a este StatefulWidget.
}

// Clase privada que implementa el estado del widget RatingBearScreen.
class _RatingBearScreenState extends State<RatingBearScreen> {
  StateMachineController? controller; // Controlador del state machine de la animación Rive (puede ser null).
  SMITrigger? trigSuccess; // Trigger (input) para indicar éxito en la state machine (puede ser null).
  SMITrigger? trigFail; // Trigger (input) para indicar fallo en la state machine (puede ser null).
  Artboard? mainArtboard; // Referencia al artboard cargado desde el archivo .riv (puede ser null).
  double rating = 0.0; // Estado local que guarda la calificación actual (valor inicial 0).

  // Reinicia el controlador y lanza el trigger deseado.
  Future<void> _restartControllerAndTrigger(bool? isSuccess) async {
    if (mainArtboard == null) return; // Si no hay artboard cargado, salimos (no hay nada que reiniciar).

    // 1️⃣ Removemos el controlador actual
    mainArtboard!.removeController(controller!); // Quita el controller anterior del artboard (asumimos que controller no es null).

    // 2️⃣ Creamos uno nuevo desde el artboard y la máquina de estados llamada 'Login Machine'
    controller =
        StateMachineController.fromArtboard(mainArtboard!, 'Login Machine'); // Intenta crear un controller nuevo.

    if (controller != null) { // Si la creación fue exitosa:
      mainArtboard!.addController(controller!); // Añadimos el nuevo controller al artboard.
      trigSuccess = controller!.findSMI('trigSuccess'); // Obtenemos el input/trigger 'trigSuccess' desde la state machine.
      trigFail = controller!.findSMI('trigFail'); // Obtenemos el input/trigger 'trigFail' desde la state machine.
    }

    // 3️⃣ Esperamos un frame (~50ms) antes de disparar el trigger para que el nuevo controller esté listo.
    await Future.delayed(const Duration(milliseconds: 50));

    if (isSuccess == null) return; // Si isSuccess es null no queremos disparar ningún trigger 

    if (isSuccess) {
      trigSuccess?.fire(); // Si isSuccess es true, disparar el trigger de éxito (si existe).
    } else {
      trigFail?.fire(); // Si isSuccess es false, disparar el trigger de fallo (si existe).
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size; // Obtiene el tamaño actual de la pantalla (ancho y alto).

    return Scaffold( // Estructura básica de pantalla en Flutter (barra, fondo, etc.).
      body: SafeArea( // Asegura que el contenido no quede debajo de la barra de estado o notch.
        child: SingleChildScrollView( // Permite hacer scroll vertical si el contenido no cabe en pantalla.
          child: Center( // Centra el contenido horizontalmente.
            child: ConstrainedBox( // Aplica restricciones (maxWidth, minHeight) al hijo.
              constraints: BoxConstraints(
                maxWidth: 600, // Limita el ancho máximo a 600.
                minHeight: size.height // Fuerza una altura mínima igual a la altura de la pantalla.
              ),
              child: Padding( // Añade espacio interior alrededor del contenido.
                padding: const EdgeInsets.symmetric(horizontal: 20), // Padding horizontal de 20.
                child: Column( // Organiza los widgets verticalmente uno debajo del otro.
                  children: [
                    SizedBox( // Caja con tamaño fijo que contiene la animación Rive.
                      width: size.width, // Anchura igual a la anchura de la pantalla.
                      height: 250, // Alto fijo de 250.
                      child: RiveAnimation.asset( // Carga la animación desde un asset (.riv).
                        'assets/animated_login_character.riv', // Ruta del archivo .riv dentro de assets.
                        onInit: (artboard) { // Callback que se ejecuta cuando la animación ha sido inicializada.
                          mainArtboard = artboard; // Guardamos la referencia al artboard cargado.
                          controller = StateMachineController.fromArtboard(
                              artboard, 'Login Machine'); // Creamos el controller desde la máquina 'Login Machine'.
                          if (controller != null) { // Si el controller se creó correctamente:
                            artboard.addController(controller!); // Lo añadimos al artboard.
                            trigSuccess = controller!.findSMI('trigSuccess'); // Buscamos el trigger 'trigSuccess'.
                            trigFail = controller!.findSMI('trigFail'); // Buscamos el trigger 'trigFail'.
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 10), // Separador vertical fijo de 10.
                    const Text( // Título principal.
                      "Enjoying Sounter?",
                      style: TextStyle(
                        fontSize: 24, // Tamaño de fuente 24.
                        fontWeight: FontWeight.bold, // Negrita.
                      ),
                    ),
                    const SizedBox(height: 10), // Separador vertical de 10.
                    Text( // Texto descriptivo con salto de línea.
                      "With how many stars do \nyou rate your experience?\nTap a star to rate!",
                      style: TextStyle(
                        fontSize: 20, // Tamaño de fuente 20.
                        color: Colors.grey[600], // Color gris para el texto.
                      ),
                      textAlign: TextAlign.center, // Centra el texto horizontalmente.
                    ),
                    const SizedBox(height: 20), // Separador vertical de 20.

                    // ⭐ Rating bar interactiva
                    RatingBar.builder( // Widget del paquete flutter_rating_bar que construye una barra de estrellas.
                      initialRating: rating, // Valor inicial (estado).
                      minRating: 0.5, // Calificación mínima permitida.
                      direction: Axis.horizontal, // Dirección horizontal.
                      allowHalfRating: true, // Permite medias estrellas.
                      itemCount: 5, // Número de estrellas.
                      itemPadding: const EdgeInsets.symmetric(horizontal: 4.0), // Espaciado entre estrellas.
                      itemBuilder: (context, _) => const Icon( // Builder que devuelve el icono para cada item.
                        Icons.star, // Icono de estrella.
                        color: Colors.amber, // Color de la estrella (ámbar).
                      ),
                      onRatingUpdate: (newRating) async { // Callback cuando el usuario cambia la calificación.
                        setState(() { // Actualiza el estado del widget para redibujar.
                          rating = newRating; // Guardamos la nueva calificación.
                        });

                        if (controller != null) { // Si el controller Rive ya existe:
                          if (rating > 3) { // Si la calificación es mayor a 3
                            await _restartControllerAndTrigger(true); // Reiniciamos el controller y disparar trigger de éxito.
                          } else if (rating < 3) { // Si la calificación es menor a 3
                            await _restartControllerAndTrigger(false); // Reinicia y dispara trigger de fallo.
                          } else { // rating == 3
                            // Si la calificación es exactamente 3, no hacemos nada (envio null).
                            await _restartControllerAndTrigger(null); // Reinicia pero no dispara triggers.
                          }

                        }
                      },
                    ),

                    const SizedBox(height: 10), // Separador vertical de 10.
                    Text( // Muestra la calificación con un decimal.
                      "Your rating: ${rating.toStringAsFixed(1)}",
                      style: const TextStyle(fontSize: 18), // Estilo del texto.
                    ),
                    const SizedBox(height: 10), // Separador vertical de 10.

                    SizedBox( // Caja que define el ancho del botón principal.
                      width: size.width*0.8, // Ancho: 80% del ancho de la pantalla.
                      child: ElevatedButton(onPressed: (){}, // Botón elevado con callback vacío.
                        style: ElevatedButton.styleFrom( 
                        backgroundColor: Colors.blue, // Color de fondo del botón.
                        foregroundColor: Colors.white, // Color del texto del botón.
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // Padding interno.
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8), // Bordes redondeados del botón.
                        ),
                      ),
                        child: const Text("Rate now") // Texto del botón.
                      ),
                    ),
                    const SizedBox(height: 10), // Separador vertical de 10.

                    SizedBox( // Caja que define el ancho del botón secundario.
                      width: size.width*0.8, // Ancho: 80% del ancho de la pantalla.
                      child: ElevatedButton(onPressed: (){}, // Botón elevado (pero estilizado como transparente).
                        style: ElevatedButton.styleFrom( 
                        backgroundColor: Colors.transparent, // Fondo transparente.
                        shadowColor: Colors.transparent, // Sin sombra.
                        foregroundColor: Colors.blue, // Color del texto azul.
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10), // Padding interno.
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8), // Bordes redondeados.
                        ),
                      ),
                        child: const Text("No, thanks") // Texto del botón secundario.
                      ),
                    )
                  ],
                ),
              ),
            ),
          ) 
        ) 
      ) 
    ); 
  } 
} 


