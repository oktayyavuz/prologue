#version 440
// Çapraz parçalar: açılış ekranındaki kesimin aynısı. Her parça kendi eğimi boyunca kayar.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 renk;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float ilerleme;   // 0: eski sahne, 1: yeni sahne
    float genislik;
    float yukseklik;
};
layout(binding = 1) uniform sampler2D eski;
layout(binding = 2) uniform sampler2D yeni;

const float PARCA = 8.0;
const float GECIKME = 0.055;

void main() {
    vec2 k = qt_TexCoord0;
    float egim = yukseklik / 5.0 / genislik;
    float p = floor((k.x + egim * k.y) / ((1.0 + egim) / PARCA));
    float t = clamp((ilerleme - p * GECIKME) / (1.0 - (PARCA - 1.0) * GECIKME), 0.0, 1.0);
    float kalan = pow(1.0 - t, 4.0);
    float yon = mod(p, 2.0) < 0.5 ? -1.0 : 1.0;
    float d = yon * kalan;
    vec2 n = vec2(k.x + egim * d, k.y - d);
    n.x = n.x > 1.0 ? 2.0 - n.x : abs(n.x);   // kenardan taşan yer aynalanır
    bool icerde = n.y >= 0.0 && n.y <= 1.0 && t > 0.0;
    // eski sahne, üstüne yenisi inerken hafifçe kararır
    vec4 e = texture(eski, k) * vec4(vec3(1.0 - 0.45 * t), 1.0);
    renk = (icerde ? texture(yeni, clamp(n, 0.0, 1.0)) : e) * qt_Opacity;
}
