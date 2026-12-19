// ===== NEW: imports =====
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
// ===== END NEW =====

import 'package:flutter/material.dart';

class MainHomeScreen extends StatefulWidget {
  @override
  State<MainHomeScreen> createState() => _MainHomeScreenState();
}

class _MainHomeScreenState extends State<MainHomeScreen> {
  int _selectedIndex = 0;
  bool showAddForm = false;
  bool showTradeForm = false;

  String savedName = 'No challenge yet';
  String savedFirm = '-';
  String savedAccountSize = '0';
  String savedStartDate = '-';
  String savedTargetAmount = '0';
  String savedDailyAmount = '0';
  String savedMaxAmount = '0';

  String name = '';
  String firm = 'FTMO';
  String accountSize = '';
  String startDate = '';
  double sizeNum = 0;
  double targetPct = 0;
  double dailyPct = 0;
  double maxPct = 0;
  double targetAmount = 0;
  double dailyAmount = 0;
  double maxAmount = 0;

  int sizeInt = 0;
  int targetInt = 0;
  int dailyInt = 0;
  int maxInt = 0;
  int currentBalance = 0;
  int progressPct = 0;
  int lossNow = 0;
  int remaining = 0;
  int statusLevel = 0;
  String statusText = 'Add a challenge to start tracking';

  String pair = 'EUR/USD';
  String direction = 'Buy';
  String result = 'Win';
  int amount = 100;

  int totalTrades = 0;
  int wins = 0;
  int winRate = 0;
  int totalPL = 0;
  int plAbs = 0;
  String plText = '\$0';
  String trade1 = '';
  String trade2 = '';
  String trade3 = '';
  bool trade1Win = true;
  bool trade2Win = true;
  bool trade3Win = true;

