// ---------- STATION CLASS ----------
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
