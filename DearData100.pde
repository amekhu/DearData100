final String[] CATEGORIES = {"entertainment", "messaging", "productivity", "social media"}; //array of categories (least-most)
final float[] ORBITS = {100, 160, 220, 320}; //distance each planet will be from centre
final float[] SPEEDS = {0.0090, 0.0065, 0.0045, 0.0030}; //speed each planet moves around its orbit (bigger = slower)

ArrayList<Unlock> unlocks = new ArrayList<Unlock>(); //empty list of every unlock (datapoints)
ArrayList<Planet> planets = new ArrayList<Planet>(); //list of categories that will be visualised as planets 

float cx, cy; //these variables will store the centre point of the screen
Planet hoveredPlanet = null; //stores the Planet currently being hovered over, initally has no object so null
Planet selectedPlanet = null; //stores the cat planet clicked and opened, null =no category open
String tipLine1 = null; //stores the first line of the box shown when hovering over an unlock dot
String tipLine2 = null; //stores second line of hover box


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

void mousePressed(){
  if (selectedPlanet == null){ // checks were at category view
    if (hoveredPlanet != null){ //if mouse over a planet
      selectedPlanet = hoveredPlanet; //opens app view when clicked
    }
  }
  else if (hoveredPlanet == null){ //if the click wasn't on an app planet or one of its dots
    selectedPlanet = null; //back to category view
  }
}

