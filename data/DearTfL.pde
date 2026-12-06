// ---------- LISTS & ARRAYS ----------
ArrayList<Station> stations = new ArrayList<Station>(); // creates an arraylist for stations , resizable list that holds every Station object (grows as the csv loads)
ArrayList<Event> events = new ArrayList<Event>(); // creates an arraylist for events 

int[] metropolitan = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13}; // these numbers are the positions of the stations in the stations list, these are all in the order each line passes through them
int[] bakerloo = {9, 14, 15}; // same stations on the Bakerloo line part of my route
int[] elizabeth = {13, 16, 17, 18}; //  9 and 13 appear on two lines as you can see on metropolitan and elizabeth, as they are interchanges. 

String[] categories = {"Waiting or delays", "Crowding or congestion", "Navigation or signage",
  "Obstruction/accessibility", "Disruptive behaviour", "Service/equipment issue",
  "Environmental condition", "Helpful/positive interaction", "Other/unsure"}; // this creates a string array named categories, laying out each possible event category

color[] colours = {color(220, 50, 50), color(240, 150, 0), color(40, 60, 140), // this creates an array for colors, this associates each type of category with a specific color for a nice and visually satisfying display
  color(130, 60, 170), color(150, 30, 30), color(30, 130, 200),
  color(20, 160, 140), color(50, 170, 80), color(150, 150, 150)};

// for the arrays above, categories and colours are parallel arrays - for example, colour[0] is the colour for categories[0].

int[] totalSeconds = new int[9]; // creates an array with 9 elements named totalSeconds, this is for each category to have a totalSeconds counter, to see which category most time was spent on during my journeys, as well as individual time consumption.

// -------- HOVER, ZOOM & DRAG SETTINGS ---------
Event hovered = null; // keeps track of which dot the mouse is currently over, it keeps refreshing for null 

float zoom = 1; // the normal, default zoom size.
float offsetX = 0; // keeps count and record of how far the map has been dragged in terms of x axis , r resets it
float offsetY = 0; // same, keeps count and record of how far the map has been dragged in terms of y axis , r resets it
float mapBottom = 470; // position where the map area ends - this prevents dragging the map from the legend
float panelTop = 485; // this marks where the text within my legend begins

// --------- SETUP (runs once at the start) --------
void setup() {
  size(1280, 720); // this sets my window size in pixels (width x height) 
  addStations(); // fills the station list with every station's name and map position, before the events from commute_observations.csv are loaded.

  String[] lines = loadStrings("commute_observations.csv"); // reads the csv from my commute_observations folder, giving back a string array with one line of the file per element 
  for (int i = 0; i < lines.length; i++) { // goes through every line, one at a time, progressing through index
    String[] parts = split(lines[i], '|'); // cuts the line ( || ) , which i have purposefully designed my csv data around in order to identify which data is which - this gives 7 parts
    if (parts.length == 7) { // a safety check to ensure that all of the 7 intended data points are present
      Event e = new Event(parts); // builds the event, based off of the 7 divided parts - it works out the event and places the dot on the map accordingly
      events.add(e); // this adds it to the event list
      totalSeconds[e.category] += e.duration; // this adds the event's duration to its category's running total e.g "Waiting or delays", this works the same way as the parallel arrays for color and category earlier.
    }
  }

  stackOverlaps(); // this runs when everything is loaded and it finds dots that land in the same spot, spreading them into rows of 8 - part of my event overlap fix - this prevents events that happen at roughly the same coordinates to not hide eachother.
  println("loaded " + events.size() + " events"); // prints the number of events loaded to the console, just for my peace of mind that each one of my commute_observations data points have been loaded
}

