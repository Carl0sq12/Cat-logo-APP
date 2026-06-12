import 'package:flutter/material.dart';

class BarraNavegacion extends StatelessWidget {
  final int indiceActual;
  final Function(int) onTap;

  const BarraNavegacion({
    super.key,
    required this.indiceActual,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 75, // Slightly increased to accommodate padding and indicator
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            spreadRadius: 1,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildBotonNav(0, Icons.home_rounded, 'Inicio'),
          _buildBotonNav(1, Icons.search_rounded, 'Buscar'),
          _buildBotonNav(2, Icons.favorite_rounded, 'Favoritos'),
          _buildBotonNav(3, Icons.shopping_cart_rounded, 'Carrito'),
          _buildBotonNav(4, Icons.person_rounded, 'Perfil'),
        ],
      ),
    );
  }

  Widget _buildBotonNav(int indice, IconData icono, String label) {
    final bool estaActivo = indice == indiceActual;
    
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(indice),
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icono con escala animada y fondo de capsula animado
              AnimatedScale(
                scale: estaActivo ? 1.08 : 1.0,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutBack,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: estaActivo 
                      ? const EdgeInsets.symmetric(horizontal: 12, vertical: 3) 
                      : const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  decoration: BoxDecoration(
                    color: estaActivo ? Colors.blue.withOpacity(0.08) : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    icono,
                    color: estaActivo ? Colors.blue : Colors.grey[500],
                    size: 24,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              // Texto con color animado e ignorando escalado de fuentes del sistema
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                style: TextStyle(
                  color: estaActivo ? Colors.blue : Colors.grey[600],
                  fontSize: 10,
                  fontWeight: estaActivo ? FontWeight.bold : FontWeight.w500,
                ),
                child: Text(label, textScaleFactor: 1.0),
              ),
              const SizedBox(height: 2),
              // Indicador animado debajo (una barra expansiva)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 2,
                width: estaActivo ? 16 : 0,
                decoration: BoxDecoration(
                  color: Colors.blue,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
