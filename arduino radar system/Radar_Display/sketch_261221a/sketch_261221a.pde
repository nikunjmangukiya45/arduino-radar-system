import processing.serial.*;

// ================= CONFIGURATION =================

final String SERIAL_PORT = "COM23";
final int BAUD_RATE = 9600;
final int MAX_RANGE_CM = 40;
final String BRAND_TEXT = "Nikunj Radar Project";

// =================================================

Serial myPort;

int iAngle = 0;

int iDistance = 0;

float pixsDistance;

boolean connected = false;
boolean objectDetected = false;
boolean receivedData = false;

int lastDataTime = 0;

float centerX;
float centerY;
float radarRadius;

// ================= SETUP =================

void setup() {

  size(1200, 700);
  smooth();

  background(0);

  centerX = width / 2;
  centerY = height - 75;
  radarRadius = 540;

  println("Available Serial Ports:");
  printArray(Serial.list());

  try {

    myPort = new Serial(
      this,
      SERIAL_PORT,
      BAUD_RATE
    );

    myPort.clear();
    myPort.bufferUntil('.');

    connected = true;

    println("Arduino Connected Successfully!");
    println("Connected Port: " + SERIAL_PORT);

  }

  catch (Exception e) {

    connected = false;

    println("Arduino Connection Failed!");
    println(e.getMessage());

  }
}

// ================= MAIN DRAW =================

void draw() {

  // Radar fading effect

  noStroke();
  fill(0, 18);
  rect(0, 0, width, height);

  // Check incoming data

  if (receivedData &&
      millis() - lastDataTime > 2000) {

    receivedData = false;
    objectDetected = false;

  }

  // Draw radar interface

  drawRadar();

  if (connected && receivedData) {

    drawLine();
    drawObject();

  }

  drawText();
  drawConnectionStatus();

}

// ================= SERIAL DATA =================

void serialEvent(Serial port) {

  try {

    String packet = port.readStringUntil('.');

    if (packet == null) {
      return;
    }

    packet = trim(packet);

    if (packet.length() < 4) {
      return;
    }

    if (!packet.endsWith(".")) {
      return;
    }

    // Remove final dot

    packet = packet.substring(
      0,
      packet.length() - 1
    );

    // Separate angle and distance

    String[] values = split(packet, ',');

    if (values.length != 2) {
      return;
    }

    int newAngle = Integer.parseInt(
      trim(values[0])
    );

    int newDistance = Integer.parseInt(
      trim(values[1])
    );

    // Validate incoming data

    if (newAngle < 0 || newAngle > 180) {
      return;
    }

    if (newDistance < 0) {
      return;
    }

    iAngle = newAngle;
    iDistance = newDistance;

    receivedData = true;

    lastDataTime = millis();

    // Object detection condition

    objectDetected =
      iDistance >= 2 &&
      iDistance <= MAX_RANGE_CM;

  }

  catch (Exception e) {

    // Ignore corrupted serial data

  }
}

// ================= RADAR GRID =================

void drawRadar() {

  pushMatrix();

  translate(centerX, centerY);

  noFill();

  stroke(98, 245, 31);
  strokeWeight(2);

  // Distance circles

  for (int i = 1; i <= 4; i++) {

    float radius = radarRadius * i / 4.0;

    arc(
      0,
      0,
      radius * 2,
      radius * 2,
      PI,
      TWO_PI
    );

  }

  // Horizontal baseline

  line(
    -radarRadius,
    0,
    radarRadius,
    0
  );

  // Angle grid lines

  for (int angle = 0; angle <= 180; angle += 30) {

    float x = radarRadius * cos(radians(angle));
    float y = -radarRadius * sin(radians(angle));

    line(0, 0, x, y);

  }

  // Small angle markings

  strokeWeight(1);

  for (int angle = 0; angle <= 180; angle += 5) {

    float r1 = radarRadius - 10;
    float r2 = radarRadius;

    float x1 = r1 * cos(radians(angle));
    float y1 = -r1 * sin(radians(angle));

    float x2 = r2 * cos(radians(angle));
    float y2 = -r2 * sin(radians(angle));

    line(x1, y1, x2, y2);

  }

  popMatrix();

  // Angle labels

  fill(98, 245, 31);

  textSize(22);
  textAlign(CENTER, CENTER);

  for (int angle = 0; angle <= 180; angle += 30) {

    float labelRadius = radarRadius + 30;

    float x = centerX +
      labelRadius * cos(radians(angle));

    float y = centerY -
      labelRadius * sin(radians(angle));

    text(angle + "°", x, y);

  }

  // Distance labels

  textSize(18);

  for (int i = 1; i <= 4; i++) {

    float x = centerX +
      radarRadius * i / 4.0;

    float y = centerY - 16;

    text(
      (MAX_RANGE_CM * i / 4) + " cm",
      x - 28,
      y
    );

  }

}

