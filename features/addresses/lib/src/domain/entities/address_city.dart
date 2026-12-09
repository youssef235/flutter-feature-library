/// One delivery city the app ships to, with the price the owner set for it.
///
/// The customer picks one of these on an address; the cart then asks the
/// server to price delivery for that city instead of using a fixed number.
final class AddressCity {
  const AddressCity({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final double price;
}
