import '../util/assetdata.dart';
import '../util/bidsandasks.dart';
import '../util/stockdata.dart';

/// An already-loaded read snapshot, independent of the transport that made it.
abstract interface class MarketDataSnapshot {
  String get network;
  int? get ledger;
  DateTime get asOf;
  String get provenance;

  List<StockData> prices();
  List<AssetData> holdings();
  List<BidsAndAsks> bids();
  List<BidsAndAsks> asks();
}

/// Fixed synthetic figures. This module does not use a network or SDK.
class DemoMarketData implements MarketDataSnapshot {
  const DemoMarketData();

  @override
  String get network => 'offline-demo';
  @override
  int? get ledger => null;
  @override
  DateTime get asOf => DateTime.utc(2026, 1, 3);
  @override
  String get provenance => 'synthetic demo fixture';

  @override
  List<StockData> prices() => [
    StockData(DateTime.utc(2026, 1, 1), 12),
    StockData(DateTime.utc(2026, 1, 2), 14),
    StockData(asOf, 13),
  ];
  @override
  List<AssetData> holdings() => [AssetData('DEMO', '10.00', '')];
  @override
  List<BidsAndAsks> bids() => [BidsAndAsks(5, 12)];
  @override
  List<BidsAndAsks> asks() => [BidsAndAsks(5, 14)];
}
