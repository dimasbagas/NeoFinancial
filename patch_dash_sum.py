import os

# --- PATCH DASHBOARD ---
file_path = 'lib/screeen/dashboard.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

dashboard_target = """        Row(
          children: [
            Expanded(
              child: _metricCard(
                "Net Worth",
                _formatCurrency(netWorth),
                Colors.purple.shade100,
              ),
            ),
          ],
        ),
      ],
    );
  }"""

dashboard_replacement = """        Row(
          children: [
            Expanded(
              child: _metricCard(
                "Net Worth",
                _formatCurrency(netWorth),
                Colors.purple.shade100,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildDailyBudgetCard(provider),
      ],
    );
  }

  Widget _buildDailyBudgetCard(FinanceProvider provider) {
    double totalBudget = provider.budgets.fold(0.0, (sum, b) => sum + b.amount);
    if (totalBudget == 0) return const SizedBox();

    double totalExpense = provider.transactions
        .where((t) => !t.isIncome && t.date.month == DateTime.now().month && t.date.year == DateTime.now().year)
        .fold(0.0, (sum, t) => sum + t.amount);
    
    double remainingBudget = totalBudget - totalExpense;
    int daysInMonth = DateUtils.getDaysInMonth(DateTime.now().year, DateTime.now().month);
    int remainingDays = daysInMonth - DateTime.now().day + 1;
    double dailySafeToSpend = remainingBudget > 0 ? remainingBudget / remainingDays : 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dailySafeToSpend > 0 ? Colors.cyanAccent.shade100 : Colors.redAccent.shade100,
        border: Border.all(color: Colors.black, width: 3),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(4, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.fastfood, color: Colors.black),
              SizedBox(width: 8),
              Text('Batas Jajan Hari Ini', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatCurrency(dailySafeToSpend),
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 32),
          ),
          const SizedBox(height: 4),
          Text(
            dailySafeToSpend > 0 ? 'Aman! Belanjakan ini tanpa melebihi budget.' : 'Oops! Budget bulananmu sudah habis/minus.',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }"""

content = content.replace(dashboard_target, dashboard_replacement)
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)


# --- PATCH SUMMERY ---
file_path = 'lib/screeen/summery.dart'
with open(file_path, 'r', encoding='utf-8') as f:
    content = f.read()

summery_target = """                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}"""

summery_replacement = """                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Top 5 Expenses
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.orangeAccent.shade100,
                  border: Border.all(color: Colors.black, width: 3),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(5, 5))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('TOP 5 PENGELUARAN TERBESAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        final expenses = provider.transactions.where((t) => !t.isIncome).toList();
                        expenses.sort((a, b) => b.amount.compareTo(a.amount));
                        final top5 = expenses.take(5).toList();

                        if (top5.isEmpty) {
                          return const Text('Belum ada data pengeluaran.', style: TextStyle(fontStyle: FontStyle.italic));
                        }

                        return Column(
                          children: top5.asMap().entries.map((entry) {
                            int idx = entry.key;
                            var tx = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(color: Colors.black, width: 2),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
                              ),
                              child: Row(
                                children: [
                                  Text('#${idx + 1}', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.red)),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(tx.description.isEmpty ? tx.category : tx.description, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                        Text(tx.date.toString().split(' ')[0], style: const TextStyle(fontSize: 12, color: Colors.black54)),
                                      ],
                                    ),
                                  ),
                                  Text(formatRupiah(tx.amount), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                                ],
                              ),
                            );
                          }).toList(),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}"""

content = content.replace(summery_target, summery_replacement)
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)
