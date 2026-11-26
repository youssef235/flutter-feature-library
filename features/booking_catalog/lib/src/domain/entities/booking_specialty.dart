/// One booking specialty chip (design b1: حلاقة / أسنان / سبا / تدريب).
final class BookingSpecialty {
  const BookingSpecialty({required this.id, required this.name});

  final String id;
  final String name;

  @override
  bool operator ==(Object other) =>
      other is BookingSpecialty && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}
