class Expense {
  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String? note;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    this.note,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'amount': amount,
        'date': date.millisecondsSinceEpoch,
        'category': category,
        'note': note,
      };

  factory Expense.fromMap(Map<String, dynamic> map) => Expense(
        id: map['id'],
        title: map['title'],
        amount: map['amount'],
        date: DateTime.fromMillisecondsSinceEpoch(map['date']),
        category: map['category'],
        note: map['note'],
      );
}

const List<Map<String, dynamic>> kCategories = [
  {'name': 'Еда', 'icon': '🍔', 'color': 0xFFE53935},
  {'name': 'Транспорт', 'icon': '🚗', 'color': 0xFF1E88E5},
  {'name': 'Жильё', 'icon': '🏠', 'color': 0xFF43A047},
  {'name': 'Развлечения', 'icon': '🎮', 'color': 0xFF8E24AA},
  {'name': 'Здоровье', 'icon': '💊', 'color': 0xFF00ACC1},
  {'name': 'Одежда', 'icon': '👕', 'color': 0xFFFF7043},
  {'name': 'Образование', 'icon': '📚', 'color': 0xFFFFB300},
  {'name': 'Прочее', 'icon': '💳', 'color': 0xFF78909C},
];
