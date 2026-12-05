final String[] CATEGORIES = {"entertainment", "messaging", "productivity", "social media"}; //array of categories (least-most)
final float[] ORBITS = {100, 160, 220, 320}; //distance each planet will be from centre
final float[] SPEEDS = {0.0090, 0.0065, 0.0045, 0.0030}; //speed each planet moves around its orbit (bigger = slower)

ArrayList<Unlock> unlocks = new ArrayList<Unlock>(); //empty list of every unlock (datapoints)
ArrayList<Planet> planets = new ArrayList<Planet>(); //list of categories that will be visualised as planets 
float cx, cy; //these variables will store the centre point of the screen

void setup() {
  size(1000, 800); //window size
  cx = width/2; //sets the centre x pos to half window width
  cy = height/2; //y pos half the window height (we now have a centre)
  textFont(createFont("SansSerif", 16)); //sets the font used for text in sketch
  
  Table table = loadTable("data.csv", "header, csv"); //loads csv file
  for (TableRow row:table.rows()){ //loops through all rows, storing them in table.rows
    unlocks.add(new Unlock(row)); //adds unlock to the total unlocks list
   }
   for (int i = 0; i < CATEGORIES.length; i++){ //loops through number of categories
     planets.add(new Planet(CATEGORIES[i], i, unlocks)); //creates a new Planet object passing the category, pos in array,
                                                         // and all unlock data and adds this object to the planets list
   }
  
  //run check to see if csv is accessed properly
  println(unlocks.size() + " total unlocks");
  for (int i = 0; i<5; i++) { //loops 5 times so the first 5 unlocks are printed only
    Unlock u = unlocks.get(i);
    println(u.app + ", " + u.category + ", " + u.when());
  }
}

void draw() {
  background(10,12,28); //dark navy blue (like a night skyy)
  text("phone unlocks", cx, cy);
  for (Planet i : planets) { // goes through every planet in planets and tells it to update its position
    i.update();
  }
  
  noFill(); //makes the orbit rings transparent
  stroke(255, 22); //sets  orbit ring outline to white ish
  strokeWeight(1); //sets the thickness of ring
  for (Planet i : planets) { //loops through every planet to draw its orbit ring
    ellipse(cx, cy, i.orbitR * 2, i.orbitR * 2); //draws a circle around the centre using the planets orbit radius
  }
  
  for (Planet i : planets) { // goes through every planet in planets and tells it to draw itself
    i.display();
  }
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

//one category = one planet (more used = bigger)
class Planet{
  String name, label; //category name and label for when planet is displayed
  color colour; //planet colour
  int count; //number of unlocks for each vategory
  float radius, x, y; // these will store planet positioning
  float orbitR, angle, speed; //these store the orbit size, current angle and movement speed
  
  Planet(String catName, int index, ArrayList<Unlock> unlocks) { //constructor takes the values passed through
    name = catName;
    label = name;
    colour = catColour(name); //calls method to assign the category/planet colour
    orbitR = ORBITS[index]; //gets the orbit radius for this planet using its position in the categories array
    speed = SPEEDS[index]; //gets speed for planet
    angle = random(TWO_PI); //starts the planet at a random angle around its orbit
    
    count = 0;
    for (Unlock i : unlocks) { //loops through every unlock in unlocks list
      if(i.category.equals(name))  
      count++; //increases count everytime 'name' category is repeated in the list
    }
    radius = count; //planet radius using count (more counts = bigger)
    x = 200 + index*200; // places plnets in order across the screen
    y = height/2; //centres vertically
    }
  
  color catColour(String cat) { //method to colour planet
    if (cat.equals("messaging")) 
      return color(192, 207, 140); //green
    if (cat.equals("social media")) 
      return color(207, 140, 140); //red
    if (cat.equals("productivity")) 
      return color(140, 182, 207); //blue
    if (cat.equals("entertainment"))
      return color(203, 140, 207); //purple
    return color(255); //default in case no match is found (this was a syntax error i kept getting so i asked chatgpt to figure it out)
  }

  void display() { // draws the planet and its category label
    noStroke(); //removes the outline around the planet
    fill(colour); //sets the fill colour to this planet's category colour
    ellipse(x, y, radius * 2, radius * 2); //draws the planet (ellipse uses width and height radius is multiplied by 2

    fill(255); //sets the text colour to white
    textAlign(CENTER, CENTER); //centres the label around its x/y coordinates
    textSize(13); //sets the label text size
    text(label, x, y + radius + 20); //draws the category label underneath the planet
  }
  
  void update() { //method to update the planet's position every frame
    angle += speed; //increases the angle slightly so the planet moves around its orbit
    x = cx + cos(angle) * orbitR; //calculates the x position using the centre, angle and orbit radius
    y = cy + sin(angle) * orbitR; //calculates the y position using the centre, angle and orbit radius
  }
 }
