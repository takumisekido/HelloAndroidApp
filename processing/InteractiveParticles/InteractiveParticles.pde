// Interactive Particle System
// - Move mouse to attract particles
// - Click to explode particles outward
// - Press 'r' to reset
// - Press 'c' to cycle color modes

ArrayList<Particle> particles;
int colorMode = 0;
boolean exploding = false;

void setup() {
  size(800, 600);
  colorMode(HSB, 360, 100, 100, 100);
  particles = new ArrayList<Particle>();
  for (int i = 0; i < 150; i++) {
    particles.add(new Particle(random(width), random(height)));
  }
}

void draw() {
  // Semi-transparent background for trail effect
  fill(0, 0, 10, 15);
  noStroke();
  rect(0, 0, width, height);

  for (Particle p : particles) {
    p.update();
    p.display();
  }

  // HUD
  fill(0, 0, 100, 80);
  textSize(12);
  text("Move: attract  |  Click: explode  |  R: reset  |  C: color mode", 10, height - 10);
}

void mousePressed() {
  // Explode particles away from mouse
  for (Particle p : particles) {
    PVector dir = PVector.sub(p.pos, new PVector(mouseX, mouseY));
    float d = dir.mag();
    if (d < 200) {
      dir.normalize();
      dir.mult(map(d, 0, 200, 20, 2));
      p.vel.add(dir);
    }
  }
}

void keyPressed() {
  if (key == 'r' || key == 'R') {
    particles.clear();
    for (int i = 0; i < 150; i++) {
      particles.add(new Particle(random(width), random(height)));
    }
  }
  if (key == 'c' || key == 'C') {
    colorMode = (colorMode + 1) % 3;
  }
}

class Particle {
  PVector pos;
  PVector vel;
  PVector acc;
  float size;
  float hue;
  float lifespan;

  Particle(float x, float y) {
    pos = new PVector(x, y);
    vel = PVector.random2D();
    vel.mult(random(0.5, 2));
    acc = new PVector(0, 0);
    size = random(4, 10);
    hue = random(360);
    lifespan = 100;
  }

  void update() {
    PVector mouse = new PVector(mouseX, mouseY);
    PVector attraction = PVector.sub(mouse, pos);
    float d = attraction.mag();

    // Attraction force toward mouse
    attraction.normalize();
    float strength = map(d, 0, 300, 0.8, 0.05);
    attraction.mult(strength);
    acc.add(attraction);

    // Slight repulsion when very close to mouse
    if (d < 50) {
      PVector repel = PVector.sub(pos, mouse);
      repel.normalize();
      repel.mult(map(d, 0, 50, 2.0, 0));
      acc.add(repel);
    }

    vel.add(acc);
    vel.limit(6);
    pos.add(vel);
    acc.mult(0);

    // Friction
    vel.mult(0.96);

    // Wrap around edges
    if (pos.x < 0)     pos.x = width;
    if (pos.x > width) pos.x = 0;
    if (pos.y < 0)     pos.y = height;
    if (pos.y > height) pos.y = 0;

    // Shift hue slowly
    hue = (hue + 0.5) % 360;
  }

  void display() {
    float speed = vel.mag();
    float alpha = map(speed, 0, 6, 60, 100);
    float currentSize = size + speed * 0.5;

    float h, s, b;
    switch (colorMode) {
      case 0: // Rainbow based on hue
        h = hue;
        s = 80;
        b = 100;
        break;
      case 1: // Color based on mouse distance
        float dist = dist(pos.x, pos.y, mouseX, mouseY);
        h = map(dist, 0, 400, 180, 360);
        s = 90;
        b = 100;
        break;
      case 2: // Color based on velocity
        h = map(speed, 0, 6, 120, 0);
        s = 100;
        b = 100;
        break;
      default:
        h = hue; s = 80; b = 100;
    }

    noStroke();
    // Glow effect: outer soft circle
    fill(h, s, b, alpha * 0.3);
    ellipse(pos.x, pos.y, currentSize * 2.5, currentSize * 2.5);
    // Core circle
    fill(h, s, b, alpha);
    ellipse(pos.x, pos.y, currentSize, currentSize);
  }
}
