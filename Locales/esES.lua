-------------------------------------------------------------------------------
-- Tidy - Spanish translation (esES / esMX)
-- Key: English text · value: Spanish text
-------------------------------------------------------------------------------

local _, ns = ...

ns.translations.esES = {
    -- Commands

    -- Window
    ["Icons"] = "Iconos",
    ["Click again to confirm"] = "Haz clic otra vez para confirmar",
    ["Search..."] = "Buscar...",
    ["Accept"] = "Aceptar",
    ["Cancel"] = "Cancelar",

    -- Icons
    ["Where"] = "Dónde",
    ["Square icons with a flat border."] = "Iconos cuadrados con borde plano.",
    ["Enabled"] = "Activado",
    ["Action bars"] = "Barras de acción",
    ["Your buffs and debuffs"] = "Tus beneficios y perjuicios",
    ["Items"] = "Objetos",
    ["Bags, bank, loot, merchant, character..."] = "Bolsas, banco, botín, vendedor, personaje...",
    ["Look"] = "Aspecto",
    ["Border thickness"] = "Grosor del borde",
    ["Border color"] = "Color del borde",
    ["Zoom"] = "Zoom",
    ["Background"] = "Fondo",
    ["Shown on empty buttons. Opacity 0 hides it."] =
        "Se ve en botones vacíos. Opacidad 0 lo oculta.",
    ["Crops the icon edge. Blizzard icons have a ~8% bevel."] =
        "Recorta el borde del icono. Los iconos de Blizzard tienen un bisel de ~8%.",
    ["Debuff type color"] = "Color por tipo de perjuicio",
    ["Debuff border by type (magic, curse, poison...) instead of the chosen color."] =
        "Borde de los perjuicios según su tipo (magia, maldición, veneno...) en vez del color elegido.",
    ["Item quality color"] = "Color por calidad del objeto",
    ["Item border by rarity (green, blue, purple...) instead of the chosen color."] =
        "Borde de los objetos según su rareza (verde, azul, morado...) en vez del color elegido.",
    ["Defaults"] = "Valores por defecto",

    -- Profiles
    ["Profiles"] = "Perfiles",
    ["Profile: %s"] = "Perfil: %s",
    ["This character"] = "Este personaje",
    ["Profile in use"] = "Perfil en uso",
    ["New profile"] = "Nuevo perfil",
    ["Profile per spec"] = "Perfil por especialización",
    ["Primary spec"] = "Especialización principal",
    ["Secondary spec"] = "Especialización secundaria",
    ["Copy and reset"] = "Copiar y restablecer",
    ["Copy from"] = "Copiar de",
    ["Copy into this profile"] = "Copiar en este perfil",
    ["Reset this profile"] = "Restablecer este perfil",
    ["Delete profile"] = "Borrar perfil",
    ["Delete"] = "Borrar",    ["Delete the profile \"%s\"?"] = "¿Borrar el perfil \"%s\"?",
    ["Copy"] = "Copiar",
    ["Sure?"] = "¿Seguro?",
    ["Reset"] = "Restablecer",
    ["Share"] = "Compartir",
    ["Export this profile as text, or paste one to import it."] =
        "Exporta este perfil como texto, o pega uno para importarlo.",
    ["Export"] = "Exportar",
    ["Import"] = "Importar",
    ["Copied to the box: press Ctrl+C."] = "Copiado en el cuadro: pulsa Ctrl+C.",
    ["This replaces every setting of the profile in use. Continue?"] =
        "Esto sustituye toda la configuración del perfil en uso. ¿Continuar?",
    ["Profile imported."] = "Perfil importado.",
    ["The text is damaged."] = "El texto está dañado.",

    -- General
    ["General"] = "General",
    ["Editing"] = "Edición",
    ["Keybinding mode"] = "Modo de atajos",
    ["Unlock bars (window header): drag a bar to move it, click it to edit it."] =
        "Desbloquear barras (cabecera de la ventana): arrastra una barra para moverla, haz clic para editarla.",
    ["Presets"] = "Plantillas",
    ["Layout"] = "Disposición",
    ["Blizzard-like"] = "Como Blizzard",
    ["Compact"] = "Compacta",
    ["Split"] = "Dividida",
    ["Sets position, rows, padding and scale of bars 1 and 3-6. Nothing else changes."] =
        "Ajusta posición, filas, espaciado y escala de las barras 1 y 3-6. Nada más cambia.",
    ["Gryphons"] = "Grifos",
    ["At the sides of bar 1. Wyverns for the Horde."] =
        "A los lados de la barra 1. Dracoleones para la Horda.",
    ["Minimap button"] = "Botón del minimapa",
    ["Profile"] = "Perfil",
    ["Click"] = "Clic",
    ["Right click"] = "Clic derecho",
    ["Drag"] = "Arrastrar",
    ["Open the options"] = "Abrir las opciones",
    ["Move this button"] = "Mover este botón",

    ["Addon"] = "Addon",
    ["Language"] = "Idioma",
    ["Reset this bar"] = "Restablecer esta barra",
    ["Move 0.5 px. Shift-click: 5 px."] = "Mover 0,5 px. Mayús+clic: 5 px.",
    ["Resets every setting of this bar, position included."] =
        "Restablece todos los ajustes de esta barra, posición incluida.",

    -- Tabs and card titles
    ["Size"] = "Tamaño",
    ["Arrangement"] = "Disposición de botones",
    ["Fade"] = "Desvanecer",
    ["Hide"] = "Ocultar",
    ["Paging"] = "Páginas",
    ["Actions"] = "Acciones",
    ["This bar's buttons"] = "Botones de esta barra",
    ["For every button of Tidy's action bars."] = "Para todos los botones de las barras de acción de Tidy.",
    ["Self-cast"] = "Lanzar sobre ti",
    ["Focus"] = "Foco",
    ["Mouse-over"] = "Bajo el ratón",

    ["Modifier keys"] = "Teclas modificadoras",
    ["Hold the key to switch the bar to that page."] =
        "Mantén la tecla para cambiar la barra a esa página.",
    ["Flyouts"] = "Desplegables",
    ["Menus that open from a button (portals, totems, pets...)."] =
        "Menús que se abren desde un botón (portales, tótems, mascotas...).",
    ["Show"] = "Mostrar",


    ["Hide in a stance or form"] = "Ocultar en una postura o forma",
    ["Center horizontally"] = "Centrar en horizontal",
    ["Center vertically"] = "Centrar en vertical",
    ["This bar only"] = "Solo de esta barra",
    ["Only the backpack"] = "Solo la mochila",
    ["Keyring"] = "Llavero",
    ["Hide the artwork"] = "Ocultar el adorno",
    ["The frame around the extra button and the zone ability."] =
        "El marco alrededor del botón extra y la habilidad de zona.",

    ["Unlock bars"] = "Desbloquear barras",
    ["Drag a bar to move it, click it to edit it."] = "Arrastra una barra para moverla, haz clic para editarla.",
    ["Hover a button and press a key. Esc to leave."] = "Pasa el ratón por un botón y pulsa una tecla. Esc para salir.",

    ["Side where button 1 starts. The bar stays in place."] =
        "Lado donde empieza el botón 1. La barra no se mueve.",
    ["Side where row 1 starts."] =
        "Lado donde empieza la fila 1.",

    ["Flat"] = "Plano",
    ["Blizzard"] = "Blizzard",
    ["Hover"] = "Al pasar el ratón",
    ["Pressed"] = "Pulsado",
    ["Active"] = "Activo",

    ["Button"] = "Botón",

    -- Keybinding mode
    ["no key"] = "sin tecla",
    ["Press a key to bind it"] = "Pulsa una tecla para asignarla",
    ["Esc: leave · Delete: clear"] = "Esc: salir · Supr: borrar",
    ["Keybinding mode: hover a button and press a key. Esc to leave."] =
        "Modo de atajos: pasa el ratón por un botón y pulsa una tecla. Esc para salir.",

    -- Bar page
    ["Button width"] = "Anchura del botón",
    ["Button height"] = "Altura del botón",
    ["Icon"] = "Icono",
    ["Cover"] = "Cubrir",
    ["Contain"] = "Contener",
    ["Stretch"] = "Estirar",
    ["Cover: fills, cropped. Contain: whole icon, may leave gaps. Stretch: fills, distorted."] =
        "Cubrir: llena, recortado. Contener: icono entero, puede dejar huecos. Estirar: llena, deformado.",
    ["Fill"] = "Rellenar",
    ["To the right"] = "Hacia la derecha",
    ["To the left"] = "Hacia la izquierda",
    ["Downwards"] = "Hacia abajo",
    ["Upwards"] = "Hacia arriba",
    ["Click-through"] = "Atravesable por el ratón",
    ["Clicks pass through. Keybinds still work."] =
        "Los clics atraviesan los botones. Los atajos siguen funcionando.",
    ["X position"] = "Posición X",
    ["Y position"] = "Posición Y",
    ["From the screen's bottom-left corner to the bar's top-left corner."] =
        "Desde la esquina inferior izquierda de la pantalla a la superior izquierda de la barra.",
    ["Visibility"] = "Visibilidad",
    ["Fade out when the mouse is not over it"] = "Desvanecer cuando el ratón no está encima",
    ["Faded opacity"] = "Opacidad desvanecida",
    ["Delay"] = "Retraso",
    ["Hide in combat"] = "Ocultar en combate",
    ["Hide out of combat"] = "Ocultar fuera de combate",
    ["Hide with a pet"] = "Ocultar con mascota",
    ["Hide without a pet"] = "Ocultar sin mascota",
    ["Hide in vehicles"] = "Ocultar en vehículos",
    ["Custom conditions"] = "Condiciones propias",
    ["Macro conditions, e.g. [combat] show; hide. Overrides the options above."] =
        "Condiciones de macro, p. ej. [combat] show; hide. Anulan las opciones de arriba.",
    ["Page"] = "Página",
    ["Page %d"] = "Página %d",
    ["None"] = "Ninguna",
    ["Warrior stances, druid forms, rogue stealth, priest shadowform: pages 7 to 10."] =
        "Posturas de guerrero, formas de druida, sigilo de pícaro, forma de las sombras: páginas 7 a 10.",
    ["Page with Ctrl"] = "Página con Ctrl",
    ["Page with Alt"] = "Página con Alt",
    ["Page with Shift"] = "Página con Mayús",
    ["Hide macro names"] = "Ocultar nombres de macro",
    ["Hide keybinds"] = "Ocultar atajos",
    ["Hide equipped border"] = "Ocultar borde de equipado",
    ["Flyout direction"] = "Dirección del desplegable",
    ["Up"] = "Arriba",
    ["Down"] = "Abajo",
    ["Left"] = "Izquierda",
    ["Right"] = "Derecha",

    -- Buttons page
    ["Behaviour"] = "Comportamiento",
    ["Tooltips"] = "Descripciones emergentes",
    ["Always"] = "Siempre",
    ["Out of combat"] = "Fuera de combate",
    ["Never"] = "Nunca",
    ["Out of range"] = "Fuera de alcance",
    ["Pressed on cooldown"] = "Pulsado en reutilización",
    ["Bright line on the sweep edge."] =
        "Línea brillante en el borde del barrido.",
    ["Pressed when not usable"] = "Pulsado sin poder usarse",
    ["Pressed on an empty slot"] = "Pulsado en un hueco vacío",
    ["Pressed while active"] = "Pulsado estando activo",
    ["Queued next-swing spell, auto attack, current stance."] =
        "Hechizo de siguiente golpe en cola, ataque automático, actitud actual.",
    ["Pressed on global cooldown"] = "Pulsado en reutilización global",
    ["Lock buttons"] = "Bloquear botones",
    ["Spells can't be dragged off. Shift-drag still works."] =
        "No se pueden sacar hechizos arrastrando. Mayús + arrastrar sí.",
    ["Style"] = "Estilo",
    ["Default"] = "Predeterminado",
    ["Square"] = "Cuadrado",
    ["Interrupted"] = "Interrumpido",
    ["Cast on key down"] = "Lanzar al pulsar la tecla",
    ["Game setting: also affects Blizzard's bars."] =
        "Ajuste del juego: afecta también a las barras de Blizzard.",
    ["Self-cast with a key"] = "Lanzar sobre ti con una tecla",
    ["Self-cast key"] = "Tecla para lanzar sobre ti",
    ["Focus-cast with a key"] = "Lanzar al foco con una tecla",
    ["Focus-cast key"] = "Tecla para lanzar al foco",
    ["Mouse-over casting"] = "Lanzar bajo el ratón",
    ["Spells go to the unit under the mouse."] = "Los hechizos van a la unidad bajo el ratón.",
    ["Mouse-over key"] = "Tecla para lanzar bajo el ratón",
    ["Right click casts on yourself"] = "Clic derecho lanza sobre ti",
    ["Texts"] = "Textos",
    ["Keybind"] = "Atajo",
    ["Count"] = "Cantidad",
    ["Macro name"] = "Nombre de macro",
    ["Cooldown"] = "Reutilización",
    ["Font"] = "Fuente",
    ["Outline"] = "Contorno",
    ["Thick outline"] = "Contorno grueso",
    ["Color"] = "Color",
    ["Position"] = "Posición",
    ["X offset"] = "Desplazamiento X",
    ["Y offset"] = "Desplazamiento Y",
    ["Top left"] = "Arriba izquierda",
    ["Top"] = "Arriba",
    ["Top right"] = "Arriba derecha",
    ["Center"] = "Centro",
    ["Bottom left"] = "Abajo izquierda",
    ["Bottom"] = "Abajo",
    ["Bottom right"] = "Abajo derecha",
    ["Tidy and Blizzard bars, pet and stance bars."] =
        "Barras de Tidy y de Blizzard, de mascota y de posturas.",

    -- Bars
    ["%s is loaded: Tidy's bars stay off. Disable one of them and reload."] =
        "%s está cargado: las barras de Tidy se quedan desactivadas. Desactiva uno de los dos y recarga.",
    ["Bars"] = "Barras",
    ["Bar %d"] = "Barra %d",
    ["Replaces Blizzard's action bars."] =
        "Sustituye las barras de acción de Blizzard.",
    ["Lock / unlock bars"] = "Bloquear / desbloquear barras",
    ["Snap while moving"] = "Imantar al mover",
    ["Bars stick to other bars, the screen center and the screen edges."] =
        "Las barras se pegan a otras barras, al centro y a los bordes de la pantalla.",
    ["Show this bar"] = "Mostrar esta barra",
    ["Pet bar"] = "Barra de mascota",
    ["Stance bar"] = "Barra de posturas",
    ["Micro menu"] = "Micromenú",
    ["Bags"] = "Bolsas",
    ["XP / reputation"] = "PX / reputación",
    ["Totem bar"] = "Barra de tótems",
    ["Extra button"] = "Botón extra",
    ["Leave vehicle"] = "Salir del vehículo",
    ["Queue status"] = "Estado de cola",
    ["Width"] = "Anchura",
    ["Buttons"] = "Botones",
    ["Rows"] = "Filas",
    ["Padding"] = "Espaciado",
    ["Scale"] = "Escala",
    ["Opacity"] = "Opacidad",
    ["Show empty buttons"] = "Mostrar botones vacíos",
    ["Change page with stance / form"] = "Cambiar de página con postura / forma",
    -- Buttons: states, timers, flashes, texts
    ["States"] = "Estados",
    ["Timers"] = "Tiempos",
    ["Flashes"] = "Destellos",
    ["Attacking"] = "Atacando",
    ["Auto-repeat"] = "Repetición automática",
    ["Out of mana"] = "Sin maná",
    ["Not usable"] = "No utilizable",
    ["Equipped"] = "Equipado",
    ["Tints"] = "Tiñe",
    ["Global cooldown"] = "Reutilización global",
    ["Casting"] = "Lanzando",
    ["Darkness"] = "Oscuridad",
    ["Spark"] = "Destello",
    ["Ready"] = "Listo",
    ["Macro"] = "Macro",
    ["When the game doesn't flag the GCD, Cooldown darkness is used."] =
        "Si el juego no marca el GCD, se usa la oscuridad de Reutilización.",
    ["Flat: the button fills during a cast, empties during a channel. Blizzard: the game's animation."] =
        "Plano: el botón se llena al lanzar y se vacía al canalizar. Blizzard: la animación del juego.",
    ["No target, out of range, not enough power, not usable..."] =
        "Sin objetivo, fuera de alcance, sin recurso suficiente, no utilizable...",
    ["Works on hidden empty slots too."] =
        "También en huecos vacíos ocultos.",
    ["When a cooldown of 2 seconds or more ends."] = "Cuando termina una reutilización de 2 segundos o más.",
    ["Needs the Flat style (Timers > Casting)."] =
        "Requiere el estilo Plano (Tiempos > Lanzando).",
    ["Per-bar hide: Bars > Actions."] =
        "Ocultar por barra: Barras > Acciones.",
    ["Bright line on the fill edge."] =
        "Línea brillante en el borde del relleno.",
    ["Blizzard style has no preview: it only plays on a real cast."] =
        "El estilo Blizzard no tiene vista previa: solo se ve en un lanzamiento real.",
    ["Needs the square style (Icons page)."] =
        "Requiere el estilo cuadrado (página Iconos).",
    ["Resets every setting in this tab."] =
        "Restablece todos los ajustes de esta pestaña.",
    ["Resets the look. Where is kept."] =
        "Restablece el aspecto. Dónde se mantiene.",
    -- LibFlatyUI texts
    ["Each character uses one profile. Several characters can share it."] = "Cada personaje usa un perfil. Varios personajes pueden compartirlo.",
    ["Type a name and press Enter: a new profile with the default settings."] = "Escribe un nombre y pulsa Intro: un perfil nuevo con la configuración por defecto.",
    ["Press a key"] = "Pulsa una tecla",
    ["Not bound"] = "Sin asignar",
    ["This is not a %s profile."] = "Esto no es un perfil de %s.",
    -- options navigation
    ["BARS"] = "BARRAS",
    ["SETTINGS"] = "AJUSTES",
}
ns.translations.esMX = ns.translations.esES
