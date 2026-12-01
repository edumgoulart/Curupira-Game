shader_type canvas_item;
// Árvore do mapa com o Curupira atrás: abre um furo na copa em volta dele. Perto do Curupira a copa
// fica bem transparente e, mais longe, vai voltando aos poucos até ficar inteira; o resto da árvore
// não muda. O tronco nunca fica transparente: "tronco" é a linha (em pixels do desenho, na mesma
// conta do offset do Sprite2D) onde ele começa, e dela para baixo nada muda ("tronco" no dados.json).
// Os números vêm de cenario_mapa.gd (FURO_*).

uniform float tronco = 0.0;
// centro do furo (o meio do corpo do Curupira), na mesma conta de posição do mundo
uniform vec2 centro = vec2(0.0);
// até "raio" a copa fica com alfa_centro; daí até raio + borda ela volta a ficar inteira
uniform float raio = 64.0;
uniform float borda = 56.0;
uniform float alfa_centro = 0.2;
// o furo é mais alto que largo, como o Curupira: a distância na vertical conta menos
uniform float achatar = 0.7;
// 0 = sem furo, 1 = furo inteiro (cresce e some aos poucos)
uniform float forca = 0.0;

varying float y_local;
varying vec2 mundo;

void vertex() {
	y_local = VERTEX.y;
	mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	if (y_local < tronco) {
		// cada pixel do desenho (4×4 na tela) inteiro com a mesma transparência, sem degradê dentro dele
		vec2 p = (floor(mundo / 4.0) + 0.5) * 4.0;
		vec2 d = p - centro;
		d.y *= achatar;
		float fora = smoothstep(raio, raio + borda, length(d));
		COLOR.a *= mix(1.0, mix(alfa_centro, 1.0, fora), forca);
	}
}
