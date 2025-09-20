class TodoModel {
  String title;
  String description;
  String date;
  int id;

  TodoModel({

    this.id = 0,
    required this.description,
    required this.date,
    required this.title,
  });
}