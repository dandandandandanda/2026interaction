// =====================================================
// GLOBAL VARIABLES
// =====================================================

float px, py;
float moveSpeed = 4.2;
float hitboxRadius = 4.0;

float playerBoundaryY;

int lives = 3;
int playerHP = 10;
int maxPlayerHP = 10;

int bombs = 3;
int score = 0;

int invulnTimer = 0;
int bombFlashTimer = 0;

boolean upPressed, downPressed, leftPressed, rightPressed;

// Dash system
int dashUsesRemaining = 10;
int dashDuration = 10;
int dashTimer = 0;

float dashSpeed = 15;
int dashDirection = 0;

boolean dashLeftHeld = false;
boolean dashRightHeld = false;

ArrayList<Bullet> playerBullets = new ArrayList<Bullet>();
ArrayList<Bullet> enemyBullets = new ArrayList<Bullet>();
ArrayList<Enemy> enemies = new ArrayList<Enemy>();
ArrayList<TimedBomb> timedBombs = new ArrayList<TimedBomb>();

LaserAttack laserAttack = null;

int playerFireTimer = 0;
int bossTransitionTimer = 0;

int bossLives = 3;
boolean bossDefeated = false;
boolean gameOver = false;

int clearAttackCount = 0;


// =====================================================
// SETUP
// =====================================================

void setup() {
  size(700, 850);
  smooth();

  playerBoundaryY = height / 2;

  px = width / 2;
  py = height - 100;

  enemies.add(new Enemy(width / 2, 150));
}


// =====================================================
// MAIN DRAW
// =====================================================

void draw() {
  background(12, 12, 28);

  drawBackground();

  if (gameOver) {
    drawHUD();
    drawGameOver();
    return;
  }

  if (bossDefeated) {
    drawHUD();
    drawVictory();
    return;
  }

  if (bossTransitionTimer > 0) {
    bossTransitionTimer--;
  }

  updatePlayer();
  updatePlayerShooting();
  updatePlayerBullets();

  updateBoss();
  updateTimedBombs();
  updateLaser();
  updateEnemyBullets();

  // Draw the middle boundary
  drawPlayerBoundary();

  drawPlayer();
  drawHUD();

  if (invulnTimer > 0) {
    invulnTimer--;
  }

  if (bombFlashTimer > 0) {
    bombFlashTimer--;
  }
}

// =====================================================
// BACKGROUND
// =====================================================

void drawBackground() {
  stroke(65, 65, 100, 90);

  for (int i = 0; i < 45; i++) {
    float x = (i * 137) % width;
    float y = (i * 193 + frameCount * 0.35) % height;

    point(x, y);
  }
}

// =====================================================
// PLAYER BOUNDARY
// =====================================================

void drawPlayerBoundary() {
  // Outer glow
  stroke(50, 130, 255, 35);
  strokeWeight(12);
  line(0, playerBoundaryY, width, playerBoundaryY);

  // Main barrier
  stroke(80, 170, 255, 200);
  strokeWeight(3);
  line(0, playerBoundaryY, width, playerBoundaryY);

  // Animated light markers
  float offset = (frameCount * 1.5) % 40;

  stroke(190, 225, 255, 190);
  strokeWeight(2);

  for (float x = -40 + offset; x < width; x += 40) {
    line(x, playerBoundaryY - 5, x + 10, playerBoundaryY + 5);
  }

  // Small glowing center markers
  noStroke();
  fill(120, 190, 255, 180);

  ellipse(width / 2, playerBoundaryY, 8, 8);
  ellipse(width / 2 - 100, playerBoundaryY, 5, 5);
  ellipse(width / 2 + 100, playerBoundaryY, 5, 5);

  strokeWeight(1);
}


// =====================================================
// PLAYER MOVEMENT
// =====================================================

void updatePlayer() {

  // -----------------------------------------
  // DASH MOVEMENT
  // -----------------------------------------

  if (dashTimer > 0) {
    px += dashDirection * dashSpeed;

    dashTimer--;

    px = constrain(px, 15, width - 15);

    return;
  }

  // -----------------------------------------
  // NORMAL MOVEMENT
  // -----------------------------------------

  float dx = 0;
  float dy = 0;

  if (upPressed) dy -= 1;
  if (downPressed) dy += 1;
  if (leftPressed) dx -= 1;
  if (rightPressed) dx += 1;

  if (dx != 0 && dy != 0) {
    dx *= 0.7071;
    dy *= 0.7071;
  }

  px += dx * moveSpeed;
  py += dy * moveSpeed;

  px = constrain(px, 15, width - 15);

  py = constrain(
    py,
    playerBoundaryY + hitboxRadius,
    height - 15
  );
}

