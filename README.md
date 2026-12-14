# CG Assignments – Lab 3 README

## 1. 完成的項目

| 項目 | 函式 | 狀態 |
|---|---|---|
| Rotation Matrix (X / Y / Z) | `Matrix4::makeRotX / makeRotY / makeRotZ` | ✅ |
| Model Matrix | `GameObject::localToWorld()` | ✅ |
| View Matrix | `Camera::setPositionOrientation()` | ✅ |
| Projection Matrix | `Camera::setSize()` | ✅ |
| Depth Buffer | `util::getDepth()` | ✅ |
| Camera Control | `HW3::cameraControl()` | ✅ |
| Backculling | `GameObject::debugDraw()` | ✅ |
| Bonus: 3D Clipping | `GameObject::drawClippedLine()` | ✅ |



## 3. 實作說明

本作業所有矩陣皆為 **row-major**（`m[row*4+col]`），採 **column vector** 慣例，座標系為右手系，**Y 軸向上**，相機在眼空間中看向 −Z。

### 3.1 旋轉矩陣

```java
void makeRotX(float a) { // pitch
    float c = cos(a), sn = sin(a);
    makeIdentity();
    m[5] = c;  m[6]  = -sn;
    m[9] = sn; m[10] = c;
}
void makeRotY(float a) { // yaw
    float c = cos(a), sn = sin(a);
    makeIdentity();
    m[0] = c;   m[2]  = sn;
    m[8] = -sn; m[10] = c;
}
void makeRotZ(float a) { // roll
    float c = cos(a), sn = sin(a);
    makeIdentity();
    m[0] = c;  m[1] = -sn;
    m[4] = sn; m[5] = c;
}
```

**Yaw / Pitch / Roll**：因為本系統 Y 軸為上，繞 **Y 軸 = Yaw**（左右轉頭）、繞 **X 軸 = Pitch**（上下點頭）、繞 **Z 軸 = Roll**（左右歪頭）。

### 3.2 Model Matrix

`worldToLocal()` 的順序為 `S⁻¹ · Rz⁻¹ · Rx⁻¹ · Ry⁻¹ · T⁻¹`，其反矩陣即為 model matrix：

```java
M = T · Ry · Rx · Rz · S
```

先縮放，再依 Z → X → Y 旋轉，最後平移到世界座標，與 `worldToLocal()` 互為反矩陣。

### 3.3 View Matrix

給定 `pos` 與 `lookat`：

```
f = normalize(lookat - pos)        // forward
r = normalize(f × up)              // right   (up = (0,1,0))
u = r × f                          // true up
```

View matrix 為：

```
|  r.x   r.y   r.z   -r·pos |
|  u.x   u.y   u.z   -u·pos |
| -f.x  -f.y  -f.z    f·pos |
|   0     0     0       1   |
```

前三列是把世界座標投影到相機座標軸上（旋轉），最後一欄是先把相機移到原點（平移）。第三列使用 `-f` 是因為眼空間看向 −Z。

### 3.4 Projection Matrix

```java
float fov = radians(GH_FOV);
float t = 1.0f / tan(fov / 2.0f);
m[0]  = t / aspect;
m[5]  = t;
m[10] = -(f + n) / (f - n);
m[11] = -2 * f * n / (f - n);
m[14] = -1;
```

- `aspect = w / h`，`t = cot(fov/2)`。
- 第四列 `m[14] = -1` 使得 `w_clip = -z_eye`，之後除以 w 就產生透視縮小效果。
- z 會被映射到 NDC 的 [-1, 1]（近平面 → -1，遠平面 → 1）。這與 `Camera::inverseProjection()` 的假設（`m[11]=d, m[14]=e`）一致，也與 `GH_DEPTH` 初始值 1.0 搭配（比較 `GH_DEPTH[index] > z`）。

### 3.5 Depth Buffer

以三角形頂點 A、B、C 對點 (x, y) 計算重心座標 (w0, w1, w2)，再線性內插 z：

```java
z = w0 * A.z + w1 * B.z + w2 * C.z;
```


### 3.6 Camera Control

支援鍵盤與滑鼠：

| 操作 | 功能 |
|---|---|
| W / S | 沿視線方向前進 / 後退 |
| A / D | 左右平移 |
| Q / E | 下降 / 上升 |
| 方向鍵 | 左右轉 yaw、上下轉 pitch |
| 滑鼠右鍵拖曳（畫布內） | 轉動視角 |

做法是維護 `camYaw`、`camPitch` 兩個角度：

```java
fwd   = ( sin(yaw)*cos(pitch), sin(pitch), cos(yaw)*cos(pitch) );
right = ( -cos(yaw), 0, sin(yaw) );
lookat = cam_position + fwd;
main_camera.setPositionOrientation(cam_position, lookat);
```

- yaw = 0 時看向 +Z，與原本預設視角（從 z = −10 看向原點）相同。
- pitch 限制在 ±(90° − 0.01 rad) 以內，避免 forward 與 up 平行導致 `f × up` 為零向量。


### 3.7 Backculling

對每個三角形，先把三個頂點乘上 MVP 得到 clip-space 座標 `(x, y, z, w)`，再計算：

```
det = | x0 y0 w0 |
      | x1 y1 w1 |
      | x2 y2 w2 |
```

此行列式的正負等於螢幕上三角形的繞向（w 為 1 時即為有號面積的兩倍）：

- `det > 0`：逆時針 → 正面，繪製
- `det <= 0`：順時針 → 背面，跳過

使用 clip space 的行列式而非先除以 w，好處是不需要先處理 w ≤ 0 的頂點，數值上也比較穩定。若模型的頂點繞向相反，將判斷改為 `det >= 0` 即可。

### 3.8 Bonus：3D Clipping

在 **clip space**（尚未除以 w）以 **Liang–Barsky** 演算法，將每條邊對 6 個裁切平面裁切：

```
-w ≤ x ≤ w,  -w ≤ y ≤ w,  -w ≤ z ≤ w
```

對每個平面，令 `d = w ± coord`（≥ 0 為內側）：

1. 兩端點的 d 皆 < 0 → 整條線段在外側，直接丟棄。
2. 起點在外 → 更新進入參數 `t0 = max(t0, da / (da - db))`。
3. 終點在外 → 更新離開參數 `t1 = min(t1, da / (da - db))`。
4. 若 `t0 > t1` → 線段不可見。

全部平面處理完後，以 `t0 ~ t1` 重新內插出新端點，再除以 w、映射到螢幕座標並呼叫 `CGLine`。

必須在除以 w **之前**裁切，因為相機後方（w ≤ 0）的點在透視除法後會被翻轉到錯誤的位置，無法再判斷；近平面的裁切同時解決了這個問題。

> 僅在 `debugDraw()`（線框）實作；填色用的 `Draw()` 未做裁切。


## 4.結果
<img width="743" height="465" alt="image" src="https://github.com/user-attachments/assets/8f5219f0-05b1-41e5-8345-00024337b210" />
<img width="744" height="464" alt="image" src="https://github.com/user-attachments/assets/872ea9e0-a549-4e7c-a8d0-7b29ad1bcf02" />

## 5. LLM 使用說明

本Hakcmd使用 Claude協助完成。
