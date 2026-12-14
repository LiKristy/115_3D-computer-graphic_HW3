import javax.swing.JFileChooser;
import javax.swing.filechooser.FileNameExtensionFilter;

public Vector4 renderer_size;
static public float GH_FOV = 45.0f;
static public float GH_NEAR_MIN = 1e-3f;
static public float GH_NEAR_MAX = 1e-1f;
static public float GH_FAR = 1000.0f;

public boolean debug = true;

public float[] GH_DEPTH;
public PImage renderBuffer;

Engine engine;
Camera main_camera;
Vector3 cam_position;
Vector3 lookat;

void setup() {
    size(1000, 600);
    renderer_size = new Vector4(20, 50, 520, 550);
    cam_position = new Vector3(0, 0, -10);
    lookat = new Vector3(0, 0, 0);
    setDepthBuffer();
    main_camera = new Camera();
    engine = new Engine();

}

void setDepthBuffer(){
    renderBuffer = new PImage(int(renderer_size.z - renderer_size.x) , int(renderer_size.w - renderer_size.y));
    GH_DEPTH = new float[int(renderer_size.z - renderer_size.x) * int(renderer_size.w - renderer_size.y)];
    for(int i = 0 ; i < GH_DEPTH.length;i++){
        GH_DEPTH[i] = 1.0;
        renderBuffer.pixels[i] = color(1.0*250);
    }
}

void draw() {
    background(255);

    engine.run();
    cameraControl();
}

String selectFile() {
    JFileChooser fileChooser = new JFileChooser();
    fileChooser.setCurrentDirectory(new File("."));
    fileChooser.setFileSelectionMode(JFileChooser.FILES_ONLY);
    FileNameExtensionFilter filter = new FileNameExtensionFilter("Obj Files", "obj");
    fileChooser.setFileFilter(filter);

    int result = fileChooser.showOpenDialog(null);
    if (result == JFileChooser.APPROVE_OPTION) {
        String filePath = fileChooser.getSelectedFile().getAbsolutePath();
        return filePath;
    }
    return "";
}
// Camera orientation (radians). yaw = 0 looks toward +Z (the initial view).
float camYaw = 0.0f;
float camPitch = 0.0f;
boolean camDragging = false;

void cameraControl(){
    // Keyboard: W/S forward/back, A/D strafe left/right, Q/E down/up,
    //           arrow keys rotate the view (left/right = yaw, up/down = pitch).
    // Mouse   : hold the RIGHT button and drag inside the canvas to look around.
    float moveSpeed = 0.15f;
    float rotSpeed = 0.03f;
    float mouseSens = 0.005f;

    // ---- mouse look (polled, so no extra event callbacks are needed) ----
    boolean inCanvas = mouseX >= renderer_size.x && mouseX <= renderer_size.z
                    && mouseY >= renderer_size.y && mouseY <= renderer_size.w;
    if (mousePressed && mouseButton == RIGHT) {
        if (!camDragging && inCanvas) camDragging = true;
        if (camDragging) {
            camYaw   -= (mouseX - pmouseX) * mouseSens;   // drag right -> look right
            camPitch -= (mouseY - pmouseY) * mouseSens;   // drag up    -> look up
        }
    } else {
        camDragging = false;
    }

    // ---- keyboard rotation ----
    if (keyPressed && key == CODED) {
        if (keyCode == LEFT)  camYaw   += rotSpeed;   // yaw+ turns toward screen-left
        if (keyCode == RIGHT) camYaw   -= rotSpeed;
        if (keyCode == UP)    camPitch += rotSpeed;
        if (keyCode == DOWN)  camPitch -= rotSpeed;
    }
    camPitch = constrain(camPitch, -HALF_PI + 0.01f, HALF_PI - 0.01f);

    // forward / right vectors (right = forward x up, flattened onto XZ)
    float fx = sin(camYaw) * cos(camPitch);
    float fy = sin(camPitch);
    float fz = cos(camYaw) * cos(camPitch);
    float rx = -cos(camYaw);
    float rz = sin(camYaw);

    // ---- keyboard movement ----
    if (keyPressed && key != CODED) {
        float px = cam_position.x, py = cam_position.y, pz = cam_position.z;
        if (key == 'w' || key == 'W') { px += fx * moveSpeed; py += fy * moveSpeed; pz += fz * moveSpeed; }
        if (key == 's' || key == 'S') { px -= fx * moveSpeed; py -= fy * moveSpeed; pz -= fz * moveSpeed; }
        if (key == 'd' || key == 'D') { px += rx * moveSpeed; pz += rz * moveSpeed; }
        if (key == 'a' || key == 'A') { px -= rx * moveSpeed; pz -= rz * moveSpeed; }
        if (key == 'e' || key == 'E') { py += moveSpeed; }
        if (key == 'q' || key == 'Q') { py -= moveSpeed; }
        cam_position = new Vector3(px, py, pz);
    }

    lookat = new Vector3(cam_position.x + fx, cam_position.y + fy, cam_position.z + fz);
    main_camera.setPositionOrientation(cam_position, lookat);
}