void startDash(int direction) {

  if (dashUsesRemaining <= 0) return;

  // Prevent starting another dash during the current one
  if (dashTimer > 0) return;

  dashDirection = direction;
  dashTimer = dashDuration;

  dashUsesRemaining--;
}

// =====================================================
// PLAYER SHOOTING
// =====================================================

void updatePlayerShooting() {
  playerFireTimer++;

  if (playerFireTimer >= 5) {
    playerFireTimer = 0;

    playerBullets.add(
      new Bullet(px, py - 12, 0, -9, 4, color(80, 190, 255), 0)
    );

    playerBullets.add(
      new Bullet(px - 10, py - 8, -1.1, -8.5, 3, color(80, 190, 255), 0)
    );

    playerBullets.add(
      new Bullet(px + 10, py - 8, 1.1, -8.5, 3, color(80, 190, 255), 0)
    );
  }
}

// =====================================================
// PLAYER BULLETS
// =====================================================

void updatePlayerBullets() {
  for (int i = playerBullets.size() - 1; i >= 0; i--) {
    if (i >= playerBullets.size()) continue;

    Bullet b = playerBullets.get(i);

    b.update();
    b.display();

    if (b.offscreen()) {
      playerBullets.remove(i);
      continue;
    }

    if (enemies.size() > 0 && bossTransitionTimer <= 0) {
      Enemy e = enemies.get(0);

      if (dist(b.x, b.y, e.x, e.y) < 35) {
        e.hp--;
        playerBullets.remove(i);

        if (e.hp <= 0) {
          defeatBoss(e);
          return;
        }
      }
    }
  }
}

// =====================================================
// PLAYER DISPLAY
// =====================================================

void drawPlayer() {
  if (invulnTimer > 0 && frameCount % 8 < 4) {
    return;
  }

  noStroke();

  fill(100, 190, 255);
  ellipse(px, py, 20, 24);

  fill(255);
  ellipse(px, py - 2, 8, 8);

  fill(255, 255, 255, 130);
  ellipse(px, py + 12, 14, 5);

  // Hitbox
  noFill();
  stroke(255);
  ellipse(px, py, hitboxRadius * 2, hitboxRadius * 2);

  // Bomb flash
  if (bombFlashTimer > 0) {
    noFill();
    stroke(100, 220, 255, 180);
    strokeWeight(5);
    ellipse(px, py, 100 + (8 - bombFlashTimer) * 20,
      100 + (8 - bombFlashTimer) * 20);
    strokeWeight(1);
  }
}


// =====================================================
// PLAYER DAMAGE
// =====================================================

void takeDamage(int damage) {
  if (invulnTimer > 0 || dashTimer > 0 || gameOver) {
  return;
}

  playerHP -= damage;
  invulnTimer = 120;

  if (playerHP <= 0) {
    lives--;

    if (lives <= 0) {
      gameOver = true;
      return;
    }

    playerHP = maxHP();
    px = width / 2;
    py = height - 100;

    enemyBullets.clear();
    timedBombs.clear();
    laserAttack = null;
  }
}

int maxHP() {
  return maxPlayerHP;
}


// =====================================================
// BOMB
// =====================================================

void clearEnemyAttacks() {
  if (bombs > 0 && !bossDefeated) {
    bombs--;

    invulnTimer = 60;
    bombFlashTimer = 8;

    enemyBullets.clear();
    timedBombs.clear();
    laserAttack = null;

    clearAttackCount++;
  }
}


// =====================================================
// KEY INPUT
// =====================================================

boolean keyPressedPreviously = false;

void keyPressed() {
  if (key == 'w' || key == 'W') upPressed = true;
  if (key == 's' || key == 'S') downPressed = true;
  if (key == 'a' || key == 'A') leftPressed = true;
  if (key == 'd' || key == 'D') rightPressed = true;

  // Bomb
  if (key == ' ' && !keyPressedPreviously) {
    clearEnemyAttacks();
    keyPressedPreviously = true;
  }
  // Left arrow dash
  if (key == CODED && keyCode == LEFT && !dashLeftHeld) {
    dashLeftHeld = true;
    startDash(-1);
  }
  // Right arrow dash
  if (key == CODED && keyCode == RIGHT && !dashRightHeld) {
    dashRightHeld = true;
    startDash(1);
  }
}

