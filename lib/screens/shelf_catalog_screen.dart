//este lo pase tal cual


import 'package:flutter/material.dart';
import '../models/order.dart';
import '../models/shelf.dart';

class ShelfCatalogScreen extends StatefulWidget {
  final List<Shelf> shelves;
  final List<Order> orders;
  final Function(String orderId) onNavigateToOrderDetail;

  const ShelfCatalogScreen({
    super.key,
    required this.shelves,
    required this.orders,
    required this.onNavigateToOrderDetail,
  });

  @override
  State<ShelfCatalogScreen> createState() =>
      _ShelfCatalogScreenState();
}

class _ShelfCatalogScreenState
    extends State<ShelfCatalogScreen> {

  void openShelf(Shelf shelf) {
    final activeOrders = widget.orders.where(
      (o) =>
          o.shelfAssignment == shelf.id &&
          o.status != "Entregado",
    ).toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * .75,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [

              Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Estante ${shelf.id}",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "Prendas almacenadas",
                      ),
                    ],
                  ),

                  IconButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close),
                  )
                ],
              ),

              const SizedBox(height: 15),

              Expanded(
                child: activeOrders.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisSize:
                              MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.layers,
                              size: 60,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Este estante está vacío",
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount:
                            activeOrders.length,
                        itemBuilder:
                            (context, index) {
                          final ord =
                              activeOrders[index];

                          return Card(
                            child: ListTile(
                              title: Text(
                                ord.title,
                                style:
                                    const TextStyle(
                                  fontWeight:
                                      FontWeight
                                          .bold,
                                ),
                              ),
                              subtitle: Text(
                                "Cliente: ${ord.clientName}",
                              ),
                              trailing:
                                  const Icon(
                                Icons
                                    .arrow_forward_ios,
                                size: 16,
                              ),
                              onTap: () {
                                Navigator.pop(
                                    context);

                                widget
                                    .onNavigateToOrderDetail(
                                  ord.id,
                                );
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color statusColor(String status) {
    switch (status) {
      case "Open":
        return Colors.green;
      case "Near Full":
        return Colors.orange;
      case "Full":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
  Widget _statChip(
  String text,
  Color textColor,
  Color bg,
) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 18,
      vertical: 12,
    ),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Text(
      text,
      style: TextStyle(
        color: textColor,
        fontWeight: FontWeight.bold,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final totalShelves =
        widget.shelves.length;

    final availableCount = widget.shelves
        .where((s) => s.status == "Open")
        .length;

    final nearCount = widget.shelves
        .where((s) => s.status == "Near Full")
        .length;

    final fullCount = widget.shelves
        .where((s) => s.status == "Full")
        .length;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,

      floatingActionButton:
          FloatingActionButton.extended(
        backgroundColor: const Color(0xff4F46E5),
        foregroundColor: Colors.white,
        onPressed: () {
          ScaffoldMessenger.of(context)
              .showSnackBar(
            const SnackBar(
              content: Text(
                "¡Función disponible en versión Pro!",
              ),
            ),
          );
        },
        icon: const Icon(Icons.grid_view),
        label: const Text(
          "Agregar Estante",
        ),
      ),

      body: SafeArea(
        child: Column(
          children: [

            /// HEADER
            Container(
  width: double.infinity,
  padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
  decoration: const BoxDecoration(
    color: Colors.white,
    border: Border(
      bottom: BorderSide(
        color: Color(0xffE5E7EB),
      ),
    ),
  ),
  child: const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [

      Text(
        "Organizador de Estantes",
        style: TextStyle(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: Color(0xff0F172A),
        ),
      ),

      SizedBox(height: 6),

      Text(
        "Control de almacenamiento de prendas del taller",
        style: TextStyle(
          fontSize: 16,
          color: Color(0xff94A3B8),
        ),
      ),
    ],
  ),
),

            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.all(16),
                child: Column(
                  children: [

                    /// RESUMEN
                    Wrap(
  spacing: 12,
  runSpacing: 12,
  children: [

    _statChip(
      "ESTANTES TOTALES: $totalShelves",
      const Color(0xff4F46E5),
      const Color(0xffEEF2FF),
    ),

    _statChip(
      "DISPONIBLES: $availableCount",
      const Color(0xff15803D),
      const Color(0xffDCFCE7),
    ),

    _statChip(
      "CASI LLENOS: $nearCount",
      const Color(0xffD97706),
      const Color(0xffFEF3C7),
    ),

    _statChip(
      "SATURADOS: $fullCount",
      const Color(0xffDC2626),
      const Color(0xffFEE2E2),
    ),
  ],
),

                    const SizedBox(height: 16),

                    Container(
  width: double.infinity,
  padding: const EdgeInsets.all(22),

  decoration: BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(24),
    border: Border.all(
      color: const Color(0xffE5E7EB),
    ),
  ),

  child: const Text(
    "💡 Puedes pulsar sobre cualquier estante del taller para visualizar las prendas asignadas.",
    style: TextStyle(
      fontSize: 16,
      color: Color(0xff64748B),
    ),
  ),
),

                    const SizedBox(height: 16),

                    GridView.builder(
                      shrinkWrap: true,
                      physics:
                          const NeverScrollableScrollPhysics(),
                      itemCount:
                          widget.shelves.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        crossAxisSpacing:
                            12,
                        mainAxisSpacing:
                            12,
                        childAspectRatio:
                            1.05,
                      ),
                      itemBuilder:
                          (context, index) {

                        final shelf =
                            widget.shelves[index];

                        final usagePercent =
                            shelf.garmentsCount /
                                shelf.capacity;

                        return InkWell(
                          onTap: () =>
                              openShelf(
                                  shelf),
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      18),
                          child: Container(
  padding: const EdgeInsets.all(20),

  decoration: BoxDecoration(
    color: Colors.white,

    borderRadius: BorderRadius.circular(28),

    border: Border.all(
      color: const Color(0xffE5E7EB),
    ),

    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(.04),
        blurRadius: 12,
        offset: const Offset(0, 4),
      )
    ],
  ),

  child: Column(
    crossAxisAlignment:
        CrossAxisAlignment.start,
    children: [

      Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [

          Text(
            shelf.id,
            style: const TextStyle(
              fontSize: 42,
              fontWeight: FontWeight.bold,
              color: Color(0xff0F172A),
            ),
          ),

          Container(
            padding:
                const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: statusColor(
                shelf.status,
              ).withOpacity(.12),
              borderRadius:
                  BorderRadius.circular(30),
            ),
            child: Text(
              shelf.status.toUpperCase(),
              style: TextStyle(
                color: statusColor(
                  shelf.status,
                ),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),

      const SizedBox(height: 25),

      Text(
        "Capacidad",
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 16,
        ),
      ),

      const SizedBox(height: 8),

      Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween,
        children: [

          const SizedBox(),

          Text(
            "${shelf.garmentsCount}/${shelf.capacity} prendas",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),

      const SizedBox(height: 12),

      ClipRRect(
        borderRadius:
            BorderRadius.circular(20),
        child: LinearProgressIndicator(
          value: usagePercent,
          minHeight: 12,
          color: statusColor(
            shelf.status,
          ),
          backgroundColor:
              Colors.grey.shade200,
        ),
      ),

      const Spacer(),

      Divider(
        color: Colors.grey.shade200,
      ),

      Text(
        shelf.lastActivity,
        style: TextStyle(
          color: Colors.grey.shade500,
          fontSize: 15,
        ),
      ),
    ],
  ),
),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}