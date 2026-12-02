import 'dart:io';

import 'package:cross_file/cross_file.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/service_order_model.dart';
import '../../../models/user_model.dart';
import '../../../providers/admin_provider.dart';

class AdminMechanicOrdersTab extends StatefulWidget {
  const AdminMechanicOrdersTab({super.key});

  @override
  State<AdminMechanicOrdersTab> createState() => _AdminMechanicOrdersTabState();
}

class _AdminMechanicOrdersTabState extends State<AdminMechanicOrdersTab> {
  UserModel? _selectedMechanic;
  String? _selectedMonth; // 'YYYY-MM' o null = todos
  bool _isDownloading = false;

  static const _monthNames = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminProvider>().fetchMechanics();
    });
  }

  List<MapEntry<String, String>> get _monthOptions {
    final options = <MapEntry<String, String>>[
      const MapEntry('', 'Todos los meses'),
    ];
    final now = DateTime.now();
    for (var i = 0; i < 12; i++) {
      final d = DateTime(now.year, now.month - i, 1);
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}';
      options.add(
        MapEntry(key, '${_monthNames[d.month - 1]} ${d.year}'),
      );
    }
    return options;
  }

  void _selectMechanic(UserModel mechanic) {
    setState(() {
      _selectedMechanic = mechanic;
      _selectedMonth = null;
    });
    context.read<AdminProvider>().fetchMechanicOrders(mechanic.idUsuario);
  }

  void _onMonthChanged(String? value) {
    setState(() => _selectedMonth = value);
    if (_selectedMechanic != null) {
      context.read<AdminProvider>().fetchMechanicOrders(
            _selectedMechanic!.idUsuario,
            month: value,
          );
    }
  }

  Future<void> _downloadReport() async {
    final mechanic = _selectedMechanic;
    if (mechanic == null || _isDownloading) return;

    setState(() => _isDownloading = true);
    try {
      final bytes = await context
          .read<AdminProvider>()
          .downloadMechanicOrdersReport(
            mechanic.idUsuario,
            month: _selectedMonth,
          );

      final dir = await getTemporaryDirectory();
      final safeName = mechanic.nombreCompleto
          .replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
      final period = _selectedMonth ?? 'TODOS';
      final file = File('${dir.path}/Reporte_${safeName}_$period.xlsx');
      await file.writeAsBytes(bytes);

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          subject: 'Reporte de órdenes - ${mechanic.nombreCompleto}',
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No se pudo generar el reporte: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isDownloading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminProvider>(
      builder: (context, provider, _) {
        if (_selectedMechanic == null) {
          return _buildMechanicsList(context, provider);
        }
        return _buildOrdersView(context, provider);
      },
    );
  }

  Widget _buildMechanicsList(BuildContext context, AdminProvider provider) {
    if (provider.isLoading && provider.mechanics.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.green),
      );
    }

    if (provider.mechanics.isEmpty) {
      return Center(
        child: Text(
          'No hay mecánicos registrados.',
          style: TextStyle(color: AppTheme.textMutedColor(context)),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Órdenes de Técnicos',
          style: GoogleFonts.rajdhani(
            color: AppTheme.textColor(context),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Selecciona un técnico para ver sus órdenes asignadas.',
          style: GoogleFonts.dmSans(
            color: AppTheme.textMutedColor(context),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 16),
        ...provider.mechanics.map((m) => _buildMechanicCard(context, m)),
      ],
    );
  }

  Widget _buildMechanicCard(BuildContext context, UserModel mechanic) {
    final initials =
        '${mechanic.nombre.isNotEmpty ? mechanic.nombre[0] : ''}${mechanic.apellido.isNotEmpty ? mechanic.apellido[0] : ''}';

    return Card(
      color: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.borderColor(context)),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppTheme.greenDim,
          child: Text(
            initials.toUpperCase(),
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ),
        title: Text(
          mechanic.nombreCompleto,
          style: TextStyle(
            color: AppTheme.textColor(context),
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          mechanic.especialidad ?? 'Técnico',
          style: TextStyle(color: AppTheme.textMutedColor(context)),
        ),
        trailing: Icon(
          Icons.arrow_forward_ios,
          color: AppTheme.textMutedColor(context),
          size: 16,
        ),
        onTap: () => _selectMechanic(mechanic),
      ),
    );
  }

  Widget _buildOrdersView(BuildContext context, AdminProvider provider) {
    return Column(
      children: [
        // Header con regreso + nombre del técnico
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 16, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppTheme.green,
                  size: 22,
                ),
                onPressed: () {
                  setState(() => _selectedMechanic = null);
                  context.read<AdminProvider>().fetchMechanics();
                },
              ),
              Expanded(
                child: Text(
                  _selectedMechanic!.nombreCompleto,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.rajdhani(
                    color: AppTheme.textColor(context),
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Filtro por mes
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: DropdownButtonFormField<String>(
            initialValue: _selectedMonth ?? '',
            decoration: InputDecoration(
              labelText: 'Filtrar por mes',
              labelStyle: TextStyle(
                color: AppTheme.textMutedColor(context),
              ),
              filled: true,
              fillColor: AppTheme.inputColor(context),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
            dropdownColor: AppTheme.cardColor(context),
            style: TextStyle(color: AppTheme.textColor(context)),
            items: _monthOptions
                .map(
                  (o) => DropdownMenuItem<String>(
                    value: o.key,
                    child: Text(o.value),
                  ),
                )
                .toList(),
            onChanged: _onMonthChanged,
          ),
        ),
        // Botón descargar reporte
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isDownloading ? null : _downloadReport,
              icon: _isDownloading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.download_rounded, size: 20),
              label: Text(
                _isDownloading
                    ? 'Generando reporte...'
                    : 'Descargar reporte Excel',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: _buildOrdersList(context, provider),
        ),
      ],
    );
  }

  Widget _buildOrdersList(BuildContext context, AdminProvider provider) {
    if (provider.isLoading && provider.mechanicOrders.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(color: AppTheme.green),
      );
    }

    if (provider.mechanicOrders.isEmpty) {
      return Center(
        child: Text(
          'No hay órdenes asignadas en este periodo.',
          style: TextStyle(color: AppTheme.textMutedColor(context)),
        ),
      );
    }

    return RefreshIndicator(
      color: AppTheme.green,
      onRefresh: () => provider.fetchMechanicOrders(
        _selectedMechanic!.idUsuario,
        month: _selectedMonth,
      ),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        itemCount: provider.mechanicOrders.length,
        itemBuilder: (context, index) =>
            _buildOrderCard(context, provider.mechanicOrders[index]),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, ServiceOrderModel order) {
    final ingreso = order.fechaIngreso;
    final salida = order.fechaSalida ?? 'En taller';

    return Card(
      color: AppTheme.cardColor(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: AppTheme.borderColor(context)),
      ),
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    order.numeroOrden.isNotEmpty
                        ? order.numeroOrden
                        : 'Orden #${order.idOrden}',
                    style: TextStyle(
                      color: AppTheme.textColor(context),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.green.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.estadoOrden,
                    style: const TextStyle(
                      color: AppTheme.green,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Placa: ${order.placaVehiculo ?? '-'}  •  '
              '${order.marcaVehiculo ?? ''} ${order.modeloVehiculo ?? ''}'.trim(),
              style: TextStyle(color: AppTheme.textColor(context)),
            ),
            const SizedBox(height: 4),
            Text(
              'Cliente: ${order.clienteNombre}',
              style: TextStyle(color: AppTheme.textMutedColor(context)),
            ),
            const SizedBox(height: 4),
            Text(
              'Ingreso: $ingreso  •  Salida: $salida',
              style: TextStyle(color: AppTheme.textMutedColor(context)),
            ),
            if (order.trabajosARealizar.isNotEmpty &&
                order.trabajosARealizar != 'Sin detalles') ...[
              const SizedBox(height: 6),
              Text(
                'Trabajos: ${order.trabajosARealizar}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppTheme.textMutedColor(context),
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