void keyReleased() {
  if (key == 'w' || key == 'W') upPressed = false;
  if (key == 's' || key == 'S') downPressed = false;
  if (key == 'a' || key == 'A') leftPressed = false;
  if (key == 'd' || key == 'D') rightPressed = false;

  if (key == ' ') {
    keyPressedPreviously = false;
  }
  if (key == CODED && keyCode == LEFT) {
    dashLeftHeld = false;
  }
  if (key == CODED && keyCode == RIGHT) {
    dashRightHeld = false;
  }
}

// =====================================================
// BOSS UPDATE
// =====================================================

void updateBoss() {
  if (enemies.size() == 0) return;

  Enemy e = enemies.get(0);

  e.update();
  e.display();
}

// =====================================================
// BOSS DEFEAT / PHASE TRANSITION
// =====================================================

void defeatBoss(Enemy e) {
  bossLives--;
  score += 1000;

  enemyBullets.clear();
  timedBombs.clear();
  playerBullets.clear();
  laserAttack = null;

  bossTransitionTimer = 90;

  if (bossLives <= 0) {
    bossDefeated = true;
    return;
  }

  e.hp = e.maxHP;
  e.phase++;

  e.fireTimer = 0;
  e.firstFireTimer = 0;
  e.secondFireTimer = 0;
  e.patternTimer = 0;
  e.spiralAngle = 0;

  if (e.phase >= 3) {
    e.chooseTwoPatterns();
  }

  int upgrade = int(random(3));

  if (upgrade == 0 || upgrade == 2) {
    e.bulletSpeedMultiplier *= 1.2;
  }

  if (upgrade == 1 || upgrade == 2) {
    e.bulletCountBonus += 2;
  }
}

// =====================================================
// ENEMY BULLET UPDATE
// =====================================================

void updateEnemyBullets() {
  for (int i = enemyBullets.size() - 1; i >= 0; i--) {
    if (i >= enemyBullets.size()) continue;

    Bullet b = enemyBullets.get(i);

    b.update();
    b.display();

    if (b.offscreen()) {
      enemyBullets.remove(i);
      continue;
    }

    if (invulnTimer <= 0 &&
        dist(px, py, b.x, b.y) < hitboxRadius + b.r) {

      int damage = b.damage;

      enemyBullets.remove(i);
      takeDamage(damage);

      // takeDamage() may clear the entire enemy bullet list.
      // Stop this loop to prevent accessing a cleared list.
      return;
    }
  }
}

// =====================================================
// TIMED BOMBS
// =====================================================

void updateTimedBombs() {
  for (int i = timedBombs.size() - 1; i >= 0; i--) {
    if (i >= timedBombs.size()) continue;

    TimedBomb b = timedBombs.get(i);

    b.update();
    b.display();

    if (b.exploded) {
      timedBombs.remove(i);
    }
  }
}

// =====================================================
// LASER UPDATE
// =====================================================

void updateLaser() {
  if (laserAttack == null) return;

  // Keep a local reference to the current laser.
  LaserAttack currentLaser = laserAttack;

  currentLaser.update();

  // The laser might have been cleared during update().
  // For example, when the player loses all HP.
  if (laserAttack != currentLaser) return;

  currentLaser.display();

  if (currentLaser.isFinished()) {
    laserAttack = null;
  }
}

// =====================================================
// HUD
// =====================================================

void drawHUD() {
  fill(255);
  textSize(17);
  textAlign(LEFT);

  text("Score: " + score, 20, 30);
  text("Lives: " + lives, 20, 55);
  text("HP: " + playerHP + " / " + maxPlayerHP, 20, 80);
  text("Bombs: " + bombs, 20, 105);
  text("Cleared Attacks [SPACE]: " + clearAttackCount, 20, 130);
  text("Dashes [LEFT / RIGHT]: " + dashUsesRemaining + " / 10", 20, 155);

  noStroke();
  fill(70);
  rect(20, 175, 150, 10);

  fill(80, 230, 120);
  rect(20, 175, 150 * (float)playerHP / maxPlayerHP, 10);

  if (enemies.size() > 0) {
    Enemy e = enemies.get(0);

    textAlign(CENTER);
    textSize(16);

    text("BOSS - PHASE " + e.phase, width / 2, 25);
    text("Boss Lives: " + bossLives, width / 2, 48);

    fill(70);
    rect(width / 2 - 150, 60, 300, 12);

    fill(255, 70, 100);
    rect(width / 2 - 150, 60,
      300 * (float)e.hp / e.maxHP, 12);
  }

  textAlign(LEFT);
}

