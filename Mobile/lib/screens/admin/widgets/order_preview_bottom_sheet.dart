import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_theme.dart';
import '../../../models/service_order_model.dart';

class OrderPreviewBottomSheet extends StatelessWidget {
  final ServiceOrderModel order;

  const OrderPreviewBottomSheet({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: BoxDecoration(
        color: AppTheme.cardColor(context),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header fijo
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            decoration: BoxDecoration(
              color: AppTheme.cardColor(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Column(
              children: [
                // Handle de arrastre
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.borderColor(context),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Título
                Row(
                  children: [
                    const Icon(
                      Icons.visibility_rounded,
                      color: AppTheme.green,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detalles de la Orden',
                            style: GoogleFonts.rajdhani(
                              color: AppTheme.textColor(context),
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            order.numeroOrden.isNotEmpty
                                ? order.numeroOrden
                                : 'ORD-${order.idOrden}',
                            style: GoogleFonts.dmSans(
                              color: AppTheme.textMutedColor(context),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(context),
                      color: AppTheme.textMutedColor(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          // Contenido scrollable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Información del cliente
                  _SectionTitle(
                    icon: Icons.person_rounded,
                    title: 'Cliente',
                    context: context,
                  ),
                  const SizedBox(height: 10),
                  _CopyableRow(
                    label: 'Nombre',
                    value: order.clienteNombre,
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _CopyableRow(
                    label: 'Teléfono',
                    value: order.clienteTelefono,
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _CopyableRow(
                    label: 'Cédula',
                    value: order.clienteIdentificacion,
                    context: context,
                  ),
                  const SizedBox(height: 16),

                  // Información del conductor (si aplica)
                  if (order.conductorNombre != null && order.conductorNombre!.isNotEmpty) ...[
                    _SectionTitle(
                      icon: Icons.badge_rounded,
                      title: 'Conductor',
                      context: context,
                    ),
                    const SizedBox(height: 10),
                    _CopyableRow(
                      label: 'Nombre',
                      value: order.conductorNombre!,
                      context: context,
                    ),
                    const SizedBox(height: 6),
                    if (order.conductorTelefono != null &&
                        order.conductorTelefono!.isNotEmpty)
                      _CopyableRow(
                        label: 'Teléfono',
                        value: order.conductorTelefono!,
                        context: context,
                      ),
                    const SizedBox(height: 16),
                  ],

                  // Información del vehículo
                  _SectionTitle(
                    icon: Icons.directions_car_rounded,
                    title: 'Vehículo',
                    context: context,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.confirmation_number,
                    label: 'Placa',
                    value: order.placaVehiculo ?? 'ID: ${order.idVehiculo}',
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.branding_watermark,
                    label: 'Marca',
                    value: order.marcaVehiculo ?? '-',
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.car_repair,
                    label: 'Modelo',
                    value: order.modeloVehiculo ?? '-',
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.category,
                    label: 'Tipo',
                    value: order.tipoVehiculo ?? '-',
                    context: context,
                  ),
                  const SizedBox(height: 16),

                  // Trabajos a realizar
                  _SectionTitle(
                    icon: Icons.build_rounded,
                    title: 'Trabajos a Realizar',
                    context: context,
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.inputColor(context),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.borderColor(context)),
                    ),
                    child: Text(
                      order.trabajosARealizar,
                      style: GoogleFonts.dmSans(
                        color: AppTheme.textColor(context),
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Datos de ingreso
                  _SectionTitle(
                    icon: Icons.access_time_rounded,
                    title: 'Datos de Ingreso',
                    context: context,
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(
                    icon: Icons.calendar_today,
                    label: 'Fecha',
                    value: order.fechaIngreso,
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.schedule,
                    label: 'Hora',
                    value: order.horaIngreso,
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.speed,
                    label: 'Kilometraje',
                    value: '${order.kilometrajeIngreso} km',
                    context: context,
                  ),
                  const SizedBox(height: 6),
                  _InfoRow(
                    icon: Icons.local_gas_station,
                    label: 'Combustible',
                    value: order.nivelCombustible,
                    context: context,
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final IconData icon;
  final String title;
  final BuildContext context;

  const _SectionTitle({
    required this.icon,
    required this.title,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.green, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.rajdhani(
            color: AppTheme.green,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _CopyableRow extends StatelessWidget {
  final String label;
  final String value;
  final BuildContext context;

  const _CopyableRow({
    required this.label,
    required this.value,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: AppTheme.textMutedColor(context),
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.dmSans(
                  color: AppTheme.textColor(context),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(Icons.content_copy, size: 18),
          onPressed: () => _copyToClipboard(context, value),
          color: AppTheme.textMutedColor(context),
          tooltip: 'Copiar',
          padding: const EdgeInsets.all(8),
          constraints: const BoxConstraints(),
        ),
      ],
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text)).then((_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Copiado al portapapeles'),
            backgroundColor: AppTheme.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    });
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final BuildContext context;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppTheme.textMutedColor(context), size: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.dmSans(
                  color: AppTheme.textMutedColor(context),
                  fontSize: 12,
                ),
              ),
              Text(
                value,
                style: GoogleFonts.dmSans(
                  color: AppTheme.textColor(context),
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