// -------- DRAW (runs every frame) ---------
void draw() {
  background(255); // makes the screen white to prevent "smearing", happened a lot during testing

  drawLine(metropolitan, color(155, 0, 86)); // draws each tube line in its TfL colour e.g the metropolitan one is magenta
  drawLine(bakerloo, color(178, 99, 0));
  drawLine(elizabeth, color(105, 80, 161));

  for (Station s : stations) { // draws every single station and its text label
    s.display();
  }
  for (Event e : events) { // "for each event in the event listcall it e" - on each pass, e is the next event.
    e.display(e == hovered); // == compares, asking if its the same event stored in hovered, outputting a boolean true for the dot the user has their mouse on
  }

  fill(255);
  noStroke();
  rect(0, mapBottom, width, height - mapBottom); // this code block (includes lines above it) draws the white box below the "mapbottom"
  stroke(200);
  strokeWeight(1);
  line(0, mapBottom, width, mapBottom); // this line and the 2 above it draw a thin divider between the map and the panel

// the reason the bottom legend panel is drawn after the map loads, is so that dots and lines never end up into the legend section

  drawTitle(); // loads the title, "Dear TfL" 
  drawKey(); // loads all the legend - category - colour and impact as well as dot size
  drawTotals(); // loads the total time recorded per category - plus overall total, does it a bit later on in the program for most accurate totals (after all csv data is loaded)
  drawInstructions(); // loads the entire part regarding instructions on how to interact with the sketch

  if (hovered != null) { // prevents calling null on something not hovered
    hovered.showDetails(); // if a mouse is over a dot, its details box is shown - this shows tihngs like time, type, impact, duration, description.
  }
}

// -------- MOUSE & KEYBOARD CONTROLS --------
void mouseMoved() { // this runs everytime the mouse moves
  hovered = null; // assumes the mouse is over no dot 
  for (Event e : events) {
    if (e.mouseOver()) {
      hovered = e;
    }
  }
}

void mouseDragged() { // runs while the mouse moves with the button held down
  if (mouseY < mapBottom) { // this means dragging only works on the map, not on the bottom panel
    offsetX += mouseX - pmouseX; // distance of mouse drag is added to the offsetX and offsetY
    offsetY += mouseY - pmouseY; // above line
  }
}

void keyPressed() { // runs everytime a key is pressed and make sure its an actual significant one 
  if (keyCode == UP) { // a significant key in my program would be up arrow, which zooms in
    zoom = zoom * 1.2; // once the up arrow is detected, it goes back to the zoom, and multiplies it by 1.2 ,giving a 20% zoom each key press
  }
  if (keyCode == DOWN) { // this reads for a down arrow, which in turn does a different calculation
    zoom = zoom / 1.2; // the calculation that the down arrow key dooes is a 1.2 division - this removes 20% from zoom, zooming out by 20% each press.
  }
  zoom = constrain(zoom, 1, 6); // it gives the zoom a limit, this prevents zooming out of the map forever or zooming in forever

  if (key == 'r' || key == 'R') { // this runs everytime a key is pressed and it checks for r or R - incase user has caps lock enabled etc
    zoom = 1; // this resets the zoom exactly back to 1, discarding all negative or positive multiplication to zoom
    offsetX = 0; // this fixes the x offset 
    offsetY = 0; // this fixes the y offset 
  }
}

// --------- MAP POSITION -> SCREEN POSITION --------
float sx(float x) {
  return x * zoom + offsetX; // every station line and dot has a fixed position on the map - this function and the one below turn it into where it appears on the screen at  that moment, scaling it by zoom then shifting it by how far the user drags
}

float sy(float y) {
  return y * zoom + offsetY; // same as above function but for y 
}

