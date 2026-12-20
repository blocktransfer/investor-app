import 'package:flutter/material.dart';

import '../../demo/market_data.dart';
import '../../util/assetdata.dart';
import '../../util/stockdata.dart';
import 'assetview.dart';

enum DiscoveryCategory {
  publicStocks('Public Stocks'),
  privateStocks('Private Stocks'),
  bonds('Bonds');

  const DiscoveryCategory(this.label);
  final String label;
}

typedef DiscoveryAsset = ({
  String symbol,
  DiscoveryCategory category,
  double samplePrice,
  String description,
});

const _demoAssets = <DiscoveryAsset>[
  (
    symbol: 'DEMO',
    category: DiscoveryCategory.publicStocks,
    samplePrice: 13,
    description: 'Demo Public Company · Manufacturing',
  ),
  (
    symbol: 'DEMO-PRIVATE',
    category: DiscoveryCategory.privateStocks,
    samplePrice: 24,
    description: 'Demo Private Company · Technology',
  ),
];

class _DiscoveryMarket extends DemoMarketData {
  const _DiscoveryMarket(this.asset);

  final DiscoveryAsset asset;

  @override
  String get provenance => 'Synthetic Discover fixture for ${asset.symbol}';

  @override
  List<StockData> prices() => [
    StockData(DateTime.utc(2026, 1, 1), asset.samplePrice - 1),
    StockData(asOf, asset.samplePrice),
  ];

  @override
  bids() => <Never>[];

  @override
  asks() => <Never>[];
}

class DiscoverView extends StatelessWidget {
  const DiscoverView({super.key, this.onSaveDraft});

  final ValueChanged<String>? onSaveDraft;

  Future<void> _openAsset(BuildContext context, DiscoveryAsset asset) async {
    final draft = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (context) => AssetView(
          AssetData(asset.symbol, '0', ''),
          market: _DiscoveryMarket(asset),
          showDiscoveryContext: true,
        ),
      ),
    );
    if (context.mounted && draft != null) onSaveDraft?.call(draft);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Discover')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Synthetic catalog. No live listings or market data.'),
            const SizedBox(height: 12),
            for (final category in DiscoveryCategory.values)
              Card(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                      child: Text(
                        category.label,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    if (!_demoAssets.any((asset) => asset.category == category))
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                        child: Text('No demo assets in this category.'),
                      ),
                    for (final asset in _demoAssets.where(
                      (asset) => asset.category == category,
                    ))
                      ListTile(
                        leading: const Icon(Icons.business_outlined),
                        title: Text(asset.symbol),
                        subtitle: Text(asset.description),
                        trailing: Text(
                          '\$${asset.samplePrice.toStringAsFixed(2)}',
                        ),
                        onTap: () => _openAsset(context, asset),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