  // ===== NEW: save and load functions =====

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }

  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final data = {
      'savedName': savedName,
      'savedFirm': savedFirm,
      'savedAccountSize': savedAccountSize,
      'savedStartDate': savedStartDate,
      'savedTargetAmount': savedTargetAmount,
      'savedDailyAmount': savedDailyAmount,
      'savedMaxAmount': savedMaxAmount,
      'sizeInt': sizeInt,
      'targetInt': targetInt,
      'dailyInt': dailyInt,
      'maxInt': maxInt,
      'currentBalance': currentBalance,
      'progressPct': progressPct,
      'lossNow': lossNow,
      'remaining': remaining,
      'statusLevel': statusLevel,
      'statusText': statusText,
      'totalTrades': totalTrades,
      'wins': wins,
      'winRate': winRate,
      'totalPL': totalPL,
      'plAbs': plAbs,
      'plText': plText,
      'trade1': trade1,
      'trade2': trade2,
      'trade3': trade3,
      'trade1Win': trade1Win,
      'trade2Win': trade2Win,
      'trade3Win': trade3Win,
    };
    await prefs.setString('forexitp_state', jsonEncode(data));
  }

  Future<void> _loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('forexitp_state');
    if (raw == null) return;
    final d = jsonDecode(raw) as Map<String, dynamic>;
    setState(() {
      savedName = d['savedName'] ?? savedName;
      savedFirm = d['savedFirm'] ?? savedFirm;
      savedAccountSize = d['savedAccountSize'] ?? savedAccountSize;
      savedStartDate = d['savedStartDate'] ?? savedStartDate;
      savedTargetAmount = d['savedTargetAmount'] ?? savedTargetAmount;
      savedDailyAmount = d['savedDailyAmount'] ?? savedDailyAmount;
      savedMaxAmount = d['savedMaxAmount'] ?? savedMaxAmount;
      sizeInt = d['sizeInt'] ?? 0;
      targetInt = d['targetInt'] ?? 0;
      dailyInt = d['dailyInt'] ?? 0;
      maxInt = d['maxInt'] ?? 0;
      currentBalance = d['currentBalance'] ?? 0;
      progressPct = d['progressPct'] ?? 0;
      lossNow = d['lossNow'] ?? 0;
      remaining = d['remaining'] ?? 0;
      statusLevel = d['statusLevel'] ?? 0;
      statusText = d['statusText'] ?? statusText;
      totalTrades = d['totalTrades'] ?? 0;
      wins = d['wins'] ?? 0;
      winRate = d['winRate'] ?? 0;
      totalPL = d['totalPL'] ?? 0;
      plAbs = d['plAbs'] ?? 0;
      plText = d['plText'] ?? plText;
      trade1 = d['trade1'] ?? '';
      trade2 = d['trade2'] ?? '';
      trade3 = d['trade3'] ?? '';
      trade1Win = d['trade1Win'] ?? true;
      trade2Win = d['trade2Win'] ?? true;
      trade3Win = d['trade3Win'] ?? true;
    });
  }

  // ===== END NEW =====

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,

      appBar: AppBar(
        backgroundColor: Colors.black87,
        toolbarHeight: 100,
        title: Text(
          'ForexITP',
          style: TextStyle(
            fontSize: 35,
            color: Colors.green.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: () {},
            icon: Icon(Icons.star, color: Colors.amber, size: 20),
            label: Text(
              'Premium',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              minimumSize: Size(0, 40),
            ),
          ),
        ],
      ),

      // ADD CHALLENGE FORM (black screen)

      body: showAddForm
          ? Container(
              color: Colors.black,
              width: double.infinity,
              height: double.infinity,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add Challenge',
                      style: TextStyle(
                        fontSize: 24,
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Tap to choose your challenge details.',
                      style: TextStyle(color: Colors.grey),
                    ),
                    SizedBox(height: 20),

                    Text('Challenge name', style: TextStyle(color: Colors.white)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                name = 'Phase 1';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: name == 'Phase 1' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Phase 1', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                name = 'Phase 2';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: name == 'Phase 2' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Phase 2', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                name = 'Funded Account';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: name == 'Funded Account' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Funded', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    Text('Prop firm', style: TextStyle(color: Colors.green)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                firm = 'FTMO';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: firm == 'FTMO' ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('FTMO', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                firm = 'FundedNext';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: firm == 'FundedNext' ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('FundedNext', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                firm = 'Other';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: firm == 'Other' ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Other', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                                                            Text('Account size', style: TextStyle(color: Colors.white)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                accountSize = '5000';
                                sizeNum = 5000;
                                targetAmount = sizeNum * targetPct / 100;
                                dailyAmount = sizeNum * dailyPct / 100;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: accountSize == '5000' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('5K', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                accountSize = '10000';
                                sizeNum = 10000;
                                targetAmount = sizeNum * targetPct / 100;
                                dailyAmount = sizeNum * dailyPct / 100;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: accountSize == '10000' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('10K', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                accountSize = '25000';
                                sizeNum = 25000;
                                targetAmount = sizeNum * targetPct / 100;
                                dailyAmount = sizeNum * dailyPct / 100;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: accountSize == '25000' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('25K', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                accountSize = '50000';
                                sizeNum = 50000;
                                targetAmount = sizeNum * targetPct / 100;
                                dailyAmount = sizeNum * dailyPct / 100;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: accountSize == '50000' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('50K', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                accountSize = '100000';
                                sizeNum = 100000;
                                targetAmount = sizeNum * targetPct / 100;
                                dailyAmount = sizeNum * dailyPct / 100;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(color: accountSize == '100000' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('100K', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    Text('Profit target', style: TextStyle(color: Colors.green)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                targetPct = 5;
                                targetAmount = sizeNum * targetPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: targetPct == 5 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('5%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                targetPct = 8;
                                targetAmount = sizeNum * targetPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: targetPct == 8 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('8%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                targetPct = 10;
                                targetAmount = sizeNum * targetPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: targetPct == 10 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('10%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),
                                                            Text('Daily drawdown', style: TextStyle(color: Colors.white)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                dailyPct = 3;
                                dailyAmount = sizeNum * dailyPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: dailyPct == 3 ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('3%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                dailyPct = 4;
                                dailyAmount = sizeNum * dailyPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: dailyPct == 4 ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('4%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                dailyPct = 5;
                                dailyAmount = sizeNum * dailyPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: dailyPct == 5 ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('5%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    Text('Max drawdown', style: TextStyle(color: Colors.green)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                maxPct = 8;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: maxPct == 8 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('8%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                maxPct = 10;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: maxPct == 10 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('10%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                maxPct = 12;
                                maxAmount = sizeNum * maxPct / 100;
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: maxPct == 12 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('12%', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 16),

                    Text('Start date', style: TextStyle(color: Colors.white)),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                startDate = 'Today';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: startDate == 'Today' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Today', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                startDate = 'Tomorrow';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: startDate == 'Tomorrow' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Tomorrow', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                startDate = 'Next week';
                              });
                            },
                            child: Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(color: startDate == 'Next week' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                              child: Center(child: Text('Next week', style: TextStyle(color: Colors.white, fontSize: 12))),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 20),
                                        Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Summary', style: TextStyle(color: Colors.grey, fontSize: 12)),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Target', style: TextStyle(color: Colors.grey)),
                              Text('\$$targetAmount', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Daily loss limit', style: TextStyle(color: Colors.grey)),
                              Text('\$$dailyAmount', style: TextStyle(color: Colors.black)),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Max loss limit', style: TextStyle(color: Colors.grey)),
                              Text('\$$maxAmount', style: TextStyle(color: Colors.black)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),

                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          savedName = name == '' ? 'My Challenge' : name;
                          savedFirm = firm;
                          savedStartDate = startDate == '' ? '-' : startDate;

                          sizeInt = sizeNum ~/ 1;
                          targetInt = (sizeNum * targetPct) ~/ 100;
                          dailyInt = (sizeNum * dailyPct) ~/ 100;
                          maxInt = (sizeNum * maxPct) ~/ 100;
                          savedAccountSize = '$sizeInt';
                          savedTargetAmount = '$targetInt';
                          savedDailyAmount = '$dailyInt';
                          savedMaxAmount = '$maxInt';

                          totalTrades = 0;
                          wins = 0;
                          winRate = 0;
                          totalPL = 0;
                          plAbs = 0;
                          plText = '\$0';
                          trade1 = '';
                          trade2 = '';
                          trade3 = '';
                          trade1Win = true;
                          trade2Win = true;
                          trade3Win = true;

                          currentBalance = sizeInt;
                          progressPct = 0;
                          lossNow = 0;
                          remaining = targetInt;
                          statusLevel = targetInt == 0 ? 0 : 1;
                          statusText = targetInt == 0 ? 'Choose an account size and profit target' : 'On track';

                          showAddForm = false;
                          _selectedIndex = 1;
                        });
                        _saveAll(); // NEW
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: Text('Save challenge'),
                    ),
                    SizedBox(height: 12),

                    InkWell(
                      onTap: () {
                        setState(() {
                          showAddForm = false;
                        });
                      },
                      child: Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.white),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text('Cancel', style: TextStyle(color: Colors.white)),
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                  ],
                ),
              ),
            )
                      // ADD TRADE FORM (black screen)

          : showTradeForm
              ? Container(
                  color: Colors.black,
                  width: double.infinity,
                  height: double.infinity,
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Add Trade',
                          style: TextStyle(
                            fontSize: 24,
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Record a trade in your journal.',
                          style: TextStyle(color: Colors.grey),
                        ),
                        SizedBox(height: 20),

                        Text('Pair', style: TextStyle(color: Colors.white)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    pair = 'EUR/USD';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: pair == 'EUR/USD' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('EUR/USD', style: TextStyle(color: Colors.white, fontSize: 11))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    pair = 'GBP/USD';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: pair == 'GBP/USD' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('GBP/USD', style: TextStyle(color: Colors.white, fontSize: 11))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    pair = 'XAU/USD';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: pair == 'XAU/USD' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('XAU/USD', style: TextStyle(color: Colors.white, fontSize: 11))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    pair = 'USD/JPY';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(10),
                                  decoration: BoxDecoration(color: pair == 'USD/JPY' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('USD/JPY', style: TextStyle(color: Colors.white, fontSize: 11))),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                                                Text('Direction', style: TextStyle(color: Colors.green)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    direction = 'Buy';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: direction == 'Buy' ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('Buy', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    direction = 'Sell';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: direction == 'Sell' ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('Sell', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        Text('Result', style: TextStyle(color: Colors.white)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    result = 'Win';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: result == 'Win' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('Win', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    result = 'Loss';
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: result == 'Loss' ? Colors.green : Colors.black, border: Border.all(color: Colors.white), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('Loss', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),

                        Text('Amount', style: TextStyle(color: Colors.green)),
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    amount = 50;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: amount == 50 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('\$50', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    amount = 100;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: amount == 100 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('\$100', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    amount = 250;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: amount == 250 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('\$250', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    amount = 500;
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  decoration: BoxDecoration(color: amount == 500 ? Colors.green : Colors.black, border: Border.all(color: Colors.green), borderRadius: BorderRadius.circular(8)),
                                  child: Center(child: Text('\$500', style: TextStyle(color: Colors.white))),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Trade summary', style: TextStyle(color: Colors.grey, fontSize: 12)),
                              SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Pair', style: TextStyle(color: Colors.grey)),
                                  Text(pair, style: TextStyle(color: Colors.black)),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Direction', style: TextStyle(color: Colors.grey)),
                                  Text(direction, style: TextStyle(color: Colors.black)),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Result', style: TextStyle(color: Colors.grey)),
                                  Text(result, style: TextStyle(color: Colors.black)),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Profit / Loss', style: TextStyle(color: Colors.grey)),
                                  Text(
                                    result == 'Loss' ? '-\$$amount' : '+\$$amount',
                                    style: TextStyle(
                                      color: result == 'Loss' ? Colors.red : Colors.green,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 16),

                        ElevatedButton(
                          onPressed: () {
                            setState(() {
                              totalTrades = totalTrades + 1;
                              wins = result == 'Win' ? wins + 1 : wins;
                              totalPL = result == 'Win' ? totalPL + amount : totalPL - amount;
                              plAbs = totalPL < 0 ? 0 - totalPL : totalPL;
                              plText = totalPL < 0 ? '-\$$plAbs' : '\$$plAbs';
                              winRate = wins * 100 ~/ totalTrades;

                              trade3 = trade2;
                              trade3Win = trade2Win;
                              trade2 = trade1;
                              trade2Win = trade1Win;
                              trade1 = result == 'Win' ? '$pair  $direction  +\$$amount' : '$pair  $direction  -\$$amount';
                              trade1Win = result == 'Win';

                              currentBalance = sizeInt + totalPL;
                              lossNow = totalPL < 0 ? 0 - totalPL : 0;
                              remaining = targetInt - totalPL;
                              remaining = remaining < 0 ? 0 : remaining;
                              progressPct = targetInt == 0 ? 0 : (totalPL < 0 ? 0 : totalPL * 100 ~/ targetInt);
                              progressPct = progressPct > 100 ? 100 : progressPct;
                              statusLevel = targetInt == 0 ? 0 : (maxInt > 0 && lossNow >= maxInt ? 3 : (totalPL >= targetInt ? 4 : (maxInt > 0 && lossNow * 100 >= maxInt * 80 ? 2 : 1)));
                              statusText = statusLevel == 0 ? 'Add a challenge to start tracking' : (statusLevel == 3 ? 'Max loss limit breached' : (statusLevel == 4 ? 'Profit target reached' : (statusLevel == 2 ? 'Close to max loss limit' : 'On track')));

                              showTradeForm = false;
                              _selectedIndex = 3;
                            });
                            _saveAll(); // NEW
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 50),
                          ),
                          child: Text('Save trade'),
                        ),
                        SizedBox(height: 12),

                        InkWell(
                          onTap: () {
                            setState(() {
                              showTradeForm = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.white),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text('Cancel', style: TextStyle(color: Colors.white)),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    ),
                  ),
                )
                          // FIRST TAB: DASHBOARD

          : _selectedIndex == 0
              ? SingleChildScrollView(
                  padding: EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, Trader',
                        style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Your trading overview',
                        style: TextStyle(color: Colors.grey),
                      ),
                      SizedBox(height: 25),
                      Text(
                        'Account Overview',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 15),

                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.credit_card, color: Colors.green),
                                  SizedBox(height: 10),
                                  Text('Balance', style: TextStyle(color: Colors.white70)),
                                  SizedBox(height: 5),
                                  Text(
                                    '\$$currentBalance',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.arrow_upward, color: Colors.green),
                                      Icon(Icons.arrow_downward, color: Colors.red),
                                    ],
                                  ),
                                  SizedBox(height: 10),
                                  Text('Profit / Loss', style: TextStyle(color: Colors.white70)),
                                  SizedBox(height: 5),
                                  Text(
                                    plText,
                                    style: TextStyle(
                                      color: totalPL < 0 ? Colors.red : Colors.green,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 15),
                                            Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.security, color: Colors.green),
                                  SizedBox(height: 10),
                                  Text('Win Rate', style: TextStyle(color: Colors.white70)),
                                  SizedBox(height: 5),
                                  Text(
                                    '$winRate%',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Container(
                              padding: EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: Colors.black87,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(Icons.work, color: Colors.green),
                                  SizedBox(height: 10),
                                  Text('Total Trades', style: TextStyle(color: Colors.white70)),
                                  SizedBox(height: 5),
                                  Text(
                                    '$totalTrades',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 25),

                      Text(
                        'Trading Performance',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 15),

                      Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.black87,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Center(
                          child: Text(
                            'Performance chart will appear here',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                              // SECOND TAB: CHALLENGE

              : _selectedIndex == 1
                  ? SingleChildScrollView(
                      padding: EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            savedName,
                            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Prop firm: $savedFirm  |  Started: $savedStartDate',
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 20),

                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              border: Border.all(
                                color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : Colors.green)),
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  statusLevel == 3 ? Icons.warning : (statusLevel == 4 ? Icons.flag : Icons.check_circle),
                                  color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : Colors.green)),
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    statusText,
                                    style: TextStyle(
                                      color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : Colors.green)),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 20),

                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Current Balance', style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 8),
                                Text(
                                  '\$$currentBalance',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 30,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text('Profit Target', style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 8),
                                Text(
                                  '\$$savedTargetAmount',
                                  style: TextStyle(color: Colors.white, fontSize: 23),
                                ),
                                SizedBox(height: 20),
                                Text('Profit / Loss so far', style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 8),
                                Text(
                                  plText,
                                  style: TextStyle(
                                    color: totalPL < 0 ? Colors.red : Colors.green,
                                    fontSize: 23,
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text('Remaining to target', style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 8),
                                Text(
                                  '\$$remaining',
                                  style: TextStyle(color: Colors.white, fontSize: 23),
                                ),
                                SizedBox(height: 20),
                                Text('Challenge Progress', style: TextStyle(color: Colors.white70)),
                                SizedBox(height: 10),
                                LinearProgressIndicator(
                                  value: progressPct / 100,
                                  backgroundColor: Colors.grey,
                                  color: Colors.green,
                                  minHeight: 10,
                                ),
                                SizedBox(height: 8),
                                Text('$progressPct% completed', style: TextStyle(color: Colors.green)),
                              ],
                            ),
                          ),

                          SizedBox(height: 25),

                          Text(
                            'Risk Limits',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 15),

                          ListTile(
                            leading: Icon(Icons.calendar_today, color: Colors.green),
                            title: Text('Daily Drawdown'),
                            subtitle: Text('Daily loss limit: \$$savedDailyAmount'),
                            trailing: Icon(Icons.arrow_forward_ios, size: 16),
                          ),
                          ListTile(
                            leading: Icon(Icons.error, color: Colors.green),
                            title: Text('Maximum Drawdown'),
                            subtitle: Text('Used: \$$lossNow of \$$savedMaxAmount'),
                            trailing: Icon(Icons.arrow_forward_ios, size: 16),
                          ),
                          ListTile(
                            leading: Icon(Icons.map, color: Colors.green),
                            title: Text('Profit Target'),
                            subtitle: Text('Target: \$$savedTargetAmount'),
                            trailing: Icon(Icons.arrow_forward_ios, size: 16),
                          ),

                          SizedBox(height: 15),
                                                    ElevatedButton(
                            onPressed: () {
                              setState(() {
                                name = '';
                                firm = 'FTMO';
                                accountSize = '';
                                startDate = '';
                                sizeNum = 0;
                                targetPct = 0;
                                dailyPct = 0;
                                maxPct = 0;
                                targetAmount = 0;
                                dailyAmount = 0;
                                maxAmount = 0;
                                showAddForm = true;
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              minimumSize: Size(double.infinity, 50),
                            ),
                            child: Text('Add Challenge'),
                          ),
                        ],
                      ),
                    )                  // THIRD TAB: PROFILE

                  : _selectedIndex == 2
                      ? Center(
                          child: SingleChildScrollView(
                            padding: EdgeInsets.all(20),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.green,
                                  child: Icon(Icons.person, color: Colors.white, size: 55),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  'Trader Profile',
                                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                                ),
                                SizedBox(height: 8),
                                Text(
                                  'Manage your trading identity and preferences.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey),
                                ),
                                SizedBox(height: 30),
                                ListTile(
                                  leading: Icon(Icons.person_outline),
                                  title: Text('Personal Information'),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                ),
                                ListTile(
                                  leading: Icon(Icons.account_circle),
                                  title: Text('Trading Accounts'),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                ),
                                ListTile(
                                  leading: Icon(Icons.settings),
                                  title: Text('Settings'),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                ),
                                ListTile(
                                  leading: Icon(Icons.notifications),
                                  title: Text('Notifications'),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                ),
                                ListTile(
                                  leading: Icon(Icons.help_outline),
                                  title: Text('Help and Support'),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16),
                                ),
                              ],
                            ),
                          ),
                        )

                      // FOURTH TAB: JOURNAL

                      : SingleChildScrollView(
                          padding: EdgeInsets.all(18),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Trading Journal',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Record and analyse your trades.',
                                style: TextStyle(color: Colors.grey),
                              ),
                              SizedBox(height: 25),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Trade History',
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  Icon(Icons.filter_list, color: Colors.green),
                                ],
                              ),
                              SizedBox(height: 20),

                              totalTrades == 0
                                  ? Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(25),
                                      decoration: BoxDecoration(
                                        color: Colors.black87,
                                        borderRadius: BorderRadius.circular(15),
                                      ),
                                      child: Column(
                                        children: [
                                          Icon(Icons.menu, color: Colors.green, size: 45),
                                          SizedBox(height: 15),
                                          Text(
                                            'No trades recorded yet',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 8),
                                          Text(
                                            'Your recorded trades will appear here.',
                                            style: TextStyle(color: Colors.white70),
                                            textAlign: TextAlign.center,
                                          ),
                                        ],
                                      ),
                                    )
                                  : Column(
                                      children: [
                                        Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(16),
                                          decoration: BoxDecoration(
                                            color: Colors.black87,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                trade1Win ? Icons.arrow_upward : Icons.arrow_downward,
                                                color: trade1Win ? Colors.green : Colors.red,
                                              ),
                                              SizedBox(width: 10),
                                              Text(
                                                trade1,
                                                style: TextStyle(
                                                  color: trade1Win ? Colors.green : Colors.red,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(height: 10),
                                        trade2 == ''
                                            ? SizedBox(height: 0)
                                            : Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.black87,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      trade2Win ? Icons.arrow_upward : Icons.arrow_downward,
                                                      color: trade2Win ? Colors.green : Colors.red,
                                                    ),
                                                    SizedBox(width: 10),
                                                    Text(
                                                      trade2,
                                                      style: TextStyle(
                                                        color: trade2Win ? Colors.green : Colors.red,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                        SizedBox(height: 10),
                                        trade3 == ''
                                            ? SizedBox(height: 0)
                                            : Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.all(16),
                                                decoration: BoxDecoration(
                                                  color: Colors.black87,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                      trade3Win ? Icons.arrow_upward : Icons.arrow_downward,
                                                      color: trade3Win ? Colors.green : Colors.red,
                                                    ),
                                                    SizedBox(width: 10),
                                                    Text(
                                                      trade3,
                                                      style: TextStyle(
                                                        color: trade3Win ? Colors.green : Colors.red,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                      ],
                                    ),

                              SizedBox(height: 25),
                              ElevatedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    pair = 'EUR/USD';
                                    direction = 'Buy';
                                    result = 'Win';
                                    amount = 100;
                                    showTradeForm = true;
                                  });
                                },
                                icon: Icon(Icons.add),
                                label: Text('Add New Trade'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  foregroundColor: Colors.white,
                                  minimumSize: Size(double.infinity, 50),
                                ),
                              ),
                            ],
                          ),
                        ),

      // BOTTOM NAVIGATION BAR

      bottomNavigationBar: Container(
        color: Colors.black,
        padding: EdgeInsets.all(10),
        child: Container(
          width: double.infinity,
          height: 45,
          decoration: BoxDecoration(
            color: Color(0xFF2A2A2A),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      showAddForm = false;
                      showTradeForm = false;
                      _selectedIndex = 0;
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _selectedIndex == 0 ? Colors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.home,
                          color: _selectedIndex == 0 ? Colors.white : Colors.green,
                        ),
                        Text(
                          'Dashboard',
                          style: TextStyle(
                            color: _selectedIndex == 0 ? Colors.white : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      showAddForm = false;
                      showTradeForm = false;
                      _selectedIndex = 1;
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _selectedIndex == 1 ? Colors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.security,
                          color: _selectedIndex == 1 ? Colors.white : Colors.green,
                        ),
                        Text(
                          'Challenge',
                          style: TextStyle(
                            color: _selectedIndex == 1 ? Colors.white : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      showAddForm = false;
                      showTradeForm = false;
                      _selectedIndex = 3;
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _selectedIndex == 3 ? Colors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.book,
                          color: _selectedIndex == 3 ? Colors.white : Colors.green,
                        ),
                        Text(
                          'Journal',
                          style: TextStyle(
                            color: _selectedIndex == 3 ? Colors.white : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      showAddForm = false;
                      showTradeForm = false;
                      _selectedIndex = 2;
                    });
                  },
                  child: Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: _selectedIndex == 2 ? Colors.green : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person,
                          color: _selectedIndex == 2 ? Colors.white : Colors.green,
                        ),
                        Text(
                          'Profile',
                          style: TextStyle(
                            color: _selectedIndex == 2 ? Colors.white : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}