public class Camera {
    Matrix4 projection = new Matrix4();
    Matrix4 worldView = new Matrix4();
    int wid;
    int hei;
    float near;
    float far;
    Transform transform;

    Camera() {
        wid = 256;
        hei = 256;
        worldView.makeIdentity();
        projection.makeIdentity();
        transform = new Transform();
    }

    Matrix4 inverseProjection() {
        Matrix4 invProjection = Matrix4.Zero();
        float a = projection.m[0];
        float b = projection.m[5];
        float c = projection.m[10];
        float d = projection.m[11];
        float e = projection.m[14];
        invProjection.m[0] = 1.0f / a;
        invProjection.m[5] = 1.0f / b;
        invProjection.m[11] = 1.0f / e;
        invProjection.m[14] = 1.0f / d;
        invProjection.m[15] = -c / (d * e);
        return invProjection;
    }

    Matrix4 Matrix() {
        return projection.mult(worldView);
    }

    void setSize(int w, int h, float n, float f) {
        wid = w;
        hei = h;
        near = n;
        far = f;
        
        // TODO HW3
        // This function takes four parameters, which are 
        // the width of the screen, the height of the screen
        // the near plane and the far plane of the camera.
        // Where GH_FOV has been declared as a global variable.
        // Finally, pass the result into projection matrix.

        // GH_FOV is the vertical field of view (degrees).
        float fov = radians(GH_FOV);
        float aspect = (float) w / (float) h;
        float t = 1.0f / tan(fov / 2.0f);

        // Right-handed, camera looks down -Z, NDC z in [-1, 1] (row-major m[row*4+col])
        projection = Matrix4.Zero();
        projection.m[0]  = t / aspect;
        projection.m[5]  = t;
        projection.m[10] = -(f + n) / (f - n);
        projection.m[11] = -2.0f * f * n / (f - n);
        projection.m[14] = -1.0f;
    }

    void setPositionOrientation(Vector3 pos, float rotX, float rotY) {

    }

    void setPositionOrientation(Vector3 pos, Vector3 lookat) {
        // TODO HW3
        // This function takes two parameters, which are the position of the camera and
        // the point the camera is looking at.
        // We uses topVector = (0,1,0) to calculate the eye matrix.
        // Finally, pass the result into worldView matrix.

        Vector3 up = new Vector3(0, 1, 0);

        // forward (camera looks toward -Z in eye space)
        float fx = lookat.x - pos.x, fy = lookat.y - pos.y, fz = lookat.z - pos.z;
        float fl = sqrt(fx*fx + fy*fy + fz*fz);
        fx /= fl; fy /= fl; fz /= fl;

        // right = forward x up
        float rx = fy * up.z - fz * up.y;
        float ry = fz * up.x - fx * up.z;
        float rz = fx * up.y - fy * up.x;
        float rl = sqrt(rx*rx + ry*ry + rz*rz);
        rx /= rl; ry /= rl; rz /= rl;

        // true up = right x forward
        float ux = ry * fz - rz * fy;
        float uy = rz * fx - rx * fz;
        float uz = rx * fy - ry * fx;

        worldView = Matrix4.Identity();
        worldView.m[0]  = rx;  worldView.m[1]  = ry;  worldView.m[2]  = rz;  worldView.m[3]  = -(rx*pos.x + ry*pos.y + rz*pos.z);
        worldView.m[4]  = ux;  worldView.m[5]  = uy;  worldView.m[6]  = uz;  worldView.m[7]  = -(ux*pos.x + uy*pos.y + uz*pos.z);
        worldView.m[8]  = -fx; worldView.m[9]  = -fy; worldView.m[10] = -fz; worldView.m[11] = (fx*pos.x + fy*pos.y + fz*pos.z);
        worldView.m[12] = 0;   worldView.m[13] = 0;   worldView.m[14] = 0;   worldView.m[15] = 1;
    }
}
