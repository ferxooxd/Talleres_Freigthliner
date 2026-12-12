import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/dashboard_header.dart';
import '../client/widgets/agendamiento_cliente.dart';
import '../client/widgets/comentarios_cliente.dart';
import '../client/widgets/vehiculo_cliente.dart';

class ClientDashboardScreen extends StatefulWidget {
  final int? bookingId;
  final int? orderId;

  const ClientDashboardScreen({super.key, this.bookingId, this.orderId});

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    // Deep-link desde notificación: ir directo a Agendamiento
    _currentIndex =
        (widget.bookingId != null || widget.orderId != null) ? 0 : 1;
  }

  @override
  void didUpdateWidget(covariant ClientDashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.bookingId != oldWidget.bookingId ||
        widget.orderId != oldWidget.orderId) {
      setState(() {
        _currentIndex =
            (widget.bookingId != null || widget.orderId != null) ? 0 : _currentIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ScheduleTab(
        focusBookingId: widget.bookingId,
        focusOrderId: widget.orderId,
      ),
      const VehiclesTab(),
      const CommentsTab(),
    ];
    
    final initials = context.watch<AuthProvider>().initials;

    return Scaffold(
      backgroundColor: AppTheme.bgColor(context),
      body: SafeArea(
        child: Column(
          children: [
            DashboardHeader(
              role: 'Cliente',
              avatarText: initials,
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: pages[_currentIndex],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _ClientBottomNav(
        currentIndex: _currentIndex,
        onChanged: (index) => setState(() => _currentIndex = index),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/chat', extra: {
            'contactId': 'admin', // En el backend, esto se resuelve automáticamente al ID del administrador.
            'contactName': 'Administrador',
          });
        },
        backgroundColor: AppTheme.green,
        child: const Icon(Icons.chat_rounded, color: Colors.black),
      ),
    );
  }
}

class _ClientBottomNav extends StatelessWidget {
  const _ClientBottomNav({
    required this.currentIndex,
    required this.onChanged,
  });

  final int currentIndex;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final items = [
      const _ClientNavItem(
        label: 'Agendamiento',
        icon: Icons.calendar_month_rounded,
      ),
      const _ClientNavItem(
        label: 'Vehiculos',
        icon: Icons.directions_car_filled_rounded,
      ),
      const _ClientNavItem(
        label: 'Comentarios',
        icon: Icons.star_rounded,
      ),
    ];

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: AppTheme.navBarColor(context),
          border: Border(
            top: BorderSide(color: AppTheme.borderColor(context), width: 1),
          ),
        ),
        child: Row(
          children: List.generate(items.length, (index) {
            final selected = currentIndex == index;
            final item = items[index];

            return Expanded(
              child: InkWell(
                onTap: () => onChanged(index),
                borderRadius: BorderRadius.circular(14),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  height: 58,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: selected ? AppTheme.greenBg : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected ? AppTheme.borderGreen : Colors.transparent,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        item.icon,
                        color: selected ? AppTheme.green : AppTheme.textMutedColor(context),
                        size: 23,
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          item.label,
                          maxLines: 1,
                          style: GoogleFonts.dmSans(
                            color:
                                selected ? AppTheme.green : AppTheme.textMutedColor(context),
                            fontSize: 12,
                            fontWeight:
                                selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _ClientNavItem {
  const _ClientNavItem({
    required this.label,
    required this.icon,
  });

  final String label;
  final IconData icon;
}
