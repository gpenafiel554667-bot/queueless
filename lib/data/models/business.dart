/// Another place for an owner who already has an account.
class NewPlaceForOwner {
  const NewPlaceForOwner({
    required this.ownerUid,
    required this.name,
    required this.address,
    required this.type,
  });

  final String ownerUid, name, address, type;
}

class PlaceEdit {
  const PlaceEdit({
    required this.placeId,
    required this.name,
    required this.address,
    required this.type,
  });

  final String placeId, name, address, type;
}
