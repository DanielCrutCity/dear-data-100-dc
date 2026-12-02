ArrayList<Station> stations = new ArrayList<Station>();
ArrayList<Event> events = new ArrayList<Event>();

int[] metropolitan = {0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13};
int[] bakerloo = {9, 14, 15};
int[] elizabeth = {13, 16, 17, 18};

String[] categories = {"Waiting or delays", "Crowding or congestion", "Navigation or signage",
  "Obstruction/accessibility", "Disruptive behaviour", "Service/equipment issue",
  "Environmental condition", "Helpful/positive interaction", "Other/unsure"};

color[] colours = {color(220, 50, 50), color(240, 150, 0), color(40, 60, 140),
  color(130, 60, 170), color(150, 30, 30), color(30, 130, 200),
  color(20, 160, 140), color(50, 170, 80), color(150, 150, 150)};

int[] totalSeconds = new int[9];

Event hovered = null;

float zoom = 1;
float offsetX = 0;
float offsetY = 0;
float mapBottom = 470;
float panelTop = 485;

void setup() {
  size(1280, 720);
  addStations();

  String[] lines = loadStrings("commute_observations.csv");
  for (int i = 0; i < lines.length; i++) {
    String[] parts = split(lines[i], '|');
    if (parts.length == 7) {
      Event e = new Event(parts);
      events.add(e);
      totalSeconds[e.category] += e.duration;
    }
  }

  stackOverlaps();
  println("loaded " + events.size() + " events");
}

void draw() {
  background(255);

  drawLine(metropolitan, color(155, 0, 86));
  drawLine(bakerloo, color(178, 99, 0));
  drawLine(elizabeth, color(105, 80, 161));

  for (Station s : stations) {
    s.display();
  }
  for (Event e : events) {
    e.display(e == hovered);
  }

  fill(255);
  noStroke();
  rect(0, mapBottom, width, height - mapBottom);
  stroke(200);
  strokeWeight(1);
  line(0, mapBottom, width, mapBottom);

  drawTitle();
  drawKey();
  drawTotals();
  drawInstructions();

  if (hovered != null) {
    hovered.showDetails();
  }
}

void mouseMoved() {
  hovered = null;
  for (Event e : events) {
    if (e.mouseOver()) {
      hovered = e;
    }
  }
}

void mouseDragged() {
  if (mouseY < mapBottom) {
    offsetX += mouseX - pmouseX;
    offsetY += mouseY - pmouseY;
  }
}

void keyPressed() {
  if (keyCode == UP) {
    zoom = zoom * 1.2;
  }
  if (keyCode == DOWN) {
    zoom = zoom / 1.2;
  }
  zoom = constrain(zoom, 1, 6);

  if (key == 'r' || key == 'R') {
    zoom = 1;
    offsetX = 0;
    offsetY = 0;
  }
}

float sx(float x) {
  return x * zoom + offsetX;
}

float sy(float y) {
  return y * zoom + offsetY;
}

