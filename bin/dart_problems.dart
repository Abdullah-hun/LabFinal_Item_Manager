// ============================================================
// Assignment 1 - Part 1: Dart Problems
// ============================================================

// ---------- Problem 1: sum of even numbers ----------
int sumOfEvens(List<int> numbers) {
  return numbers.where((n) => n % 2 == 0).fold(0, (sum, n) => sum + n);
}

// ---------- Problem 2: word frequency ----------
Map<String, int> wordCount(List<String> words) {
  final Map<String, int> counts = {};
  for (final word in words) {
    counts[word] = (counts[word] ?? 0) + 1;
  }
  return counts;
}

// ---------- Problem 3: Student class ----------
class Student {
  final String name;
  final double gpa;

  Student({required this.name, required this.gpa});

  bool isHonors() => gpa >= 3.5;

  @override
  String toString() => 'Student(name: $name, gpa: $gpa)';
}

// ---------- Problem 4: main ----------
void main() {
  print('=== Problem 1: Sum of evens ===');
  print(sumOfEvens([1, 2, 3, 4, 5, 6, 10])); // 22

  print('\n=== Problem 2: Word count ===');
  print(wordCount(['apple', 'banana', 'apple', 'cherry', 'banana', 'apple']));

  print('\n=== Problem 3 & 4: Honors students sorted by GPA ===');
  final List<Student> students = [
    Student(name: 'Ali', gpa: 3.8),
    Student(name: 'Sara', gpa: 3.2),
    Student(name: 'Omar', gpa: 3.9),
    Student(name: 'Layla', gpa: 3.5),
    Student(name: 'Hassan', gpa: 2.9),
  ];

  final honors = students.where((s) => s.isHonors()).toList()
    ..sort((a, b) => b.gpa.compareTo(a.gpa));

  for (final s in honors) {
    print(s);
  }
}