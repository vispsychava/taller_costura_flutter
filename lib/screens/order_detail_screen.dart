//este lo pase tal cual

import 'package:flutter/material.dart';
import '../models/order.dart';

class OrderDetailScreen extends StatefulWidget {
  final Order order;

  const OrderDetailScreen({
    super.key,
    required this.order,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late double paymentAmount;

  @override
  void initState() {
    super.initState();
    paymentAmount = widget.order.balanceDue;
  }

  void _showPaymentModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Registrar Pago',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 20),

              TextField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Monto',
                  border: OutlineInputBorder(),
                ),
                onChanged: (value) {
                  paymentAmount =
                      double.tryParse(value) ?? widget.order.balanceDue;
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Pago registrado: \$${paymentAmount.toStringAsFixed(2)}',
                      ),
                    ),
                  );
                },
                child: const Text('Confirmar Pago'),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  Widget infoCard({
    required String title,
    required Widget child,
    required IconData icon,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.indigo),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(),

            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ficha Técnica',
        ),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: order.balanceDue > 0
                  ? ElevatedButton.icon(
                      onPressed: _showPaymentModal,
                      icon: const Icon(Icons.attach_money),
                      label: const Text("Registrar Pago"),
                    )
                  : ElevatedButton.icon(
                      onPressed: null,
                      icon: const Icon(Icons.check_circle),
                      label: const Text("Cobro Completado"),
                    ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.history),
                label: const Text("Estado"),
              ),
            ),
          ],
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// CABECERA
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Chip(
                      label: Text(order.status),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      order.id,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    Text(
                      "Entrega: ${order.expectedDeliveryDate}",
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            /// CLIENTE
            infoCard(
              title: "Información del Cliente",
              icon: Icons.person,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundImage:
                        NetworkImage(order.clientAvatar),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    order.clientName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  Text(order.clientPhone),
                  Text(order.clientEmail),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// PRENDA
            infoCard(
              title: "Detalles de la Prenda",
              icon: Icons.description,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(order.description),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// FINANZAS
            infoCard(
              title: "Acuerdo Financiero",
              icon: Icons.attach_money,
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      const Text("Total"),
                      Text("\$${order.totalAmount}"),
                    ],
                  ),
                  Column(
                    children: [
                      const Text("Anticipo"),
                      Text("\$${order.advancePaid}"),
                    ],
                  ),
                  Column(
                    children: [
                      const Text("Saldo"),
                      Text("\$${order.balanceDue}"),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// MEDIDAS
            infoCard(
              title: "Mediciones",
              icon: Icons.straighten,
              child: GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                childAspectRatio: 2.2,
                children: [
                  _measure(
                    "Busto",
                    order.measurements.bust ?? "-",
                  ),
                  _measure(
                    "Cintura",
                    order.measurements.waist ?? "-",
                  ),
                  _measure(
                    "Cadera",
                    order.measurements.hips ?? "-",
                  ),
                  _measure(
                    "Largo",
                    order.measurements.length ?? "-",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            /// HISTORIAL
            infoCard(
              title: "Actividad Reciente",
              icon: Icons.history,
              child: ListView.builder(
                shrinkWrap: true,
                physics:
                    const NeverScrollableScrollPhysics(),
                itemCount: order.activityHistory.length,
                itemBuilder: (context, index) {
                  final h = order.activityHistory[index];

                  return ListTile(
                    leading: const Icon(
                      Icons.circle,
                      size: 12,
                      color: Colors.indigo,
                    ),
                    title: Text(h.title),
                    subtitle: Text(
                      "${h.description}\n${h.date} ${h.time}",
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _measure(String label, String value) {
    return Card(
      child: Center(
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Text(label),
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}