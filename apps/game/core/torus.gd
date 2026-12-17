extends RefCounted
# Geometría del mundo: un toro de 52 unidades (al salir por un borde se entra por el opuesto).

const SIZE := 52.0

# Desplazamiento con signo más corto de a hacia b.
static func offset(a: Vector2, b: Vector2) -> Vector2:
	return (b - a + Vector2.ONE * 26.).posmod(SIZE) - Vector2.ONE * 26.
