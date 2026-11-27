class MsgModel {

  String Name;
  String message;
  String Date;
  //String Description;
  int id;
  //bool isliked;
  
   MsgModel(

    {

        this.id=0,
        required this.Name,
        required this.message,
        required this.Date,
        //required this.Description,
        // this.isliked=false, 

    }
    );
}