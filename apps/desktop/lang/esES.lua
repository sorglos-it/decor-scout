-- housing-vendors / lang/esES.lua - Español (also used by esMX clients)
local _, ns = ...
local locale = GetLocale()
if locale ~= "esES" and locale ~= "esMX" then return end

ns.AddTexts({
    TITLE            = "Vendedores de adornos",
    SEARCHING        = "Buscando en el catálogo... %d%%",
    STATUS           = "Vendedores: %d, adornos que te faltan: %d.",
    STATUS_LOADING   = "Vendedores: %d, adornos que te faltan: %d, aún cargando: %d.",
    EMPTY            = "Aquí aparecen los vendedores de adornos que te faltan.",
    EMPTY_TRACKING   = "El seguimiento de colecciones no está disponible ahora mismo, así que no se puede encontrar ningún vendedor.",
    NOT_AVAILABLE    = "Los hogares no están disponibles en esta versión del juego.",
    NO_ANSWER        = "El catálogo de hogares no ha respondido. Inténtalo de nuevo en un momento.",
    READ_ERRORS      = "Entradas del catálogo ilegibles: %d.",
    RESCAN           = "Buscar de nuevo",
    COUNT            = "%d de %d comprables",
    TIP_MISSING      = "Adornos que te faltan:",
    TIP_MORE         = "y %d más",
    TIP_CLICK        = "Haz clic para fijar un punto de ruta.",
    TIP_BLOCKED      = "Aquí todavía no puedes comprar nada.",
    TIP_PRICE_UNREAD = "No se pudo leer el precio.",
    TIP_UNSURE       = "no comprobable",
    TIP_STANDING     = "%s (tú: %s)",
    REASON_COST      = "No tienes suficiente %s: %s de %s",
    REASON_FACTION   = "Requiere %s: %s",
    RENOWN           = "Renombre %d",
    UNKNOWN_ITEM     = "Objeto %d",
    UNKNOWN_CURRENCY = "Moneda %d",
    WAYPOINT_SET     = "Punto de ruta fijado: %s (%s).",
    GUIDE_SET        = "El juego te muestra el camino hasta %s (%s).",
    NOT_SENT         = "Sin punto de ruta. %s",
    HELP             = "/hv abre la lista. /hv debug muestra lo que ha encontrado el accesorio.",
    DEBUG            = "Catálogo %d, faltan %d, en vendedores %d, en otro sitio %d, cargando %d, ilegibles %d. Vendedores %d, precio ilegible %d, requisitos sin comprobar %d. Seguimiento %s, TomTom %s.",
    DEBUG_LOOKUP     = "Búsqueda de vendedores: %d por objetivo, %d por adorno, %d sin confirmar.",
    DEBUG_ERROR      = "Primer error: %s",
    YES              = "sí",
    NO               = "no",
})
