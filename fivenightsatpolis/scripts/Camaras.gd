extends Control

# --- Diccionario de Cámaras ---
var rutas_imagenes = {
	"Cam_PasilloA_Piso1": "res://imagenes/camaras/pasilloA.png",
	"Cam_PasilloB_Piso1": "res://imagenes/camaras/pasilloB.png"
}

func _ready():
	# IMPORTANTE: Permitir que el mouse pase a través para detectar la ZonaCamaras
	self.mouse_filter = Control.MOUSE_FILTER_IGNORE
	$SpriteRender.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	cambiar_fuente_camara("Cam_PasilloA_Piso1")
	
	for boton in $ContenedorMapa/BotonesCamaras.get_children():
		if boton is TextureButton or boton is Button:
			boton.pressed.connect(_on_boton_presionado.bind(boton.name))

func _on_boton_presionado(nombre_del_boton):
	print("Diste click en: ", nombre_del_boton)
	cambiar_fuente_camara(nombre_del_boton)

func cambiar_fuente_camara(nombre_camara):
	if rutas_imagenes.has(nombre_camara):
		var nueva_textura = load(rutas_imagenes[nombre_camara])
		$SpriteRender.texture = nueva_textura
	else:
		print("Error: No existe ruta para ", nombre_camara)
