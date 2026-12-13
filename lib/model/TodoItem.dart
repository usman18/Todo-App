import 'package:material_ui/material_ui.dart';

class TodoItem extends StatelessWidget {
  final int? _id;
  final String _itemName;
  final String _dateCreated;

  const TodoItem(this._itemName, this._dateCreated, {super.key}) : _id = null;

  TodoItem.map(dynamic obj, {super.key})
      : _itemName = obj['itemname'],
        _dateCreated = obj['datecreated'],
        _id = obj['id'];

  int? get id => _id;

  String get itemName => _itemName;

  String get dateCreated => _dateCreated;

  Map<String, dynamic> toMap() {
    var map = <String, dynamic>{};
    map['itemname'] = _itemName;
    map['datecreated'] = _dateCreated;

    if (_id != null) {
      map['id'] = _id;
    }
    return map;
  }

  TodoItem.fromMap(Map<String, dynamic> map, {super.key})
      : _id = map['id'],
        _itemName = map['itemname'],
        _dateCreated = map['datecreated'];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, top: 8, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            _itemName,
            style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16.9),
          ),
          Padding(
            padding: const EdgeInsets.only(top : 8.0),
            child: Text(
              _dateCreated,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontStyle: FontStyle.italic,
              ),
            ),
          )
        ],
      ),
    );
  }
}