// --------- STATIONS ---------
void addStations() { // each line creates one station object, adding it to the stations list
  stations.add(new Station("Northwood", 51.61128, -0.42378, 80, 110, 0));
  stations.add(new Station("Northwood Hills", 51.60062, -0.40936, 140, 160, 0));
  stations.add(new Station("Pinner", 51.59288, -0.38084, 200, 210, 0));
  stations.add(new Station("North Harrow", 51.58500, -0.36253, 260, 260, 0));
  stations.add(new Station("Harrow-on-the-Hill", 51.57939, -0.33702, 320, 310, 0));
  stations.add(new Station("Northwick Park", 51.57865, -0.31816, 400, 310, 1));
  stations.add(new Station("Preston Road", 51.57202, -0.29486, 480, 310, 1));
  stations.add(new Station("Wembley Park", 51.56337, -0.27932, 560, 310, 1));
  stations.add(new Station("Finchley Road", 51.54695, -0.17989, 770, 310, 1));
  stations.add(new Station("Baker Street", 51.52316, -0.15687, 860, 310, 4));
  stations.add(new Station("Great Portland St", 51.52375, -0.14392, 925, 310, 3));
  stations.add(new Station("Euston Square", 51.52565, -0.13502, 990, 310, 1));
  stations.add(new Station("King's Cross St Pancras", 51.53091, -0.12388, 1060, 310, 3));
  stations.add(new Station("Farringdon", 51.52016, -0.10473, 1120, 360, 2));
  stations.add(new Station("Regent's Park", 51.52344, -0.14713, 860, 360, 2));
  stations.add(new Station("Oxford Circus", 51.51517, -0.14119, 860, 410, 2));
  stations.add(new Station("Liverpool Street", 51.51765, -0.08644, 1150, 390, 2));
  stations.add(new Station("Whitechapel", 51.51976, -0.06009, 1180, 420, 2));
  stations.add(new Station("Stratford", 51.54126, -0.00345, 1210, 450, 2));
}

// for the code block above: name, latitude, longitude, position on map, y position on map and the label side ( where the name sits next to the dot ) are featured 
// label side values: 0 = left of the dot, 1 = below, 2 = right, 3 = above, 4 = above-left. These were set per station to stop names overlapping

// --------- DRAWING THE TUBE LINES ---------
void drawLine(int[] route, color c) { // route is one of the station-number arrays, e.g metropolitan. this line draws one tube line by joining each station to the next one in the route
  stroke(c); //  c is the line's colour e.g metropolitan' line's magenta
  strokeWeight(6);
  for (int i = 0; i < route.length - 1; i++) { // stops the loop one early to prevent off-by-one error crash
    Station a = stations.get(route[i]);
    Station b = stations.get(route[i + 1]);
    line(sx(a.x), sy(a.y), sx(b.x), sy(b.y));
  }
}

// ---------- DISTANCE & OVERLAP HELPERS ---------
float realDistance(float lat1, float lon1, float lat2, float lon2) { // measures how far apart the two GPS points are, so the code can find which stations an event was closest to
  return dist(lon1 * 0.62, lat1, lon2 * 0.62, lat2); // this was a real hard one to work around: the Earth narrows towards the poles - at London's latitude, one degree of longitude covers only about 0.62 of the ground's distance that one degree of latittude does.
} // multiplying by 0.62 corrects it as much as possible - this makes it so that east-west and north-south distances compare fairly - makes comparing distances much mroe accurate

void stackOverlaps() { // nested loop 
  for (int i = 0; i < events.size(); i++) { // takes each event in turn 
    Event e = events.get(i);
    int count = 0;
    for (int j = 0; j < i; j++) { // counts how many earlier events sit at almost the same spot on the line
      Event other = events.get(j);
      if (dist(e.lineX, e.lineY, other.lineX, other.lineY) < 3) { 
        count++;
      }
    }
    e.x = e.lineX + (count % 8) * 9; // the column (0-7), each step moves the dot 9 pixels to the right 
    e.y = e.lineY - (count / 8) * 9; // every 8 dots start a new row 9 pixels up 
  }
}

// ---------- TIME FORMATTING --------
String timeText(int seconds) { // this turns a number of seconds into readable text,using int division and MOD %
  int h = seconds / 3600; // full hours ( int / int ) 
  int m = (seconds % 3600) / 60; // these are the seconds left after the hours, in minutes (whole minutes since it's integer)
  int s = seconds % 60; // seconds left over after the whole minutes.
  if (h > 0) { 
    return h + " h " + m + " min"; // concatenation to return hours and minutes cleanly
  }
  return m + " min " + s + " s"; // if it doesnt have atleast an hour, it returns minutes and secodns instead
}

// ---------- BOTTOM PANEL (TITLE, KEY, TOTALS, INSTRUCTIONS) ----------
void drawTitle() { // draws the three title lines - "Dear TfL" as well as the subtitle
  fill(0); 
  textAlign(LEFT, TOP); // translates x and y given to top-left of the corner 
  textSize(13); // size of text 
  text("Dear Data 100 Project:", 40, 14); // the x and y assigned
  textSize(28); // size of the text the project tag is in 
  text("Dear TfL,", 40, 32);
  textSize(13); // size of Dear TfL dispaly 
  text("My journey observations, recorded", 40, 66); // a small description of what the data , sketch mostly show
}

