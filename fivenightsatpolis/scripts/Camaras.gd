extends Node2D

var puerta_izq_cerrada = false
var energia = 100.0
var hora_actual = 0
var tiempo_por_hora = 90.0
var timer_hora = 0.0
var juego_terminado = false

# 0 = izquierda, 1 = frente, 2 = derecha
var vista_actual = 1

func _ready():
	actualizar_vista()
	actualizar_ui()

func _process(delta):
	if juego_terminado:
		return

	var consumo = 1.0
	if puerta_izq_cerrada:
		consumo += 1.5

	energia -= consumo * delta * 0.5
	energia = clamp(energia, 0, 100)

	timer_hora += delta
	if timer_hora >= tiempo_por_hora:
		timer_hora = 0
		hora_actual += 1
		if hora_actual >= 6:
			ganar()

	actualizar_ui()

	if energia <= 0:
		perder_energia()

func mirar_izquierda():
	vista_actual = 0
	actualizar_vista()

func mirar_frente():
	vista_actual = 1
	actualizar_vista()

func mirar_derecha():
	vista_actual = 2
	actualizar_vista()

func actualizar_vista():
	# Mostrá/ocultá nodos según la vista
	if has_node("VistaDerecha"):
		$VistaDerecha.visible = (vista_actual == 2)
	if has_node("VistaIzquierda"):
		$VistaIzquierda.visible = (vista_actual == 0)
	if has_node("VistaFrente"):
		$VistaFrente.visible = (vista_actual == 1)
	# Cámaras solo disponibles mirando al frente
	if has_node("BtnCamaras"):
		$BtnCamaras.visible = (vista_actual == 1)

func actualizar_ui():
	if has_node("LabelEnergia"):
		$LabelEnergia.text = "⚡ " + str(int(energia)) + "%"
	if has_node("LabelHora"):
		var horas = ["12 AM","1 AM","2 AM","3 AM","4 AM","5 AM","6 AM"]
		$LabelHora.text = "🕐 " + horas[hora_actual]

func _on_BtnIzquierda_pressed():
	mirar_izquierda()

func _on_BtnFrente_pressed():
	mirar_frente()

func _on_BtnDerecha_pressed():
	mirar_derecha()

func _on_BtnPuertaIzq_pressed():
	if vista_actual == 0:
		puerta_izq_cerrada = !puerta_izq_cerrada

func _on_BtnCamaras_pressed():
	if vista_actual == 1:
		get_parent().abrir_camaras()

func perder_energia():
	juego_terminado = true
	print("GAME OVER - Sin energía")

func ganar():
	juego_terminado = true
	print("¡GANASTE!")
