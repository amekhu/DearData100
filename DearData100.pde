final String[] CATEGORIES = {"entertainment", "messaging", "productivity", "social_media"}; //array of categories (least-most)
ArrayList<Unlock> allUnlocks = new ArrayList<Unlock>(); //empty list of every unlock (datapoints)

void setup() {
  size(1000, 800); //window size
  Table table = loadTable("data.csv", "header, csv"); //loads csv file
  for (TableRow row:table.rows()){ //loops through all rows, storing them in table.rows
    allUnlocks.add(new Unlock(row)); //adds unlock to the allUnlocks list
   }
  
  //run check to see if csv is accessed properly
  println(allUnlocks.size() + " total unlocks");
  for (int i = 0; i<5; i++) { //loops 5 times so the first 5 unlocks are printed only
    Unlock u = allUnlocks.get(i);
    println(u.app + ", " + u.category + ", " + u.when());
  }
}

void draw() {
  background(10,12,28); //dark navy blue (like a night skyy)
}

//one row = one unlock
class Unlock{
  String app, category, time, date; //each unlock will have these fields
  Unlock(TableRow row){ //constructor
    app = row.getString("app"); //gets values from the column
    category = row.getString("category");
    time = row.getString("time");
    date = row.getString("date");
  }
    
  String when(){ //method to put date and time together
    return (date + " at " + time);
  }
}
  
