// ---------- EVENT CLASS ----------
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

