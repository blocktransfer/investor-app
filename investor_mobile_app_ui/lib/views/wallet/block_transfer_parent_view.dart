import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../demo/market_data.dart';

import 'package:investor_mobile_app_ui/views/wallet/discover.dart';
import 'package:investor_mobile_app_ui/views/wallet/notification.dart';
import 'package:investor_mobile_app_ui/views/wallet/portfolio.dart';
import 'package:investor_mobile_app_ui/views/wallet/profile.dart';
import 'package:investor_mobile_app_ui/views/wallet/trade.dart';

class BlockTransferParentView extends StatefulWidget {
  const BlockTransferParentView({
    super.key,
    this.market = const DemoMarketData(),
  });

  final MarketDataSnapshot market;

  @override
  State<BlockTransferParentView> createState() =>
      _BlockTransferParentViewState();
}

class _BlockTransferParentViewState extends State<BlockTransferParentView> {
  int bottomSelectedIndex = 0;
  final _drafts = <String>[];
  final pageController = PageController(initialPage: 0, keepPage: true);

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  void pageChanged(int index) {
    setState(() {
      bottomSelectedIndex = index;
    });
  }

  void bottomTapped(int index) {
    setState(() {
      bottomSelectedIndex = index;
      pageController.animateToPage(
        index,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  void _saveDraft(String draft) {
    setState(() {
      _drafts.insert(0, draft);
      if (_drafts.length > 50) _drafts.removeLast();
    });
    bottomTapped(3);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          bottomTapped(index);
        },
        currentIndex: bottomSelectedIndex,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        backgroundColor: Colors.black54,
        selectedItemColor: Colors.tealAccent,
        unselectedItemColor: Colors.grey,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'Portfolio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.insert_chart_outlined_rounded),
            label: 'Discover',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.compare_arrows_rounded),
            label: 'Trade',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.messenger_outline_rounded),
            label: 'Notifications',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.menu), label: 'Profile'),
        ],
      ),
      body: PageView(
        physics: const NeverScrollableScrollPhysics(),
        controller: pageController,
        onPageChanged: (index) {
          pageChanged(index);
        },
        children: [
          PortfolioView(market: widget.market, onSaveDraft: _saveDraft),
          DiscoverView(onSaveDraft: _saveDraft),
          TradeView(onSave: _saveDraft),
          NotificationView(
            drafts: List.unmodifiable(_drafts),
            onOpenTrade: () => bottomTapped(2),
          ),
          ProfileView(
            onOpenPortfolio: () => bottomTapped(0),
            onOpenActivity: () => bottomTapped(3),
          ),
        ],
      ),
    );
  }
}
