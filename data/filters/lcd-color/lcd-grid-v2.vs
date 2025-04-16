uniform vec3 RedSubpixel;   // vec3(1.0, 0.0, 0.0)
uniform vec3 GreenSubpixel; // vec3(0.0, 1.0, 0.0)
uniform vec3 BlueSubpixel;  // vec3(0.0, 0.0, 1.0)
uniform float OutGamma;     // 2.2

out mat3 colorMatrix;

void hs_main() {
  vec3 cred   = pow(RedSubpixel,   vec3(OutGamma));
  vec3 cgreen = pow(GreenSubpixel, vec3(OutGamma));
  vec3 cblue  = pow(BlueSubpixel,  vec3(OutGamma));

  colorMatrix = mat3(cred, cgreen, cblue);
}