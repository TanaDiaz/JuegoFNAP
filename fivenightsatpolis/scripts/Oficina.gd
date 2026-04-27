extends Node2D

# --- Variables de Estado del Juego ---
var energia = 100.0
var hora_actual = 0
var tiempo_por_hora = 90.0
var timer_hora = 0.0
var juego_terminado = false

# --- Estado de la Oficina ---
var puerta_izq_cerrada = false
var puerta_der_cerrada = false
var ventana_cerrada = false
var luz_ventana_activa = false
var camaras_abiertas = false

# Escena de las cámaras (Asegúrate de que la ruta sea correcta)
var escena_camaras = preload("res://Camaras.tscn")
var instancia_camaras = null

# 0 = Izquierda, 1 = Frente, 2 = Derecha
var vista_actual = 1 

# --- Configuración del Mouse ---
@onready var ancho_pantalla = get_viewport_rect().size.x
var margen_movimiento = 100 
var puede_cambiar_vista = true
var tiempo_espera_giro = 0.4 
var timer_giro = 0.0

func _ready():
	actualizar_vista()
	actualizar_ui()

func _process(delta):
	if juego_terminado: return
	manejar_recursos(delta)
			
	if not puede_cambiar_vista:
		timer_giro += delta
		if timer_giro >= tiempo_espera_giro:
			puede_cambiar_vista = true
			timer_giro = 0.0

	# Solo giramos si NO hay cámaras abiertas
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
	
	# --- ABRIR CÁMARAS (FNAF 2 Style) ---
	# Si el mouse baja al borde inferior y estamos en el FRENTE
	if vista_actual == 1 and mouse_pos.y > (get_viewport_rect().size.y - 40):
		if not camaras_abiertas:
			abrir_camaras()
	
	# --- LÓGICA DE GIRO ---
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

func abrir_camaras():
	if camaras_abiertas: return
	camaras_abiertas = true
	
	# Instanciamos la escena de cámaras y la añadimos a la oficina
	instancia_camaras = escena_camaras.instantiate()
	add_child(instancia_camaras)
	
	actualizar_vista()
	print("Tablet arriba")

func cerrar_camaras():
	if not camaras_abiertas: return
	camaras_abiertas = false
	
	# Eliminamos la tablet de la pantalla
	if instancia_camaras:
		instancia_camaras.queue_free()
		instancia_camaras = null
	
	actualizar_vista()
	print("Tablet abajo")

func actualizar_vista():
	# Ocultamos la oficina si las cámaras están abiertas
	if camaras_abiertas:
		$VistaIzquierda.visible = false
		$VistaFrente.visible = false
		$VistaDerecha.visible = false
	else:
		$VistaIzquierda.visible = (vista_actual == 0)
		$VistaFrente.visible = (vista_actual == 1)
		$VistaDerecha.visible = (vista_actual == 2)

# --- SEÑALES DE BOTONES ---

func _on_btn_ventana_frente_pressed():
	ventana_cerrada = !ventana_cerrada
	if has_node("VistaFrente/SpriteVentanaCerrada"):
		$VistaFrente/SpriteVentanaCerrada.visible = ventana_cerrada

func _on_btn_puerta_izq_pressed():
	puerta_izq_cerrada = !puerta_izq_cerrada
	if has_node("VistaIzquierda/SpritePuertaIzq"):
		$VistaIzquierda/SpritePuertaIzq.visible = puerta_izq_cerrada

func _on_btn_puerta_der_pressed():
	puerta_der_cerrada = !puerta_der_cerrada
	if has_node("VistaDerecha/SpritePuertaDer"):
		$VistaDerecha/SpritePuertaDer.visible = puerta_der_cerrada

func actualizar_ui():
	if has_node("UI/LabelEnergia"):
		$UI/LabelEnergia.text = "⚡ " + str(int(energia)) + "%"
	if has_node("UI/LabelHora"):
		var horas = ["12 AM","1 AM","2 AM","3 AM","4 AM","5 AM","6 AM"]
		$UI/LabelHora.text = "🕐 " + horas[hora_actual]

func perder_por_energia():
	juego_terminado = true
	cerrar_camaras()
	actualizar_vista() 
	print("Sin luz...")

func ganar():
	juego_terminado = true
	print("6 AM")