void draw() {
  background(10,12,28); //dark navy blue (like a night skyy)
  tipLine1 = null; //resets hover box every frame
  tipLine2 = null;
  
  if (selectedPlanet == null){ //default category view (no cat clicked)
    fill(200,170,80); //yellow colour for text (like a sun)
    textAlign(CENTER, CENTER); //centres the text (has to be set again bcs hover box changes it)
    text(unlocks.size() + " phone unlocks", cx, cy);
    for (Planet i : planets) { // goes through every planet in planets and tells it to update its position
      i.update();
    }
    hoveredPlanet = null; //resets hoveredPlanet at the start of every frame
    for (Planet i : planets) { //checks every planet to see if the mouse is over it
      if (i.isOver()) { //checks whether the mouse is inside this planet
        hoveredPlanet = i; //stores the planet the mouse is currently over
      }
    }
    for (Planet i : planets) { //updates the hover and dim effects after finding the hovered planet
      i.updateHover();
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
  
  else{ //category is clicked
    hoveredPlanet = null; //reset hover
    fill(200,170,80); //yellow
    textAlign(CENTER, CENTER); //centres the text again (the hover box changes it)
    text(selectedPlanet.name, cx, cy); //displays what cat was clicked
    for(App app: selectedPlanet.apps){ //checks every app to see if the mouse is over it (or over one of its dots)
      if (app.isOver()){
        hoveredPlanet = app; //an App can be stored here because it is also a Planet
      }
    }
    for(App app: selectedPlanet.apps){ //goes through every app now the hovered one has been found
      app.updateHover(); //inherited from Planet, highlights the hovered app and dims the others
      app.updateTip(); //checks if the mouse is over one of this apps dots and sets the hover box text
      app.display(); //draws apps as planets (and their dots)
    }
  }
  drawTip(); //draws the hover box last so it sits on top of everything
}

//draws a small box beside the mouse showing the date and time of the unlock dot being hovered over
void drawTip(){
  if (tipLine1 == null) return; //does nothing if no dot is being hovered over
  textSize(12);
  float w = max(textWidth(tipLine1), textWidth(tipLine2)) +20; //works out width of box to fit text
  float h = 46; //height
  float tx = constrain(mouseX + 16, 6, width - w -6); //places box beside mouse, but within window
  float ty = constrain(mouseY +16, 6, height - h -6);
  stroke(255); //white
  strokeWeight(1);
  fill(15, 18,40, 235); //dark box
  rect(tx,ty,w,h,8); //draws box (rounds corners)
  noStroke();
  textAlign(LEFT, TOP);
  fill(255);
  text(tipLine1, tx+10, ty+8); //date and time
  text(tipLine2, tx+10, ty+26); //app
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
  float hover = 0; //highlights planet
  float dark = 0; //darkens planet
  ArrayList<App> apps = new ArrayList<App>(); //stores all the different apps used in this category
  
  Planet(String catName, int index, ArrayList<Unlock> unlocks) { //constructor takes the values passed through (for categories)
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
    
    //groups all the unlocks in this category by the app they came from
    for (Unlock i : unlocks) { //loops through every unlock in the unlocks list
      if (i.category.equals(name)) { //checks the unlock belongs to this category
        App found = null; //temporary variable, stays null if this app doesn't have a planet yet
        for (App app:apps) { //loops through the apps already made for this category
          if (app.name.equals(i.app)) 
          found = app; //if an app planet with the same name exists, store it
        }
        if (found == null) { //if this app hasn't been added yet
          found = new App(i.app, colour); //creates a new app planet using the app name and its category colour
          apps.add(found); //adds it to this categorys list of apps
        }
        found.unlocks.add(i); //stores unlock inside its matching app
      }
     }
     
    for (int j = 0; j < apps.size(); j++) {//loops through every app in cat
      App app = apps.get(j); //gets current app
      float appAngle = TWO_PI*j/apps.size(); //gets angle for aopp to distribute evenly
      float appOrbit = 180; //distance from centre
      app.x = cx + cos(appAngle) * appOrbit; //x pos
      app.y = cy + sin(appAngle) * appOrbit; //y pos
      app.radius = (app.unlocks.size()*2)+10; //app size based off its unlock count
      app.count = app.unlocks.size(); //stores the number of unlocks so hover label displays it
    }
     
   }
    
   Planet(String appName, color appColour){ //second contructor for different values passed (for App planet)
     name = appName;
     label = name;
     colour = appColour;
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
    float currentRadius = radius * (1 + hover * 0.18); //slightly expands plaent when hovered
    float transparency = 255 * (1-dark*0.7); //a set darkness for planets not hovered over
    
    noStroke(); //removes the outline around the planet
    fill(colour, transparency); //sets the fill colour to this planet's category colour
    ellipse(x, y, currentRadius * 2, currentRadius * 2); //draws the planet (ellipse uses width and height radius is multiplied by 2
    
    if (hover > 0.05){
      noFill();
      stroke(255, transparency * hover * 0.8); //sets the outline to white and fades it in with the hover effect
      strokeWeight(2); //makes the outline thicker
      ellipse(x, y, currentRadius * 2 + 14, currentRadius * 2 + 14); //draws a ring around the planet
    }
    
    noStroke(); //removes the outline before drawing text
    fill(255, transparency * (0.55 + hover * 0.45)); //makes the label brighter when its planet is hovered
    textAlign(CENTER, CENTER); //centres the label around its x/y coordinates
    textSize(13); //sets the label text size
    text(label, x, y + currentRadius + 20); //draws the category label underneath the planet

    if (hover > 0.5) { //only displays the unlock count once the hover effect is more than halfway complete
      fill(255, transparency * 0.6); //sets the unlock count text to slightly transparent white
      textSize(11); //makes the unlock count text smaller than the category label
      text(count + " unlocks", x, y + currentRadius + 36); //displays the number of unlocks underneath the category label
    }
  }
  
  void update() { //method to update the planet's position every frame
    angle += speed; //increases the angle slightly so the planet moves around its orbit
    x = cx + cos(angle) * orbitR; //updates x pos
    y = cy + sin(angle) * orbitR; //updates y pos
  }
  
  boolean isOver(){
    return dist(mouseX, mouseY, x, y) < radius; //return true if the distance between mouse pos and planet pos 
  }                                            // are within the planets radius (that means its hovered)
  
  void updateHover() {
    hover = lerp(hover, (this == hoveredPlanet)?1:0, 0.15); //1 if hovered, 0 if not
    boolean otherHovered = (hoveredPlanet != null && hoveredPlanet != this); //checks if another planet is being hovered
    dark = lerp(dark, otherHovered ? 1 : 0, 0.12); //gradually dims planet if another is hovered (gradually with lerp)
  }
  
 }

//one app = one planet, orbited by every individual unlock
class App extends Planet{
  ArrayList<Unlock> unlocks = new ArrayList<Unlock>(); //stores every unlock belonging to the app
  int hoveredDot = -1; //stores which dot the mosue is over (-1 means no dot)
  App(String app, color appcolour){
    super(app, appcolour); //runs second constructor
  }
  
  PVector dotPos(int index){
    float dotAngle = TWO_PI*index/unlocks.size(); //spaces dots evenly around app
    float dotOrbit = radius*(1 + hover*0.18) + 12; //distance from app centre (uses hovered size so
                                                   //dots dont overlap the planet
    return new PVector(x+ cos(dotAngle)*dotOrbit, y + sin(dotAngle) * dotOrbit); //returns dot x and y pos
  }
  
  int dotUnderMouse(){ //checks  every dot and returns the number of the hovered one (-1 if none)
    for (int i=0; i<unlocks.size(); i++){
      PVector p = dotPos(i); //gets this dots pos
      if (dist(mouseX, mouseY, p.x, p.y) < 9){ //checks if mouse is close enough to dot
        return i;
      }
    }
    return -1;
  }
  
  boolean isOver(){ //overrides Planets isOver check method so hovering a dot is like hovering the app
    return super.isOver() || dotUnderMouse() != -1; //true if the mouse is over the planet (Planets version) or one of its dots
  }
  
  void updateTip(){ //sets the hover box text if mouse is over one of this apps dots
    hoveredDot = dotUnderMouse(); //stores which dot is hovered (-1 if none)
    if (hoveredDot != -1){
      tipLine1 = unlocks.get(hoveredDot).when(); //date and time of that individual unlock
      tipLine2 = name; //which app it came from
    }
  }
  
  void display(){ //overrised Planets display method so dots get drawn too
    super.display(); //runs planets first so everything else is drawns first
    float transparency = 255 * (1-dark*0.7); //same dimming as the planets so dots fade with their app
    noStroke(); //removes outlines of dots
    fill (255, transparency);
    for (int i=0; i < unlocks.size(); i++){ //loops through every unlock belonging to app
      PVector p = dotPos(i); //gets position of dot
      if (i==hoveredDot){
        ellipse(p.x, p.y, 11, 11); //draws the hovered dot slightly bigger
       } else {
        ellipse(p.x, p.y, 6, 6); //draws one small dot for this unlock
      }
    }
  }
}
