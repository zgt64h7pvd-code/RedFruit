shader_type sky;

uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec4 sky_color : source_color = vec4(0.0, 0.0, 0.0, 1.0);
uniform vec4 cloud_color : source_color = vec4(0.2, 0.2, 0.2, 1.0);
uniform float cloud_speed : hint_range(0.0, 1.0) = 0.05;

void sky() {
    // 時間の経過を使って、強制的にUV（座標）を動かします
    vec2 moving_uv = SKY_COORDS;
    moving_uv.x += TIME * cloud_speed;
    moving_uv.y += TIME * (cloud_speed * 0.2); // 斜めに動かして不気味さを演出

    // ノイズテクスチャから雲の形を読み込む
    float noise_value = texture(noise_tex, moving_uv).r;

    // 空の色と雲の色をブレンドする
    vec3 final_color = mix(sky_color.rgb, cloud_color.rgb, noise_value);
    
    COLOR = final_color;
}
