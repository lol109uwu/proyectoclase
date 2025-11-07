import 'package:flutter/material.dart';
import 'genetic_algorithm.dart'; // Asegúrate de que este archivo exista en tu proyecto
import 'dart:math';

class TSPInterface extends StatefulWidget {
  const TSPInterface({super.key});

  @override
  State<TSPInterface> createState() => _TSPInterfaceState();
}

class _TSPInterfaceState extends State<TSPInterface> with SingleTickerProviderStateMixin {
  List<Node> nodes = [];
  List<Edge> edges = [];
  List<Node>? optimalRoute;
  bool isSolving = false;
  int nodeCounter = 0;
  double? optimalDistance;
  
  String selectedFrom = '';
  String selectedTo = '';
  final TextEditingController weightController = TextEditingController();
  bool edgeIsCurved = false;
  double edgeCurvature = 0.5;
  
  // Animación
  late AnimationController _animationController;
  late Animation<double> _animation;
  List<Node> _animatedRoute = [];
  int _currentAnimationStep = 0;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    
    _animationController.addListener(() {
      setState(() {
        _currentAnimationStep = (_animation.value * (optimalRoute?.length ?? 1)).floor();
        _animatedRoute = optimalRoute?.sublist(0, _currentAnimationStep + 1) ?? [];
      });
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // --- ESTE ES EL NUEVO MÉTODO BUILD RESPONSIVO ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PROBLEMA DEL VIAJANTE - ALGORITMOS GENÉTICOS - 100 PUNTOS'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      // 1. Usamos un LayoutBuilder para hacer el body responsivo
      body: LayoutBuilder(
        builder: (context, constraints) {
          
          // 2. Definimos un "breakpoint" o punto de quiebre
          const double breakpointAncho = 700.0;

          // 3. Verificamos el ancho de la pantalla
          if (constraints.maxWidth < breakpointAncho) {
            // --- VISTA MÓVIL (Pantalla estrecha) ---
            // Usamos una Columna para apilar los widgets verticalmente
            return Column(
              children: [
                // ÁREA DEL GRAFO (arriba)
                Expanded(
                  flex: 3, // Damos más espacio al grafo
                  child: Container(
                    color: Colors.grey[100],
                    child: Stack(
                      children: [
                        // DIBUJAR ARISTAS
                        CustomPaint(
                          size: Size.infinite,
                          painter: _GraphPainter(
                            nodes: nodes,
                            edges: edges,
                            optimalRoute: _animatedRoute,
                          ),
                        ),
                        // DIBUJAR NODOS
                        ...nodes.map((node) => _buildNodeWidget(node)),
                      ],
                    ),
                  ),
                ),
                
                // PANEL DE CONTROL (abajo)
                Expanded(
                  flex: 2, // El panel de control usa el espacio restante
                  child: Container(
                    // IMPORTANTE: Quitamos el 'width: 380'
                    padding: const EdgeInsets.all(16),
                    color: Colors.white,
                    // _buildControlPanel() ya tiene un SingleChildScrollView,
                    // así que funcionará perfecto dentro de este Expanded.
                    child: _buildControlPanel(),
                  ),
                ),
              ],
            );
            
          } else {
            // --- VISTA ESCRITORIO (Pantalla ancha) ---
            // Mantenemos tu layout original con el Row
            return Row(
              children: [
                // ÁREA DEL GRAFO
                Expanded(
                  child: Container(
                    color: Colors.grey[100],
                    child: Stack(
                      children: [
                        // DIBUJAR ARISTAS
                        CustomPaint(
                          size: Size.infinite,
                          painter: _GraphPainter(
                            nodes: nodes,
                            edges: edges,
                            optimalRoute: _animatedRoute,
                          ),
                        ),
                        // DIBUJAR NODOS
                        ...nodes.map((node) => _buildNodeWidget(node)),
                      ],
                    ),
                  ),
                ),
                
                // PANEL DE CONTROL
                Container(
                  width: 380, // Mantenemos el ancho fijo para la vista ancha
                  padding: const EdgeInsets.all(16),
                  color: Colors.white,
                  child: _buildControlPanel(),
                ),
              ],
            );
          }
        },
      ),
    );
  }
  // --- FIN DEL MÉTODO BUILD ---


