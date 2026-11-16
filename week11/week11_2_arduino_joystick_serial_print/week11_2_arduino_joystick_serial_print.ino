///week11_2_arduino_joystick_serial_print
///connect it with A0 A1
void setup() {
  Serial.begin(9600)
  pinMode(2, INPUT_PULLUP);

}

void loop() {
  int x = analogRead(A0);
  int y = analogRead(A1);
  //int sw = digitalRead(2)
  if (digitalRead(2)==LOW) sw = 1; //pressed to set 1
  else sw = 0; //bounce back set 0
  char line[200];
  sprintf(line, "x:%d y:%d sw:%d\n", x, y, sw);
  Serial.print(line);
  
}
