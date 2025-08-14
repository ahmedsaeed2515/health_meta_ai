String composeRoomId(String a, String b) {
  final List<String> list = <String>[a, b]..sort();
  return '${list[0]}_${list[1]}';
}