void drawGameOver() {
  textAlign(CENTER);
  fill(255, 70, 70);
  textSize(50);
  text("GAME OVER", width / 2, height / 2);

  fill(255);
  textSize(20);
  text("Final Score: " + score, width / 2, height / 2 + 45);
}

void drawVictory() {
  textAlign(CENTER);
  fill(255, 220, 100);
  textSize(50);
  text("YOU WIN!", width / 2, height / 2);

  fill(255);
  textSize(20);
  text("Final Score: " + score, width / 2, height / 2 + 45);
}


// =====================================================
// BULLET CLASS
// =====================================================

class Bullet {
  float x, y;
  float vx, vy;
  float r;
  color c;
  int damage;

  Bullet(float x, float y, float vx, float vy,
         float r, color c, int damage) {

    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
    this.r = r;
    this.c = c;
    this.damage = damage;
  }
  void update() {
    x += vx;
    y += vy;
  }
  void display() {
    noStroke();
    fill(c);
    ellipse(x, y, r * 2, r * 2);
  }
  boolean offscreen() {
    return x < -50 || x > width + 50 ||
           y < -50 || y > height + 50;
  }
}

// =====================================================
// ENEMY / BOSS CLASS
// =====================================================

class Enemy {
  float x, y;

  float vx = 2;
  float vy = 1.5;

  int hp = 100;
  int maxHP = 100;

  int phase = 1;

  float bulletSpeedMultiplier = 1;
  int bulletCountBonus = 0;

  int fireTimer = 0;

  int firstFireTimer = 0;
  int secondFireTimer = 0;

  int patternTimer = 0;
  int patternIndex = 0;
  int secondPatternIndex = -1;

  float spiralAngle = 0;

  Enemy(float x, float y) {
    this.x = x;
    this.y = y;
  }

  void update() {
    move();

    if (bossTransitionTimer > 0) {
      return;
    }
    if (phase >= 3 && secondPatternIndex < 0) {
      chooseTwoPatterns();
    }
    if (phase < 3) {
      updateSingleAttack();
    } else {
      updateDualAttacks();
    }
  }

  void move() {
    x += vx;
    y += vy;

    if (x < 50 || x > width - 50) {
      vx *= -1;
    }
    if (y < 50 || y > height * 0.38) {
      vy *= -1;
    }

    if (frameCount % 70 == 0) {
      vx = random(1.5, 2.5) * (random(1) < 0.5 ? -1 : 1);
      vy = random(0.8, 1.8) * (random(1) < 0.5 ? -1 : 1);
    }
  }

  void updateSingleAttack() {
    int totalPatterns = (phase >= 2) ? 5 : 4;

    patternTimer++;

    if (patternTimer >= 180) {
      patternTimer = 0;

      patternIndex++;
      if (patternIndex >= totalPatterns) {
        patternIndex = 0;
      }
      fireTimer = 0;
    }
    fireTimer++;

    int interval = getAttackInterval(patternIndex);

    if (fireTimer >= interval) {
      fireTimer = 0;
      executeAttack(patternIndex);
    }
  }

  void updateDualAttacks() {
    patternTimer++;

    if (patternTimer >= 180) {
      patternTimer = 0;
      chooseTwoPatterns();

      firstFireTimer = 0;
      secondFireTimer = 0;
    }

    firstFireTimer++;
    secondFireTimer++;

    int firstInterval = getAttackInterval(patternIndex);
    int secondInterval = getAttackInterval(secondPatternIndex);

    if (firstFireTimer >= firstInterval) {
      firstFireTimer = 0;
      executeAttack(patternIndex);
    }
    if (secondFireTimer >= secondInterval) {
      secondFireTimer = 0;
      executeAttack(secondPatternIndex);
    }
  }