// ================= SCANNING LINE =================

void drawLine() {

  pushMatrix();

  translate(centerX, centerY);

  // Green scanning glow

  stroke(0, 255, 60, 50);
  strokeWeight(14);

  line(
    0,
    0,
    radarRadius * cos(radians(iAngle)),
    -radarRadius * sin(radians(iAngle))
  );

  // Main scanning line

  stroke(30, 255, 60);
  strokeWeight(4);

  line(
    0,
    0,
    radarRadius * cos(radians(iAngle)),
    -radarRadius * sin(radians(iAngle))
  );

  // Center point

  noStroke();
  fill(0, 255, 60);

  ellipse(0, 0, 12, 12);

  popMatrix();

}

// ================= OBJECT DETECTION =================

void drawObject() {

  if (!objectDetected) {
    return;
  }

  pushMatrix();

  translate(centerX, centerY);

  // Convert distance into pixels

  pixsDistance = map(
    iDistance,
    0,
    MAX_RANGE_CM,
    0,
    radarRadius
  );

  float objectX =
    pixsDistance * cos(radians(iAngle));

  float objectY =
    -pixsDistance * sin(radians(iAngle));

  float endX =
    radarRadius * cos(radians(iAngle));

  float endY =
    -radarRadius * sin(radians(iAngle));

  // Red detection glow

  stroke(255, 0, 0, 100);
  strokeWeight(14);

  line(
    objectX,
    objectY,
    endX,
    endY
  );

  // Red detection line

  stroke(255, 0, 0);
  strokeWeight(7);

  line(
    objectX,
    objectY,
    endX,
    endY
  );

  // Object position dot

  fill(255, 30, 30);
  noStroke();

  ellipse(
    objectX,
    objectY,
    12,
    12
  );

  popMatrix();

}

// ================= INFORMATION PANEL =================

void drawText() {

  // Bottom black panel

  noStroke();
  fill(0);

  rect(0, 650, width, 50);

  // Panel border

  stroke(98, 245, 31);
  strokeWeight(2);

  line(0, 650, width, 650);

  textAlign(LEFT, CENTER);

  // Project name

  fill(98, 245, 31);
  textSize(25);

  text(
    BRAND_TEXT,
    20,
    675
  );

  // Angle display

  textSize(24);

  text(
    "Angle: " + iAngle + "°",
    350,
    675
  );

  // Distance display

  if (objectDetected && receivedData) {

    fill(255, 50, 50);

    text(
      "Distance: " + iDistance + " cm",
      570,
      675
    );

    text(
      "DETECTED",
      970,
      675
    );

  }

  else {

    fill(98, 245, 31);

    text(
      "Distance: --",
      570,
      675
    );

    text(
      receivedData ? "OUT OF RANGE" : "NO DATA",
      930,
      675
    );

  }

}

// ================= CONNECTION STATUS =================

void drawConnectionStatus() {

  noStroke();
  fill(0);

  rect(0, 0, width, 42);

  textSize(18);
  textAlign(LEFT, CENTER);

  if (connected && receivedData) {

    fill(0, 255, 80);

    ellipse(20, 20, 12, 12);

    text(
      "ARDUINO CONNECTED | " +
      SERIAL_PORT +
      " | 9600 BAUD",
      35,
      20
    );

  }

  else if (connected) {

    fill(255, 200, 0);

    ellipse(20, 20, 12, 12);

    text(
      "WAITING FOR ARDUINO DATA...",
      35,
      20
    );

  }

  else {

    fill(255, 40, 40);

    ellipse(20, 20, 12, 12);

    text(
      "CONNECTION FAILED - CHECK COM23",
      35,
      20
    );

  }

  // Radar title

  textAlign(RIGHT, CENTER);

  fill(98, 245, 31);

  text(
    "ULTRASONIC RADAR SYSTEM | 180°",
    width - 20,
    20
  );

}
