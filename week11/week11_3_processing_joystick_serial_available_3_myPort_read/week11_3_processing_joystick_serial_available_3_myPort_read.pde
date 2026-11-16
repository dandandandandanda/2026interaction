//week11_3_processing_joystick_serial_available_3_myPort_read
//turn off arduino serial monitor
import processing.serial.*;//USB Serial Hack
Serial myPort;
void setup(){
  size(200, 200);
  myPort = new Serial( this, "COM4", 9600);
}
int x = 0, y = 0, sw = 0;
void draw(){
  if (myPort.available() >= 4){//亂碼,亂碼,U/D,
    x = (int) myPort.read();
    y = (int) myPort.read();
    sw = (int) myPort.read();
    //myPort.read();
  }
  ellipse( x+128, y+128, 8, 8);
}