  Widget _buildNodeWidget(Node node) {
    return Positioned(
      left: node.x - 25,
      top: node.y - 25,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            node.x += details.delta.dx;
            node.y += details.delta.dy;
          });
        },
        onDoubleTap: () {
          setState(() {
            node.changeShape();
          });
        },
        onLongPress: () {
          setState(() {
            node.changeColor();
          });
        },
        child: MouseRegion(
          cursor: SystemMouseCursors.grab,
          child: Container(
            width: 50,
            height: 50,
            child: CustomPaint(
              painter: _NodePainter(node: node, isInOptimalRoute: _animatedRoute.contains(node)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildControlPanel() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'CONTROLES AVANZADOS - 100 PUNTOS',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
          ),
          const SizedBox(height: 20),
          
          // AGREGAR NODO
          _buildControlCard(
            'GESTIÓN DE NODOS',
            Column(
              children: [
                ElevatedButton(
                  onPressed: _addNode,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('AGREGAR NODO', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Interacción con nodos:',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Text(
                  '• Arrastrar: Mover nodo',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Text(
                  '• Doble toque: Cambiar forma',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
                const Text(
                  '• Mantener: Cambiar color',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 15),
          
          // CONECTAR NODOS CON CURVAS
          _buildControlCard(
            'GESTIÓN DE ARISTAS CURVAS',
            Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedFrom.isEmpty ? null : selectedFrom,
                        items: nodes.map((node) => DropdownMenuItem(
                          value: node.name,
                          child: Text('Nodo ${node.name}'),
                        )).toList(),
                        onChanged: (value) => setState(() => selectedFrom = value ?? ''),
                        decoration: const InputDecoration(labelText: 'Origen'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: selectedTo.isEmpty ? null : selectedTo,
                        items: nodes.map((node) => DropdownMenuItem(
                          value: node.name,
                          child: Text('Nodo ${node.name}'),
                        )).toList(),
                        onChanged: (value) => setState(() => selectedTo = value ?? ''),
                        decoration: const InputDecoration(labelText: 'Destino'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: weightController,
                  decoration: const InputDecoration(
                    labelText: 'Peso/Distancia',
                    border: OutlineInputBorder(),
                    hintText: 'Dejar vacío para distancia automática',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Checkbox(
                      value: edgeIsCurved,
                      onChanged: (value) => setState(() => edgeIsCurved = value ?? false),
                    ),
                    const Text('Arista curva'),
                  ],
                ),
                if (edgeIsCurved) ...[
                  const SizedBox(height: 10),
                  Text('Pronunciación curva: ${edgeCurvature.toStringAsFixed(2)}'),
                  Slider(
                    value: edgeCurvature,
                    min: 0.1,
                    max: 1.0,
                    divisions: 9,
                    onChanged: (value) => setState(() => edgeCurvature = value),
                  ),
                ],
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: _canConnectNodes() ? _connectNodes : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('CONECTAR NODOS', style: TextStyle(fontSize: 16)),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 15),
          
          // ALGORITMO GENÉTICO CON PARÁMETROS
          _buildControlCard(
            'ALGORITMO GENÉTICO AVANZADO',
            Column(
              children: [
                ElevatedButton(
                  onPressed: nodes.length >= 3 && !isSolving ? _solveTSP : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: isSolving 
                      ? const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(color: Colors.white),
                            SizedBox(width: 10),
                            Text('PROCESANDO...', style: TextStyle(fontSize: 16)),
                          ],
                        )
                      : const Text('EJECUTAR ALGORITMO GENÉTICO', style: TextStyle(fontSize: 16)),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _clearAll,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('LIMPIAR TODO'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: optimalRoute != null ? _animateRoute : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('ANIMAR RUTA'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 15),
          
          // INFORMACIÓN DETALLADA
          _buildControlCard(
            'INFORMACIÓN Y ESTADÍSTICAS',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Nodos: ${nodes.length}', style: const TextStyle(fontSize: 14)),
                Text('Aristas: ${edges.length}', style: const TextStyle(fontSize: 14)),
                Text('Aristas curvas: ${edges.where((e) => e.isCurved).length}', style: const TextStyle(fontSize: 14)),
                if (optimalRoute != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '✅ RUTA ÓPTIMA ENCONTRADA',
                          style: TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'Distancia total: ${optimalDistance?.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 13, color: Colors.green),
                        ),
                        Text(
                          'Recorrido: ${optimalRoute!.map((node) => node.name).join(' → ')} → ${optimalRoute!.first.name}',
                          style: const TextStyle(fontSize: 12, color: Colors.green),
                        ),
                        if (_animationController.isAnimating) ...[
                          const SizedBox(height: 5),
                          LinearProgressIndicator(
                            value: _animation.value,
                            backgroundColor: Colors.grey[300],
                            valueColor: const AlwaysStoppedAnimation<Color>(Colors.green),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
                if (nodes.length < 3 && nodes.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  const Text(
                    '⚠️ Se necesitan al menos 3 nodos para resolver el TSP',
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard(String title, Widget child) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.blue),
            ),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }

  bool _canConnectNodes() {
    return selectedFrom.isNotEmpty && 
            selectedTo.isNotEmpty && 
            selectedFrom != selectedTo;
  }

  void _addNode() {
    setState(() {
      nodes.add(Node(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: String.fromCharCode(65 + nodeCounter),
        x: 150 + nodes.length * 60,
        y: 150 + nodes.length * 40,
      ));
      nodeCounter++;
    });
  }

  void _connectNodes() {
    if (!_canConnectNodes()) return;
    
    setState(() {
      Node from = nodes.firstWhere((node) => node.name == selectedFrom);
      Node to = nodes.firstWhere((node) => node.name == selectedTo);
      
      double weight;
      if (weightController.text.isEmpty) {
        weight = from.distanceTo(to);
      } else {
        weight = double.tryParse(weightController.text) ?? from.distanceTo(to);
      }
      
      edges.add(Edge(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        from: from,
        to: to,
        weight: weight,
        isCurved: edgeIsCurved,
        curvature: edgeCurvature,
      ));
      
      // Limpiar selección
      selectedFrom = '';
      selectedTo = '';
      weightController.clear();
      edgeIsCurved = false;
      edgeCurvature = 0.5;
    });
  }

  Future<void> _solveTSP() async {
    setState(() {
      isSolving = true;
      optimalRoute = null;
      optimalDistance = null;
      _animatedRoute = [];
      _animationController.reset();
    });
    
    // Simular procesamiento del algoritmo genético
    await Future.delayed(const Duration(seconds: 2));
    
    setState(() {
      GeneticAlgorithm ga = GeneticAlgorithm(nodes: nodes, edges: edges);
      optimalRoute = ga.findBestRoute();
      optimalDistance = _calculateRouteDistance(optimalRoute!);
      isSolving = false;
    });
    
    // Iniciar animación automáticamente
    _animateRoute();
  }

  void _animateRoute() {
    if (optimalRoute != null) {
      _animationController.reset();
      _animationController.forward();
    }
  }

  double _calculateRouteDistance(List<Node> route) {
    if (route.length < 2) return 0;
    double total = 0;
    for (int i = 0; i < route.length; i++) {
      Node from = route[i];
      Node to = route[(i + 1) % route.length];
      total += from.distanceTo(to);
    }
    return total;
  }

  void _clearAll() {
    setState(() {
      nodes.clear();
      edges.clear();
      optimalRoute = null;
      optimalDistance = null;
      nodeCounter = 0;
      selectedFrom = '';
      selectedTo = '';
      weightController.clear();
      edgeIsCurved = false;
      edgeCurvature = 0.5;
      _animatedRoute = [];
      _animationController.reset();
    });
  }
}

class _NodePainter extends CustomPainter {
  final Node node;
  final bool isInOptimalRoute;

  const _NodePainter({
    required this.node,
    required this.isInOptimalRoute,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    Path nodePath = _createNodeShape(center, 20, node.shapeType);
    
    final nodePaint = Paint()
      ..color = isInOptimalRoute ? Colors.green : node.color
      ..style = PaintingStyle.fill;

    canvas.drawPath(nodePath, nodePaint);
    
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawPath(nodePath, borderPaint);
    
    // Texto del nodo
    final textPainter = TextPainter(
      text: TextSpan(
        text: node.name,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    final textOffset = Offset(
      center.dx - textPainter.width / 2,
      center.dy - textPainter.height / 2,
    );
    
    textPainter.paint(canvas, textOffset);
  }

  Path _createNodeShape(Offset center, double size, int shapeType) {
    switch (shapeType) {
      case 0: // Círculo
        return Path()..addOval(Rect.fromCircle(center: center, radius: size));
      case 1: // Cuadrado
        return Path()..addRect(Rect.fromCenter(center: center, width: size * 2, height: size * 2));
      case 2: // Triángulo
        return Path()
          ..moveTo(center.dx, center.dy - size)
          ..lineTo(center.dx - size, center.dy + size)
          ..lineTo(center.dx + size, center.dy + size)
          ..close();
      case 3: // Estrella/Personalizado
        return Path()
          ..moveTo(center.dx, center.dy - size)
          ..lineTo(center.dx + size * 0.3, center.dy - size * 0.3)
          ..lineTo(center.dx + size, center.dy)
          ..lineTo(center.dx + size * 0.3, center.dy + size * 0.3)
          ..lineTo(center.dx, center.dy + size)
          ..lineTo(center.dx - size * 0.3, center.dy + size * 0.3)
          ..lineTo(center.dx - size, center.dy)
          ..lineTo(center.dx - size * 0.3, center.dy - size * 0.3)
          ..close();
      default:
        return Path()..addOval(Rect.fromCircle(center: center, radius: size));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class _GraphPainter extends CustomPainter {
  final List<Node> nodes;
  final List<Edge> edges;
  final List<Node> optimalRoute;

  const _GraphPainter({
    required this.nodes,
    required this.edges,
    required this.optimalRoute,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Dibujar aristas normales
    for (final edge in edges) {
      final paint = Paint()
        ..color = Colors.grey
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      if (edge.isCurved) {
        // Arista curva con control de pronunciación
        _drawCurvedEdge(canvas, edge, paint);
      } else {
        // Arista recta
        canvas.drawLine(Offset(edge.from.x, edge.from.y), Offset(edge.to.x, edge.to.y), paint);
      }
      
      // Dibujar peso
      _drawWeight(canvas, edge, edge.isCurved);
    }
    
    // Dibujar ruta óptima animada
    if (optimalRoute.length > 1) {
      final paint = Paint()
        ..color = Colors.green
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      final path = Path();
      path.moveTo(optimalRoute.first.x, optimalRoute.first.y);
      
      for (int i = 1; i < optimalRoute.length; i++) {
        path.lineTo(optimalRoute[i].x, optimalRoute[i].y);
      }
      
      // Solo cerrar el ciclo si tenemos todos los nodos
      if (optimalRoute.length == nodes.length) {
        path.lineTo(optimalRoute.first.x, optimalRoute.first.y);
      }
      
      canvas.drawPath(path, paint);
      
      // Resaltar nodos de la ruta óptima
      for (final node in optimalRoute) {
        final highlightPaint = Paint()
          ..color = Colors.green.withOpacity(0.3)
          ..style = PaintingStyle.fill;
        
        canvas.drawCircle(Offset(node.x, node.y), 30, highlightPaint);
      }
    }
  }

  void _drawCurvedEdge(Canvas canvas, Edge edge, Paint paint) {
    final path = Path();
    path.moveTo(edge.from.x, edge.from.y);
    
    // Calcular punto de control para la curva Bézier
    final midX = (edge.from.x + edge.to.x) / 2;
    final midY = (edge.from.y + edge.to.y) / 2;
    
    // Calcular dirección perpendicular
    final dx = edge.to.x - edge.from.x;
    final dy = edge.to.y - edge.from.y;
    final distance = sqrt(dx * dx + dy * dy);
    
    // Control de pronunciación basado en la curvatura
    final curvatureFactor = edge.curvature * distance * 0.5;
    
    // Punto de control perpendicular
    final controlX = midX + (-dy) * curvatureFactor / distance;
    final controlY = midY + dx * curvatureFactor / distance;
    
    path.quadraticBezierTo(controlX, controlY, edge.to.x, edge.to.y);
    canvas.drawPath(path, paint);
  }

  void _drawWeight(Canvas canvas, Edge edge, bool isCurved) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: edge.weight.toStringAsFixed(1),
        style: const TextStyle(
          color: Colors.black,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    
    Offset textPosition;
    if (isCurved) {
      // Para aristas curvas, posicionar en un punto calculado
      final midX = (edge.from.x + edge.to.x) / 2;
      final midY = (edge.from.y + edge.to.y) / 2;
      final dx = edge.to.x - edge.from.x;
      final dy = edge.to.y - edge.from.y;
      final distance = sqrt(dx * dx + dy * dy);
      final curvatureFactor = edge.curvature * distance * 0.3;
      
      textPosition = Offset(
        midX + (-dy) * curvatureFactor / distance - textPainter.width / 2,
        midY + dx * curvatureFactor / distance - textPainter.height / 2,
      );
    } else {
      // Para aristas rectas, posicionar en el centro
      textPosition = Offset(
        (edge.from.x + edge.to.x) / 2 - textPainter.width / 2,
        (edge.from.y + edge.to.y) / 2 - textPainter.height / 2,
      );
    }
    
    // Fondo para el texto
    final backgroundRect = Rect.fromCenter(
      center: textPosition + Offset(textPainter.width / 2, textPainter.height / 2),
      width: textPainter.width + 6,
      height: textPainter.height + 2,
    );
    
    final backgroundPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(backgroundRect, backgroundPaint);
    canvas.drawRect(backgroundRect, Paint()..color = Colors.black..style = PaintingStyle.stroke..strokeWidth = 1);
    
    textPainter.paint(canvas, textPosition);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// --- FALTARÍAN TUS CLASES Node, Edge Y GeneticAlgorithm ---
// --- (Probablemente en tu archivo 'genetic_algorithm.dart') ---

/* // Ejemplo de cómo podrían ser tus otras clases (SOLO si no las tienes)

// (En tu archivo 'genetic_algorithm.dart' o aquí mismo si prefieres)

class Node {
  String id;
  String name;
  double x, y;
  Color color;
  int shapeType; // 0: Círculo, 1: Cuadrado, 2: Triángulo, 3: Estrella
  
  final List<Color> _colors = [Colors.blue, Colors.red, Colors.orange, Colors.purple, Colors.teal];
  
  Node({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.color = Colors.blue,
    this.shapeType = 0,
  });

  double distanceTo(Node other) {
    final dx = x - other.x;
    final dy = y - other.y;
    return sqrt(dx * dx + dy * dy) / 10.0; // Dividir para pesos más manejables
  }

  void changeShape() {
    shapeType = (shapeType + 1) % 4;
  }
  
  void changeColor() {
    int currentIndex = _colors.indexOf(color);
    int nextIndex = (currentIndex + 1) % _colors.length;
    color = _colors[nextIndex];
  }
}

class Edge {
  String id;
  Node from;
  Node to;
  double weight;
  bool isCurved;
  double curvature;
  
  Edge({
    required this.id,
    required this.from,
    required this.to,
    required this.weight,
    this.isCurved = false,
    this.curvature = 0.5,
  });
}

class GeneticAlgorithm {
  final List<Node> nodes;
  final List<Edge> edges;
  
  // Parámetros del AG (ajusta estos valores)
  final int populationSize = 100;
  final int generations = 200;
  final double mutationRate = 0.05;
  final int tournamentSize = 5;

  GeneticAlgorithm({required this.nodes, required this.edges});

  List<Node> findBestRoute() {
    if (nodes.length < 3) return nodes;

    // --- Implementación simple de Algoritmo Genético ---
    // (Esta es una simulación básica, la tuya puede ser más compleja)
    
    // 1. Crear población inicial
    List<List<Node>> population = [];
    for (int i = 0; i < populationSize; i++) {
      List<Node> newRoute = List.from(nodes)..shuffle();
      population.add(newRoute);
    }

    // Simular generaciones (en un caso real, esto sería asíncrono)
    for (int gen = 0; gen < generations; gen++) {
      List<List<Node>> newPopulation = [];

      // Guardar el mejor
      population.sort((a, b) => _getRouteDistance(a).compareTo(_getRouteDistance(b)));
      newPopulation.add(population.first);
      
      // Crossover y Mutación
      while (newPopulation.length < populationSize) {
        // Selección (Torneo)
        List<Node> parent1 = _tournamentSelection(population);
        List<Node> parent2 = _tournamentSelection(population);

        // Crossover
        List<Node> child = _crossover(parent1, parent2);
        
        // Mutación
        _mutate(child);
        
        newPopulation.add(child);
      }
      population = newPopulation;
    }

    // Devolver el mejor de la última generación
    population.sort((a, b) => _getRouteDistance(a).compareTo(_getRouteDistance(b)));
    return population.first;
  }
  
  List<Node> _tournamentSelection(List<List<Node>> population) {
    List<List<Node>> tournament = [];
    final random = Random();
    for (int i = 0; i < tournamentSize; i++) {
      tournament.add(population[random.nextInt(population.length)]);
    }
    tournament.sort((a, b) => _getRouteDistance(a).compareTo(_getRouteDistance(b)));
    return tournament.first;
  }
  
  List<Node> _crossover(List<Node> parent1, List<Node> parent2) {
    final random = Random();
    int start = random.nextInt(parent1.length);
    int end = random.nextInt(parent1.length - start) + start;
    
    List<Node> child = List.filled(parent1.length, parent1.first, growable: true); // Placeholder
    List<Node> parent1Segment = parent1.sublist(start, end + 1);
    
    // Copiar segmento
    for (int i = 0; i < parent1Segment.length; i++) {
      child[start + i] = parent1Segment[i];
    }
    
    // Copiar nodos restantes de parent2
    int childIndex = 0;
    for (Node node in parent2) {
      if (childIndex == start) {
        childIndex = end + 1;
      }
      if (!parent1Segment.contains(node)) {
        if (childIndex < child.length) {
          child[childIndex] = node;
          childIndex++;
        }
      }
    }
    // Rellenar si faltan (esto es un fix rápido, la lógica de crossover debe ser robusta)
    List<Node> missingNodes = List.from(nodes);
    child.forEach((node) { missingNodes.remove(node); });
    for(int i = 0; i < child.length; i++) {
        if(child[i] == parent1.first && !parent1Segment.contains(parent1.first)) { // Reemplazar placeholders
            if(missingNodes.isNotEmpty) {
              child[i] = missingNodes.removeLast();
            }
        }
    }
    
    // Limpieza final
    if (Set.from(child).length != nodes.length) {
      return List.from(parent1)..shuffle(); // Fallback
    }

    return child;
  }
  
  void _mutate(List<Node> route) {
    final random = Random();
    if (random.nextDouble() < mutationRate) {
      int index1 = random.nextInt(route.length);
      int index2 = random.nextInt(route.length);
      
      Node temp = route[index1];
      route[index1] = route[index2];
      route[index2] = temp;
    }
  }

  double _getRouteDistance(List<Node> route) {
    if (route.length < 2) return 0;
    double total = 0;
    for (int i = 0; i < route.length; i++) {
      Node from = route[i];
      Node to = route[(i + 1) % route.length];
      
      // Buscar arista específica o usar distancia euclidiana
      Edge? edge = _findEdge(from, to);
      total += edge?.weight ?? from.distanceTo(to);
    }
    return total;
  }
  
  Edge? _findEdge(Node n1, Node n2) {
    try {
      return edges.firstWhere((e) => (e.from == n1 && e.to == n2) || (e.from == n2 && e.to == n1));
    } catch (e) {
      return null;
    }
  }
}
*/