import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/code_block.dart';
import 'glass_container.dart';

final _currency = NumberFormat.currency(symbol: '\$', decimalDigits: 0);

/// Tarjeta de un bloque de código en el marketplace (estilo card del Diseño 3).
class CodeBlockCard extends StatelessWidget {
  final CodeBlock block;
  final VoidCallback onTap;
  final bool wide;

  const CodeBlockCard({
    super.key,
    required this.block,
    required this.onTap,
    this.wide = false,
  });

  @override
  Widget build(BuildContext context) {
    final sold = block.status == 'vendido';
    final primaryColor = Theme.of(context).colorScheme.primary;

    if (wide) {
      return GlassContainer(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        backgroundImage: _imagePathFor(block.category),
        child: Row(
          children: [
            // Icono de categoría izquierdo en círculo de vidrio
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.0),
              ),
              child: Icon(
                _iconFor(block.category),
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            // Detalles derecha
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          block.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _pill(block.category, Colors.white.withOpacity(0.2)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    block.techStack,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.person_outline, size: 14, color: Colors.white70),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          block.hasSupport
                              ? '@${block.githubUser} · ${block.supportHours}h soporte'
                              : '@${block.githubUser}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _currency.format(block.price),
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          color: primaryColor,
                        ),
                      ),
                      if (sold)
                        _pill('VENDIDO', Colors.redAccent.withOpacity(0.85)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return GlassContainer(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      backgroundImage: _imagePathFor(block.category),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Fila superior: Categoria y Vendido
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _pill(block.category, Colors.white.withOpacity(0.2)),
              if (sold)
                _pill('VENDIDO', Colors.redAccent.withOpacity(0.85))
              else
                const SizedBox(height: 18),
            ],
          ),
          const SizedBox(height: 14),
          // Icono central grande en vidrio
          Center(
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.08),
                border: Border.all(color: Colors.white.withOpacity(0.18), width: 1.0),
              ),
              child: Icon(
                _iconFor(block.category),
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
          const SizedBox(height: 14),
          // Detalles inferiores
          Text(
            block.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            block.techStack,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: primaryColor,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.person_outline, size: 14, color: Colors.white70),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '@${block.githubUser} · ${block.supportHours}h soporte',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withOpacity(0.8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _currency.format(block.price),
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 16,
              color: primaryColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, Color bg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(text,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600)),
      );

  static IconData _iconFor(String category) {
    switch (category) {
      case 'App Móvil':
        return Icons.phone_android;
      case 'App Web':
        return Icons.language;
      case 'Backend / API':
        return Icons.dns_outlined;
      case 'E-commerce':
        return Icons.shopping_cart_outlined;
      case 'IA / ML':
        return Icons.psychology_outlined;
      default:
        return Icons.code;
    }
  }

  String _imagePathFor(String category) {
    switch (category) {
      case 'App Móvil':
        return 'assets/images/cat_widget.jpg';
      case 'App Web':
        return 'assets/images/cat_architecture.jpg';
      case 'Backend / API':
        return 'assets/images/cat_microservice.jpg';
      default:
        return 'assets/images/cat_default.jpg';
    }
  }
}
