extends Control

# --- Variables de Estado del Juego ---
var energia = 100.0
var hora_actual = 0
var tiempo_por_hora = 90.0
var timer_hora = 0.0
var j_terminado = false

# --- Estado de la Oficina ---
var puerta_izq_cerrada = false
var puerta_der_cerrada = false
var ventana_cerrada = false
var luz_ventana_activa = false
var camaras_abiertas = false

# --- Configuración de Cámaras ---
# Confirmado por tu imagen: es Camaras.tscn con C MAYÚSCULA
var escena_camaras = preload("res://escenas/Camaras.tscn")
var instancia_camaras = null
var puede_usar_tablet = true 

# 0 = Izquierda, 1 = Frente, 2 = Derecha
var vista_actual = 1 

# --- Configuración del Mouse ---
@onready var ancho_pantalla = get_viewport_rect().size.x
var margen_movimiento = 100 
var puede_cambiar_vista = true
var tiempo_espera_giro = 0.4 
var timer_giro = 0.0

func _ready():
	# 1. Configuración del sensor ZonaCamaras
	if has_node("ZonaCamaras"):
		var alto_v = get_viewport_rect().size.y
		var ancho_v = get_viewport_rect().size.x
		
		# Forzamos tamaño y posición para que no se pierda
		$ZonaCamaras.custom_minimum_size = Vector2(ancho_v, 60)
		$ZonaCamaras.position = Vector2(0, alto_v - 60)
		
		# Color rojo sólido para pruebas (cambiar a Alfa 0 después)
		$ZonaCamaras.color = Color(1, 0, 0, 1) 
		$ZonaCamaras.z_index = 100
		$ZonaCamaras.visible = true
		
		# Conectamos la señal por código (limpia cualquier conexión manual rota)
		if $ZonaCamaras.mouse_entered.is_connected(_on_zona_camaras_mouse_entered):
			$ZonaCamaras.mouse_entered.disconnect(_on_zona_camaras_mouse_entered)
		$ZonaCamaras.mouse_entered.connect(_on_zona_camaras_mouse_entered)
			
		print("DEBUG: Sensor listo. Ruta: ", escena_camaras.resource_path)
	
	actualizar_vista()
	actualizar_ui()

func _process(delta):
	if j_terminado: return
	manejar_recursos(delta)
			
	if not puede_cambiar_vista:
		timer_giro += delta
		if timer_giro >= tiempo_espera_giro:
			puede_cambiar_vista = true
			timer_giro = 0.0

	if not camaras_abiertas and puede_cambiar_vista:
		procesar_movimiento_mouse()

func manejar_recursos(delta):
	var consumo = 1.0 
	if puerta_izq_cerrada: consumo += 1.5
	if puerta_der_cerrada: consumo += 1.5
	if ventana_cerrada: consumo += 1.5
	if luz_ventana_activa: consumo += 0.8
	if camaras_abiertas: consumo += 1.2

	energia -= consumo * delta * 0.5
	energia = clamp(energia, 0, 100)

	timer_hora += delta
	if timer_hora >= tiempo_por_hora:
		timer_hora = 0
		hora_actual += 1
		if hora_actual >= 6: ganar()

	if energia <= 0: perder_por_energia()
	actualizar_ui()

func procesar_movimiento_mouse():
	var mouse_pos = get_viewport().get_mouse_position()
	
	if mouse_pos.x < margen_movimiento:
		if vista_actual == 1: ejecutar_giro(0)
		elif vista_actual == 2: ejecutar_giro(1)
	elif mouse_pos.x > (ancho_pantalla - margen_movimiento):
		if vista_actual == 1: ejecutar_giro(2)
		elif vista_actual == 0: ejecutar_giro(1)

func ejecutar_giro(nueva_vista):
	vista_actual = nueva_vista
	puede_cambiar_vista = false 
	actualizar_vista()

# --- ÚNICA FUNCIÓN DE DETECCIÓN (Sin duplicados) ---

func _on_zona_camaras_mouse_entered():
	print("ENTRANDO AL SENSOR")
	if j_terminado or not puede_usar_tablet: return
	
	puede_usar_tablet = false
	get_tree().create_timer(0.5).timeout.connect(func(): puede_usar_tablet = true)

	if not camaras_abiertas:
		if vista_actual == 1:
			abrir_camaras()
	else:
		cerrar_camaras()
		
func abrir_camaras():
	if camaras_abiertas: return
	camaras_abiertas = true
	
	instancia_camaras = escena_camaras.instantiate()
	add_child(instancia_camaras)
	
	# ESTO ES CLAVE: Mueve la barra roja al final de la lista de hijos
	# para que esté "por encima" de la tablet visualmente y al tacto.
	move_child($ZonaCamaras, get_child_count() - 1)
	
	actualizar_vista()

func cerrar_camaras():
	if not camaras_abiertas: return
	camaras_abiertas = false
	
	if instancia_camaras:
		instancia_camaras.queue_free()
		instancia_camaras = null
	
	actualizar_vista()
	print("Tablet ABAJO")

func actualizar_vista():
	var oficina_visible = !camaras_abiertas
	
	$VistaIzquierda.visible = oficina_visible and (vista_actual == 0)
	$VistaFrente.visible = oficina_visible and (vista_actual == 1)
	$VistaDerecha.visible = oficina_visible and (vista_actual == 2)
	
	if vista_actual == 1 or camaras_abiertas:
		$ZonaCamaras.show()
	else:
		$ZonaCamaras.hide()

# --- Otros métodos ---

func actualizar_ui():
	if has_node("UI/LabelEnergia"):
		$UI/LabelEnergia.text = "⚡ " + str(int(energia)) + "%"

func ganar():
	j_terminado = true
	print("6 AM")

func perder_por_energia():
	j_terminado = true
	cerrar_camaras()
	actualizar_vista() 
	print("GAME OVER")

# (Asegúrate de que no haya OTRO _on_zona_camaras_mouse_entered al final del archivo)
