import 'dart:math';
import 'dart:ui';

class Node {
  String id;
  String name;
  double x, y;
  int shapeType;
  Color color;
  
  Node({
    required this.id,
    required this.name,
    required this.x,
    required this.y,
    this.shapeType = 0,
    this.color = const Color(0xFF2196F3), // Azul por defecto
  });
  
  double distanceTo(Node other) {
    return sqrt(pow(x - other.x, 2) + pow(y - other.y, 2));
  }
  
  void changeShape() {
    shapeType = (shapeType + 1) % 4;
  }
  
  void changeColor() {
    final colors = [
      const Color(0xFF2196F3), // Azul
      const Color(0xFFF44336), // Rojo
      const Color(0xFF4CAF50), // Verde
      const Color(0xFFFF9800), // Naranja
      const Color(0xFF9C27B0), // Púrpura
      const Color(0xFFE91E63), // Rosa
    ];
    
    int currentIndex = colors.indexWhere((c) => c.value == color.value);
    if (currentIndex == -1) currentIndex = 0;
    color = colors[(currentIndex + 1) % colors.length];
  }
  
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Node && runtimeType == other.runtimeType && id == other.id;
  
  @override
  int get hashCode => id.hashCode;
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
  List<Node> nodes;
  List<Edge> edges;
  int populationSize;
  double mutationRate;
  int maxGenerations;
  
  GeneticAlgorithm({
    required this.nodes,
    required this.edges,
    this.populationSize = 100,
    this.mutationRate = 0.01,
    this.maxGenerations = 1000,
  });
  
  double getDistance(Node a, Node b) {
    for (var edge in edges) {
      if ((edge.from == a && edge.to == b) || (edge.from == b && edge.to == a)) {
        return edge.weight;
      }
    }
    return a.distanceTo(b);
  }
  
  double calculateTotalDistance(List<Node> route) {
    double total = 0;
    for (int i = 0; i < route.length; i++) {
      Node from = route[i];
      Node to = route[(i + 1) % route.length];
      total += getDistance(from, to);
    }
    return total;
  }
  
  List<List<Node>> initializePopulation() {
    List<List<Node>> population = [];
    Random random = Random();
    
    for (int i = 0; i < populationSize; i++) {
      List<Node> individual = List.from(nodes);
      
      for (int j = individual.length - 1; j > 0; j--) {
        int k = random.nextInt(j + 1);
        Node temp = individual[j];
        individual[j] = individual[k];
        individual[k] = temp;
      }
      
      population.add(individual);
    }
    return population;
  }
  
  List<Node> crossover(List<Node> parent1, List<Node> parent2) {
    Random random = Random();
    int start = random.nextInt(parent1.length);
    int end = random.nextInt(parent1.length - start) + start;
    
    List<Node> child = List<Node>.filled(parent1.length, parent1[0]);
    Set<Node> used = <Node>{};
    
    for (int i = start; i <= end; i++) {
      child[i] = parent1[i];
      used.add(parent1[i]);
    }
    
    int currentIndex = 0;
    for (int i = 0; i < parent2.length; i++) {
      if (!used.contains(parent2[i])) {
        while (currentIndex >= start && currentIndex <= end) {
          currentIndex++;
        }
        if (currentIndex < child.length) {
          child[currentIndex] = parent2[i];
          currentIndex++;
        }
      }
    }
    
    return child;
  }
  
  void mutate(List<Node> individual) {
    Random random = Random();
    if (random.nextDouble() < mutationRate) {
      int index1 = random.nextInt(individual.length);
      int index2 = random.nextInt(individual.length);
      
      Node temp = individual[index1];
      individual[index1] = individual[index2];
      individual[index2] = temp;
    }
  }
  
  List<Node> findBestRoute() {
    if (nodes.length < 3) return nodes;
    
    List<List<Node>> population = initializePopulation();
    List<Node> bestRoute = List.from(population.first);
    double bestDistance = calculateTotalDistance(bestRoute);
    
    for (int generation = 0; generation < maxGenerations; generation++) {
      population.sort((a, b) => calculateTotalDistance(a).compareTo(calculateTotalDistance(b)));
      
      double currentBest = calculateTotalDistance(population.first);
      if (currentBest < bestDistance) {
        bestDistance = currentBest;
        bestRoute = List.from(population.first);
      }
      
      List<List<Node>> newPopulation = [];
      
      int eliteCount = (populationSize * 0.1).round();
      newPopulation.addAll(population.sublist(0, eliteCount));
      
      while (newPopulation.length < populationSize) {
        List<Node> parent1 = _selectParent(population);
        List<Node> parent2 = _selectParent(population);
        List<Node> child = crossover(parent1, parent2);
        mutate(child);
        newPopulation.add(child);
      }
      
      population = newPopulation;
    }
    
    return bestRoute;
  }
  
  List<Node> _selectParent(List<List<Node>> population) {
    Random random = Random();
    int tournamentSize = 5;
    List<List<Node>> tournament = [];
    
    for (int i = 0; i < tournamentSize; i++) {
      tournament.add(population[random.nextInt(population.length)]);
    }
    
    tournament.sort((a, b) => calculateTotalDistance(a).compareTo(calculateTotalDistance(b)));
    return tournament.first;
  }
}