void addStations() {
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

void drawLine(int[] route, color c) {
  stroke(c);
  strokeWeight(6);
  for (int i = 0; i < route.length - 1; i++) {
    Station a = stations.get(route[i]);
    Station b = stations.get(route[i + 1]);
    line(sx(a.x), sy(a.y), sx(b.x), sy(b.y));
  }
}

float realDistance(float lat1, float lon1, float lat2, float lon2) {
  return dist(lon1 * 0.62, lat1, lon2 * 0.62, lat2);
}

void stackOverlaps() {
  for (int i = 0; i < events.size(); i++) {
    Event e = events.get(i);
    int count = 0;
    for (int j = 0; j < i; j++) {
      Event other = events.get(j);
      if (dist(e.lineX, e.lineY, other.lineX, other.lineY) < 3) {
        count++;
      }
    }
    e.x = e.lineX + (count % 8) * 9;
    e.y = e.lineY - (count / 8) * 9;
  }
}

String timeText(int seconds) {
  int h = seconds / 3600;
  int m = (seconds % 3600) / 60;
  int s = seconds % 60;
  if (h > 0) {
    return h + " h " + m + " min";
  }
  return m + " min " + s + " s";
}

void drawTitle() {
  fill(0);
  textAlign(LEFT, TOP);
  textSize(13);
  text("Dear Data 100 Project:", 40, 14);
  textSize(28);
  text("Dear TfL,", 40, 32);
  textSize(13);
  text("My journey observations, recorded", 40, 66);
}

void drawKey() {
  textAlign(LEFT, TOP);
  fill(0);
  textSize(14);
  text("Category (colour)", 40, panelTop);
  textSize(12);
  for (int i = 0; i < categories.length; i++) {
    float y = panelTop + 24 + i * 18;
    fill(colours[i]);
    stroke(0);
    strokeWeight(1);
    circle(48, y + 7, 10);
    fill(0);
    text(categories[i], 60, y);
  }

  textSize(14);
  text("Impact (size)", 270, panelTop);
  textSize(12);
  String[] names = {"Minor", "Notice", "Major"};
  for (int i = 1; i <= 3; i++) {
    float y = panelTop + 30 + (i - 1) * 28;
    fill(200);
    stroke(0);
    circle(285, y + 6, i * 5 + 3);
    fill(0);
    text(i + " - " + names[i - 1], 305, y);
  }
}

void drawTotals() {
  textAlign(LEFT, TOP);
  fill(0);
  textSize(14);
  text("Total time recorded per category", 420, panelTop);
  textSize(12);
  int all = 0;
  for (int i = 0; i < categories.length; i++) {
    float y = panelTop + 24 + i * 18;
    fill(colours[i]);
    noStroke();
    rect(420, y + 2, 10, 10);
    fill(0);
    text(categories[i] + ":  " + timeText(totalSeconds[i]), 438, y);
    all += totalSeconds[i];
  }
  textSize(13);
  text("All categories:  " + timeText(all), 420, panelTop + 192);
}

void drawInstructions() {
  float x = 715;
  float y = panelTop;
  fill(0);
  textAlign(LEFT, TOP);
  textSize(14);
  text("Instructions on how to read & use this sketch:", x, y);
  textSize(11);
  textLeading(13);
  String info = "Every circle is one event which I had logged on my commute using my Apple Shortcuts sequence. "
    + "The colour of the event shows what kind of category event it was, and its size represents the "
    + "level it had affected me, from 1 (minor) to 3 (major). Some events happen at approximately the "
    + "same location e.g. a platform, so they are stacked above them and joined with a grey line to "
    + "prevent overlap.\n\n"
    + "My Apple Shortcuts sequence saved the latitude and longitude from my phone's GPS (a few were "
    + "estimated from how far I was between two stations). The sketch uses those coordinates to find "
    + "which two stations it falls between and places the circle the same distance along that stretch "
    + "of the tube map.\n\n"
    + "To see event details, hover over them.\n\n"
    + "To zoom in: Up arrow\n"
    + "To zoom out: Down arrow\n"
    + "To reset the zoom: R\n"
    + "To move around, drag with left click.";
  text(info, x, y + 20, 550, height - y - 20);
}

class Station {
  String name;
  float lat, lon;
  float x, y;
  int labelSide;

  Station(String n, float la, float lo, float px, float py, int side) {
    name = n;
    lat = la;
    lon = lo;
    x = px;
    y = py;
    labelSide = side;
  }

  void display() {
    fill(255);
    stroke(0);
    strokeWeight(2);
    circle(sx(x), sy(y), 12);

    fill(0);
    textSize(11);
    if (labelSide == 0) {
      textAlign(RIGHT, CENTER);
      text(name, sx(x) - 10, sy(y));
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

class Event {
  String time;
  float lat, lon;
  String type;
  int category;
  int impact;
  String impactText;
  int duration;
  String description;

  float lineX, lineY;
  float x, y;

  Event(String[] parts) {
    time = trim(parts[0]);
    lat = float(trim(parts[1]));
    lon = float(trim(parts[2]));
    type = trim(parts[3]);
    impactText = trim(parts[4]);
    impact = int(impactText.substring(0, 1));
    duration = int(trim(parts[5]));
    description = trim(parts[6]);

    category = findCategory();
    placeOnMap();
  }

  int findCategory() {
    for (int i = 0; i < categories.length; i++) {
      if (categories[i].equals(type)) {
        return i;
      }
    }
    return 8;
  }

  void placeOnMap() {
    float smallest = 999999;
    int[][] routes = {metropolitan, bakerloo, elizabeth};

    for (int r = 0; r < routes.length; r++) {
      for (int i = 0; i < routes[r].length - 1; i++) {
        Station a = stations.get(routes[r][i]);
        Station b = stations.get(routes[r][i + 1]);

        float toA = realDistance(lat, lon, a.lat, a.lon);
        float toB = realDistance(lat, lon, b.lat, b.lon);
        float extra = toA + toB - realDistance(a.lat, a.lon, b.lat, b.lon);

        if (extra < smallest) {
          smallest = extra;
          float amount = toA / (toA + toB);
          lineX = lerp(a.x, b.x, amount);
          lineY = lerp(a.y, b.y, amount);
        }
      }
    }
    x = lineX;
    y = lineY;
  }

  float size() {
    return impact * 5 + 3;
  }

  void display(boolean highlight) {
    if (x != lineX || y != lineY) {
      stroke(170);
      strokeWeight(1);
      line(sx(lineX), sy(lineY), sx(x), sy(y));
    }

    fill(colours[category]);
    stroke(0);
    if (highlight) {
      strokeWeight(3);
    } else {
      strokeWeight(1);
    }
    circle(sx(x), sy(y), size());
  }

  boolean mouseOver() {
    if (mouseY > mapBottom) {
      return false;
    }
    return dist(mouseX, mouseY, sx(x), sy(y)) < size() / 2 + 1;
  }

  void showDetails() {
    float w = 300;
    float h = 120;
    float bx = constrain(mouseX + 15, 0, width - w);
    float by = constrain(mouseY + 15, 0, height - h);

    fill(255);
    stroke(0);
    strokeWeight(1);
    rect(bx, by, w, h);

    fill(0);
    textAlign(LEFT, TOP);
    textSize(12);
    text(time, bx + 10, by + 8);
    text(type + "   |   Impact " + impactText, bx + 10, by + 26);
    text("Duration: " + timeText(duration), bx + 10, by + 44);
    text(description, bx + 10, by + 64, w - 20, h - 68);
  }
}