  void chooseTwoPatterns() {
    patternIndex = int(random(6));
    do {
      secondPatternIndex = int(random(6));
    } while (secondPatternIndex == patternIndex);
  }

  int getAttackInterval(int index) {
    switch (index) {
      case 0:
        return 65;

      case 1:
        return 30;

      case 2:
        return 7;

      case 3:
        return 45;

      case 4:
        return 100;

      case 5:
        return 30;
    }
    return 60;
  }

  void executeAttack(int index) {
    switch (index) {
      case 0:
        radialAttack();
        break;

      case 1:
        aimedAttack();
        break;

      case 2:
        spiralAttack();
        break;

      case 3:
        fanAttack();
        break;

      case 4:
        timedBombAttack();
        break;

      case 5:
        if (laserAttack == null) {
          laserAttack = new LaserAttack(x, y);
        }
        break;
    }
  }

  void radialAttack() {
    int count = 16 + bulletCountBonus;
    float speed = 3.2 * bulletSpeedMultiplier;

    for (int i = 0; i < count; i++) {
      float angle = TWO_PI * i / count;

      float bx = cos(angle) * speed;
      float by = sin(angle) * speed;

      enemyBullets.add(
        new Bullet(x, y, bx, by, 6,
          color(255, 100, 170), 1)
      );
    }
  }

  void aimedAttack() {
    int count = 3 + bulletCountBonus;

    float baseAngle = atan2(py - y, px - x);
    float speed = 4.0 * bulletSpeedMultiplier;

    for (int i = 0; i < count; i++) {
      float offset = (i - (count - 1) / 2.0) * 0.12;

      float angle = baseAngle + offset;

      enemyBullets.add(
        new Bullet(
          x, y,
          cos(angle) * speed,
          sin(angle) * speed,
          6,
          color(255, 220, 70),
          2
        )
      );
    }
  }

  void spiralAttack() {
    int streams = 2 + bulletCountBonus;
    float speed = 3.0 * bulletSpeedMultiplier;

    for (int i = 0; i < streams; i++) {
      float angle = spiralAngle + TWO_PI * i / streams;

      enemyBullets.add(
        new Bullet(
          x, y,
          cos(angle) * speed,
          sin(angle) * speed,
          5,
          color(100, 255, 140),
          1
        )
      );
    }
    spiralAngle += 0.12;
  }
  void fanAttack() {
    int count = 9 + bulletCountBonus;

    float baseAngle = atan2(py - y, px - x);
    float speed = 3.5 * bulletSpeedMultiplier;

    for (int i = 0; i < count; i++) {
      float offset = map(i, 0, count - 1, -PI / 3, PI / 3);
      float angle = baseAngle + offset;

      enemyBullets.add(
        new Bullet(
          x, y,
          cos(angle) * speed,
          sin(angle) * speed,
          6,
          color(190, 120, 255),
          2
        )
      );
    }
  }

  void timedBombAttack() {
    for (int i = 0; i < 5; i++) {
      float offset = radians(map(i, 0, 4, -40, 40));

      float angle = atan2(py - y, px - x) + offset;

      float speed = 1.6 * bulletSpeedMultiplier;

      timedBombs.add(
        new TimedBomb(
          x, y,
          cos(angle) * speed,
          sin(angle) * speed
        )
      );
    }
  }

  void display() {
    noStroke();

    fill(255, 70, 100);
    ellipse(x, y, 65, 65);

    fill(255, 180, 190);
    ellipse(x, y, 38, 38);

    fill(255);
    ellipse(x - 10, y - 5, 8, 8);
    ellipse(x + 10, y - 5, 8, 8);

    fill(255, 70, 100);
    ellipse(x - 10, y - 5, 3, 3);
    ellipse(x + 10, y - 5, 3, 3);
  }
}


// =====================================================
// TIMED BOMB CLASS
// =====================================================

class TimedBomb {
  float x, y;
  float vx, vy;

  int countdown = 105;
  boolean exploded = false;

  TimedBomb(float x, float y, float vx, float vy) {
    this.x = x;
    this.y = y;
    this.vx = vx;
    this.vy = vy;
  }

  void update() {
    if (exploded) return;

    x += vx;
    y += vy;

    countdown--;

    if (countdown <= 0) {
      explode();
    }
  }

