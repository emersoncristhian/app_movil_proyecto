import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/spare_part.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class PartStoresScreen extends StatefulWidget {
  final SparePart part;

  const PartStoresScreen({super.key, required this.part});

  @override
  State<PartStoresScreen> createState() => _PartStoresScreenState();
}

class _PartStoresScreenState extends State<PartStoresScreen> {
  bool _sending = false;

  Future<void> _requestQuote(StoreOffer offer) async {
    setState(() => _sending = true);
    final error = await context.read<AppState>().requestQuote(widget.part, offer);
    if (!mounted) return;
    setState(() => _sending = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error ?? '¡Cotización enviada a ${offer.storeName}!',
        ),
        backgroundColor: error != null ? AppColors.statusRed : AppColors.statusGreen,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final part = widget.part;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Detalle del repuesto', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Repuesto Image Card
            Container(
              width: double.infinity,
              height: 170,
              decoration: BoxDecoration(
                color: const Color(0xFF181C26),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: AppColors.cardBorder),
              ),
              child: const Center(
                child: Icon(Icons.settings, size: 70, color: Color(0xFF7A8494)),
              ),
            ),
            const SizedBox(height: 18),

            Text(
              part.name,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              'Compatible con ${part.compatibility}',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
            const SizedBox(height: 24),

            // Precios en tiendas
            Row(
              children: [
                Container(width: 4, height: 16, decoration: BoxDecoration(gradient: AppColors.orangeGradient, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 8),
                const Text('Comparativa de tiendas', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
              ],
            ),
            const SizedBox(height: 14),

            if (part.offers.isEmpty)
              const CustomCard(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Sin ofertas disponibles en tiendas por el momento.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              )
            else
              ...part.offers.asMap().entries.map((entry) {
                final index = entry.key;
                final offer = entry.value;
                final isBestPrice = index == 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: CustomCard(
                    borderColor: isBestPrice
                        ? AppColors.accentOrange.withValues(alpha: 0.6)
                        : null,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                offer.storeName,
                                style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15, color: Colors.white),
                              ),
                            ),
                            if (isBestPrice)
                              const StatusPill(label: 'MEJOR PRECIO', color: AppColors.statusGreen),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.star, color: AppColors.statusYellow, size: 15),
                            const SizedBox(width: 4),
                            Text('${offer.rating}', style: const TextStyle(color: AppColors.statusYellow, fontWeight: FontWeight.w700, fontSize: 12.5)),
                            Text(' · ${offer.distance} · ', style: const TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                            Text(
                              offer.inStock ? 'En stock' : 'Bajo pedido',
                              style: TextStyle(
                                color: offer.inStock ? AppColors.statusGreen : AppColors.textMuted,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Precio', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                                Text(
                                  '\$${offer.price.toStringAsFixed(2)} MXN',
                                  style: const TextStyle(color: AppColors.accentOrange, fontSize: 18, fontWeight: FontWeight.w700),
                                ),
                              ],
                            ),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentOrange,
                                foregroundColor: const Color(0xFF160B00),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              onPressed: _sending ? null : () => _requestQuote(offer),
                              child: Text(
                                _sending ? 'Enviando...' : 'Cotizar',
                                style: const TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
