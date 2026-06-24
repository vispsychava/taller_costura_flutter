import 'package:flutter/material.dart';
import '../models/reminder.dart';
import 'new_order_screen.dart';
import '../models/shelf.dart';

class RemindersScreen extends StatefulWidget {
  final List<Reminder> reminders;
  final Function(String, String) onAddReminder;
  final Function(String) onCheckReminder;
  final List<Shelf> shelves;

  const RemindersScreen({
    super.key,
    required this.reminders,
    required this.onAddReminder,
    required this.onCheckReminder,
    this.shelves = const [],
  });

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool showAddForm = false;

  final TextEditingController taskController = TextEditingController();
  final TextEditingController clientController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  // Función para obtener el nombre del mes - DECLARADA PRIMERO
  String _getMonthName(int month) {
    const months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    return months[month - 1];
  }

  // Función para formatear fecha
  String _formatDate(DateTime date) {
    const weekdays = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes', 'Sábado', 'Domingo'];
    return '${weekdays[date.weekday - 1]}, ${date.day} de ${_getMonthName(date.month)}';
  }

  void submitReminder() {
    if (taskController.text.trim().isEmpty ||
        clientController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    widget.onAddReminder(
      taskController.text,
      clientController.text,
    );

    taskController.clear();
    clientController.clear();
    timeController.clear();

    setState(() {
      showAddForm = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Recordatorio creado con éxito!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// Navegar a NewOrderScreen
  void _navigateToNewOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => NewOrderScreen(
          shelves: widget.shelves,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Obtener la fecha actual
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));

    // Filtrar recordatorios por fecha
    final todayReminders = widget.reminders.where((r) {
      final date = DateTime(r.dateTime.year, r.dateTime.month, r.dateTime.day);
      return date == today && !r.isCompleted;
    }).toList();

    final tomorrowReminders = widget.reminders.where((r) {
      final date = DateTime(r.dateTime.year, r.dateTime.month, r.dateTime.day);
      return date == tomorrow && !r.isCompleted;
    }).toList();

    final futureReminders = widget.reminders.where((r) {
      final date = DateTime(r.dateTime.year, r.dateTime.month, r.dateTime.day);
      return date.isAfter(tomorrow) && !r.isCompleted;
    }).toList();

    final completedReminders = widget.reminders.where((r) => r.isCompleted).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Próximas Entregas',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xff102A43),
                fontSize: 22,
              ),
            ),
            Text(
              'Gestiona tu agenda de costura',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xff64748B),
              ),
            ),
          ],
        ),
        actions: [
          /// BOTÓN "+" - Navega a NewOrderScreen
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: FloatingActionButton.small(
              onPressed: _navigateToNewOrder,
              backgroundColor: const Color(0xff6D3EFF),
              child: const Icon(
                Icons.add,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// FORMULARIO PARA AGREGAR
            if (showAddForm)
              Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          'Nuevo Recordatorio',
                          style: TextStyle(
                            color: Color(0xff6D3EFF),
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextField(
                        controller: taskController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.task),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: clientController,
                        decoration: const InputDecoration(
                          labelText: 'Cliente',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.person),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: timeController,
                        decoration: const InputDecoration(
                          labelText: 'Hora (ej: 16:00)',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.access_time),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                              onPressed: () {
                                setState(() {
                                  showAddForm = false;
                                });
                              },
                              child: const Text('Cancelar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xff6D3EFF),
                                foregroundColor: Colors.white,
                              ),
                              onPressed: submitReminder,
                              child: const Text('Añadir'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

            if (showAddForm) const SizedBox(height: 20),

            /// SIN RECORDATORIOS
            if (widget.reminders.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 80),
                child: Column(
                  children: const [
                    Icon(
                      Icons.inbox,
                      size: 70,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'No hay más entregas pendientes',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      '¡Buen trabajo!',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),

            /// GRUPOS DE RECORDATORIOS - NUEVO DISEÑO
            if (widget.reminders.isNotEmpty)
              Column(
                children: [
                  /// HOY
                  if (todayReminders.isNotEmpty)
                    buildGroup(
                      _formatDate(today), // Usar _formatDate
                      todayReminders.toList(),
                      Colors.red,
                    ),

                  /// MAÑANA
                  if (tomorrowReminders.isNotEmpty)
                    buildGroup(
                      _formatDate(tomorrow), // Usar _formatDate
                      tomorrowReminders.toList(),
                      Colors.orange,
                    ),

                  /// FUTUROS
                  if (futureReminders.isNotEmpty)
                    buildGroup(
                      "Entregas Futuras",
                      futureReminders.toList(),
                      const Color(0xff6D3EFF),
                    ),

                  /// COMPLETADOS
                  if (completedReminders.isNotEmpty)
                    buildGroup(
                      "Completados ✓",
                      completedReminders.toList(),
                      Colors.green,
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget buildGroup(
    String title,
    List<Reminder> reminders,
    Color color,
  ) {
    if (reminders.isEmpty) {
      return const SizedBox();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        /// TÍTULO DEL GRUPO
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: const Color(0xff102A43),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: color.withOpacity(.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  reminders.length.toString(),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        ...reminders.map(
          (r) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: r.isCompleted ? Colors.green.shade200 : Colors.grey.shade100,
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                /// Ícono
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: r.isCompleted 
                        ? Colors.green.withOpacity(.12) 
                        : color.withOpacity(.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    r.isCompleted ? Icons.check : Icons.event_note,
                    color: r.isCompleted ? Colors.green : color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                /// Contenido
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.title,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          decoration: r.isCompleted ? TextDecoration.lineThrough : null,
                          color: r.isCompleted ? Colors.grey : const Color(0xff102A43),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Cliente: ${r.clientName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: r.isCompleted ? Colors.grey.shade500 : const Color(0xff64748B),
                        ),
                      ),
                      if (r.time.isNotEmpty)
                        Text(
                          '${r.time}',
                          style: TextStyle(
                            fontSize: 13,
                            color: r.isCompleted ? Colors.grey.shade400 : const Color(0xff829AB1),
                          ),
                        ),
                    ],
                  ),
                ),
                /// Botón de completar
                if (!r.isCompleted)
                  InkWell(
                    onTap: () {
                      widget.onCheckReminder(r.id);
                    },
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.green.withOpacity(.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        color: Colors.green,
                        size: 28,
                      ),
                    ),
                  ),
                if (r.isCompleted)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 28,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}