  void explode() {
    if (exploded) return;

    exploded = true;

    if (enemies.size() == 0) return;

    int count = 12 + enemies.get(0).bulletCountBonus;
    float speed = 2.5 * enemies.get(0).bulletSpeedMultiplier;

    for (int i = 0; i < count; i++) {
      float angle = TWO_PI * i / count;

      enemyBullets.add(
        new Bullet(
          x, y,
          cos(angle) * speed,
          sin(angle) * speed,
          6,
          color(255, 150, 40),
          1
        )
      );
    }
  }

  void display() {
    if (exploded) return;

    float pulse = 1 + sin(frameCount * 0.25) * 0.2;

    noStroke();

    fill(255, 120, 30, 70);
    ellipse(x, y, 28 * pulse, 28 * pulse);

    fill(255, 170, 40);
    ellipse(x, y, 14, 14);

    fill(255);
    ellipse(x, y, 5, 5);
  }
}


// =====================================================
// LASER ATTACK CLASS
// =====================================================

class LaserAttack {
  float centerX;
  float startY;

  int warningTimer = 150;
  int activeTimer = 90;

  boolean firing = false;

  float[] beamWidths = {34, 42, 56, 42, 34};
  int[] beamDamage = {5, 7, 10, 7, 5};

  float laserFront = 0;
  float fadeAlpha = 255;


  LaserAttack(float x, float y) {
    centerX = x;
    startY = y + 20;
  }


  void update() {
    if (!firing) {
      warningTimer--;

      if (warningTimer <= 0) {
        firing = true;
        laserFront = 0;
        activeTimer = 90;
      }
    } else {
      activeTimer--;

      laserFront += 0.09;
      laserFront = constrain(laserFront, 0, 1);

      if (activeTimer <= 15) {
        fadeAlpha = map(activeTimer, 0, 15, 0, 255);
      } else {
        fadeAlpha = 255;
      }

      // Check player collision only when not invulnerable
      // and not currently dashing.
      if (invulnTimer <= 0 &&
        dashTimer <= 0 &&
        activeTimer > 15 &&
        laserFront >= 0.95) {

      int damage = getCollisionDamage();

      if (damage > 0) {
        takeDamage(damage);
        }
      }
    }
  }

  int getCollisionDamage() {
    float beamEnd = lerp(startY, height, laserFront);

    if (py < startY || py > beamEnd) {
      return 0;
    }
    float totalWidth = 0;

    for (int i = 0; i < beamWidths.length; i++) {
      float w = beamWidths[i];

      float left = centerX - totalWidth - w / 2;
      float right = left + w;

      if (px >= left && px <= right) {
        return beamDamage[i];
      }
      totalWidth += w;
    }
    return 0;
  }

  void display() {
    if (!firing) {
      drawWarningBeam();
    } else {
      drawActiveBeam();
    }
  }
  void drawWarningBeam() {
    float pulse = 0.5 + 0.5 * sin(frameCount * 0.12);

    float totalWidth = 0;

    for (int i = 0; i < beamWidths.length; i++) {
      float w = beamWidths[i];

      float left = centerX - totalWidth - w / 2;

      float alpha = 35 + pulse * 45;

      if (i == 2) {
        alpha += 35;
      }
      noStroke();
      fill(255, 40, 80, alpha);

      rect(left, startY, w, height - startY);

      totalWidth += w;
    }
  }

  void drawActiveBeam() {
    float beamEnd = lerp(startY, height, laserFront);

    float totalWidth = 0;

    for (int i = 0; i < beamWidths.length; i++) {
      float w = beamWidths[i];

      float left = centerX - totalWidth - w / 2;

      noStroke();
      fill(255, 30, 80, fadeAlpha * 0.25);
      rect(left - 7, startY, w + 14, beamEnd - startY);

      fill(255, 40, 90, fadeAlpha * 0.75);
      rect(left, startY, w, beamEnd - startY);

      fill(255, 180, 200, fadeAlpha * 0.65);
      rect(left + w * 0.35, startY,
           w * 0.3, beamEnd - startY);
      totalWidth += w;
    }
    stroke(255, 240, 255, fadeAlpha);
    strokeWeight(4);
    line(centerX - 150, beamEnd, centerX + 150, beamEnd);
    strokeWeight(1);
  }
  boolean isFinished() {
    return firing && activeTimer <= 0;
  }
}
