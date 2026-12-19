import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

const Color kDark = Color(0xFF1A1A1A);
const Color kDarker = Color(0xFF121212);
const Color kGreen = Colors.green;

class Trade {
  final int id;
  final String pair;
  final String direction;
  String status;
  int amount;
  final int time;

  Trade({
    required this.id,
    required this.pair,
    required this.direction,
    required this.status,
    required this.amount,
    required this.time,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pair': pair,
      'direction': direction,
      'status': status,
      'amount': amount,
      'time': time,
    };
  }

  factory Trade.fromJson(Map<String, dynamic> j) {
    return Trade(
      id: j['id'] ?? 0,
      pair: j['pair'] ?? '',
      direction: j['direction'] ?? 'Buy',
      status: j['status'] ?? 'Open',
      amount: j['amount'] ?? 0,
      time: j['time'] ?? 0,
    );
  }
}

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
  int openCount = 0;
  int wins = 0;
  int winRate = 0;
  int totalPL = 0;
  int plAbs = 0;
  String plText = '\$0';

  List<Trade> trades = [];
  int nextTradeId = 1;
  String filter = 'All';
  int weekFilter = 0;

  final List<String> monthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  final List<String> monthShort = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  void initState() {
    super.initState();
    _loadSaved();
  }
  Future<void> _saveAll() async {
    final prefs = await SharedPreferences.getInstance();
    final Map<String, dynamic> data = {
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
      'nextTradeId': nextTradeId,
      'trades': trades.map((t) => t.toJson()).toList(),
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
      nextTradeId = d['nextTradeId'] ?? 1;
      trades = [];
      final rawTrades = d['trades'];
      if (rawTrades is List) {
        for (final item in rawTrades) {
          trades.add(Trade.fromJson(Map<String, dynamic>.from(item as Map)));
        }
      }
      _recalc();
    });
  }

  void _recalc() {
    totalTrades = trades.length;
    openCount = 0;
    wins = 0;
    totalPL = 0;
    int closed = 0;
    for (final t in trades) {
      if (t.status == 'Open') {
        openCount = openCount + 1;
      } else if (t.status == 'Win') {
        wins = wins + 1;
        closed = closed + 1;
        totalPL = totalPL + t.amount;
      } else {
        closed = closed + 1;
        totalPL = totalPL - t.amount;
      }
    }
    winRate = closed == 0 ? 0 : wins * 100 \~/ closed;
    plAbs = totalPL < 0 ? 0 - totalPL : totalPL;
    plText = totalPL < 0 ? '-\\[ plAbs' : '\ \]plAbs';
    currentBalance = sizeInt + totalPL;
    lossNow = totalPL < 0 ? 0 - totalPL : 0;
    remaining = targetInt - totalPL;
    remaining = remaining < 0 ? 0 : remaining;
    progressPct = targetInt == 0 ? 0 : (totalPL < 0 ? 0 : totalPL * 100 \~/ targetInt);
    progressPct = progressPct > 100 ? 100 : progressPct;
    statusLevel = targetInt == 0 ? 0 : (maxInt > 0 && lossNow >= maxInt ? 3 : (totalPL >= targetInt ? 4 : (maxInt > 0 && lossNow * 100 >= maxInt * 80 ? 2 : 1)));
    statusText = statusLevel == 0 ? 'Add a challenge to start tracking' : (statusLevel == 3 ? 'Max loss limit breached' : (statusLevel == 4 ? 'Profit target reached' : (statusLevel == 2 ? 'Close to max loss limit' : 'On track')));
  }

  String _two(int n) {
    return n < 10 ? '0$n' : '$n';
  }

  String _fmt(int ms) {
    final d = DateTime.fromMillisecondsSinceEpoch(ms);
    return '${d.day} ${monthShort[d.month - 1]} \( {_two(d.hour)}: \){_two(d.minute)}';
  }

  int _weekOf(DateTime d) {
    return ((d.day - 1) \~/ 7) + 1;
  }
  bool _matches(Trade t) {
    if (filter == 'Open' && t.status != 'Open') return false;
    if (filter == 'Wins' && t.status != 'Win') return false;
    if (filter == 'Losses' && t.status != 'Loss') return false;
    if (filter == 'Buy' && t.direction != 'Buy') return false;
    if (filter == 'Sell' && t.direction != 'Sell') return false;
    if (weekFilter != 0) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.time);
      final now = DateTime.now();
      if (d.year != now.year || d.month != now.month || _weekOf(d) != weekFilter) {
        return false;
      }
    }
    return true;
  }

  int _countFor(String f) {
    int c = 0;
    for (final t in trades) {
      bool ok = false;
      if (f == 'All') {
        ok = true;
      } else if (f == 'Open') {
        ok = t.status == 'Open';
      } else if (f == 'Wins') {
        ok = t.status == 'Win';
      } else if (f == 'Losses') {
        ok = t.status == 'Loss';
      } else if (f == 'Buy') {
        ok = t.direction == 'Buy';
      } else if (f == 'Sell') {
        ok = t.direction == 'Sell';
      }
      if (ok) {
        c = c + 1;
      }
    }
    return c;
  }

  int _monthCount() {
    final now = DateTime.now();
    int c = 0;
    for (final t in trades) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.time);
      if (d.year == now.year && d.month == now.month) {
        c = c + 1;
      }
    }
    return c;
  }

  int _monthPL() {
    final now = DateTime.now();
    int pl = 0;
    for (final t in trades) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.time);
      if (d.year != now.year || d.month != now.month) {
        continue;
      }
      if (t.status == 'Win') {
        pl = pl + t.amount;
      }
      if (t.status == 'Loss') {
        pl = pl - t.amount;
      }
    }
    return pl;
  }

  String _monthPLText() {
    final int pl = _monthPL();
    return pl < 0 ? '-\\[ {0 - pl}' : '+\ \]pl';
  }

  String _monthCountText() {
    final int c = _monthCount();
    return c == 1 ? '1 trade' : '$c trades';
  }

  Color _weekColor(int week) {
    final now = DateTime.now();
    int n = 0;
    int pl = 0;
    for (final t in trades) {
      final d = DateTime.fromMillisecondsSinceEpoch(t.time);
      if (d.year != now.year || d.month != now.month || _weekOf(d) != week) {
        continue;
      }
      n = n + 1;
      if (t.status == 'Win') {
        pl = pl + t.amount;
      }
      if (t.status == 'Loss') {
        pl = pl - t.amount;
      }
    }
    if (n == 0 || pl == 0) {
      return Colors.grey;
    }
    return pl > 0 ? kGreen : Colors.red;
  }

  Widget _filterChip(String label) {
    final bool sel = filter == label;
    return InkWell(
      onTap: () {
        setState(() {
          filter = label;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: sel ? kGreen : kDark,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          '$label ${_countFor(label)}',
          style: TextStyle(color: sel ? Colors.black : Colors.white, fontSize: 12),
        ),
      ),
    );
  }

  Widget _weekButton(int w) {
    final bool sel = weekFilter == w;
    return InkWell(
      onTap: () {
        setState(() {
          weekFilter = sel ? 0 : w;
        });
      },
      child: Padding(
        padding: EdgeInsets.only(right: 14),
        child: Column(
          children: [
            Container(
              width: 16,
              height: 3,
              decoration: BoxDecoration(
                color: _weekColor(w),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 4),
            Text(
              'W$w',
              style: TextStyle(
                color: sel ? kGreen : Colors.grey,
                fontSize: 12,
                fontWeight: sel ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
  Widget _tradeCard(Trade t) {
    final bool open = t.status == 'Open';
    final bool win = t.status == 'Win';
    final String right = open ? 'Open' : (win ? '+\\[ {t.amount}' : '-\ \]{t.amount}');
    final Color rightColor = open ? Colors.orange : (win ? kGreen : Colors.red);
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kDark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                if (open) {
                  _closeTradeDialog(t);
                }
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        t.pair.replaceAll('/', ''),
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      SizedBox(width: 8),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          t.direction.toUpperCase(),
                          style: TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Text(
                    '#${t.id} · ${_fmt(t.time)}',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                  open
                      ? Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            'Tap to close this trade',
                            style: TextStyle(color: Colors.orange, fontSize: 11),
                          ),
                        )
                      : SizedBox(height: 0),
                ],
              ),
            ),
          ),
          Text(
            right,
            style: TextStyle(color: rightColor, fontWeight: FontWeight.bold, fontSize: 15),
          ),
          SizedBox(width: 6),
          InkWell(
            onTap: () {
              _deleteTradeDialog(t);
            },
            child: Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.delete_outline, color: Colors.grey, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroups() {
    final List<Widget> out = [];
    if (trades.isEmpty) {
      out.add(
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: kDark,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            children: [
              Icon(Icons.menu, color: kGreen, size: 45),
              SizedBox(height: 15),
              Text(
                'No trades recorded yet',
                style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Your recorded trades will appear here.',
                style: TextStyle(color: Colors.grey),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
      return out;
    }

    final List<Trade> list = [];
    for (final t in trades) {
      if (_matches(t)) {
        list.add(t);
      }
    }
    if (list.isEmpty) {
      out.add(
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(25),
          decoration: BoxDecoration(
            color: kDark,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            'No trades match this filter',
            style: TextStyle(color: Colors.grey),
            textAlign: TextAlign.center,
          ),
        ),
      );
      return out;
    }

    final now = DateTime.now();
    int prevMonthKey = -1;
    int i = 0;
    while (i < list.length) {
      final d0 = DateTime.fromMillisecondsSinceEpoch(list[i].time);
      final int wk = _weekOf(d0);
      final int key = d0.year * 10000 + d0.month * 100 + wk;
      final List<Trade> group = [];
      while (i < list.length) {
        final d1 = DateTime.fromMillisecondsSinceEpoch(list[i].time);
        final int k1 = d1.year * 10000 + d1.month * 100 + _weekOf(d1);
        if (k1 != key) {
          break;
        }
        group.add(list[i]);
        i = i + 1;
      }

      int openN = 0;
      for (final t in group) {
        if (t.status == 'Open') {
          openN = openN + 1;
        }
      }
      final bool thisWeek = d0.year == now.year && d0.month == now.month && wk == _weekOf(now);
      final int monthKey = d0.year * 100 + d0.month;
      final bool showMonth = monthKey != prevMonthKey;
      prevMonthKey = monthKey;

      String head = 'Week $wk';
      if (thisWeek) {
        head = head + ' · This week';
      }
      head = head + ' · ${group.length} ' + (group.length == 1 ? 'trade' : 'trades');
      if (openN > 0) {
        head = head + ' · $openN open';
      }
      final String monthLabel = '${monthNames[d0.month - 1].toUpperCase()} ${d0.year}';

      out.add(
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(bottom: 12),
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.shade800),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              showMonth
                  ? Padding(
                      padding: EdgeInsets.only(left: 4, bottom: 8),
                      child: Text(
                        monthLabel,
                        style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    )
                  : SizedBox(height: 0),
              Padding(
                padding: EdgeInsets.only(left: 4, bottom: 10),
                child: Text(head, style: TextStyle(fontSize: 13, color: Colors.white70)),
              ),
              for (final t in group) _tradeCard(t),
            ],
          ),
        ),
      );
    }
    return out;
  }
  Widget _dialogChip(String label, bool selected, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? kGreen : kDark,
          border: Border.all(color: selected ? kGreen : Colors.grey),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.black : Colors.white)),
      ),
    );
  }

  void _closeTradeDialog(Trade t) {
    String res = 'Win';
    int amt = 100;
    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx2, setD) {
            return AlertDialog(
              backgroundColor: kDark,
              title: Text('Close trade #${t.id}', style: TextStyle(color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Result', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      _dialogChip('Win', res == 'Win', () {
                        setD(() {
                          res = 'Win';
                        });
                      }),
                      SizedBox(width: 8),
                      _dialogChip('Loss', res == 'Loss', () {
                        setD(() {
                          res = 'Loss';
                        });
                      }),
                    ],
                  ),
                  SizedBox(height: 16),
                  Text('Amount', style: TextStyle(color: Colors.grey)),
                  SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _dialogChip('\$50', amt == 50, () {
                        setD(() {
                          amt = 50;
                        });
                      }),
                      _dialogChip('\$100', amt == 100, () {
                        setD(() {
                          amt = 100;
                        });
                      }),
                      _dialogChip('\$250', amt == 250, () {
                        setD(() {
                          amt = 250;
                        });
                      }),
                      _dialogChip('\$500', amt == 500, () {
                        setD(() {
                          amt = 500;
                        });
                      }),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(ctx);
                  },
                  child: Text('Cancel', style: TextStyle(color: Colors.grey)),
                ),
                TextButton(
                  onPressed: () {
                    setState(() {
                      t.status = res;
                      t.amount = amt;
                      _recalc();
                    });
                    _saveAll();
                    Navigator.pop(ctx);
                  },
                  child: Text('Save', style: TextStyle(color: kGreen)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteTradeDialog(Trade t) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: kDark,
          title: Text('Delete trade #${t.id}?', style: TextStyle(color: Colors.white)),
          content: Text('This cannot be undone.', style: TextStyle(color: Colors.grey)),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
              },
              child: Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            TextButton(
              onPressed: () {
                setState(() {
                  trades.remove(t);
                  _recalc();
                });
                _saveAll();
                Navigator.pop(ctx);
              },
              child: Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData.dark(),
      child: Scaffold(
        backgroundColor: Colors.black,
        appBar: AppBar(
          backgroundColor: kDarker,
          toolbarHeight: 100,
          title: Text(
            'ForexITP',
            style: TextStyle(
              fontSize: 35,
              color: kGreen,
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
                backgroundColor: kGreen,
                foregroundColor: Colors.black,
                minimumSize: Size(0, 40),
              ),
            ),
          ],
        ),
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
                          color: kGreen,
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
                                decoration: BoxDecoration(color: name == 'Phase 1' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Phase 1', style: TextStyle(color: name == 'Phase 1' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: name == 'Phase 2' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Phase 2', style: TextStyle(color: name == 'Phase 2' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: name == 'Funded Account' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Funded', style: TextStyle(color: name == 'Funded Account' ? Colors.black : Colors.white, fontSize: 12))),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      Text('Prop firm', style: TextStyle(color: kGreen)),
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
                                decoration: BoxDecoration(color: firm == 'FTMO' ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('FTMO', style: TextStyle(color: firm == 'FTMO' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: firm == 'FundedNext' ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('FundedNext', style: TextStyle(color: firm == 'FundedNext' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: firm == 'Other' ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Other', style: TextStyle(color: firm == 'Other' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: accountSize == '5000' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('5K', style: TextStyle(color: accountSize == '5000' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: accountSize == '10000' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('10K', style: TextStyle(color: accountSize == '10000' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: accountSize == '25000' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('25K', style: TextStyle(color: accountSize == '25000' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: accountSize == '50000' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('50K', style: TextStyle(color: accountSize == '50000' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: accountSize == '100000' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('100K', style: TextStyle(color: accountSize == '100000' ? Colors.black : Colors.white, fontSize: 12))),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),
                      Text('Profit target', style: TextStyle(color: kGreen)),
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
                                decoration: BoxDecoration(color: targetPct == 5 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('5%', style: TextStyle(color: targetPct == 5 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: targetPct == 8 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('8%', style: TextStyle(color: targetPct == 8 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: targetPct == 10 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('10%', style: TextStyle(color: targetPct == 10 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: dailyPct == 3 ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('3%', style: TextStyle(color: dailyPct == 3 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: dailyPct == 4 ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('4%', style: TextStyle(color: dailyPct == 4 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: dailyPct == 5 ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('5%', style: TextStyle(color: dailyPct == 5 ? Colors.black : Colors.white, fontSize: 12))),
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 16),

                      Text('Max drawdown', style: TextStyle(color: kGreen)),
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
                                decoration: BoxDecoration(color: maxPct == 8 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('8%', style: TextStyle(color: maxPct == 8 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: maxPct == 10 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('10%', style: TextStyle(color: maxPct == 10 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: maxPct == 12 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('12%', style: TextStyle(color: maxPct == 12 ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: startDate == 'Today' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Today', style: TextStyle(color: startDate == 'Today' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: startDate == 'Tomorrow' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Tomorrow', style: TextStyle(color: startDate == 'Tomorrow' ? Colors.black : Colors.white, fontSize: 12))),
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
                                decoration: BoxDecoration(color: startDate == 'Next week' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                child: Center(child: Text('Next week', style: TextStyle(color: startDate == 'Next week' ? Colors.black : Colors.white, fontSize: 12))),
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
                          color: kDark,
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
                                Text('\\[ {targetAmount.toStringAsFixed(0)}', style: TextStyle(color: kGreen, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Daily loss limit', style: TextStyle(color: Colors.grey)),
                                Text('\ \]{dailyAmount.toStringAsFixed(0)}', style: TextStyle(color: Colors.white)),
                              ],
                            ),
                            SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Max loss limit', style: TextStyle(color: Colors.grey)),
                                Text('\\[ {maxAmount.toStringAsFixed(0)}', style: TextStyle(color: Colors.white)),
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

                            sizeInt = sizeNum \~/ 1;
                            targetInt = (sizeNum * targetPct) \~/ 100;
                            dailyInt = (sizeNum * dailyPct) \~/ 100;
                            maxInt = (sizeNum * maxPct) \~/ 100;
                            savedAccountSize = '$sizeInt';
                            savedTargetAmount = '$targetInt';
                            savedDailyAmount = '$dailyInt';
                            savedMaxAmount = '$maxInt';

                            trades = [];
                            nextTradeId = 1;
                            filter = 'All';
                            weekFilter = 0;
                            _recalc();
                            if (targetInt == 0) {
                              statusText = 'Choose an account size and profit target';
                            }

                            showAddForm = false;
                            _selectedIndex = 1;
                          });
                          _saveAll();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kGreen,
                          foregroundColor: Colors.black,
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
                            border: Border.all(color: Colors.grey),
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
                              color: kGreen,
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
                                    decoration: BoxDecoration(color: pair == 'EUR/USD' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('EUR/USD', style: TextStyle(color: pair == 'EUR/USD' ? Colors.black : Colors.white, fontSize: 11))),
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
                                    decoration: BoxDecoration(color: pair == 'GBP/USD' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('GBP/USD', style: TextStyle(color: pair == 'GBP/USD' ? Colors.black : Colors.white, fontSize: 11))),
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
                                    decoration: BoxDecoration(color: pair == 'XAU/USD' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('XAU/USD', style: TextStyle(color: pair == 'XAU/USD' ? Colors.black : Colors.white, fontSize: 11))),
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
                                    decoration: BoxDecoration(color: pair == 'USD/JPY' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('USD/JPY', style: TextStyle(color: pair == 'USD/JPY' ? Colors.black : Colors.white, fontSize: 11))),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Text('Direction', style: TextStyle(color: kGreen)),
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
                                    decoration: BoxDecoration(color: direction == 'Buy' ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('Buy', style: TextStyle(color: direction == 'Buy' ? Colors.black : Colors.white))),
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
                                    decoration: BoxDecoration(color: direction == 'Sell' ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('Sell', style: TextStyle(color: direction == 'Sell' ? Colors.black : Colors.white))),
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
                                    decoration: BoxDecoration(color: result == 'Win' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('Win', style: TextStyle(color: result == 'Win' ? Colors.black : Colors.white))),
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
                                    decoration: BoxDecoration(color: result == 'Loss' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('Loss', style: TextStyle(color: result == 'Loss' ? Colors.black : Colors.white))),
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    setState(() {
                                      result = 'Open';
                                    });
                                  },
                                  child: Container(
                                    padding: EdgeInsets.all(12),
                                    decoration: BoxDecoration(color: result == 'Open' ? kGreen : kDark, border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                                    child: Center(child: Text('Open', style: TextStyle(color: result == 'Open' ? Colors.black : Colors.white))),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),

                          Text('Amount', style: TextStyle(color: kGreen)),
                          SizedBox(height: 8),
                          result == 'Open'
                              ? Text(
                                  'The amount is added when you close the trade.',
                                  style: TextStyle(color: Colors.grey),
                                )
                              : Row(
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
                                          decoration: BoxDecoration(color: amount == 50 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                          child: Center(child: Text('\$50', style: TextStyle(color: amount == 50 ? Colors.black : Colors.white))),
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
                                          decoration: BoxDecoration(color: amount == 100 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                          child: Center(child: Text('\$100', style: TextStyle(color: amount == 100 ? Colors.black : Colors.white))),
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
                                          decoration: BoxDecoration(color: amount == 250 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                          child: Center(child: Text('\$250', style: TextStyle(color: amount == 250 ? Colors.black : Colors.white))),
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
                                          decoration: BoxDecoration(color: amount == 500 ? kGreen : kDark, border: Border.all(color: kGreen), borderRadius: BorderRadius.circular(8)),
                                          child: Center(child: Text('\$500', style: TextStyle(color: amount == 500 ? Colors.black : Colors.white))),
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
                              color: kDark,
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
                                    Text(pair, style: TextStyle(color: Colors.white)),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Direction', style: TextStyle(color: Colors.grey)),
                                    Text(direction, style: TextStyle(color: Colors.white)),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Result', style: TextStyle(color: Colors.grey)),
                                    Text(result, style: TextStyle(color: Colors.white)),
                                  ],
                                ),
                                SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Profit / Loss', style: TextStyle(color: Colors.grey)),
                                    Text(
                                      result == 'Open' ? 'Open' : (result == 'Loss' ? '-\ \]amount' : '+\\[ amount'),
                                      style: TextStyle(
                                        color: result == 'Open' ? Colors.orange : (result == 'Loss' ? Colors.red : kGreen),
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
                                trades.insert(
                                  0,
                                  Trade(
                                    id: nextTradeId,
                                    pair: pair,
                                    direction: direction,
                                    status: result,
                                    amount: result == 'Open' ? 0 : amount,
                                    time: DateTime.now().millisecondsSinceEpoch,
                                  ),
                                );
                                nextTradeId = nextTradeId + 1;
                                _recalc();

                                showTradeForm = false;
                                _selectedIndex = 3;
                              });
                              _saveAll();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: kGreen,
                              foregroundColor: Colors.black,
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
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text('Cancel', style: TextStyle(color: Colors.white)),
                              ),
                            ),
                          )
                          : _selectedIndex == 0
                    ? SingleChildScrollView(
                        padding: EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Welcome, Trader',
                              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 5),
                            Text(
                              'Your trading overview',
                              style: TextStyle(color: Colors.grey),
                            ),
                            SizedBox(height: 25),
                            Text(
                              'Account Overview',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 15),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.credit_card, color: kGreen),
                                        SizedBox(height: 10),
                                        Text('Balance', style: TextStyle(color: Colors.grey)),
                                        SizedBox(height: 5),
                                        Text(
                                          '\\[ currentBalance',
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
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Icon(Icons.arrow_upward, color: kGreen),
                                            Icon(Icons.arrow_downward, color: Colors.red),
                                          ],
                                        ),
                                        SizedBox(height: 10),
                                        Text('Profit / Loss', style: TextStyle(color: Colors.grey)),
                                        SizedBox(height: 5),
                                        Text(
                                          plText,
                                          style: TextStyle(
                                            color: totalPL < 0 ? Colors.red : kGreen,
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
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.security, color: kGreen),
                                        SizedBox(height: 10),
                                        Text('Win Rate', style: TextStyle(color: Colors.grey)),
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
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.work, color: kGreen),
                                        SizedBox(height: 10),
                                        Text('Total Trades', style: TextStyle(color: Colors.grey)),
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

                            SizedBox(height: 15),

                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.timelapse, color: Colors.orange),
                                        SizedBox(height: 10),
                                        Text('Open Trades', style: TextStyle(color: Colors.grey)),
                                        SizedBox(height: 5),
                                        Text(
                                          '$openCount',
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
                                      color: kDark,
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Icon(Icons.check_circle_outline, color: kGreen),
                                        SizedBox(height: 10),
                                        Text('Closed Trades', style: TextStyle(color: Colors.grey)),
                                        SizedBox(height: 5),
                                        Text(
                                          '${totalTrades - openCount}',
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
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                            ),
                            SizedBox(height: 15),

                            Container(
                              height: 160,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: kDark,
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Center(
                                child: Text(
                                  'Performance chart will appear here',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )

                    : _selectedIndex == 1
                        ? SingleChildScrollView(
                            padding: EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  savedName,
                                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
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
                                    color: kDark,
                                    border: Border.all(
                                      color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : kGreen)),
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        statusLevel == 3 ? Icons.warning : (statusLevel == 4 ? Icons.flag : Icons.check_circle),
                                        color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : kGreen)),
                                      ),
                                      SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          statusText,
                                          style: TextStyle(
                                            color: statusLevel == 3 ? Colors.red : (statusLevel == 2 ? Colors.orange : (statusLevel == 0 ? Colors.grey : kGreen)),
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
                                    color: kDark,
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('Current Balance', style: TextStyle(color: Colors.grey)),
                                      SizedBox(height: 8),
                                      Text(
                                        '\ \]currentBalance',
                                        style: TextStyle(
                                          color: kGreen,
                                          fontSize: 30,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      Text('Profit Target', style: TextStyle(color: Colors.grey)),
                                      SizedBox(height: 8),
                                      Text(
                                        '\\[ savedTargetAmount',
                                        style: TextStyle(color: Colors.white, fontSize: 23),
                                      ),
                                      SizedBox(height: 20),
                                      Text('Profit / Loss so far', style: TextStyle(color: Colors.grey)),
                                      SizedBox(height: 8),
                                      Text(
                                        plText,
                                        style: TextStyle(
                                          color: totalPL < 0 ? Colors.red : kGreen,
                                          fontSize: 23,
                                        ),
                                      ),
                                      SizedBox(height: 20),
                                      Text('Remaining to target', style: TextStyle(color: Colors.grey)),
                                      SizedBox(height: 8),
                                      Text(
                                        '\ \]remaining',
                                        style: TextStyle(color: Colors.white, fontSize: 23),
                                      ),
                                      SizedBox(height: 20),
                                      Text('Challenge Progress', style: TextStyle(color: Colors.grey)),
                                      SizedBox(height: 10),
                                      LinearProgressIndicator(
                                        value: progressPct / 100,
                                        backgroundColor: Colors.grey.shade800,
                                        color: kGreen,
                                        minHeight: 10,
                                      ),
                                      SizedBox(height: 8),
                                      Text('$progressPct% completed', style: TextStyle(color: kGreen)),
                                    ],
                                  ),
                                ),

                                SizedBox(height: 25),

                                Text(
                                  'Risk Limits',
                                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                                SizedBox(height: 15),

                                ListTile(
                                  leading: Icon(Icons.calendar_today, color: kGreen),
                                  title: Text('Daily Drawdown', style: TextStyle(color: Colors.white)),
                                  subtitle: Text('Daily loss limit: \\[ savedDailyAmount', style: TextStyle(color: Colors.grey)),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                ),
                                ListTile(
                                  leading: Icon(Icons.error, color: kGreen),
                                  title: Text('Maximum Drawdown', style: TextStyle(color: Colors.white)),
                                  subtitle: Text('Used: \ \]lossNow of \\[ savedMaxAmount', style: TextStyle(color: Colors.grey)),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                ),
ListTile(
                                  leading: Icon(Icons.map, color: kGreen),
                                  title: Text('Profit Target', style: TextStyle(color: Colors.white)),
                                  subtitle: Text('Target: \ \]savedTargetAmount', style: TextStyle(color: Colors.grey)),
                                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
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
                                    backgroundColor: kGreen,
                                    foregroundColor: Colors.black,
                                    minimumSize: Size(double.infinity, 50),
                                  ),
                                  child: Text('Add Challenge'),
                                ),
                              ],
                            ),
                          )
                          : _selectedIndex == 2
                            ? Center(
                                child: SingleChildScrollView(
                                  padding: EdgeInsets.all(20),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 50,
                                        backgroundColor: kGreen,
                                        child: Icon(Icons.person, color: Colors.black, size: 55),
                                      ),
                                      SizedBox(height: 20),
                                      Text(
                                        'Trader Profile',
                                        style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: Colors.white),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Manage your trading identity and preferences.',
                                        textAlign: TextAlign.center,
                                        style: TextStyle(color: Colors.grey),
                                      ),
                                      SizedBox(height: 30),
                                      ListTile(
                                        leading: Icon(Icons.person_outline, color: Colors.white),
                                        title: Text('Personal Information', style: TextStyle(color: Colors.white)),
                                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.account_circle, color: Colors.white),
                                        title: Text('Trading Accounts', style: TextStyle(color: Colors.white)),
                                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.settings, color: Colors.white),
                                        title: Text('Settings', style: TextStyle(color: Colors.white)),
                                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.notifications, color: Colors.white),
                                        title: Text('Notifications', style: TextStyle(color: Colors.white)),
                                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                      ),
                                      ListTile(
                                        leading: Icon(Icons.help_outline, color: Colors.white),
                                        title: Text('Help and Support', style: TextStyle(color: Colors.white)),
                                        trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : SingleChildScrollView(
                                padding: EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Trading Journal',
                                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Record and analyse your trades.',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                    SizedBox(height: 20),

                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        _filterChip('All'),
                                        _filterChip('Open'),
                                        _filterChip('Wins'),
                                        _filterChip('Losses'),
                                        _filterChip('Buy'),
                                        _filterChip('Sell'),
                                      ],
                                    ),
                                    SizedBox(height: 16),

                                    Container(
                                      width: double.infinity,
                                      padding: EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: kDark,
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${monthNames[DateTime.now().month - 1]} ${DateTime.now().year}',
                                                style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold),
                                              ),
                                              SizedBox(height: 10),
                                              Row(
                                                children: [
                                                  _weekButton(1),
                                                  _weekButton(2),
                                                  _weekButton(3),
                                                  _weekButton(4),
                                                  _weekButton(5),
                                                ],
                                              ),
                                            ],
                                          ),
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.end,
                                            children: [
                                              Text(
                                                _monthPLText(),
                                                style: TextStyle(
                                                  color: _monthPL() < 0 ? Colors.red : kGreen,
                                                  fontSize: 17,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 4),
                                              Text(
                                                _monthCountText(),
                                                style: TextStyle(color: Colors.grey, fontSize: 12),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 16),

                                    ..._buildGroups(),

                                    SizedBox(height: 10),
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
                                        backgroundColor: kGreen,
                                        foregroundColor: Colors.black,
                                        minimumSize: Size(double.infinity, 50),
                                      ),
                                    ),
                                    SizedBox(height: 20),
                                  ],
                                ),
                              ),

        bottomNavigationBar: Container(
          color: kDarker,
          padding: EdgeInsets.all(10),
          child: Container(
            width: double.infinity,
            height: 45,
            decoration: BoxDecoration(
              color: kDark,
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
                        color: _selectedIndex == 0 ? kGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.home,
                            color: _selectedIndex == 0 ? Colors.black : kGreen,
                          ),
                          Text(
                            'Dashboard',
                            style: TextStyle(
                              color: _selectedIndex == 0 ? Colors.black : kGreen,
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
                        color: _selectedIndex == 1 ? kGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.security,
                            color: _selectedIndex == 1 ? Colors.black : kGreen,
                          ),
                          Text(
                            'Challenge',
                            style: TextStyle(
                              color: _selectedIndex == 1 ? Colors.black : kGreen,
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
                        color: _selectedIndex == 3 ? kGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.book,
                            color: _selectedIndex == 3 ? Colors.black : kGreen,
                          ),
                          Text(
                            'Journal',
                            style: TextStyle(
                              color: _selectedIndex == 3 ? Colors.black : kGreen,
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
                        color: _selectedIndex == 2 ? kGreen : Colors.transparent,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person,
                            color: _selectedIndex == 2 ? Colors.black : kGreen,
                          ),
                          Text(
                            'Profile',
                            style: TextStyle(
                              color: _selectedIndex == 2 ? Colors.black : kGreen,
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
      ),
    );
  }
}