import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/reminder.dart';
import 'new_order_screen.dart';
import '../models/shelf.dart';
import 'orders_screen.dart';
import 'shelf_catalog_screen.dart';
import 'settings_screen.dart';
import 'reminders_screen.dart'; // Importar RemindersScreen

class DashboardScreen extends StatefulWidget {
  final List<Order> orders;
  final List<Reminder> reminders;
  final List<Shelf> shelves;

  const DashboardScreen({
    super.key,
    required this.orders,
    required this.reminders,
    required this.shelves,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int notificationsCount = 3;
  String searchQuery = '';

  List<Reminder> get upcomingReminders {
    final sorted = List<Reminder>.from(widget.reminders);
    sorted.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    return sorted.take(3).toList();
  }

  /// Función para navegar a OrdersView con un filtro específico
  void _navigateToOrdersWithFilter(String filter) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrdersView(
          orders: widget.orders,
          onNavigate: (screen, [orderId]) {
            print("Pantalla: $screen");
            if (orderId != null) {
              print("Pedido: $orderId");
            }
          },
          initialFilter: filter,
        ),
      ),
    );
  }

  /// Función para navegar a RemindersScreen
  void _navigateToReminders() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RemindersScreen(
          reminders: widget.reminders,
          onAddReminder: (title, client) {
            // Aquí va la lógica para agregar un recordatorio
            print("Agregar recordatorio: $title - $client");
          },
          onCheckReminder: (id) {
            // Aquí va la lógica para marcar un recordatorio como completado
            print("Completar recordatorio: $id");
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = widget.orders
        .where((o) => o.status == 'Sin empezar')
        .length;

    final processCount = widget.orders
        .where((o) => o.status == 'En proceso')
        .length;

    final finishedCount = widget.orders
        .where((o) => o.status == 'Terminado')
        .length;

    final deliveredCount = widget.orders
        .where((o) => o.status == 'Entregado')
        .length;

    return Scaffold(
      backgroundColor: const Color(0xffF8FAFC),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewOrderScreen(
                shelves: widget.shelves,
              ),
            ),
          );
        },
        backgroundColor: const Color(0xff6D3EFF),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// HEADER
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        "Buenos días, Doña Tere",
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w800,
                          color: Color(0xff102A43),
                        ),
                      ),
                      Text(
                        "¡Lista para un día creativo en el taller!",
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xff64748B),
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      /// NOTIFICACIONES
                      Stack(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.notifications_none, size: 28),
                            onPressed: () {},
                          ),
                          Positioned(
                            right: 10,
                            top: 10,
                            child: Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                color: Color(0xff8B5CF6),
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),

                      /// CONFIGURACIÓN
                      IconButton(
                        icon: const Icon(Icons.settings_outlined, size: 28),
                        color: const Color(0xff64748B),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              /// BARRA DE BÚSQUEDA
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ],
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: "Buscar cliente o pedido...",
                    hintStyle: TextStyle(
                      color: Colors.grey.shade400,
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: Color(0xff829AB1),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                  ),
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),

              /// MÉTRICAS - Ahora con navegación
              Wrap(
                spacing: 16,
                runSpacing: 16,
                children: [
                  _metricCard(
                    "Pendientes",
                    pendingCount.toString(),
                    Icons.access_time,
                    const Color(0xff6366F1),
                    () => _navigateToOrdersWithFilter('Sin empezar'),
                  ),
                  _metricCard(
                    "En Proceso",
                    processCount.toString(),
                    Icons.trending_up,
                    const Color(0xffF59E0B),
                    () => _navigateToOrdersWithFilter('En proceso'),
                  ),
                  _metricCard(
                    "Terminados",
                    finishedCount.toString(),
                    Icons.check_circle,
                    const Color(0xff10B981),
                    () => _navigateToOrdersWithFilter('Terminado'),
                  ),
                  _metricCard(
                    "Entregados",
                    deliveredCount.toString(),
                    Icons.local_shipping,
                    const Color(0xff3B82F6),
                    () => _navigateToOrdersWithFilter('Entregado'),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              /// PANEL DE CONTROL - Con 3 botones
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.05),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Panel de Control",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff102A43),
                        ),
                      ),
                      const SizedBox(height: 20),

                      /// Botones de acción en Grid - 3 botones
                      GridView.count(
                        crossAxisCount: 3,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        children: [
                          _actionButton(
                            "Nuevo Pedido",
                            Icons.add,
                            const Color(0xff6D3EFF),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => NewOrderScreen(
                                    shelves: widget.shelves,
                                  ),
                                ),
                              );
                            },
                            true,
                          ),
                          _actionButton(
                            "Ver Pedidos",
                            Icons.list_alt,
                            const Color(0xff475569),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => OrdersView(
                                    orders: widget.orders,
                                    onNavigate: (screen, [orderId]) {
                                      print("Pantalla: $screen");
                                      if (orderId != null) {
                                        print("Pedido: $orderId");
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                            false,
                          ),
                          _actionButton(
                            "Estantes Taller",
                            Icons.grid_view,
                            const Color(0xff6D3EFF),
                            () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ShelfCatalogScreen(
                                    shelves: widget.shelves,
                                    orders: widget.orders,
                                    onNavigateToOrderDetail: (orderId) {
                                      print("Abrir pedido: $orderId");
                                    },
                                  ),
                                ),
                              );
                            },
                            false,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              /// PRÓXIMOS RECORDATORIOS - Estilo calendario
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(.04),
                      blurRadius: 15,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// TÍTULO - Sin el ícono de calendario
                    const Text(
                      "Próximos Recordatorios",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xff102A43),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    if (upcomingReminders.isEmpty)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Text(
                            "No hay recordatorios pendientes",
                            style: TextStyle(
                              color: Color(0xff829AB1),
                            ),
                          ),
                        ),
                      )
                    else
                      ...upcomingReminders.map((reminder) => _reminderCard(reminder)),
                    
                    const SizedBox(height: 16),
                    Center(
                      child: TextButton(
                        onPressed: _navigateToReminders, // Navegar a RemindersScreen
                        child: const Text(
                          "Ver Calendario Completo →",
                          style: TextStyle(
                            color: Color(0xff6D3EFF),
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricCard(
    String title,
    String value,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: MediaQuery.of(context).size.width / 2 - 24,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: color.withOpacity(.12),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    color: Colors.blueGrey.shade300,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff102A43),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton(
    String text,
    IconData icon,
    Color color,
    VoidCallback onTap,
    bool isPrimary,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isPrimary
              ? const LinearGradient(
                  colors: [
                    Color(0xff6D3EFF),
                    Color(0xff4F2FFF),
                  ],
                )
              : null,
          color: isPrimary ? null : Colors.white,
          border: Border.all(
            color: isPrimary ? Colors.transparent : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.04),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 32,
              color: isPrimary ? Colors.white : color,
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isPrimary
                      ? Colors.white
                      : const Color(0xff23395B),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reminderCard(Reminder reminder) {
    final today = DateTime.now();
    final isToday = reminder.dateTime.year == today.year &&
        reminder.dateTime.month == today.month &&
        reminder.dateTime.day == today.day;
    
    final tomorrow = today.add(const Duration(days: 1));
    final isTomorrow = reminder.dateTime.year == tomorrow.year &&
        reminder.dateTime.month == tomorrow.month &&
        reminder.dateTime.day == tomorrow.day;

    String displayText = reminder.deadlineText;
    Color deadlineColor = const Color(0xff6D3EFF);

    if (isToday) {
      displayText = "HOY";
      deadlineColor = const Color(0xffEF4444);
    } else if (isTomorrow) {
      displayText = "MAÑANA";
      deadlineColor = const Color(0xffF59E0B);
    } else {
      final day = reminder.dateTime.day.toString();
      final month = reminder.dateTime.month.toString();
      displayText = "$day/$month";
      deadlineColor = const Color(0xff6D3EFF);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isToday 
            ? Colors.red.shade50 
            : isTomorrow 
                ? Colors.orange.shade50 
                : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isToday 
              ? Colors.red.shade200 
              : isTomorrow 
                  ? Colors.orange.shade200 
                  : Colors.grey.shade200,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  reminder.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xff102A43),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Cliente: ${reminder.clientName} • ${reminder.time}",
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xff64748B),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: deadlineColor.withOpacity(.12),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              displayText,
              style: TextStyle(
                color: deadlineColor,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}