void drawKey() {
  textAlign(LEFT, TOP);
  fill(0);
  textSize(14);
  text("Category (colour)", 40, panelTop);
  textSize(12);
  for (int i = 0; i < categories.length; i++) {
    float y = panelTop + 24 + i * 18;
    fill(colours[i]); // draws a dot in that category's colour - this is also a parallel array like above, and it links to the matching colour and name which were defined above
    stroke(0);
    strokeWeight(1);
    circle(48, y + 7, 10); // nudges the circle down a little bit so that it lines up with  the middle of the text, not the top 
    fill(0);
    text(categories[i], 60, y);
  }

  textSize(14);
  text("Impact (size)", 270, panelTop); // title of impacts 
  textSize(12); // title size of the impacts section on the bottom 
  String[] names = {"Minor", "Notice", "Major"}; // the three impact levels 
  for (int i = 1; i <= 3; i++) { // my impact levels arwe 1, 2 and 3, not 0 , 1 ,2 like a standard index would be - this line matches it to the 1 2 and 3 
    float y = panelTop + 30 + (i - 1) * 28;
    fill(200);
    stroke(0);
    circle(285, y + 6, i * 5 + 3); // uses the same sizing formula as dots on the map - can give sizes 8 13 and 18 - e.g (impact x 5 + 3) - a bigger impact would equate to a bigger circle 
    fill(0);
    text(i + " - " + names[i - 1], 305, y); //concatenation writes: e.g 1 - Minor 
  }
}

void drawTotals() { // draws the third colunn: which is how much time each category adds up to, as well as the big grand total, combining all categories.
  textAlign(LEFT, TOP);
  fill(0);
  textSize(14);
  text("Total time recorded per category", 420, panelTop); // the heading of total time, the 3rd column and its position (x = 420 ) 
  textSize(12);
  int all = 0; // running total that starts at 0 - the reason for this is that the .csv data changes the total e.g if i keep adding to it 
  for (int i = 0; i < categories.length; i++) {
    float y = panelTop + 24 + i * 18;
    fill(colours[i]);
    noStroke();
    rect(420, y + 2, 10, 10); // draws a small square in that category's colour - each total is visibly linked to its dots - this is also parallel arrays.
    fill(0);
    text(categories[i] + ":  " + timeText(totalSeconds[i]), 438, y); // writes via concatenation something for example like: Waiting or delays: 1 h 12 min
    all += totalSeconds[i]; // adds the category's seconds to the running total
  }
  textSize(13);
  text("All categories:  " + timeText(all), 420, panelTop + 192); // this fully writes out the grand total of all of the recorded time 
}

void drawInstructions() { // this is the fourth column of the panel - the sketch instructions
  float x = 715; // positions it on the rightmost column
  float y = panelTop;
  fill(0);
  textAlign(LEFT, TOP);
  textSize(14);
  text("Instructions on how to read & use this sketch:", x, y);
  textSize(11);
  textLeading(13); // sets the line spacing so the paragraph sits tighter
  String info = "Every circle is one event which I had logged on my commute using my Apple Shortcuts sequence. " // builds one long string out of many shorter pieces, joining it with "+", java sees it as one piece of text 
    + "The colour of the event shows what kind of category event it was, and its size represents the "
    + "level it had affected me, from 1 (minor) to 3 (major). Some events happen at approximately the "
    + "same location e.g. a platform, so they are stacked above them and joined with a grey line to "
    + "prevent overlap.\n\n" // \n is equal to a new line, and \n\n is a blank line between paragraphs - these are escape sequences
    + "My Apple Shortcuts sequence saved the latitude and longitude from my phone's GPS (a few were "
    + "estimated from how far I was between two stations). The sketch uses those coordinates to find "
    + "which two stations it falls between and places the circle the same distance along that stretch "
    + "of the tube map.\n\n"
    + "To see event details, hover over them.\n\n"
    + "To zoom in: Up arrow\n"
    + "To zoom out: Down arrow\n"
    + "To reset the zoom: R\n"
    + "To move around, drag with left click.";
  text(info, x, y + 20, 550, height - y - 20); // uses a variation of text() but with a width and height to control how the text looks like and restrict its width and height ( 550 pixels wide) 
}

