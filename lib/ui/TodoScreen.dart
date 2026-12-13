import 'package:material_ui/material_ui.dart';
import 'package:todo_app/util/DatabaseHelper.dart';

import '../model/TodoItem.dart';
import 'package:todo_app/util/date_formatter.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key});

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  final TextEditingController _textEditingController = TextEditingController();
  var dbHelper = DatabaseHelper();
  final List<TodoItem> _itemsList = <TodoItem>[];

  @override
  void initState() {
    super.initState();
    _readTodoItemsList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: <Widget>[
          Flexible(
            child: ListView.builder(
              itemBuilder: (_, int position) {
                return Card(
                  color: Colors.white10,
                  child: ListTile(
                    title: _itemsList[position],
                    onTap: () => _updateTodoItemDialog(_itemsList[position], position),
                    trailing: Listener(
                      key: Key(_itemsList[position].itemName),
                      child: Icon(
                        Icons.remove_circle,
                        color: Colors.redAccent,
                      ),
                      onPointerDown: (pointerEvent) => _deleteTodoItem(_itemsList[position].id!, position)
                      ,
                    ),
                  ),
                );
              },
              padding: EdgeInsets.all(8.0),
              reverse: false,
              itemCount: _itemsList.length,
            ),
          )
        ],
      ),
      backgroundColor: Colors.black87,
      floatingActionButton: FloatingActionButton(
        onPressed: _showFormDialog,
        backgroundColor: Colors.redAccent,
        tooltip: 'Tap to add item',
        child: Icon(Icons.add),
      ),
    );
  }

  void _showFormDialog() {
    var alert = AlertDialog(
      content: Row(
        children: <Widget>[
          Expanded(
              child: TextField(
            controller: _textEditingController,
            decoration: InputDecoration(
                labelText: 'Item',
                hintText: 'Add this item',
                icon: Icon(Icons.note_add)),
          ))
        ],
      ),
      actions: <Widget>[
        TextButton(
            onPressed: () {
              _handleSubmit(_textEditingController.text);
              _textEditingController.clear();
              Navigator.pop(context);
            },
            child: Text('Add')),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },
          child: Text('Cancel'),
        )
      ],
    );
    showDialog(
        context: context,
        builder: (_) {
          return alert;
        });
  }

  Future<void> _handleSubmit(String text) async {
    _textEditingController.clear();
    var item = TodoItem(text, dateFormatted());
    int savedItemId = await dbHelper.saveItem(item);
    var addedItem = await dbHelper.getItem(savedItemId);
    setState(() {
      _itemsList.insert(0, addedItem);
    });
  }

  Future<void> _readTodoItemsList() async {
    var items = await dbHelper.getAllItems();
    debugPrint('List $_itemsList');
    for (var item in items) {
      setState(() {
        var todoItem = TodoItem.fromMap(item);
        _itemsList.add(todoItem);
      });
    }
  }

  Future<void> _deleteTodoItem(int id, int position) async{
    await dbHelper.deleteItem(id);

    setState(() {
      _itemsList.removeAt(position);
    });

  }

  void _updateTodoItemDialog(TodoItem item, int position) {

    var alert = AlertDialog(
      title: Text(
        'Update Item'
      ),
      content: Row(
        children: <Widget>[
          Expanded(
            child: TextField(
              controller: _textEditingController,
              decoration: InputDecoration(
                labelText: 'Item',
                icon: Icon(Icons.update)
              ),
            ),
          )
        ],
      ),
      actions: <Widget>[
        TextButton(onPressed: () async{
          TodoItem updatedItem = TodoItem.fromMap({
            'itemname' : _textEditingController.text,
            'datecreated' : dateFormatted(),
            'id' : item.id
          });

          _handleSubmittedUpdate(position, item);
          await dbHelper.updateItem(updatedItem);
          setState(() {
            _readTodoItemsList();
          });
          if (!mounted) return;
          Navigator.pop(context);

        }, child: Text(
          'Update'
        )),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(
          'Cancel'
        ))
      ],

    );
    showDialog(context: context, builder: (_) {
      return alert;
    });

  }

  void _handleSubmittedUpdate(int position, TodoItem item) {
    _itemsList.removeWhere((element) => _itemsList[position].id == item.id);
  }
}
