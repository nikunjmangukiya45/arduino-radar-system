
#include <Servo.h>

Servo myServo;

void setup() {
  myServo.attach(8);
  
}

void loop() {

  // Rotate forward
  for (int angle = 0; angle <= 180; angle++) {
    myServo.write(angle);
    delay(20);
    
  }

  delay(500);

  // Rotate backward
  for (int angle = 180; angle >= 0; angle--) {
    myServo.write(angle);
    delay(20);
  }

  delay(500);
}