// -------- STATION CLASS ----------
class Station { // classes are blueprints, they describe what every station has and can do. 
  String name; // the label text 
  float lat, lon; // it's real GPS location, used to place events appropriately
  float x, y; // its position on my schematic map, used for drawing 
  int labelSide; // which side the name goes on e.g 0, 1, 3 - explained how this is represented above 

  Station(String n, float la, float lo, float px, float py, int side) { // a constructor , it runs automatically when new Station(...) is called, it copies the values passed into the object's fields.
    name = n;
    lat = la;
    lon = lo;
    x = px;
    y = py;
    labelSide = side;
  }

// the reason parameters such as n, la, px are named like that is so that they dont clash with the field names.

  void display() {
    fill(255);
    stroke(0);
    strokeWeight(2);
    circle(sx(x), sy(y), 12); // draws the station dot, white fill, black outlien, and assigns it to its screen position

    fill(0);
    textSize(11);
    if (labelSide == 0) {
      textAlign(RIGHT, CENTER); // chooses which point of the text x,y refers to e.g RIGHT, CENTER means the text's right edge sits at that point
      text(name, sx(x) - 10, sy(y)); // places it 10 pixels away from the dot, so th name never sits on top of the circle on accident
    } else if (labelSide == 1) {
      textAlign(CENTER, TOP);
      text(name, sx(x), sy(y) + 10);
    } else if (labelSide == 2) {
      textAlign(LEFT, CENTER);
      text(name, sx(x) + 10, sy(y));
    } else if (labelSide == 3) {
      textAlign(CENTER, BOTTOM);
      text(name, sx(x), sy(y) - 10);
    } else {
      textAlign(RIGHT, BOTTOM);
      text(name, sx(x) - 6, sy(y) - 8);
    }
  }
}

// -------- EVENT CLASS ----------
class Event {
  String time;
  float lat, lon;
  String type;
  int category;
  int impact;
  String impactText;
  int duration;
  String description;

// time, type, impactText and description are text, straight from my data csv
// lat, lon are latitude and longitude, of where i logged the event

// category is the number 0-8, which determines the events position in the categories list as well as which colour it gets ( the parallel arrays i mentioned earlier) 

  float lineX, lineY; // the spot on the tube line where it happened - this is worked out by one of the most important functions, placeOnMap()
  float x, y; // where it's actually drawn - same spot, unless it was moved by the function that prevents overlaps (stackOverlaps() )

  Event(String[] parts) {
    time = trim(parts[0]); // removes the stray space spaces from the start and end of the text, e.g " 2" becomes "2"
    lat = float(trim(parts[1])); //converts text into numbers - this needs to happen because everything read from a file  starts as a String
    lon = float(trim(parts[2])); // same as line above 
    type = trim(parts[3]);
    impactText = trim(parts[4]);
    impact = int(impactText.substring(0, 1)); // takes the characters from index 0 up to, but not including, index 1, which is just the first character - this basically grabs "2" and int() and turns it into 2
    duration = int(trim(parts[5]));
    description = trim(parts[6]);

    category = findCategory(); // works out the category then places the dot on the map, line below
    placeOnMap();
  }

  int findCategory() { // finds what category number this event's type text belongs to 
    for (int i = 0; i < categories.length; i++) { 
      if (categories[i].equals(type)) { // compares the text of two strings
        return i; // hands back the matching number and exists the method immediately
      }
    }
    return 8; // only runs if nothing matched - index 8 is "Other/unsure", its a fallback, same concept as default in a switch
  }

