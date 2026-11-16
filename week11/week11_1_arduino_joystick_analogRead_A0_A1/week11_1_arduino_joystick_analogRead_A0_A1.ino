///week11_1_arduino_joystick_analogRead_A0_A1
///connect it with A0 A1
void setup() {
  

}

void loop() {
  int x = analogRead(A0);
  int y = analogRead(A1);
  tone(8, x);//very loud, can pause by moving the pin of MakerUno to the left
}
