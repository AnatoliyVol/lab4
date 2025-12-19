import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  await initializeDateFormatting('ru');
  runApp(const MaterialApp(home: CalPg()));
}

class CalPg extends StatefulWidget {
  const CalPg({super.key});

  @override
  State<CalPg> createState() => _CalPgSt();
}

class _CalPgSt extends State<CalPg> {
  final now = DateTime.now();
  late int m, y;

  @override
  void initState() {
    m = now.month;
    y = now.year;
    super.initState();
  }

  void chM(int d) {
    setState(() {
      m += d;
      if (m > 12) {
        m = 1;
        y++;
      }
      if (m < 1) {
        m = 12;
        y--;
      }
    });
  }

  void pickY() async {
    var tmpY = y;
    final pick = await showDialog<int>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setStDlg) {
            return AlertDialog(
              title: const Text("Год"),
              content: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.remove),
                    onPressed: () => setStDlg(() => tmpY--),
                  ),
                  Expanded(
                    child: Center(
                      child: Text(
                        '$tmpY',
                        style: const TextStyle(fontSize: 22),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () => setStDlg(() => tmpY++),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text("OK"),
                  onPressed: () => Navigator.pop(ctx, tmpY),
                )
              ],
            );
          },
        );
      },
    );
    if (pick != null) setState(() => y = pick);
  }

  void goNow() => setState(() {
    m = now.month;
    y = now.year;
  });

  @override
  Widget build(BuildContext ctx) {
    final mNm = DateFormat('MMMM', 'ru').format(DateTime(y, m));
    final notNow = m != now.month || y != now.year;
    final first = DateTime(y, m, 1);
    final firstWd = first.weekday;
    final days = DateTime(y, m + 1, 0).day;

    final List<Widget> lines = [];

    // Шапка с днями недели
    lines.add(
      Row(
        children: ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]
            .map(
              (w) => Expanded(
            child: Center(
              child: Text(
                w,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        )
            .toList(),
      ),
    );

    var d = 1;
    var rowCnt = 0;
    while (d <= days) {
      final List<Widget> r = [];
      for (var i = 1; i <= 7; i++) {
        if (rowCnt == 0 && i < firstWd) {
          r.add(const Expanded(child: SizedBox()));
        } else if (d > days) {
          r.add(const Expanded(child: SizedBox()));
        } else {
          final isNow = (y == now.year && m == now.month && d == now.day);
          r.add(
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isNow ? Colors.blueAccent : null,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    '$d',
                    style: TextStyle(
                      fontWeight:
                      isNow ? FontWeight.bold : FontWeight.normal,
                      color: isNow ? Colors.white : Colors.black,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          );
          d++;
        }
      }
      lines.add(Row(children: r));
      rowCnt++;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Календарь'),
        backgroundColor: Colors.cyan[100],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // панель месяца/года
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => chM(-1),
                ),
                GestureDetector(
                  onTap: pickY,
                  child: Row(
                    children: [
                      Text(
                        mNm,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$y',
                        style: const TextStyle(fontSize: 20),
                      ),
                      const Icon(Icons.arrow_drop_down),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => chM(1),
                ),
              ],
            ),
            if (notNow)
              TextButton.icon(
                icon: const Icon(Icons.today),
                label: const Text("Текущий месяц"),
                onPressed: goNow,
              ),
            const SizedBox(height: 10),
            ...lines,
          ],
        ),
      ),
    );
  }
}
