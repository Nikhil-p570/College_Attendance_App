class Student {
  final String rollNumber;
  final String fullName;
  bool isSelected;

  Student({
    required this.rollNumber,
    required this.fullName,
    this.isSelected = false,
  });
}
