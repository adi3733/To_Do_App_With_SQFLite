//import "dart:math";

import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:to_do_sqflite/database.dart";
import "todo_model.dart";

class TodoAppUI extends StatefulWidget {
  const TodoAppUI({super.key});

  @override
  State createState() => _todoAppUIState();
}

// ignore: camel_case_types
class _todoAppUIState extends State<TodoAppUI> {
  TextEditingController titleController = TextEditingController();
  TextEditingController descrController = TextEditingController();
  TextEditingController dateController = TextEditingController();

  List<TodoModel> todoCards = [];

  List<Color> colorList = [
    Color.fromRGBO(250, 232, 232, 1),
    Color.fromRGBO(232, 237, 250, 1),
    Color.fromRGBO(250, 249, 232, 1),
    Color.fromRGBO(250, 232, 250, 1),
  ];

  @override
  void initState(){
    super.initState();
    getData();
  }

  void getData() async{
    List<Map> cardList =await TodoDatabase().getTodoItems();
   // log("CARD LIST: $cardList");
    for(var element in cardList){
      todoCards.add(
        TodoModel(
          date:element['date'],
          description:element['description'],
          title:element['title'],
          id:element['id'],

        ),
      );
    }
    setState(() {});
  }

  void clearController(){
    titleController.clear();
    descrController.clear();
    dateController.clear();
  }

  void submit(bool doEdit, [TodoModel? obj]){
    if(titleController.text.isNotEmpty && 
    descrController.text.isNotEmpty && 
    dateController.text.isNotEmpty
    ){
      if(doEdit){
        obj!.title = titleController.text;
        obj.description = descrController.text;
        obj.date = dateController.text;

        Map<String,dynamic> mapObj = {
          'title':obj.title,
          'description':obj.description,
          'date':obj.date,
          'id':obj.id,
        };
        TodoDatabase().updateTodoItem(mapObj);
      }
      else{
        todoCards.add(
          TodoModel(
            title: titleController.text,
            description: descrController.text, 
            date: dateController.text, 
            
            ),
        );

        Map<String,dynamic> dataMap = {
          'title':titleController.text,
          'description':descrController.text,
          'date':dateController.text,
        };
        TodoDatabase().insertToDoItem(dataMap);
      }
      clearController();
      setState(() {});
    }
    Navigator.of(context).pop();
  }

  showBottomSheet(bool doEdit,[TodoModel? obj]) {
    return showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Create TO DO",
                    style: TextStyle(
                      fontSize: 22,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 10),
              Text(
                "Title",
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: titleController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Description",
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: descrController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 10),
              Text(
                "Date",
                style: TextStyle(
                  fontSize: 20,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              TextField(
                controller: dateController,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: Color.fromRGBO(2, 167, 177, 1),
                    ),
                  ),
                  suffixIcon: Icon(Icons.calendar_month),
                ),
                onTap: () async {
                  DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2026),
                  );
                  if (pickedDate != null) {
                    dateController.text = DateFormat.yMMMd().format(pickedDate);
                  }
                },
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () {
                      if(doEdit==true){
                        submit(true, obj);
                      }else{
                        submit(false);
                      }
                    },
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all(
                        Color.fromRGBO(2, 167, 177, 1),
                      ),
                    ),
                    child: Text("Submit"),
                  ),
                ],
              ),
              SizedBox(height: 30),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: Text(
            "TO DO App",
            style: TextStyle(
              fontSize: 25,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: Colors.blue,
        ),
        body: ListView.builder(
          itemCount: todoCards.length,
          itemBuilder: (context, index) {
            return Padding(
              padding: EdgeInsets.all(20),
              child: Container(
                decoration: BoxDecoration(
                  color: colorList[index % colorList.length],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          height: 70,
                          width: 70,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(30),
                            child: Image.asset("assets/icon/todo_icon.png"),
                          ),
                        ),
                        SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                todoCards[index].title,
                                
                                style: TextStyle(
                                  fontSize: 23,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 20),
                              Text(
                                todoCards[index].description,
                                
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Padding(
                      padding: EdgeInsets.all(10),
                      child: Row(
                        children: [
                          Text(todoCards[index].date),

                          Spacer(),
                          GestureDetector(
                            onTap: (){
                              titleController.text =todoCards[index].title;
                              descrController.text = todoCards[index].description;
                              dateController.text = todoCards[index].date;

                              showBottomSheet(true,todoCards[index]);
                            },
                            child:Icon(Icons.edit) ,
                          ),
                          
                          SizedBox(width: 10),

                          GestureDetector(
                            onTap: (){
                              int id = todoCards[index].id;
                              todoCards.removeAt(index);
                              TodoDatabase().deleteTodoItem(id);
                              setState(() {});
                            },
                            child: Icon(Icons.delete),
                          ),
                          
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () {
            //clearController();
            showBottomSheet(false);
          },
          backgroundColor: Colors.blue,
          child: Icon(Icons.add),
        ),
      ),
    );
  }
}