  void placeOnMap() { // this answers where between the two stations was the event etc, and how far along, then places the dot.
    float smallest = 999999; // start with a huge value so the first pair checked always becomes the best so far; each later pair only replaces it if its detour is smaller
    int[][] routes = {metropolitan, bakerloo, elizabeth}; // a raggged 2 array, holding the three lines

    for (int r = 0; r < routes.length; r++) { // outer r = each tube line 
      for (int i = 0; i < routes[r].length - 1; i++) { // inner i = each pair of neighbouring stations on that specific line (r) , length-1 for the same off-by-one reason
        Station a = stations.get(routes[r][i]);
        Station b = stations.get(routes[r][i + 1]);

        float toA = realDistance(lat, lon, a.lat, a.lon); // toA is t he distance from event to station a and toB is the distance to station b
        float toB = realDistance(lat, lon, b.lat, b.lon);
        float extra = toA + toB - realDistance(a.lat, a.lon, b.lat, b.lon); // extra = toA + toB - (distance from a to b) 

        if (extra < smallest) { // when a better pair is found 
          smallest = extra; // extra as the new smallest 
          float amount = toA / (toA + toB);  // this calculates how far along from a to b i was: 0 at a , 1 at b , 0.5 = halfway 
          lineX = lerp(a.x, b.x, amount); //finds the point that same fraction of the way between the two stations
          lineY = lerp(a.y, b.y, amount);
        }
      }
    }
    x = lineX; //once every pair has been checked, the drawn position starts at the line position
    y = lineY;
  }

  float size() { 
    return impact * 5 + 3; // gives 8 13 or 18 pixels for impact 1,2 or 3 - like i mentioned earlier, its the same formula as the size key - this is good since it means that the map and key can never disagree with eachother
  }

  void display(boolean highlight) { 
    if (x != lineX || y != lineY) { // asks if the dot was moved by stacking , || means moved in either direction 
      stroke(170); // draws a thin light grey line from where the event really happened on the line 
      strokeWeight(1);
      line(sx(lineX), sy(lineY), sx(x), sy(y));
    }

    fill(colours[category]); // colors the dot by its category, uses the parallel arrays i keep mentioniong one last time.. the category number picks the matching color 
    stroke(0); // gives a black outlimne 
    if (highlight) {
      strokeWeight(3); // if the user is hovering a mouse over it, it'll increase the stroke's weight to 3, giving it a darker look 
    } else {
      strokeWeight(1); // otherwise ,if not hovered over, it keeps it to a 1 stroke weigth.
    }
    circle(sx(x), sy(y), size()); // draws it at its screen position, so it follows zoom and drag with its impact size.
  }

  boolean mouseOver() { // returns true or false 
    if (mouseY > mapBottom) {
      return false; // if the mouse is down in the panel, the answer is immediately "no" , return exists the method on the spot. so the line below never runs 

// the reason the above exists is to prevent hovering over dots that are hidden underneath the panel
    }
    return dist(mouseX, mouseY, sx(x), sy(y)) < size() / 2 + 1; // measures the distance ferom the mouse to the dot's centre on screen 

// size () / 2 is the radius, if the mouse is closer than the radius - its inside the circle 
// +1 addds one pixel of tolerance, so small dots are easier to hit.

// uses sx(x), sy(y), the same screen position the dot is drawn at, if it used plain x, y, hovering would stop matching the dots as soon as the user would zoom
  }

  void showDetails() { // the hover box 
    float w = 300; // w = 300 , h = 120 is the box's size.
    float h = 120;
    float bx = constrain(mouseX + 15, 0, width - w); // this line and the one under it keep the box fully on screen
    float by = constrain(mouseY + 15, 0, height - h);

    fill(255);
    stroke(0);
    strokeWeight(1);
    rect(bx, by, w, h); // draws the white box with a thin black border 

    fill(0); // the text inside the box dropdown
    textAlign(LEFT, TOP);
    textSize(12);
    text(time, bx + 10, by + 8); // the time of event
    text(type + "   |   Impact " + impactText, bx + 10, by + 26); // the type of event 
    text("Duration: " + timeText(duration), bx + 10, by + 44); // the duration printed of the event (readable time from the timeText() method 
    text(description, bx + 10, by + 64, w - 20, h - 68); // the descritpion using the text-box version of text(), prevents long descriptions from running out of the box via (w-20) width
  }
}
